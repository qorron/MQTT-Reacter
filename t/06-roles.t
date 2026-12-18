#!/usr/bin/env perl
use 5.024;
use strict;
use warnings;

use Test::More tests => 8;
use Sys::Hostname;

use lib qw'lib t/lib';

use Net::MQTT::Reacter::Reaction;
use Net::MQTT::Reacter::ReactionExamples::StepDimmerSwitch;

# Counter: off resets the counter
my $dimmer = Net::MQTT::Reacter::ReactionExamples::StepDimmerSwitch->new;
my $level  = sub { $dimmer->react( 'x', qq({"action":"$_[0]"}) ) };
$level->('more') for 1 .. 3;
is( $dimmer->get_counter('default'), 3, 'Counter at 3 after three steps up' );
$level->('off');
is( $dimmer->get_counter('default'), 0, 'off resets the counter to 0' );
is_deeply( $level->('more'), $dimmer->single_counter_mapping->[1], 'next step up after off is level 1' );

# JSON is published compact, with stable key order
my $r = Net::MQTT::Reacter::Reaction->new( topic => 't', data => { b => 1, a => [ 'x', 'y' ] } );
is( $r->message, '{"a":["x","y"],"b":1}', 'Reaction data encoded as compact canonical JSON' );

# HostFilter works with the Basic class and with Roles::Basic
{
    package T::ClassHost;
    use Moose;
    extends 'Net::MQTT::Reacter::Basic';
    with 'Net::MQTT::Reacter::Roles::HostFilter';
    has '+subscribe_topic', default => sub { ['x'] };
}
{
    package T::RoleHost;
    use Moose;
    with 'Net::MQTT::Reacter::Roles::Basic', 'Net::MQTT::Reacter::Roles::HostFilter';
    sub react { }
}
for my $class (qw(T::ClassHost T::RoleHost)) {
    ok( $class->new( allowed_hosts => [hostname] )->can_run,         "$class runs on an allowed host" );
    ok( !$class->new( allowed_hosts => ['no-such-host'] )->can_run, "$class does not run elsewhere" );
}
