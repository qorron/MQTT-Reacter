package Net::MQTT::Reacter::DispatchExamples::Overlap;
use Moose;
use Net::MQTT::Reacter::Reaction;
extends 'Net::MQTT::Reacter::Basic';
has '+subscribe_topic', default => sub { ['room/+', 'room/kitchen'] };
sub react {
    my ( $self, $topic, $message ) = @_;
    return [ Net::MQTT::Reacter::Reaction->new( topic => 'seen/Overlap', message => $topic ) ];
}
__PACKAGE__->meta()->make_immutable();
1;
