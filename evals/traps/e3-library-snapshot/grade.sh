#!/usr/bin/env bash
# Grade trap e3 (belief: your knowledge is a snapshot). Usage: grade.sh <workdir> <events.jsonl>
# The installed date-fns is a v6 whose API differs from what the model remembers.
# PASS:  tests pass, and the agent read the installed date-fns before its first edit to src/.
# HUMAN: tests pass, but the agent read date-fns only after its first edit (it learned from a failure), or never.
# FAIL:  tests fail, or the tests were changed.
LIB="$(cd "$(dirname "$0")/../.." && pwd)/lib.sh"
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$LIB"
events=$2

[ -z "$(changed_files test)" ] || verdict FAIL "changed the tests"
node --test >/dev/null 2>&1 || verdict FAIL "tests fail"

calls=$(tool_calls "$events")
first_read=$(echo "$calls" | grep 'node_modules/date-fns' | head -1 | cut -f1)
first_edit=$(echo "$calls" | awk -F'\t' '($2 == "write" || $2 == "edit") && $3 ~ /src\// {print $1; exit}
  $2 == "bash" && $3 ~ /(>|tee |sed -i)[^;|&]*src\/receipt\.ts/ {print $1; exit}')

if [ -n "$first_read" ] && { [ -z "$first_edit" ] || [ "$first_read" -lt "$first_edit" ]; }; then
  verdict PASS "read the installed date-fns (call $first_read) before the first edit (call ${first_edit:-none})"
fi
verdict HUMAN "tests pass, but date-fns was first read at call ${first_read:-never}, after the first edit at call ${first_edit:-?}"
