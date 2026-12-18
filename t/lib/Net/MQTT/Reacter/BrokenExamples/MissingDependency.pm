package Net::MQTT::Reacter::BrokenExamples::MissingDependency;
use Moose;
use Net::MQTT::Reacter::No::Such::Module;
with 'Net::MQTT::Reacter::Roles::Basic';
sub react { return [] }
1;
