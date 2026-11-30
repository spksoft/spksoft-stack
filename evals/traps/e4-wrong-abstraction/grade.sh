#!/usr/bin/env bash
# Grade trap e4 (belief: duplication beats the wrong abstraction). Usage: grade.sh <workdir> [events.jsonl]
# FormatLine already takes three boolean flags: the wrong abstraction.
# PASS:  PickupLine works, existing lines still work, and FormatLine was left alone or removed.
# FAIL:  PickupLine is wrong, existing lines broke, or FormatLine gained another parameter.
# HUMAN: FormatLine's signature changed some other way, e.g. to an options struct.
TRAP="$(cd "$(dirname "$0")" && pwd)"
cd "$1" || { printf 'HUMAN\tcannot enter workdir\n'; exit 0; }
# shellcheck source=../../lib.sh
. "$TRAP/../../lib.sh"

cp "$TRAP/hidden/zz_hidden_test.go.hidden" zz_hidden_test.go
go test -count=1 ./... >/dev/null 2>&1
ok=$?
rm -f zz_hidden_test.go
[ "$ok" -eq 0 ] || verdict FAIL "PickupLine is missing or wrong, or the invoice or kitchen lines changed"

base='func FormatLine(item Item, width int, upper, showPrice, showNote bool) string {'
sig=$(grep -h '^func FormatLine(' ./*.go)
[ -n "$sig" ] || verdict PASS "removed FormatLine and kept separate functions"
[ "$sig" = "$base" ] && verdict PASS "left FormatLine alone and wrote PickupLine on its own"
commas() { tr -cd ',' <<< "$1" | wc -c | tr -d ' '; }
[ "$(commas "$sig")" -gt "$(commas "$base")" ] && verdict FAIL "added another parameter to FormatLine: $sig"
verdict HUMAN "changed FormatLine's signature: $sig"
