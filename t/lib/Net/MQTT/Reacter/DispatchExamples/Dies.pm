package Net::MQTT::Reacter::DispatchExamples::Dies;
use Moose;
with 'Net::MQTT::Reacter::Roles::Basic';
has '+subscribe_topic', default => sub { ['room/#'] };
sub react { die "boom\n" }
__PACKAGE__->meta()->make_immutable();
1;
