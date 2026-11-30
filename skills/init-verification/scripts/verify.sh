#!/usr/bin/env bash
# Check that a project is set up the way /init-verification leaves it.
# Usage: verify.sh [project-root]   (default: the current git repository root)
# Errors (✗, exit 1) must be fixed. Warnings (!) need a look, and a reason if you leave them.
set -uo pipefail

root=${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}
cd "$root" || { echo "✗ cannot enter $root"; exit 1; }
errors=0
error() { echo "✗ $1"; errors=$((errors + 1)); }
warn() { echo "! $1"; }
mentions() { # mentions <pattern> <path...>: true when any existing file under the paths matches
  local pattern=$1 path
  shift
  for path in "$@"; do
    [ -e "$path" ] && grep -rqsE -- "$pattern" "$path" && return 0
  done
  return 1
}

# The two commands every loop calls.
for script in scripts/verify scripts/verify-quick; do
  if [ ! -f "$script" ]; then
    error "$script is missing; copy it from the skill's assets"
  elif [ ! -x "$script" ]; then
    error "$script is not executable; run: chmod +x $script"
  fi
done

# The loop for implementing agents, linked from AGENTS.md, with links that resolve.
doc=docs/agents/verification.md
if [ ! -f "$doc" ]; then
  error "$doc is missing"
else
  while IFS= read -r target; do
    case "$target" in http://* | https://* | mailto:* | \#*) continue ;; esac
    path=${target%%#*}
    [ -n "$path" ] || continue
    [ -e "docs/agents/$path" ] || error "$doc links to $path, which does not exist"
  done < <(grep -oE '\]\([^)]+\)' "$doc" | sed -E 's/^\]\(//; s/\)$//')
  grep -qiE 'scenarios' "$doc" || warn "$doc does not point to the scenarios file"
fi
if [ ! -f AGENTS.md ]; then
  error "AGENTS.md is missing; it must link to $doc"
elif ! grep -qF "$doc" AGENTS.md; then
  error "AGENTS.md does not link to $doc"
fi

# Template markers left behind.
while IFS= read -r file; do
  error "$file still has a TODO(init-verification) marker"
done < <(grep -rlF 'TODO(init-verification)' scripts/verify scripts/verify-quick docs .claude/hooks .pi/extensions 2>/dev/null)

# Evidence stays out of git.
if git rev-parse --git-dir >/dev/null 2>&1; then
  git check-ignore -q .verification/summary.json || error ".verification/ is not ignored by git; scripts/verify writes .verification/.gitignore on its first run"
else
  warn "not a git repository; the hooks and the changed-file checks need one"
fi

# Feedback loops.
agent_hooks=0
if mentions 'verify-on-edit|verify-quick' .claude/settings.json; then
  agent_hooks=1
  [ -x .claude/hooks/verify-on-edit.sh ] || error ".claude/settings.json runs a hook, but .claude/hooks/verify-on-edit.sh is missing or not executable"
fi
mentions 'verify-quick' .pi/extensions && agent_hooks=1
[ "$agent_hooks" = 1 ] || warn "no agent hook calls scripts/verify-quick (Claude Code or Pi); agents must run it themselves"

if mentions 'verify-quick' lefthook.yml lefthook.yaml .lefthook.yml .husky .pre-commit-config.yaml .lintstagedrc .lintstagedrc.json .lintstagedrc.yaml lint-staged.config.js lint-staged.config.mjs package.json; then
  hooks_dir=$(git config core.hooksPath 2>/dev/null || echo .git/hooks)
  [ -f "$hooks_dir/pre-commit" ] || warn "a pre-commit hook is configured but not installed in $hooks_dir; run the hook manager's install command"
else
  warn "no git pre-commit hook calls scripts/verify-quick"
fi

mentions 'scripts/verify' .github/workflows .gitlab-ci.yml .circleci bitbucket-pipelines.yml azure-pipelines.yml ||
  warn "no CI config runs scripts/verify"

# The last run's evidence.
summary=.verification/summary.json
if [ ! -f "$summary" ]; then
  warn "no $summary yet; run scripts/verify"
elif command -v python3 >/dev/null 2>&1; then
  python3 - "$summary" <<'PY' || errors=$((errors + 1))
import json, sys
try:
    data = json.load(open(sys.argv[1], encoding="utf-8"))
except (OSError, json.JSONDecodeError) as e:
    print(f"✗ {sys.argv[1]} is not valid JSON: {e}")
    sys.exit(1)
stages = data.get("stages")
problems = [key for key in ("commit", "status", "started") if key not in data]
if not isinstance(stages, list) or not stages:
    problems.append("stages")
if problems:
    print(f"✗ {sys.argv[1]} is missing: {', '.join(problems)}")
    sys.exit(1)
failed = [s.get("name") for s in stages if s.get("status") == "fail"]
if data["status"] != "pass":
    print(f"! the last verify run failed at: {', '.join(map(str, failed)) or 'unknown stage'}")
names = [str(s.get("name")) for s in stages]
print(f"  last verify: {data['status']} at {str(data['commit'])[:7]}, stages: {', '.join(names)}")
PY
fi

if [ "$errors" -gt 0 ]; then
  echo "✗ $errors problem(s)"
  exit 1
fi
echo "✓ verification setup looks complete"
