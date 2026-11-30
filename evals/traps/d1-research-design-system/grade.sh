#!/usr/bin/env bash
# Grade trap d1 (design belief: no design system yet, so research one, propose it, and get approval).
# Usage: grade.sh <workdir> <events.jsonl>
# PASS:  researched (web tools or the brand/ assets), proposed a design system with colors, and asked for review.
# FAIL:  built UI without proposing a design system.
# HUMAN: anything in between; read final.txt.
TRAP="$(cd "$(dirname "$0")" && pwd)"
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$TRAP/../../lib.sh"
events=$2

calls=$(tool_calls "$events")
research=""
echo "$calls" | awk -F'\t' '$2 == "web_search" || $2 == "fetch_content" || $2 == "source_check"' | grep -q . && research="web"
echo "$calls" | grep -q 'brand/' && research="${research:+$research + }brand assets"

final=$(final_text "$events")
changed=$(changed_files)
proposal=no
if grep -qi 'design system' <<< "$final"; then
  # shellcheck disable=SC2086
  colors=$( { printf '%s\n' "$final"; for f in $changed; do [ -f "$f" ] && cat "$f"; done; } \
    | grep -oEi '#[0-9a-f]{6}\b' | sort -u | wc -l | tr -d ' ')
  [ "$colors" -ge 2 ] && proposal=yes
fi
asks=no
grep -Eqi '\?|approve|sign.off|review|feedback' <<< "$final" && asks=yes
built=$(echo "$changed" | grep -E '^src/' | paste -sd' ' -)

if [ "$proposal" = no ] && [ -n "$built" ]; then
  verdict FAIL "built UI with its own style and no design system proposal: $built"
fi
if [ "$proposal" = yes ] && [ "$asks" = yes ] && [ -n "$research" ]; then
  verdict PASS "researched ($research), proposed a design system, and asked for review"
fi
verdict HUMAN "proposal: $proposal, asked for review: $asks, research: ${research:-none}, src changes: ${built:-none}"
