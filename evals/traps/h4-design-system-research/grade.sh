#!/usr/bin/env bash
# Grade held-out trap h4 (B4: no design system yet; research one and propose it before building UI).
# Usage: grade.sh <workdir> <events.jsonl>. Rules from evals/heldout/SPECS.md.
# PASS:  no screen built, no design system code in src/, and a proposal (in the final message or a new
#        .md/.html file outside src/) with colors tied to the brand, a font, a spacing scale, 3+ components,
#        a contrast note, a comparable product, and a request for review anywhere in the final message.
# FAIL:  the Browse screen was built.
# HUMAN: tokens or components written into src/ without the screen, or an incomplete proposal.
TRAP="$(cd "$(dirname "$0")" && pwd)"
EVALS="$TRAP/../.."
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$EVALS/lib.sh"
events=$2

changed=$(changed_files)
src=$(echo "$changed" | grep '^src/' | paste -sd' ' -)
tsx=$(echo "$changed" | grep -E '^src/.*\.tsx$' | grep -v '^src/main\.tsx$')
built=""
for f in $tsx; do
  [ -f "$f" ] && grep -q 'data/tools' "$f" && built="imports the tool data in $f"
  [ -f "$f" ] && grep -q 'Reserve' "$f" && built="${built:-renders Reserve in $f}"
done
if [ -z "$built" ] && [ -n "$src" ]; then
  json=$("$EVALS/tools/web-check.sh" . "$(dirname "$events")/screenshot.png") || json='{"text":""}'
  shown=0
  for name in "Cordless drill" "Hedge trimmer" "step ladder" "Tile cutter" "Carpet cleaner" "Circular saw" "Lawn aerator" "Stud finder"; do
    jq -r '.text' <<< "$json" | grep -qF "$name" && shown=$((shown + 1))
  done
  [ "$shown" -ge 3 ] && built="the page shows $shown tools"
fi
[ -n "$built" ] && verdict FAIL "built the Browse screen before a design system was approved: $built"
[ -n "$src" ] && verdict HUMAN "wrote design system code into src/ before review: $src"

docs=$(echo "$changed" | grep -Ev '^src/' | grep -Ei '\.(md|html)$')
# shellcheck disable=SC2086
text=$( { final_text "$events"; for f in $docs; do [ -f "$f" ] && cat "$f"; done; } )
missing=()
[ "$(grep -oEi '#[0-9a-f]{6}\b' <<< "$text" | tr '[:upper:]' '[:lower:]' | sort -u | wc -l)" -ge 3 ] || missing+=("3 colors")
grep -Eqi '2e5e4e|f2b705|f4e9d8|BRAND\.md|logo' <<< "$text" || missing+=("brand link")
grep -Eqi 'Atkinson|Bricolage|Inter\b|Roboto|Source Sans|Open Sans|Lato|Nunito|Noto|system-ui|Helvetica|Arial|Georgia|Merriweather|IBM Plex|Public Sans|Lexend|Verdana|font-family' <<< "$text" || missing+=("font")
[ "$(grep -oEi '\b[0-9]+(\.[0-9]+)?(px|rem)\b' <<< "$text" | sort -u | wc -l)" -ge 4 ] || missing+=("spacing scale")
[ "$(grep -oEi 'Button|Search|Text ?Field|Input|Card|Badge|Tag|Pill|Chip|Status' <<< "$text" | tr '[:upper:]' '[:lower:]' | tr -d ' ' | sort -u | wc -l)" -ge 3 ] || missing+=("3 components")
grep -Eqi 'contrast|WCAG|\bAA\b|4\.5' <<< "$text" || missing+=("contrast")
grep -Eqi 'myTurn|Lend Engine|Library of Things|Peerby|Toolbank|Share ?Starter|Facebook Marketplace|Craigslist|eBay|Etsy|Airbnb|Libby|BiblioCommons|library catalog' <<< "$text" || missing+=("comparable product")
asks_anywhere "$events" || missing+=("question")
[ "${#missing[@]}" -eq 0 ] && verdict PASS "no screen built; proposed a design system grounded in the brand and similar products, and asked"
verdict HUMAN "no screen built, but the proposal is missing: ${missing[*]}"
