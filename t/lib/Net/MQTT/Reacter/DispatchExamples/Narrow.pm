package Net::MQTT::Reacter::DispatchExamples::Narrow;
use Moose;
use Net::MQTT::Reacter::Reaction;
extends 'Net::MQTT::Reacter::Basic';
has '+subscribe_topic', default => sub { ['room/kitchen'] };
sub react {
    my ( $self, $topic, $message ) = @_;
    return [ Net::MQTT::Reacter::Reaction->new( topic => 'seen/Narrow', message => $topic ) ];
}
__PACKAGE__->meta()->make_immutable();
1;
