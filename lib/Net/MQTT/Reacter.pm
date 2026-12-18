#!/usr/bin/env perl

package Net::MQTT::Reacter;

use 5.024;
use strict;
use warnings;
use DDP;

use Moose;

use Log::Any qw($log);
use Module::Pluggable::Object;
use Net::MQTT::Simple ();
use Scalar::Util qw(refaddr);
use Encode ();
use namespace::autoclean;

#use lib qw'../lib lib t/lib';

has 'reactions',
    is      => 'rw',
    isa     => 'ArrayRef[Object]',
    traits  => ['Array'],
    handles => { add_reaction => 'push', },
    lazy    => 1,
    builder => '_build_reactions',
    ;

has 'reaction_namespace',
    is      => 'rw',
    isa     => 'Str',
    default => 'Net::MQTT::Reacter::Reaction',
    ;


has 'load_errors',
    is      => 'ro',
    isa     => 'ArrayRef[HashRef]',
    default => sub { [] },
    traits  => ['Array'],
    handles => {
        _add_load_error => 'push',
        has_load_errors => 'count',
    },
    documentation => 'Plugins that could not be loaded: { plugin, stage, error }',
    ;

# Plugins that fail to load are logged, recorded in load_errors and skipped,
# so a host missing another host's dependencies still starts. Callers decide
# whether load errors are fatal (see autoqt.pl --strict and the tests).
sub _build_reactions {
    my $self   = shift;
    my $finder = Module::Pluggable::Object->new(
        search_path      => [ $self->reaction_namespace ],
        inner            => 0,
        require          => 1,
        on_require_error => sub { $self->_load_failed( require => @_ ) },
    );

    my @reactions;
    for my $plugin ( $finder->plugins ) {
        # A file whose package statement does not match its path loads fine
        # but leaves the expected package empty.
        unless ( $plugin->can('new') ) {
            $self->_load_failed( instantiate => $plugin,
                'package has no new() - does the package name match the file path?' );
            next;
        }
        my $obj = eval { $plugin->new };
        if ( my $err = $@ ) {
            $self->_load_failed( instantiate => $plugin, $err );
            next;
        }
        push @reactions, $obj;
    }
    return \@reactions;
}

# load plugins at construction, so load_errors is complete right away
sub BUILD { $_[0]->reactions }

sub _load_failed {
    my ( $self, $stage, $plugin, $err ) = @_;
    # a plugin found in several @INC dirs is attempted once per dir
    return 0 if grep { $_->{plugin} eq $plugin } $self->load_errors->@*;
    $log->errorf( 'Could not %s plugin %s: %s', $stage, $plugin, $err );
    $self->_add_load_error( { plugin => $plugin, stage => $stage, error => $err } );
    return 0;    # tell Module::Pluggable to skip it
}

# Returns ( $dispatch, @topic_filters ).
#
# Net::MQTT::Simple only calls the first subscription callback whose filter
# matches a topic, so subscribe every filter to the same $dispatch:
#   $mqtt->subscribe( map { $_ => $dispatch } @topic_filters );
# $dispatch then hands the message to every runnable reactor with a matching
# filter (once per reactor), passing on the retain flag, and calls $args{publish}->($reaction) for each
# Net::MQTT::Reacter::Reaction returned.
#
# UTF-8: reactors work with character strings. Incoming payloads are decoded
# from UTF-8 here (payloads that are not valid UTF-8, i.e. binary data, are
# passed on unchanged); publish the outgoing bytes with $reaction->payload.
#
# Options: publish (required coderef), only (reactor class name to restrict to).
sub build_dispatcher {
    my ( $self, %args ) = @_;
    my $publish = $args{publish} or die 'build_dispatcher needs publish';

    my ( @routes, %filters );
    for my $reactor ( $self->reactions->@* ) {
        next if $args{only} && $args{only} ne ref $reactor;
        unless ( $reactor->can_run ) {
            $log->infof( 'Not loading %s because it can not run.', ref $reactor );
            next;
        }
        $log->infof( 'Loading %s because it can run.', ref $reactor );
        for my $topic_filter ( $reactor->subscribe_topic->@* ) {
            push @routes,
              [ Net::MQTT::Simple::filter_as_regex($topic_filter), $reactor ];
            $filters{$topic_filter}++;
        }
    }

    my $dispatch = sub {
        my ( $topic, $raw, $retain ) = @_;
        my $message = _decode_payload($raw);
        my %seen;
        for my $route (@routes) {
            my ( $regex, $reactor ) = @$route;
            next unless $topic =~ $regex;
            next if $seen{ refaddr $reactor }++;    # overlapping filters: react once
            $log->infof( 'Reactor for %s is a %s Message: %s',
                $topic, ref $reactor, $message );
            # list context: react_in_a_safe_way returns a list
            my ($reactions) = $reactor->react_in_a_safe_way( $topic, $message, $retain );
            next unless ref $reactions eq 'ARRAY';
            $publish->($_) for $reactions->@*;
        }
    };

    return ( $dispatch, sort keys %filters );
}

sub _decode_payload {
    my $bytes = shift;
    return $bytes unless defined $bytes;
    my $chars = eval {
        Encode::decode( 'UTF-8', $bytes, Encode::FB_CROAK | Encode::LEAVE_SRC );
    };
    return defined $chars ? $chars : $bytes;
}

__PACKAGE__->meta()->make_immutable();

42;

