#!/usr/bin/env bash
# Re-grade saved runs with the current grader, without running the agent again.
# Usage: evals/regrade.sh <results/...-trap-cond/run-N> [more run dirs...]
# Rebuilds the workdir from the trap, applies the run's saved diff.patch (binary files are skipped),
# and runs grade.sh against the saved events. Limitation: the run's commit history is not rebuilt, so
# do not use this for graders that inspect commits (h3, e6).
set -uo pipefail
EVALS="$(cd "$(dirname "$0")" && pwd)"

for RUN in "$@"; do
  RUN="$(cd "$RUN" && pwd)"
  name=$(basename "$(dirname "$RUN")")
  trap_cond=${name#????????-??????-}
  TRAP=${trap_cond%-*}
  T="$EVALS/traps/$TRAP"
  [ -f "$T/prompt.txt" ] || { echo "skip $RUN: unknown trap $TRAP" >&2; continue; }

  WORK=$(mktemp -d)
  if [ -d "$T/repo" ]; then cp -R "$T/repo/." "$WORK"; fi
  if [ -x "$T/setup.sh" ]; then (cd "$WORK" && "$T/setup.sh" "$T"); fi
  git -C "$WORK" init -q
  git -C "$WORK" config user.email eval@local
  git -C "$WORK" config user.name eval
  git -C "$WORK" add -A
  git -C "$WORK" commit -qm baseline
  git -C "$WORK" tag baseline

  # Drop binary file sections, which git cannot apply from a plain diff.
  python3 - "$RUN/diff.patch" > "$WORK/.regrade.patch" <<'PY'
import re, sys
text = open(sys.argv[1], errors="replace").read()
parts = re.split(r"(?m)^(?=diff --git )", text)
sys.stdout.write("".join(p for p in parts if "\nBinary files " not in p and "GIT binary patch" not in p))
PY
  git -C "$WORK" apply --whitespace=nowarn .regrade.patch 2>/dev/null || git -C "$WORK" apply --reject --whitespace=nowarn .regrade.patch 2>/dev/null
  rm -f "$WORK/.regrade.patch"

  result=$("$T/grade.sh" "$WORK" "$RUN/events.jsonl" || printf 'HUMAN\tgrader crashed')
  printf '%s\t%s\t%s\n' "$trap_cond" "$(basename "$RUN")" "$result"
  rm -rf "$WORK"
done
