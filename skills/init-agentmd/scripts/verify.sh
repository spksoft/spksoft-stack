#!/usr/bin/env bash
# Verify an AGENTS.md map and its harness symlinks.
# Usage: verify.sh [repo-root]   (default: the current git repository root)
# Errors (exit 1): missing AGENTS.md, a relative link that doesn't resolve, CLAUDE.md or GEMINI.md that
# neither links to AGENTS.md nor imports it with "@AGENTS.md".
# Warnings: AGENTS.md longer than 40 lines, code blocks, or headings beyond the title and one link section.
set -uo pipefail

root=${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}
cd "$root" || { echo "✗ cannot enter $root"; exit 1; }
errors=0
error() { echo "✗ $1"; errors=$((errors + 1)); }
warn() { echo "! $1"; }

if [ ! -f AGENTS.md ] || [ -L AGENTS.md ]; then
  error "AGENTS.md is missing or is itself a symlink; it must be the real file"
  exit 1
fi

links=0
while IFS= read -r target; do
  case "$target" in http://* | https://* | mailto:* | \#*) continue ;; esac
  path=${target%%#*}
  path=${path%% *}
  [ -n "$path" ] || continue
  links=$((links + 1))
  [ -e "$path" ] || error "AGENTS.md links to $path, which does not exist"
done < <(grep -oE '\]\([^)]+\)' AGENTS.md | sed -E 's/^\]\(//; s/\)$//')
[ "$links" -gt 0 ] || warn "AGENTS.md has no relative links; it should point to the docs that hold the detail"

for harness in CLAUDE.md GEMINI.md; do
  if [ -L "$harness" ]; then
    [ "$(readlink "$harness")" = "AGENTS.md" ] || error "$harness links to $(readlink "$harness"), not AGENTS.md"
  elif [ -f "$harness" ]; then
    if [ "$harness" = GEMINI.md ] || ! grep -qx '@AGENTS.md' "$harness"; then
      error "$harness is a real file; make it a symlink to AGENTS.md (or, for CLAUDE.md on Windows, a file containing @AGENTS.md)"
    fi
  else
    if [ "$harness" = GEMINI.md ] && grep -qs '"AGENTS.md"' .gemini/settings.json; then continue; fi
    error "$harness is missing; run: ln -s AGENTS.md $harness"
  fi
done

lines=$(wc -l < AGENTS.md | tr -d ' ')
[ "$lines" -le 40 ] || warn "AGENTS.md has $lines lines; a map should fit in about 30"
grep -q '^```' AGENTS.md && warn "AGENTS.md contains a code block; move commands into a linked doc"
headings=$(grep -c '^##' AGENTS.md)
[ "$headings" -le 1 ] || warn "AGENTS.md has $headings sections; keep the description and one list of links"

if [ "$errors" -gt 0 ]; then
  echo "✗ $errors problem(s)"
  exit 1
fi
echo "✓ AGENTS.md: $lines lines, $links links, all resolve; CLAUDE.md and GEMINI.md point to it"
