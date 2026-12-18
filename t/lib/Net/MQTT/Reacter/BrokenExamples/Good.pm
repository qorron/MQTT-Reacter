package Net::MQTT::Reacter::BrokenExamples::Good;
use Moose;
with 'Net::MQTT::Reacter::Roles::Basic';
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
