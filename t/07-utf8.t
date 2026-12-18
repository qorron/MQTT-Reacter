#!/usr/bin/env perl
use 5.024;
use strict;
use warnings;
use utf8;

use Test::More tests => 11;

use lib qw'lib t/lib';

use Net::MQTT::Reacter;
use Net::MQTT::Reacter::Reaction;

# outgoing: characters are published as UTF-8 bytes
is( Net::MQTT::Reacter::Reaction->new( topic => 't', message => 'Tür 5€' )->payload,
    "T\xc3\xbcr 5\xe2\x82\xac", 'Plain message published as UTF-8' );
is( Net::MQTT::Reacter::Reaction->new( topic => 't', data => { t => 'Tür' } )->payload,
    qq({"t":"T\xc3\xbcr"}), 'JSON data published as UTF-8' );
is( Net::MQTT::Reacter::Reaction->new( topic => 't', message => 'ON' )->payload,
    'ON', 'ASCII is unchanged' );

# incoming: payloads are decoded before reactors see them
my $r = Net::MQTT::Reacter->new( reaction_namespace => 'Net::MQTT::Reacter::Utf8Examples' );
my ($echo) = $r->reactions->@*;
my @out;
my ($dispatch) = $r->build_dispatcher( publish => sub { push @out, shift->payload } );

my $kueche = "K\xc3\xbcche";    # bytes as they arrive from the broker
$dispatch->( 'echo/text', $kueche );
is( $echo->received, 'Küche', 'Reactor sees characters, not UTF-8 bytes' );
is( $out[-1], $kueche, 'Plain text round-trips byte for byte' );

$dispatch->( 'echo/json', qq({"room":"$kueche"}) );
is( $out[-1], qq({"room":"$kueche"}), 'JSON round-trips byte for byte' );

my $binary = "\xff\xfe\x00\x01";
$dispatch->( 'echo/text', $binary );
is( $echo->received, $binary, 'Invalid UTF-8 (binary) is passed on unchanged' );

# Net::MQTT::Simple warns about and re-encodes strings it cannot downgrade
ok( utf8::downgrade( my $copy = $out[1], 1 ), 'Payload is a byte string Net::MQTT::Simple sends as-is' );

$dispatch->( 'echo/text', 'plain' );
is( $echo->received, 'plain', 'ASCII payloads unchanged' );

# the retain flag reaches react()
$dispatch->( 'echo/text', 'old', 1 );
ok( $echo->retained, 'Retained message is flagged' );
$dispatch->( 'echo/text', 'new', 0 );
ok( !$echo->retained, 'Live message is not flagged' );
