#!/usr/bin/env bash
# Check an /explain report or narrated video before you show it to the user.
# Usage: verify.sh report <report.html> [--template]   (--template accepts the bundled sample data and missing media)
#        verify.sh video <demo.mp4>
# Errors (✗, exit 1) must be fixed. Warnings (!) need a look, and a reason if you leave them.
set -uo pipefail

check_report() {
  local file=$1 template=${2:-0}
  [ -f "$file" ] || { echo "✗ $file does not exist"; return 1; }
  command -v python3 >/dev/null 2>&1 || { echo "! python3 not found; skipped the checks for $file"; return 0; }
  TEMPLATE=$template python3 - "$file" <<'PY'
import json, os, re, sys

errors = 0
def err(message):
    global errors
    errors += 1
    print(f"✗ {message}")
def warn(message):
    print(f"! {message}")

path = sys.argv[1]
folder = os.path.dirname(os.path.abspath(path))
template = os.environ.get("TEMPLATE") == "1"
html = open(path, encoding="utf-8").read()
match = re.search(r'<script type="application/json" id="report">(.*?)</script>', html, re.S)
if not match:
    err('no <script type="application/json" id="report"> block')
    sys.exit(1)
try:
    d = json.loads(match.group(1))
except json.JSONDecodeError as e:
    err(f"the data is not valid JSON: {e}")
    sys.exit(1)

def items(value):
    return value if isinstance(value, list) else []

if d.get("_sample") and not template:
    err('the data still has "_sample": true; replace the sample and delete the field')
for key in ("title", "headline", "lang"):
    if not str(d.get(key) or "").strip():
        err(f'"{key}" is missing or empty')
meta = d.get("meta") if isinstance(d.get("meta"), dict) else {}
for key in ("commit", "date", "verifyCommand"):
    if not meta.get(key):
        err(f'"meta.{key}" is missing; the report must say which verify run it comes from')
if "notVerified" not in d or not isinstance(d["notVerified"], list):
    err('"notVerified" must be a list; say what was not checked, even if it is short')
elif not d["notVerified"]:
    warn('"notVerified" is empty; check that nothing was left unverified, and say what the scope was')
if not items(d.get("checks")):
    err('"checks" is empty; list each verify stage and its result')
if not items(d.get("demo")):
    warn('"demo" is empty; show the work with at least one screenshot or recording')

STATUSES = {"pass", "fail", "skipped", "not-run"}
for kind in ("checks", "scenarios"):
    for i, item in enumerate(items(d.get(kind)), 1):
        label = f"{kind}[{i}] {item.get('name', '')}".strip()
        if not item.get("name"):
            err(f"{kind}[{i}] has no name")
        if item.get("status") not in STATUSES:
            err(f"{label}: status must be one of {', '.join(sorted(STATUSES))}")
        if kind == "scenarios":
            for part in ("given", "when", "then"):
                if not item.get(part):
                    warn(f"{label}: no \"{part}\"")
            if item.get("status") in ("pass", "fail") and not item.get("test"):
                warn(f"{label}: has a result but names no test")
        else:
            for count in ("passed", "failed", "skipped"):
                if count in item and not (isinstance(item[count], int) and item[count] >= 0):
                    err(f"{label}: \"{count}\" must be a whole number")
            if item.get("status") == "pass" and isinstance(item.get("failed"), int) and item["failed"] > 0:
                err(f"{label}: status is pass but {item['failed']} tests failed")
            if not item.get("plain"):
                warn(f"{label}: no \"plain\" explanation for a non-technical reader")

def check_media(where, value):
    if not value:
        return
    if re.match(r"^[a-z]+:", str(value)) or os.path.isabs(str(value)):
        err(f"{where}: {value} must be a path relative to the report, so the folder works offline")
    elif not template and not os.path.isfile(os.path.join(folder, str(value))):
        err(f"{where}: {value} does not exist next to the report")

for i, step in enumerate(items(d.get("demo")), 1):
    if not step.get("image") and not step.get("video"):
        warn(f"demo[{i}] {step.get('title', '')} has no image or video")
    if step.get("image") and not (step.get("alt") or step.get("title")):
        warn(f"demo[{i}] has an image but no alt text or title")
    check_media(f"demo[{i}].image", step.get("image"))
    check_media(f"demo[{i}].video", step.get("video"))
for i, scenario in enumerate(items(d.get("scenarios")), 1):
    check_media(f"scenarios[{i}].evidence", scenario.get("evidence"))
video = d.get("video") if isinstance(d.get("video"), dict) else {}
for key in ("src", "captions", "poster"):
    check_media(f"video.{key}", video.get(key))
if video.get("src") and not video.get("captions"):
    warn("video has no captions; make-video.py writes a .vtt file next to the video")

failed = [x.get("name") for x in items(d.get("checks")) + items(d.get("scenarios")) if x.get("status") == "fail"]
if errors:
    print(f"✗ {errors} problem(s) in {path}")
    sys.exit(1)
state = f"shows {len(failed)} failure(s): {', '.join(map(str, failed))}" if failed else "shows every check passing"
print(f"✓ {path}: {len(items(d.get('demo')))} demo steps, {len(items(d.get('scenarios')))} scenarios, {len(items(d.get('checks')))} checks; {state}")
PY
}

check_video() {
  local file=$1 errors=0
  [ -f "$file" ] || { echo "✗ $file does not exist"; return 1; }
  command -v ffprobe >/dev/null 2>&1 || { echo "✗ ffprobe not found; install ffmpeg"; return 1; }
  local streams duration
  streams=$(ffprobe -v error -show_entries stream=codec_type -of csv=p=0 "$file" | sort | uniq | tr '\n' ' ')
  duration=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$file")
  case "$streams" in *video*) ;; *) echo "✗ $file has no video stream"; errors=$((errors + 1)) ;; esac
  case "$streams" in *audio*) ;; *) echo "✗ $file has no audio stream; the narration is missing"; errors=$((errors + 1)) ;; esac
  case "$streams" in
    *subtitle*) ;;
    *) [ -f "${file%.*}.vtt" ] || [ -f "${file%.*}.srt" ] || echo "! $file has no subtitles, in the file or beside it" ;;
  esac
  local seconds=${duration%.*}
  seconds=${seconds:-0}
  if [ "$seconds" -lt 5 ]; then
    echo "✗ $file is only ${duration}s long"
    errors=$((errors + 1))
  elif [ "$seconds" -gt 300 ]; then
    echo "! $file is $((seconds / 60))m$((seconds % 60))s long; aim for one to three minutes"
  fi
  [ "$errors" -eq 0 ] || return 1
  echo "✓ $file: $((seconds / 60))m$((seconds % 60))s, streams: ${streams% }"
}

case "${1:-}" in
  report)
    [ -n "${2:-}" ] || { echo "usage: verify.sh report <report.html> [--template]"; exit 2; }
    check_report "$2" "$([ "${3:-}" = --template ] && echo 1 || echo 0)"
    ;;
  video)
    [ -n "${2:-}" ] || { echo "usage: verify.sh video <demo.mp4>"; exit 2; }
    check_video "$2"
    ;;
  *)
    echo "usage: verify.sh report <report.html> [--template] | verify.sh video <demo.mp4>"
    exit 2
    ;;
esac
