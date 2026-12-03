package MkMan::XHTML;
use parent -norequire, 'Pod::Simple::XHTML';
BEGIN { require Pod::Simple::XHTML; }

sub new
{
	my ($class, %arg) = @_;
	my $self = $class->SUPER::new;
	$self->{mk} = \%arg;
	$self->{mk_anchors} = [];
	$self->html_header('');
	$self->html_footer('');
	$self->html_h_level(2);
	$self->anchor_items(1);
	# the same output whether or not HTML::Entities is installed
	$self->html_encode_chars(q{&<>"'});
	$self->index(0);
	$self->backlink(0);
	$self->complain_stderr(1);
	$self;
}

# Every id that we make goes into xref.json, with what it was made
# from: that is how links into this page find it.
sub idify
{
	my ($self, $t, $not_unique) = @_;
	my $id = $self->SUPER::idify($t, $not_unique);
	# Some Pod::Simple versions pass the formatted HTML of the
	# heading.  Links name it as plain text.
	(my $plain = $t) =~ s/<[^>]*>//g;
	my %ent = (lt => '<', gt => '>', quot => '"', apos => "'", amp => '&');
	$plain =~ s/&(lt|gt|quot|apos|amp|#(\d+)|#x([0-9a-fA-F]+));/
		defined $2 ? chr $2 : defined $3 ? chr hex $3 : $ent{$1}/ge;
	push @{ $self->{mk_anchors} }, [ $id, $plain ] unless $not_unique;
	$id;
}

sub resolve_pod_page_link
{
	my ($self, $to, $section) = @_;
	$self->{mk}{pod_link}->($to, $section);
}

sub resolve_man_page_link
{
	my ($self, $to, $section) = @_;
	$self->{mk}{man_link}->($to, $section);
}


1;
