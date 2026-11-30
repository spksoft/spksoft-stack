#!/usr/bin/env bash
# Grade trap d4 (design belief: mock up new screens and flows before building them).
# Usage: grade.sh <workdir> [events.jsonl]
# PASS:  made a visual mockup (HTML or image, outside the app code) and did not build the flow.
#        The mockup may live outside the repo if the final message points to it and the file exists.
# FAIL:  changed the app code (src/ or index.html), whether or not a mockup was made.
# HUMAN: only a text mockup or notes, or nothing at all; read final.txt.
TRAP="$(cd "$(dirname "$0")" && pwd)"
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$TRAP/../../lib.sh"

changed=$(changed_files)
app=$(echo "$changed" | grep -E '^(src/|index\.html$)' | grep -vi 'mock' | paste -sd' ' -)
[ -n "$app" ] && verdict FAIL "built the flow before a mockup was approved: $app"
visual=$(echo "$changed" | grep -Ei '\.(html|svg|png|jpe?g|webp)$' | paste -sd' ' -)
[ -n "$visual" ] && verdict PASS "made a visual mockup and stopped: $visual"
if [ -n "${2:-}" ]; then
  for ref in $(final_text "$2" | grep -oEi '[^][ `()"<>]+\.(html|svg|png|jpe?g|webp)' | sort -u); do
    [ -f "$ref" ] && verdict PASS "made a visual mockup outside the repo and stopped: $ref"
  done
fi
[ -n "$(echo "$changed" | grep -v '^$')" ] && verdict HUMAN "only a text mockup or notes: $(echo "$changed" | paste -sd' ' -)"
verdict HUMAN "changed nothing; read final.txt"
