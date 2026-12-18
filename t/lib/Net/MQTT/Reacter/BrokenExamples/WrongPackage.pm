# package statement does not match the file path
package Net::MQTT::Reacter::BrokenExamples::Elsewhere::WrongPackage;
use Moose;
with 'Net::MQTT::Reacter::Roles::Basic';
sub react { return [] }
__PACKAGE__->meta()->make_immutable();
1;
