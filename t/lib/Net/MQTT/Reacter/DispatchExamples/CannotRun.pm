package Net::MQTT::Reacter::DispatchExamples::CannotRun;
use Moose;
use Net::MQTT::Reacter::Reaction;
with 'Net::MQTT::Reacter::Roles::Basic';
has '+subscribe_topic', default => sub { ['room/#'] };
around 'can_run' => sub { 0 };
sub react { return [ Net::MQTT::Reacter::Reaction->new( topic => 'seen/CannotRun', message => 'x' ) ] }
__PACKAGE__->meta()->make_immutable();
1;
