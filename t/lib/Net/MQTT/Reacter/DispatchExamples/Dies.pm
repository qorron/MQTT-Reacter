package Net::MQTT::Reacter::DispatchExamples::Dies;
use Moose;
extends 'Net::MQTT::Reacter::Basic';
has '+subscribe_topic', default => sub { ['room/#'] };
sub react { die "boom\n" }
__PACKAGE__->meta()->make_immutable();
1;
