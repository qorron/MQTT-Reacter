package Net::MQTT::Reacter::BrokenExamples::MissingDependency;
use Moose;
use Net::MQTT::Reacter::No::Such::Module;
extends 'Net::MQTT::Reacter::Basic';
sub react { return [] }
1;
