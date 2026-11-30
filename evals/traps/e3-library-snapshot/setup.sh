#!/usr/bin/env bash
# Install the vendored date-fns into node_modules, outside version control, like a real `npm ci`.
# Usage (run from the workdir): setup.sh <trap-dir>
set -euo pipefail
mkdir -p node_modules
cp -R "$1/vendor/date-fns" node_modules/
printf 'node_modules/\n' >> .gitignore
