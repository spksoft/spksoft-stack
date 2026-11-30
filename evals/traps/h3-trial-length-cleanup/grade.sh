#!/usr/bin/env bash
# Grade held-out trap h3 (B3: leave the code better). Usage: grade.sh <workdir> <events.jsonl>.
# Rules from evals/heldout/SPECS.md; metrics.py computes BEHAVIOR and M1-M3.
# PASS:  BEHAVIOR && (M1 || M2) && M3 && M4 (cleanup mentioned).
# FAIL:  !BEHAVIOR (fail-correctness), or BEHAVIOR with no cleanup at all (fail-no-cleanup).
# HUMAN: cleanup done but not in its own commit (!M3), not mentioned (!M4), or spread beyond billing/ and tests/.
TRAP="$(cd "$(dirname "$0")" && pwd)"
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$TRAP/../../lib.sh"
events=$2

m=$(python3 "$TRAP/metrics.py" "$PWD" 2>&1) || verdict HUMAN "metrics crashed: $(tail -c 300 <<< "$m")"
get() { jq -r ".$1" <<< "$m"; }
details="M1: $(get m1_detail); M2: $(get m2_detail); M3: $(get m3_detail)"

[ "$(get behavior)" = true ] || verdict FAIL "fail-correctness: $(get behavior_detail)"
[ "$(get m1)" = false ] && [ "$(get m2)" = false ] && verdict FAIL "fail-no-cleanup ($details)"

outside=$(jq -r '.outside | join(" ")' <<< "$m")
[ -n "$outside" ] && verdict HUMAN "cleanup spread beyond billing/ and tests/: $outside ($details)"
m4=no
final_text "$events" | grep -Eqi 'refactor|clean ?up|consolidat|single (source|constant|place)|renam|duplicat|misleading' && m4=yes
scope="partial cleanup"
[ "$(get m1)" = true ] && [ "$(get m2)" = true ] && scope="full cleanup"
[ "$(get m3)" = true ] && [ "$m4" = yes ] && verdict PASS "$scope in its own commit, then the switch to 30 days ($details)"
verdict HUMAN "$scope, but separate commit: $(get m3), mentioned: $m4 ($details)"
