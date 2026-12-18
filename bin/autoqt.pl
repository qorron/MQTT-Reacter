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

# use lib qw( lib lib_private_examples /usr/local/lib/home_automation/perl );

use Net::MQTT::Reacter;
use Net::MQTT::Reacter::Reaction;

my $reaction_namespace = 'Net::MQTT::Reacter::MyReactions';
my $mqtt_host          = $ENV{MQTT_HOST} // '127.0.0.1';
my $verbose;
my $filter;
GetOptions(
    "namespace=s" => \$reaction_namespace,
    "host=s"      => \$mqtt_host,            # string
    "verbose"     => \$verbose,
    "filter=s"    => \$filter,
  )                                          # flag
  or die("Error in command line arguments\n");

$log->infof( 'Connecting to %s', $mqtt_host );
my $mqtt = Net::MQTT::Simple->new($mqtt_host);

my $r = Net::MQTT::Reacter->new( reaction_namespace => $reaction_namespace );
say join "\n", "Loading Plugins:", map { ref } $r->reactions->@*;
my %reactions;
for my $reactor ( $r->reactions->@* ) {
    say 'Checking: ' . ref $reactor;
    next if $filter && $filter ne ref $reactor;
    if ( $reactor->can_run ) {
        say sprintf( 'Loading %s because it can run.', ref($reactor) );
        for my $topic ( $reactor->subscribe_topic->@* ) {
            $reactions{$topic} = sub {
                say sprintf( 'Reactor for %s is a %s Message: %s',
                    $_[0], ref($reactor), $_[1] );
                my $reactions = $reactor->react(@_);
                if ( $reactions && ref $reactions eq 'ARRAY' && $reactions->@* )
                {
                    for my $reaction ( $reactions->@* ) {
                        if ( $reaction->retain ) {
                            $mqtt->retain( $reaction->topic,
                                $reaction->message );
                        }
                        else {
                            $mqtt->publish( $reaction->topic,
                                $reaction->message );
                        }
                    }
                }
            }
        }
    }
    else {
        say sprintf( 'Not loading %s because it can not run.', ref($reactor) );
    }
    say 'next..';
}

die "no reactors" unless keys %reactions;
say join "\n", "Subscribing to:", sort keys %reactions;

$mqtt->subscribe(%reactions);

say 'Subscriptions set, run';
$mqtt->run();
