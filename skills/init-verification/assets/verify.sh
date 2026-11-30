#!/usr/bin/env bash
# Full verification: every check, cheapest first. Stops at the first failing stage.
# Writes .verification/summary.json and .verification/logs/<stage>.log; CI and /explain read them.
# Usage: scripts/verify          (VERIFY_VERBOSE=1 streams each stage's output)
# Exit 0 when every stage passes, 1 otherwise. Set up by the init-verification skill.
set -uo pipefail

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1
out=.verification

# TODO(init-verification): replace these examples with this project's commands, cheapest first.
# Each entry is "name|command". Test runners write JUnit XML to .verification/junit/.
stages=(
  "format|npx prettier --check ."
  "lint|npx eslint . --max-warnings 0"
  "types|npx tsc --noEmit"
  "unit|npx vitest run --reporter=default --reporter=junit --outputFile.junit=.verification/junit/unit.xml"
  "e2e|npx playwright test"
)

rm -rf "$out/logs" "$out/junit" "$out/e2e" "$out/summary.json"
mkdir -p "$out/logs" "$out/junit" "$out/e2e"
printf '*\n' > "$out/.gitignore"   # evidence belongs to one run; keep it out of git

json() { # escape a string for JSON
  local s=$1
  s=${s//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\t'/\\t}; s=${s//$'\r'/\\r}; s=${s//$'\n'/\\n}
  printf '"%s"' "$s"
}

commit=$(git rev-parse HEAD 2>/dev/null || echo none)
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo none)
dirty=false
[ -n "$(git status --porcelain 2>/dev/null)" ] && dirty=true
started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
status=pass
entries=()

for entry in "${stages[@]}"; do
  name=${entry%%|*}
  cmd=${entry#*|}
  log="$out/logs/$name.log"
  if [ "$status" = fail ]; then
    echo "- $name (skipped)"
    entries+=("{\"name\":$(json "$name"),\"command\":$(json "$cmd"),\"status\":\"skipped\"}")
    continue
  fi
  begin=$SECONDS
  if [ "${VERIFY_VERBOSE:-0}" = 1 ]; then
    bash -c "$cmd" 2>&1 | tee "$log"
    code=${PIPESTATUS[0]}
  else
    bash -c "$cmd" > "$log" 2>&1
    code=$?
  fi
  took=$((SECONDS - begin))
  if [ "$code" -eq 0 ]; then
    echo "✓ $name (${took}s)"
    result=pass
  else
    echo "✗ $name (${took}s, exit $code). Last lines of $log:"
    tail -n 60 "$log" | sed 's/^/    /'
    result=fail
    status=fail
  fi
  entries+=("{\"name\":$(json "$name"),\"command\":$(json "$cmd"),\"status\":\"$result\",\"seconds\":$took,\"log\":$(json "$log")}")
done

{
  printf '{\n  "commit": %s,\n  "branch": %s,\n  "dirty": %s,\n  "started": "%s",\n  "status": "%s",\n  "stages": [\n' \
    "$(json "$commit")" "$(json "$branch")" "$dirty" "$started" "$status"
  for i in "${!entries[@]}"; do
    sep=,
    [ "$i" -eq $((${#entries[@]} - 1)) ] && sep=
    printf '    %s%s\n' "${entries[$i]}" "$sep"
  done
  printf '  ]\n}\n'
} > "$out/summary.json"

if [ "$status" = pass ]; then
  echo "✓ verify passed at ${commit:0:7}$([ "$dirty" = true ] && echo ' with uncommitted changes')"
  exit 0
fi
echo "✗ verify failed; evidence in $out/"
exit 1
