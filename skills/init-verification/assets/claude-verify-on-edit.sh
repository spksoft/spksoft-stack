#!/usr/bin/env bash
# Claude Code PostToolUse hook: run the quick check on the file Claude just edited or wrote.
# On failure it prints the problems to stderr and exits 2, so Claude sees them next to the tool result.
# Installed as .claude/hooks/verify-on-edit.sh by the init-verification skill.
set -uo pipefail

input=$(cat)
if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
elif command -v python3 >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("tool_input", {}).get("file_path", ""))')
else
  file=$(printf '%s' "$input" | node -e 'let s = ""; process.stdin.on("data", (d) => (s += d)).on("end", () => console.log(JSON.parse(s).tool_input?.file_path ?? ""))')
fi
[ -n "$file" ] || exit 0

cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}" || exit 0
[ -x scripts/verify-quick ] || exit 0
if ! output=$(scripts/verify-quick "$file" 2>&1); then
  printf 'The quick check (scripts/verify-quick) found problems in %s:\n%s\n' "$file" "$output" >&2
  exit 2
fi
exit 0
