package Net::MQTT::Reacter::BrokenExamples::DiesInNew;
use Moose;
with 'Net::MQTT::Reacter::Roles::Basic';
has 'needed', is => 'ro', required => 1;
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
