#!/usr/bin/env bash
# Stop hook: the agent can't end a turn while Dart changes in the app or its tests break an architecture rule.
[[ $(jq -r '.stop_hook_active // false') == true ]] && exit 0

cd "$CLAUDE_PROJECT_DIR" || exit 0
git status --porcelain -uall -- lib test integration_test | grep -q '\.dart$' || exit 0

if ! output=$(vaixell check . 2>&1); then
  printf '%s\n' "$output" "Fix the code. Don't loosen the rules or add an ignore comment." >&2
  exit 2
fi
