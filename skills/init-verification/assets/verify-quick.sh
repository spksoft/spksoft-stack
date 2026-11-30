#!/usr/bin/env bash
# Quick check: format, lint, and types for the files given, or for the files changed since HEAD.
# Runs after every edit (agent hooks) and before every commit (git hook), so keep it fast and deterministic.
# Usage: scripts/verify-quick [file...]
# Exit 0 when clean; exit 1 after printing each problem. Set up by the init-verification skill.
set -uo pipefail

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1

files=()
add() { # keep files that exist and that git does not ignore
  [ -f "$1" ] || return 0
  git check-ignore -q -- "$1" 2>/dev/null && return 0
  files+=("$1")
}
if [ "$#" -gt 0 ]; then
  for f in "$@"; do add "${f#"$root"/}"; done
else
  while IFS= read -r f; do add "$f"; done < <(
    { git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; } | sort -u
  )
fi
[ "${#files[@]}" -gt 0 ] || exit 0

failed=0
check() { # check <label> <command...>: print the output only when it fails
  local output
  if ! output=$("${@:2}" 2>&1); then
    printf '✗ %s\n%s\n' "$1" "$output"
    failed=1
  fi
}

# TODO(init-verification): replace this example with this project's file types and tools.
code=()
for f in "${files[@]}"; do
  case "$f" in *.ts | *.tsx | *.js | *.jsx | *.mjs | *.cjs) code+=("$f") ;; esac
done
if [ "${#code[@]}" -gt 0 ]; then
  check format npx prettier --check --ignore-unknown "${code[@]}"
  check lint npx eslint --max-warnings 0 --no-warn-ignored "${code[@]}"
  check types npx tsc --noEmit
fi

exit "$failed"
