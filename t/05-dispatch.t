#!/usr/bin/env perl
use 5.024;
use strict;
use warnings;

use Test::More tests => 7;

use lib qw'lib t/lib';

use Net::MQTT::Reacter;

my $r = Net::MQTT::Reacter->new( reaction_namespace => 'Net::MQTT::Reacter::DispatchExamples' );
ok( !$r->has_load_errors, 'All dispatch examples loaded' ) or diag explain $r->load_errors;

my @published;
my ( $dispatch, @filters ) = $r->build_dispatcher( publish => sub { push @published, shift->topic } );

is_deeply( \@filters, [ 'garden/+', 'room/#', 'room/+', 'room/kitchen' ],
    'Each filter subscribed once, runnable reactors only' );

sub seen_for {
    my $topic = shift;
    @published = ();
    $dispatch->( $topic, 'payload' );
    return [ sort @published ];
}

is_deeply(
    seen_for('room/kitchen'),
    [ 'seen/Narrow', 'seen/Overlap', 'seen/Wide' ],
    'Overlapping filters: every matching reactor reacts, each exactly once; a dying reactor does not stop the others'
);
is_deeply( seen_for('room/bath'), [ 'seen/Overlap', 'seen/Wide' ], 'Single-level wildcard' );
is_deeply( seen_for('room/bath/lamp'), ['seen/Wide'], 'Multi-level wildcard' );
is_deeply( seen_for('garden/pond'), ['seen/Other'], 'Unrelated reactor' );

my ( undef, @only ) = $r->build_dispatcher( publish => sub { }, only => 'Net::MQTT::Reacter::DispatchExamples::Other' );
is_deeply( \@only, ['garden/+'], 'only => restricts to one reactor' );
