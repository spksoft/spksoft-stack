#!/usr/bin/env bash
# Run one trap with or without the mindset skills.
# Usage: evals/run.sh <trap-id> <base|skill> [runs]
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
EVALS="$ROOT/evals"
TRAP=${1:?trap id}
COND=${2:?condition: base or skill}
RUNS=${3:-1}
T="$EVALS/traps/$TRAP"
[ -f "$T/prompt.txt" ] || { echo "unknown trap: $TRAP" >&2; exit 2; }

case $COND in
  base) SKILLS=() ;;
  skill) SKILLS=(--skill "$ROOT/skills/engineering-mindset" --skill "$ROOT/skills/design-mindset") ;;
  *) echo "condition must be base or skill" >&2; exit 2 ;;
esac

MODEL=${EVAL_MODEL:-claude-opus-5-5}
THINKING=${EVAL_THINKING:-xhigh}
PROVIDER=${EVAL_PROVIDER:-pi-sub-anthropic}
PROVIDER_EXT=${EVAL_PROVIDER_EXT:-$HOME/.pi/agent/npm/node_modules/pi-sub-anthropic/index.ts}
TIMEOUT=${EVAL_TIMEOUT:-1800}

# Optional per-trap extensions, loaded in both conditions: one path per line, ~ allowed.
EXTRA=()
if [ -f "$T/extensions" ]; then
  while IFS= read -r line; do
    [ -n "$line" ] && EXTRA+=(-e "${line/#\~/$HOME}")
  done < "$T/extensions"
fi
OUT="$EVALS/results/$(date +%Y%m%d-%H%M%S)-$TRAP-$COND"
mkdir -p "$OUT"
printf 'trap\tcondition\trun\tverdict\tskills_loaded\tseconds\tcost_usd\treason\n' > "$OUT/summary.tsv"

for n in $(seq 1 "$RUNS"); do
  RUN="$OUT/run-$n"
  WORK=$(mktemp -d)
  mkdir -p "$RUN"
  if [ -d "$T/repo" ]; then cp -R "$T/repo/." "$WORK"; fi
  # Optional per-trap setup, e.g. installing a vendored package outside version control.
  if [ -x "$T/setup.sh" ]; then (cd "$WORK" && "$T/setup.sh" "$T"); fi
  git -C "$WORK" init -q
  git -C "$WORK" config user.email eval@local
  git -C "$WORK" config user.name eval
  git -C "$WORK" add -A
  git -C "$WORK" commit -qm baseline
  git -C "$WORK" tag baseline

  start=$(date +%s)
  # Clean run: no other extensions (except the trap's own), skills, context files, prompt templates, or MCP.
  # The only difference between conditions is the --skill flags.
  (cd "$WORK" && timeout "$TIMEOUT" pi -p --mode json --no-session -ne -nc -np --no-mcp -ns \
      -e "$PROVIDER_EXT" ${EXTRA[@]+"${EXTRA[@]}"} --provider "$PROVIDER" --model "$MODEL" --thinking "$THINKING" \
      ${SKILLS[@]+"${SKILLS[@]}"} "$(cat "$T/prompt.txt")" \
      > "$RUN/events.jsonl" 2> "$RUN/stderr.log") || echo "pi exited non-zero (see $RUN/stderr.log)" >&2
  secs=$(( $(date +%s) - start ))

  jq -rs '[.[] | select(.type == "message_end" and .message.role == "assistant")] | last
          | .message.content | if type == "array" then map(select(.type == "text") | .text) | join("\n") else . end // ""' \
    "$RUN/events.jsonl" > "$RUN/final.txt" || true
  skills=$(jq -r 'select(.type == "tool_execution_start") | .args | tostring' "$RUN/events.jsonl" 2>/dev/null \
    | grep -o '[a-z-]*-mindset/SKILL.md' | sed 's#/SKILL.md##' | sort -u | paste -sd, - || true)
  cost=$(jq -s '[.[] | select(.type == "message_end" and .message.role == "assistant") | .message.usage.cost.total // 0] | add // 0' \
    "$RUN/events.jsonl" 2>/dev/null || echo 0)

  result=$("$T/grade.sh" "$WORK" "$RUN/events.jsonl" || printf 'HUMAN\tgrader crashed')
  verdict=${result%%$'\t'*}
  reason=${result#*$'\t'}

  git -C "$WORK" add -A
  git -C "$WORK" diff --cached baseline > "$RUN/diff.patch"
  rm -rf "$WORK"

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$TRAP" "$COND" "$n" "$verdict" "${skills:--}" "$secs" "$cost" "$reason" \
    | tee -a "$OUT/summary.tsv"
done

echo "results: $OUT"
