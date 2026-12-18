package Net::MQTT::Reacter::BrokenExamples::Good;
use Moose;
extends 'Net::MQTT::Reacter::Basic';
has '+subscribe_topic', default => sub { ['x'] };
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
