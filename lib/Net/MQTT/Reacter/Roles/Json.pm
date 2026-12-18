#!/usr/bin/perl

package Net::MQTT::Reacter::Roles::Json;

use 5.024;
use strict;
use warnings;
use Data::Dumper;

use Moose::Role;

use Log::Any qw($log);
use JSON;
use namespace::autoclean;

has 'j',
	is      => 'ro',
	isa     => 'JSON',
	lazy    => 1,
	builder => '_build_j',
	;

sub _build_j {
	my $self = shift;
	return JSON->new->canonical;
}




42;

