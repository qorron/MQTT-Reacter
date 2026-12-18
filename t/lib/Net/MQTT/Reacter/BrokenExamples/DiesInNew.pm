package Net::MQTT::Reacter::BrokenExamples::DiesInNew;
use Moose;
extends 'Net::MQTT::Reacter::Basic';
has 'needed', is => 'ro', required => 1;
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
