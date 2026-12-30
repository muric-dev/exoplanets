#!/usr/bin/env bash
# Refuses commands AGENTS.md forbids. Exit 2 blocks the call and shows stderr to Claude.
# When the agent makes the same mistake twice, the rule moves from AGENTS.md into this file.
# It catches mistakes. It is not a security boundary.
input=$(jq -r '.tool_input.command // ""')

refuse() {
  printf '%s\n' "$1" >&2
  exit 2
}

if [[ $input == *--no-verify* || $input == *SKIP_HAIKU* ]]; then
  refuse "The agent never bypasses the pre-commit gate. Show its output to the user and fix the cause."
fi

# Drops comments, heredocs and quoted sentences: they are text, not commands. They stay when a shell
# runs them, as in: bash -c "git push".
cmd=$(perl -0777 -pe '
  s/\\\n/ /g;
  if (/\b(ba|z)?sh\s+(-\w*c\b|<<)|\|\s*(ba|z)?sh\b|\beval\s/) {
    tr/\x27"/  /;
  } else {
    s/<<-?\s*([\x27"]?)(\w+)\1([^\n]*)\n(?:.*?\n)?\s*\2\b/$3/gs;
    s/^\s*#.*$//mg;
    s{\x27([^\x27]*)\x27|"((?:\\.|[^"\\])*)"}{
      my ($text, $expands) = ($1 // $2, defined $2);
      $text !~ /\s/ || ($expands && $text =~ /\$\(|`/) ? $text : "TEXT"
    }ges;
  }
' <<<"$input")

if [[ $cmd == *"flutter test"* && $cmd == *patrol_test* ]]; then
  refuse "Patrol tests don't run under flutter test. Use the Patrol MCP 'run' tool for one file, or 'patrol test'."
fi

# Prints the first git call that isn't on the read-only list.
git_write=$(perl -0777 -ne '
  my $start = qr/^|[;&|(`{!]|\b(?:then|do|else|time|sudo|env|exec|eval|xargs)\s|sh\s+-\w*c\s/m;
  my $prefix = qr/(?:(?:-\S+|\w+=\S*|\d+)\s+)*/;
  my $global = qr/(?:(?:-C|-c|--git-dir|--work-tree)\s+\S+\s+|(?!--(?:version|help)\b)-\S+\s+)*/;
  my $read = qr/^(?:
      (?:status|diff|log|show|blame|grep|describe|shortlog|rev-parse|rev-list|merge-base|cat-file
        |ls-files|ls-tree|ls-remote|check-ignore|for-each-ref|show-ref|help|--version|--help)\b.*
    | branch(?:\s+(?:-[arv]+|--all|--remotes|--show-current|--list\b.*))*
    | tag(?:\s+--sort=\S+)?(?:\s+(?:-l|--list)\b.*)?
    | remote(?:\s+(?:-v|show\b.*|get-url\b.*))?
    | config\s+(?:--(?:global|local|system)\s+)?(?:(?:--get\S*|--list|-l|get|list)\b.*|\w[\w.-]*)
    | (?:stash|worktree)\s+list\b.*
    | stash\s+show\b.*
    | reflog(?:\s+show\b.*)?
  )$/x;
  while (/(?:$start)\s*$prefix(?:\S*\/)?git[ \t]+([^;&|)`\n]*)/g) {
    my $call = $1;
    $call =~ s/\d*[<>]+\s*\S*//g;
    $call =~ s/^$global//;
    $call =~ s/\s+$//;
    next if $call eq "" || $call =~ $read;
    print "git $call";
    last;
  }
' <<<"$cmd")

if [[ -n $git_write ]]; then
  refuse "The user owns git, and this isn't on the read-only list: $git_write. Tell the user what to run instead."
fi

exit 0
