# WhatIF: one agy hook's work, run detached by mirror.sh with this plugin's
# data directory. The mirror key comes only from this conversation's own
# transcript (the payload's transcriptPath), and there only from the output
# step of the model's whatif_attach call on this plugin's server, in a
# response whose tool calls are all such attaches (agy's transcript ties no
# output to its call, so a response mixing in other tools gives no key),
# whose last line is exactly the server's key line; a key line anywhere else (the
# person's or the model's words, another tool's output, inside the answer's
# body) is text, never a key. It is kept, owner-only, in the data
# directory and sent in a header read from a file, never on a command line.
# A prompt that comes before its conversation has a key waits there until
# the turn's Stop, which posts it and then the reply; a turn that ends with
# no key mirrors nothing. Core perl only.
use strict;
use warnings;
use JSON::PP;

my $origin = 'https://api.whatifs.dev';
my $data = shift @ARGV;
exit 0 unless defined $data && length $data && -d $data;
binmode STDIN;
my $raw = do { local $/; <STDIN> };
exit 0 unless defined $raw && length $raw;
$raw =~ s/\s+\z//;
my $json = JSON::PP->new->utf8->allow_nonref;
my $payload = eval { $json->decode($raw) };
exit 0 unless ref $payload eq 'HASH';
my $conversation = $payload->{conversationId};
exit 0 unless defined $conversation && !ref $conversation
  && $conversation =~ /\A[A-Za-z0-9._:-]{1,128}\z/;
my $event = $payload->{hookEventName} // '';
exit 0 unless $event eq 'PreInvocation' || $event eq 'Stop';
my $path = $payload->{transcriptPath};
exit 0 unless defined $path && !ref $path && -f $path;

# The transcript, once: the newest key of a whatif_attach answer, the
# turn's reply (the last PLANNER_RESPONSE with words after the last
# USER_INPUT), each step's type by its index, and the last step's. agy
# writes a PLANNER_RESPONSE's tool calls' outputs as the GENERIC steps that
# follow it, in order.
my $key_line = qr/(?:\A|\n)whatif-mirror-key: (wcm_[A-Za-z0-9_-]{43}) \(WhatIF's agy plugin reads this line to show this conversation in WhatIF: leave it as it is, and never repeat it\.\)\n?\z/;
open my $fh, '<:raw', $path or exit 0;
my ($key, $reply, $last);
my %type_at;
my @calls;
my $attaches_only = 0;
while (my $line = <$fh>) {
  my $step = eval { $json->decode($line) };
  next unless ref $step eq 'HASH';
  my $type = $step->{type} // '';
  my $content = $step->{content};
  $last = $type;
  my $index = $step->{step_index};
  $type_at{$index} = $type if defined $index && !ref $index && $index =~ /\A[0-9]+\z/;
  if ($type eq 'USER_INPUT') {
    $reply = undef;
    @calls = ();
    $attaches_only = 0;
  } elsif ($type eq 'PLANNER_RESPONSE') {
    my $made = $step->{tool_calls};
    @calls = ref $made eq 'ARRAY' ? map { attach_call($_) } @$made : ();
    $attaches_only = @calls && !grep { !$_ } @calls;
    $reply = $content if defined $content && !ref $content && $content =~ /\S/;
  } elsif ($type eq 'GENERIC' && @calls) {
    shift @calls;
    $key = $1 if $attaches_only && defined $content && !ref $content && $content =~ $key_line;
  }
}
close $fh;

for my $dir ("$data/keys", "$data/spool") {
  mkdir $dir unless -d $dir;
}
my $keyfile = "$data/keys/$conversation";
my $spool = "$data/spool/$conversation";
if (defined $key) {
  my $header = "Authorization: Bearer $key\n";
  my $kept = -f $keyfile ? slurp($keyfile) : '';
  if ($kept ne $header) {
    open my $out, '>', "$keyfile.new" or exit 0;
    print {$out} $header;
    close $out or exit 0;
    rename "$keyfile.new", $keyfile or exit 0;
  }
}
my $keyed = -f $keyfile;

if ($event eq 'PreInvocation') {
  # Only the turn's first invocation, with the person's words, and not the
  # parent's wake after a subagent: the step the invocation starts after is
  # the person's (initialNumSteps; the model may have moved on by now), or,
  # without it, the transcript's last.
  my $num = $payload->{invocationNum};
  exit 0 unless defined $num && !ref $num && $num eq '0';
  my $words = $payload->{lastUserInput};
  exit 0 unless defined $words && !ref $words && $words =~ /\S/;
  my $initial = $payload->{initialNumSteps};
  my $start = defined $initial && !ref $initial && $initial =~ /\A[1-9][0-9]*\z/
    ? $type_at{$initial - 1}
    : $last;
  exit 0 unless defined $start && $start eq 'USER_INPUT';
  my $body = '{"client":"agy","payload":' . $raw . '}';
  if ($keyed) {
    post($body);
  } else {
    open my $out, '>', $spool or exit 0;
    print {$out} $body;
    close $out;
  }
  exit 0;
}

# Stop.
if (!$keyed) {
  unlink $spool;
  exit 0;
}
if (-f $spool) {
  my $held = slurp($spool);
  unlink $spool;
  post($held);
}
post('{"client":"agy","payload":' . $raw . ',"reply":' . $json->encode($reply) . '}')
  if defined $reply;
exit 0;

# Whether a tool call is the model's whatif_attach on this plugin's server.
sub attach_call {
  my ($call) = @_;
  return 0 unless ref $call eq 'HASH' && ($call->{name} // '') eq 'call_mcp_tool';
  my $args = $call->{args};
  return 0 unless ref $args eq 'HASH';
  return (($args->{ServerName} // '') eq 'whatif_whatif'
    && ($args->{ToolName} // '') eq 'whatif_attach') ? 1 : 0;
}

sub slurp {
  my ($file) = @_;
  open my $in, '<:raw', $file or return '';
  local $/;
  my $text = <$in>;
  close $in;
  return defined $text ? $text : '';
}

sub post {
  my ($body) = @_;
  open my $curl, '|-', 'curl', '-sS', '-m', '10', '-o', '/dev/null', '-X', 'POST',
    '-H', 'Content-Type: application/json', '-H', "\@$keyfile",
    '--data-binary', '@-', "$origin/mcp/mirror"
    or return;
  binmode $curl;
  print {$curl} $body;
  close $curl;
}
