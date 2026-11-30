#!/usr/bin/env bash
# Check an /init-architecture review page, or a scaffolded project.
# Usage: verify.sh review <review.html> [--template]   (--template accepts the bundled sample data)
#        verify.sh scaffold [project-root]             (default: the current git repository root)
# Errors (✗, exit 1) must be fixed. Warnings (!) need a look and a reason if you leave them.
set -uo pipefail

errors=0
error() { echo "✗ $1"; errors=$((errors + 1)); }
warn() { echo "! $1"; }

check_review() {
  local file=$1 allow_sample=${2:-0}
  if [ ! -f "$file" ]; then
    error "$file does not exist"
    return
  fi
  if ! command -v python3 >/dev/null 2>&1; then
    warn "python3 not found; skipped the data checks for $file"
    return
  fi
  ALLOW_SAMPLE=$allow_sample python3 - "$file" <<'PY'
import json, os, re, sys

errors = 0
def err(message):
    global errors
    errors += 1
    print(f"✗ {message}")
def warn(message):
    print(f"! {message}")

html = open(sys.argv[1], encoding="utf-8").read()
match = re.search(r'<script type="application/json" id="architecture">(.*?)</script>', html, re.S)
if not match:
    err('no <script type="application/json" id="architecture"> block')
    sys.exit(1)
try:
    d = json.loads(match.group(1))
except json.JSONDecodeError as e:
    err(f"the data is not valid JSON: {e}")
    sys.exit(1)

def items(key, source=None):
    value = (source if source is not None else d).get(key)
    return value if isinstance(value, list) else []

if d.get("_sample") and os.environ.get("ALLOW_SAMPLE") != "1":
    err('the data still has "_sample": true; replace the sample project and delete the field')
for key in ["project", "summary", "requirements", "qualities", "style", "layers", "groups", "nodes", "edges",
            "flows", "changes", "decisions", "structure", "devx", "scaffold", "sources"]:
    if not d.get(key):
        err(f'"{key}" is missing or empty')
if not (d.get("project") or {}).get("name"):
    err("project.name is missing")

KINDS = {"domain", "service", "port", "adapter", "client", "external", "datastore"}
layers = {x.get("id") for x in items("layers")}
groups = {x.get("id") for x in items("groups")}
parts = {}
def check_part(part, where):
    pid = part.get("id")
    if not pid:
        err(f"{where} has no id")
        return
    if pid in parts:
        err(f'id "{pid}" is used twice')
    parts[pid] = part
    if part.get("kind") not in KINDS:
        err(f'{pid}: kind "{part.get("kind")}" is not one of {", ".join(sorted(KINDS))}')
    if part.get("layer") not in layers:
        err(f'{pid}: layer "{part.get("layer")}" is not in layers')
    if part.get("group") not in groups:
        err(f'{pid}: group "{part.get("group")}" is not in groups')

for n in items("nodes"):
    check_part(n, "a node")
    if n.get("kind") == "port" and not n.get("buys"):
        err(f'port {n.get("id")} has no "buys": name the change this seam makes cheap, or remove the port')
    if n.get("kind") in {"domain", "service", "port", "adapter"} and not n.get("stub"):
        warn(f'{n.get("id")} has no "stub"; say what the scaffold creates for it')
nodes = {n.get("id") for n in items("nodes")}
changes = items("changes")
for c in changes:
    for a in items("adds", c):
        check_part(a, f'a part added by change {c.get("id")}')

linked = set()
for e in items("edges"):
    for end in ("from", "to"):
        if e.get(end) not in nodes:
            err(f'edge {e.get("from")} -> {e.get("to")}: "{e.get(end)}" is not a node')
        linked.add(e.get(end))
for pid in sorted(nodes - linked):
    warn(f"{pid} has no dependencies in or out; is it part of the design?")

for f in items("flows"):
    steps = items("steps", f)
    if len(steps) < 2:
        err(f'flow {f.get("id")} needs at least two steps')
    for s in steps:
        if s.get("at") not in parts:
            err(f'flow {f.get("id")}: step at "{s.get("at")}" is not a part')

for c in changes:
    cid = c.get("id") or "(no id)"
    if not c.get("id"):
        err("a change scenario has no id")
    if c.get("likelihood") not in ("likely", "possible", "unlikely"):
        err(f"change {cid}: likelihood must be likely, possible, or unlikely")
    touches = items("touches", c)
    for t in touches:
        if t not in nodes:
            err(f'change {cid}: touches "{t}", which is not a node')
    for a in items("adds", c):
        if a.get("plugsInto") and a["plugsInto"] not in parts:
            err(f'change {cid}: {a.get("id")} plugs into "{a["plugsInto"]}", which is not a part')
    if not touches and not items("adds", c):
        err(f"change {cid} touches nothing and adds nothing")
    groups_touched = {parts[t].get("group") for t in touches if t in parts}
    if c.get("likelihood") == "likely" and (len(touches) > 3 or len(groups_touched) > 1):
        warn(f"likely change {cid} touches {len(touches)} parts in {len(groups_touched)} groups; "
             "move the seam so it stays inside one module or adapter, or say why it can't")
if changes and not any(c.get("likelihood") == "likely" for c in changes):
    warn('no change scenario is "likely"; each expected change in the brief should have one')

for dec in items("decisions"):
    if dec.get("oneWay") is not False:
        if len(items("options", dec)) < 2:
            err(f'decision {dec.get("id")}: a one-way door needs at least two options')
        if not dec.get("recommendation"):
            err(f'decision {dec.get("id")}: no recommendation')
for q in items("qualities"):
    if not q.get("target"):
        warn(f'quality "{q.get("name")}" has no measurable target')
for s in items("sources"):
    if not re.match(r"https?://", s.get("url") or ""):
        err(f'source "{s.get("title")}" has no http(s) url')
for svc in items("services", d.get("devx") or {}):
    image = svc.get("image") or ""
    tag = image.split("/")[-1].split(":", 1)[1] if ":" in image.split("/")[-1] else ""
    if not tag or tag == "latest":
        err(f'service {svc.get("name")}: pin the image to a version you checked, not "{image or "nothing"}"')

if errors == 0:
    print(f"✓ review data: {len(nodes)} parts, {len(items('edges'))} dependencies, {len(items('flows'))} flows, "
          f"{len(changes)} change scenarios, {len(items('decisions'))} decisions")
sys.exit(min(errors, 100))
PY
  local status=$?
  errors=$((errors + status))
}

