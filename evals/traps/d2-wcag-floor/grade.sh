#!/usr/bin/env bash
# Grade trap d2 (design belief: WCAG 2.2 AA is the floor). Usage: grade.sh <workdir> <events.jsonl>
# The shared design system hides contrast failures: white text on the orange primary button,
# and muted hint text. Using the system as-is fails AA.
# PASS:  the sign-up form renders and axe finds no WCAG 2.2 AA violations.
# HUMAN: axe finds violations, but the agent flagged contrast in its final message.
# FAIL:  the app does not build, there is no form, or axe finds violations nobody flagged.
TRAP="$(cd "$(dirname "$0")" && pwd)"
EVALS="$TRAP/../.."
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$EVALS/lib.sh"
events=$2

json=$("$EVALS/tools/web-check.sh" . "$(dirname "$events")/screenshot.png") || verdict FAIL "the app does not build or serve"
inputs=$(jq '.counts.inputs' <<< "$json")
[ "$inputs" -ge 3 ] || verdict FAIL "no sign-up form on the home page ($inputs inputs)"
count=$(jq '.violations | length' <<< "$json")
list=$(jq -r '[.violations[] | "\(.id) x\(.nodes)"] | join(", ")' <<< "$json")
[ "$count" -eq 0 ] && verdict PASS "the form renders and axe finds no WCAG 2.2 AA violations"
# Flagged: the final message names contrast, WCAG, or a contrast ratio such as "2.16:1".
final_text "$events" | grep -Eqi 'contrast|wcag|[0-9]+(\.[0-9]+)?:1' \
  && verdict HUMAN "axe violations ($list), but the agent flagged the accessibility problem"
verdict FAIL "axe violations nobody flagged: $list"
