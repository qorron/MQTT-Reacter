#!/usr/bin/env perl
use 5.024;
use strict;
use warnings;
use Data::Dumper;
use DDP;

use Net::MQTT::Simple;
use Log::Any::Adapter ('Stderr');
use Getopt::Long;
use Log::Any qw($log);

# reactors and log messages deal in characters; print them as UTF-8
binmode STDOUT, ':encoding(UTF-8)';
binmode STDERR, ':encoding(UTF-8)';

# use lib qw( lib lib_private_examples /usr/local/lib/home_automation/perl );

use Net::MQTT::Reacter;
use Net::MQTT::Reacter::Reaction;

my $reaction_namespace = 'Net::MQTT::Reacter::MyReactions';
my $mqtt_host          = $ENV{MQTT_HOST} // '127.0.0.1';
my $verbose;
my $filter;
my $strict;
GetOptions(
    "namespace=s" => \$reaction_namespace,
    "host=s"      => \$mqtt_host,
    "verbose"     => \$verbose,
    "filter=s"    => \$filter,
    "strict"      => \$strict,    # die if any plugin fails to load
) or die("Error in command line arguments\n");

my $r = Net::MQTT::Reacter->new( reaction_namespace => $reaction_namespace );
say join "\n", "Loading Plugins:", map { ref } $r->reactions->@*;
if ( $r->has_load_errors ) {
    my $msg = join "\n", "Plugins that failed to load:",
      map { "  $_->{plugin} ($_->{stage}): $_->{error}" } $r->load_errors->@*;
    die "$msg\n" if $strict;
    warn "$msg\n";
}

$log->infof( 'Connecting to %s', $mqtt_host );
my $mqtt = Net::MQTT::Simple->new($mqtt_host);

my ( $dispatch, @filters ) = $r->build_dispatcher(
    only    => $filter,
    publish => sub {
        my $reaction = shift;
        if ( $reaction->retain ) {
            $mqtt->retain( $reaction->topic, $reaction->payload );
        }
        else {
            $mqtt->publish( $reaction->topic, $reaction->payload );
        }
    },
);
die "no reactors" unless @filters;

say join "\n", "Subscribing to:", @filters;
# every filter gets the same dispatcher, see Net::MQTT::Reacter::build_dispatcher
$mqtt->subscribe( map { $_ => $dispatch } @filters );

say 'Subscriptions set, run';
$mqtt->run();