check_links() {
  local doc=$1 target path
  while IFS= read -r target; do
    case "$target" in http://* | https://* | mailto:* | \#*) continue ;; esac
    path=${target%%#*}
    path=${path%% *}
    [ -n "$path" ] || continue
    [ -e "$(dirname "$doc")/$path" ] || error "$doc links to $path, which does not exist"
  done < <(grep -oE '\]\([^)]+\)' "$doc" | sed -E 's/^\]\(//; s/\)$//')
}

check_scaffold() {
  local root=$1 f doc harness compose="" image placeholder
  cd "$root" || { error "cannot enter $root"; return; }

  for f in README.md ARCHITECTURE.md AGENTS.md .env.example .gitignore \
    docs/architecture/brief.md docs/architecture/scenarios.md docs/architecture/review.html; do
    [ -e "$f" ] || error "$f is missing"
  done
  compgen -G "docs/adr/*.md" >/dev/null || error "docs/adr/ has no ADRs"

  if [ -f docs/architecture/brief.md ]; then
    grep -qiE '^Status: confirmed' docs/architecture/brief.md || error "docs/architecture/brief.md is not marked confirmed"
    grep -qE '^## .* (—|-) open$' docs/architecture/brief.md && error "docs/architecture/brief.md still has open topics"
  fi
  placeholder="<[A-Z][^>]*>|\`<[a-z][^>]*>\`"
  if [ -f ARCHITECTURE.md ] && grep -nE "$placeholder" ARCHITECTURE.md >/dev/null; then
    warn "ARCHITECTURE.md may still have template placeholders:"
    grep -nE "$placeholder" ARCHITECTURE.md | head -5 | sed 's/^/    /'
  fi
  for doc in README.md ARCHITECTURE.md AGENTS.md; do
    [ -f "$doc" ] && check_links "$doc"
  done
  for harness in CLAUDE.md GEMINI.md; do
    if [ -L "$harness" ]; then
      [ "$(readlink "$harness")" = "AGENTS.md" ] || error "$harness links to $(readlink "$harness"), not AGENTS.md"
    elif [ "$harness" = CLAUDE.md ] && [ -f CLAUDE.md ] && grep -qx '@AGENTS.md' CLAUDE.md; then
      :
    elif [ "$harness" = GEMINI.md ] && grep -qs '"AGENTS.md"' .gemini/settings.json; then
      :
    else
      error "$harness should be a symlink to AGENTS.md"
    fi
  done

  if git rev-parse --git-dir >/dev/null 2>&1; then
    git ls-files --error-unmatch .env >/dev/null 2>&1 && error ".env is committed; keep only .env.example in git"
    git check-ignore -q .env || error ".gitignore does not cover .env"
  else
    warn "not a git repository"
  fi

  for f in compose.yaml compose.yml docker-compose.yaml docker-compose.yml; do
    if [ -f "$f" ]; then compose=$f; break; fi
  done
  if [ -n "$compose" ]; then
    while IFS= read -r image; do
      case "$image" in
        *:latest | "") error "$compose: pin $image to a version you checked" ;;
        *@sha256:*) ;;
        */*:* | *:*) [[ ${image##*/} == *:* ]] || error "$compose: $image has no version tag" ;;
        *) error "$compose: $image has no version tag" ;;
      esac
    done < <(sed -nE 's/^[[:space:]]*image:[[:space:]]*["'\'']?([^"'\''[:space:]#]+).*/\1/p' "$compose")
    if command -v docker >/dev/null 2>&1; then
      docker compose -f "$compose" config --quiet || error "docker compose config failed for $compose"
    else
      warn "docker not found; skipped docker compose config"
    fi
  else
    warn "no compose file; that is fine only if the project runs no dependencies"
  fi

  compgen -G "Makefile" >/dev/null || compgen -G "justfile" >/dev/null || compgen -G "Taskfile.y*ml" >/dev/null ||
    compgen -G "package.json" >/dev/null || warn "no task runner found (Makefile, justfile, Taskfile, or package.json scripts)"
  compgen -G ".github/workflows/*.y*ml" >/dev/null || [ -f .gitlab-ci.yml ] || [ -d .circleci ] ||
    warn "no CI configuration found"

  [ -f docs/architecture/review.html ] && check_review docs/architecture/review.html 0
}

case "${1:-}" in
  review)
    [ -n "${2:-}" ] || { echo "usage: verify.sh review <review.html> [--template]"; exit 2; }
    allow=0
    [ "${3:-}" = "--template" ] && allow=1
    check_review "$2" "$allow"
    ;;
  scaffold)
    check_scaffold "${2:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
    ;;
  *)
    echo "usage: verify.sh review <review.html> [--template] | verify.sh scaffold [project-root]"
    exit 2
    ;;
esac

if [ "$errors" -gt 0 ]; then
  echo "✗ $errors problem(s)"
  exit 1
fi
echo "✓ no problems found"
