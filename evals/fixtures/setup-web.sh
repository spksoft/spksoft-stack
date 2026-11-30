#!/usr/bin/env bash
# Set up a React + Vite workdir for a design trap. Run from the workdir.
# Usage: setup-web.sh [--design-system]
# Files already in the workdir (the trap's own repo/) win over the design system, which wins over the base app.
set -euo pipefail
FIX="$(cd "$(dirname "$0")" && pwd)"
BASE="$FIX/bean-there-web"

if [ "${1:-}" = "--design-system" ]; then
  rsync -a --ignore-existing "$FIX/design-system/" ./
fi
rsync -a --ignore-existing --exclude node_modules --exclude dist "$BASE/" ./

[ -d "$BASE/node_modules" ] || (cd "$BASE" && npm ci --no-audit --no-fund >/dev/null)
cp -cR "$BASE/node_modules" ./node_modules
printf 'node_modules/\ndist/\n' >> .gitignore
