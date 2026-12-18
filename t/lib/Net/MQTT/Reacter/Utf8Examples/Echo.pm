package Net::MQTT::Reacter::Utf8Examples::Echo;
use Moose;
use Net::MQTT::Reacter::Reaction;
extends 'Net::MQTT::Reacter::Basic';
with 'Net::MQTT::Reacter::Roles::Json';
has '+subscribe_topic', default => sub { ['echo/#'] };
has 'received', is => 'rw';
has 'retained', is => 'rw';

# echo/text: echo the plain text; echo/json: decode JSON and re-encode it
sub react {
    my ( $self, $topic, $message, $retain ) = @_;
    $self->received($message);
    $self->retained($retain);
    my $data = $topic eq 'echo/json' ? $self->j->decode($message) : undef;
    return [
        Net::MQTT::Reacter::Reaction->new(
            topic => 'echoed',
            $data ? ( data => $data ) : ( message => $message )
        )
    ];
}
__PACKAGE__->meta()->make_immutable();
1;
