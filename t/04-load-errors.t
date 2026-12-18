#!/usr/bin/env perl
use 5.024;
use strict;
use warnings;

use Test::More tests => 5;

use lib qw'lib t/lib';

use Net::MQTT::Reacter;

my $r = Net::MQTT::Reacter->new( reaction_namespace => 'Net::MQTT::Reacter::BrokenExamples' );

is_deeply(
    [ map {ref} $r->reactions->@* ],
    ['Net::MQTT::Reacter::BrokenExamples::Good'],
    'Only the working plugin is loaded'
);
ok( $r->has_load_errors, 'Load errors are reported' );

my %errors = map { $_->{plugin} => $_ } $r->load_errors->@*;
is_deeply(
    [ sort keys %errors ],
    [   'Net::MQTT::Reacter::BrokenExamples::DiesInNew',
        'Net::MQTT::Reacter::BrokenExamples::MissingDependency',
        'Net::MQTT::Reacter::BrokenExamples::WrongPackage',
    ],
    'Every broken plugin is listed'
);
is( $errors{'Net::MQTT::Reacter::BrokenExamples::MissingDependency'}{stage},
    'require', 'Missing dependency fails at require' );
like( $errors{'Net::MQTT::Reacter::BrokenExamples::WrongPackage'}{error},
    qr/package name/, 'Package/path mismatch is explained' );
