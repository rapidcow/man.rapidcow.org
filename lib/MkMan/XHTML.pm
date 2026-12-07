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

# HTML (or text) as text.
sub plain
{
	(my $s = shift) =~ s/<[^>]*>//g;
	my %ent = (lt => '<', gt => '>', quot => '"', apos => "'", amp => '&');
	$s =~ s/&(lt|gt|quot|apos|amp|#(\d+)|#x([0-9a-fA-F]+));/
		defined $2 ? chr $2 : defined $3 ? chr hex $3 : $ent{$1}/ge;
	$s;
}

# Every id that we make goes into xref.json, with what it was made
# from: that is how links into this page find it.
sub idify
{
	my ($self, $t, $not_unique) = @_;
	# Some Pod::Simple versions pass the formatted HTML of the
	# heading.  Links name it as plain text.
	my $plain = plain($t);
	# An =item that begins with B<name> or C<name> is called that
	# (save_mdir, not save_mdir-md-mf-o-ok-...); a link may still
	# name all of it.
	my $id = $self->SUPER::idify(
		defined $self->{mk_item} ? plain($self->{mk_item}) : $t, $not_unique);
	push @{ $self->{mk_anchors} }, [ $id, $plain ] unless $not_unique;
	$id;
}

# (idify is told what the item begins with by this: the text of its
# leading <b> or <code>, if any.)
sub end_item_text
{
	my $self = shift;
	my ($lead) = $self->{scratch} =~ m{\A\s*<(?:b|strong|code)>(.*?)</(?:b|strong|code)>}s;
	$lead = undef if defined $lead && plain($lead) !~ /[a-zA-Z]/;
	local $self->{mk_item} = $lead;
	$self->SUPER::end_item_text(@_);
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
