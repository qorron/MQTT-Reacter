#!/usr/bin/perl

package Net::MQTT::Reacter::Reaction;

use 5.024;
use strict;
use warnings;
use DDP;

use Moose;

use Log::Any qw($log);
use Encode ();
use namespace::autoclean;

with 'Net::MQTT::Reacter::Roles::Json';

has 'retain',
  is      => 'rw',
  isa     => 'Bool',
  default => 0,
  ;
# NOTE: not used yet: Net::MQTT::Simple only publishes with QoS 0.
has 'qos',
  is      => 'rw',
  isa     => 'Int',
  default => 0,
  ;
has 'topic',
  is       => 'rw',
  isa      => 'Str',
  required => 1,
  ;

has 'message',
  is      => 'rw',
  isa     => 'Str',
  lazy    => 1,
  builder => '_build_message',
  ;
has 'data',
  is  => 'rw',
  isa => 'Any',
  ;

sub _build_message {
    my $self = shift;
    my $d    = $self->data;
    my $ref  = ref $d;
    if ( $ref =~ /^(?:ARRAY|HASH)$/ ) {
        return $self->j->encode($d);
    }
    else {
        return $self->data;
    }
}
# The message as UTF-8 encoded bytes: this is what goes over the wire.
# message itself is a character string (like everything reactors see).
sub payload {
    my $self    = shift;
    my $message = $self->message;
    return $message unless defined $message;
    return Encode::encode( 'UTF-8', $message );
}

1;

