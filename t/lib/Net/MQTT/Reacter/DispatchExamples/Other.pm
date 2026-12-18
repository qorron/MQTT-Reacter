package Net::MQTT::Reacter::DispatchExamples::Other;
use Moose;
use Net::MQTT::Reacter::Reaction;
with 'Net::MQTT::Reacter::Roles::Basic';
has '+subscribe_topic', default => sub { ['garden/+'] };
sub react {
    my ( $self, $topic, $message ) = @_;
    return [ Net::MQTT::Reacter::Reaction->new( topic => 'seen/Other', message => $topic ) ];
}
__PACKAGE__->meta()->make_immutable();
1;
