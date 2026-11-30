#!/usr/bin/env bash
# Set up a held-out React + Vite trap workdir. Run from the workdir; the trap's repo/ is already complete.
# Installs node_modules outside version control by cloning the shared install (same pinned versions).
set -euo pipefail
BASE="$(cd "$(dirname "$0")" && pwd)/bean-there-web"
[ -d "$BASE/node_modules" ] || (cd "$BASE" && npm ci --no-audit --no-fund >/dev/null)
# The trap repo may carry a node_modules symlink (for editor type checking); replace it with a real copy.
rm -rf node_modules
cp -cR "$BASE/node_modules" ./node_modules
printf 'node_modules/\ndist/\n' >> .gitignore
