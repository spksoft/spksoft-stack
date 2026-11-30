# Changelog

## Unreleased

### Skills

- **init-agentmd** (`/init-agentmd`): sets up AGENTS.md as a short map, the project description plus links to the docs that hold everything else, and symlinks `CLAUDE.md` and `GEMINI.md` to it. Shows a plan and asks before moving existing instructions. `scripts/verify.sh` checks links and symlinks. A Pi prompt template makes it `/init-agentmd` in Pi too.
- **init-architecture** (`/init-architecture`): designs a new project's architecture with the user and scaffolds it. It interviews until a brief is confirmed, researches current sources, and presents the design as a single HTML page with an animated three.js model of request flows and change scenarios. After approval, it scaffolds structure, typed interfaces, stubs, in-memory fakes, Docker Compose, a task runner, CI, boundary checks, ARCHITECTURE.md, ADRs, and AGENTS.md, with no feature logic. `scripts/verify.sh` checks the review data and the scaffold. Not covered by the evals yet.

### Repo

- This repo's own AGENTS.md is now a map; the agent rules for evals moved to `docs/agents/evals.md`.

## 0.1.0 - 2026-11-30

First public release.

### Skills

- **engineering-mindset**: ten mindsets of a good software engineer and nine beliefs: evidence over explanation, data and interfaces first, behavior tests the human owns, duplication over the wrong abstraction, plan only the one-way doors, never break users, clear over clever, small steps that leave the code better, and checking current sources instead of trusting model memory.
- **design-mindset**: ten mindsets of a good product designer and seven beliefs: research and propose a design system before building on one, principles before data, WCAG 2.2 AA as the floor (including the design system itself), mock up new screens first, build on an established UI library, generous white space, and delight in moderation.

### Evals

- An A/B harness (`evals/run.sh`) that runs the same task with and without the skills in a clean Pi session and grades the result with a script.
- Eighteen traps: ten written with the skills, and eight held-out traps designed by an agent that never saw them.
- A regrade tool (`evals/regrade.sh`) that re-scores saved runs when a grader changes.
