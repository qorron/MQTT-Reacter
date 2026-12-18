# package statement does not match the file path
package Net::MQTT::Reacter::BrokenExamples::Elsewhere::WrongPackage;
use Moose;
extends 'Net::MQTT::Reacter::Basic';
has '+subscribe_topic', default => sub { ['x'] };
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
