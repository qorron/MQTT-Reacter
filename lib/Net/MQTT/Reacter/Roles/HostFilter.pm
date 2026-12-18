#!/usr/bin/env perl

package Net::MQTT::Reacter::Roles::HostFilter;

use 5.024;
use strict;
use warnings;
use DDP;

use Sys::Hostname;
use Log::Any qw($log);
use Moose::Role;

use namespace::autoclean;

has 'allowed_hosts',
  is  => 'ro',
  isa => 'ArrayRef[Str]',
  default => sub { [] },
  ;

around 'can_run' => sub {
    my ( $orig, $self, @args ) = @_;
    my $hostname = hostname;
    return 0 unless grep { $hostname eq $_ } $self->allowed_hosts->@*;
    return $self->$orig(@args);
  };

1;
