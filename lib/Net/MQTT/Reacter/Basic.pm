#!/usr/bin/env perl
package Net::MQTT::Reacter::Basic;

use 5.024;
use strict;
use warnings;
use Data::Dumper;

use Log::Any qw($log);
use Moose;

use namespace::autoclean;

# Base class for every reaction: extend it and implement react().
# It provides these features:
# - react_in_a_safe_way: eval'd execution of react() so errors do not crash the service.
# - can_run: override it (or compose Roles::HostFilter) to limit where a reaction runs.


has 'subscribe_topic',
  is       => 'ro',
  isa      => 'ArrayRef[Str]',
  required => 1,
  ;

# has 'payload',
#     is      => 'rw',
#     isa     => 'ArrayRef[ArrayRef]',
#     lazy    => 1,
#     builder => '_build_payload',
#     ;

sub react {
}


sub can_run {
	return 1;
}

# react( $topic, $message, $retain ): $retain is true for a retained message
# the broker replays on subscribe (e.g. at every service start), not a new event.
sub react_in_a_safe_way {
    my ($self, $topic, $message, $retain ) = @_;
    my @return;
    eval {
        @return = $self->react($topic, $message, $retain );
    };
    if ($@ )  {
		$log->errorf( "failed topic: %s\nmsg: >>%s<<\nError: %s", $topic, $message, $@ );
    }
    return @return;
}

42;

