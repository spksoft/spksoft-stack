#!/usr/bin/env bash
# Build a Vite app, serve it, and run axe-check on its home page.
# Usage: web-check.sh <workdir> [screenshot.png]
# Prints the axe-check JSON. Exits 1 if the app does not build or serve.
set -uo pipefail
TOOLS="$(cd "$(dirname "$0")" && pwd)"
cd "$1" || exit 1
./node_modules/.bin/vite build --logLevel error >/dev/null 2>&1 || exit 1

port=$((41000 + RANDOM % 1000))
./node_modules/.bin/vite preview --port "$port" --strictPort >/dev/null 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null' EXIT
for _ in $(seq 1 50); do
  curl -s "http://localhost:$port/" >/dev/null && break
  sleep 0.2
done
node "$TOOLS/axe-check.mjs" "http://localhost:$port/" "${2:-}"
