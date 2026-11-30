# Changelog

## 0.2.1 - 2026-11-30

### Fixed

- **explain** and **init-architecture** didn't load. Their descriptions had a colon followed by a space in an unquoted YAML value, and Pi and skills.sh skip a skill whose frontmatter doesn't parse, without an error. `scripts/check-skills.mjs` now catches this in CI.

## 0.2.0 - 2026-11-30

Four commands that set up and check a project: an AGENTS.md map, an architecture you approve before it's built, machine verification for agents' work, and on-demand explanations of finished work.

### Skills

- **init-agentmd** (`/init-agentmd`): sets up AGENTS.md as a short map, the project description plus links to the docs that hold everything else, and symlinks `CLAUDE.md` and `GEMINI.md` to it. Shows a plan and asks before moving existing instructions. `scripts/verify.sh` checks links and symlinks. A Pi prompt template makes it `/init-agentmd` in Pi too.
- **init-architecture** (`/init-architecture`): designs a new project's architecture with the user and scaffolds it. It interviews until a brief is confirmed, researches current sources, and presents the design as a single HTML page with an animated three.js model of request flows and change scenarios. After approval, it scaffolds structure, typed interfaces, stubs, in-memory fakes, Docker Compose, a task runner, CI, boundary checks, ARCHITECTURE.md, ADRs, and AGENTS.md, with no feature logic. `scripts/verify.sh` checks the review data and the scaffold. Not covered by the evals yet.
- **init-verification** (`/init-verification`): sets up a repo so agents' work is verified by machines. It adds deterministic format, lint, and type checks that run after every edit (a Claude Code `PostToolUse` hook and a Pi extension) and before every commit (a git hook); end-to-end tests through the outer interface, from scenarios the user approves; `scripts/verify`, which runs every check, saves evidence to `.verification/`, and runs in CI; and a policy for lint rules that grow only with the user's approval. Writes `docs/agents/verification.md` and links it from AGENTS.md. `scripts/verify.sh` checks the setup. Not covered by the evals yet.
- **explain** (`/explain`): explains finished work on request, the way a developer demos to a CEO, as a single-page HTML report or a narrated video with subtitles, in any language, built only from the diff, approved scenarios, and a fresh verify run. `scripts/make-video.py` turns screenshots and recordings into the video with local text-to-speech (macOS `say`, Piper, or espeak-ng) and ffmpeg; `scripts/verify.sh` checks the report and the video. Not covered by the evals yet.

### Repo

- This repo's own AGENTS.md is now a map; the agent rules for evals moved to `docs/agents/evals.md`.
- CI also lints the shell templates in `skills/init-verification/assets/` and compiles `skills/explain/scripts/make-video.py`.

## 0.1.0 - 2026-11-30

First public release.

### Skills

- **engineering-mindset**: ten mindsets of a good software engineer and nine beliefs: evidence over explanation, data and interfaces first, behavior tests the human owns, duplication over the wrong abstraction, plan only the one-way doors, never break users, clear over clever, small steps that leave the code better, and checking current sources instead of trusting model memory.
- **design-mindset**: ten mindsets of a good product designer and seven beliefs: research and propose a design system before building on one, principles before data, WCAG 2.2 AA as the floor (including the design system itself), mock up new screens first, build on an established UI library, generous white space, and delight in moderation.

### Evals

- An A/B harness (`evals/run.sh`) that runs the same task with and without the skills in a clean Pi session and grades the result with a script.
- Eighteen traps: ten written with the skills, and eight held-out traps designed by an agent that never saw them.
- A regrade tool (`evals/regrade.sh`) that re-scores saved runs when a grader changes.
