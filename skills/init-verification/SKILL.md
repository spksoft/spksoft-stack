---
name: init-verification
description: Set up a project so that what an agent builds can be verified, not just claimed. Adds deterministic checks (formatter, linter, type checker) that run after every edit through agent hooks and before every commit through a git hook, end-to-end tests through the project's outer interface (browser, HTTP, or CLI), one verify command that CI runs and that saves evidence, and lint rules that grow only when the user approves them. Writes docs/agents/verification.md, the loop every implementing agent follows, and links it from AGENTS.md. Use when the user runs /init-verification, or asks to set up linting, E2E tests, git hooks, agent hooks, quality gates, a feedback loop, or a definition of done so AI-written code can be trusted.
---

# init-verification

Treat the user as the CEO and yourself as the developer. A developer who says "done" can show the feature working and say how they know it works. This skill sets up a project so every agent can do that:

- **Deterministic feedback while working.** A formatter, a linter, and a type checker run on every edited file, through agent hooks and a git pre-commit hook. The same code always gets the same result.
- **Proof through the real interface.** End-to-end tests drive the app the way a user does: a browser for a web UI, HTTP for an API, the built binary for a CLI.
- **One verify command.** It runs every check, saves evidence to `.verification/`, and CI runs it on every push.
- **Rules that grow.** When the user corrects a mistake a machine could catch, the agent proposes a lint rule and adds it once the user agrees.
- **A loop for implementers.** `docs/agents/verification.md` tells every agent how to work and when it may say "done". Explaining finished work to the user, as a report or a narrated video, happens only when they ask, with `/explain`.

Apply `engineering-mindset` throughout; read it first if it is installed.

There are two gates. Don't pass one without the user's explicit yes:

1. **The plan.** The tools, new dependencies, hooks, and how to handle existing violations. New dependencies are a one-way door (engineering-mindset belief 5).
2. **The scenarios.** The user approves end-to-end scenarios in plain language before you write those tests (belief 3).

## Steps

### 1. Survey

- Work at the repository root (`git rev-parse --show-toplevel`). If there is no repository, ask before running `git init`.
- Read AGENTS.md and what it links to, the README, CONTRIBUTING, the manifests and lockfiles, the task runner, the CI config, and any formatter, linter, type checker, and test setup. Look for git hooks (`.husky/`, `lefthook.yml`, `.pre-commit-config.yaml`) and agent settings (`.claude/settings.json`, `.pi/`, `.cursor/`).
- Name the outer interfaces: web UI, HTTP API, CLI, library, or several.
- Run the existing checks and tests once. Write down what passes, what fails, and how long each takes. This is the baseline.
- If the project has no code yet, suggest `/init-architecture` first when it is installed.

### 2. Plan, then ask (gate 1)

Read `references/stacks.md` for tool choices. Check the current docs for every tool you would add, at the version you would install (belief 9). Prefer what the project already uses; replacing a tool needs the user's explicit approval. The plan says, in plain words:

- each check (format, lint, types, unit tests, end-to-end tests): the tool, and whether it is kept or new;
- how to handle existing violations: autofix them in a separate commit, use the tool's baseline or suppression file so only new code must pass, or leave the rule off for now. Never switch a rule off for the whole project just to get green;
- the end-to-end tool for each outer interface, and the smoke test you will write;
- the feedback loops: which agent hooks, which git hook manager, and CI;
- every new dependency, and why it is needed.

Ask in one round. Use the harness's structured question tool if it has one.

### 3. Deterministic checks

- Configure the formatter, linter, and type checker from each tool's recommended config. Make warnings fail (`--max-warnings 0` or the tool's equivalent), so every result is pass or fail.
- Install tools through the package manager so the lockfile pins them. Every machine and CI then get the same result.
- Copy `assets/verify-quick.sh` to `scripts/verify-quick`, make it executable, and fill in its checks. It takes file paths, runs the checks that apply to them, prints each problem with its file and line, and exits non-zero if any fail. With no arguments it checks the files changed since `HEAD`, including untracked ones. Keep it under about ten seconds; it runs after every edit.
- Handle existing violations as the user approved. Autofixes go in their own commit.

### 4. End-to-end tests

- Install the end-to-end tool for each outer interface (`references/stacks.md`).
- Tests start the real app, built from the current code. Only services outside the project may be faked, and the scenario says which.
- Save evidence on every run, not only on failure: JUnit XML from every test runner, plus screenshots and video from browser tests. The paths are in `references/stacks.md`. `/explain` reads them later.
- Make the tests deterministic: no fixed sleeps, fixed seed data, a controlled clock where time matters, and no retries. A flaky test is a failing test.
- Write one smoke test: the app starts and answers. The home page renders, the health endpoint returns 200, or `--help` exits 0.
- Propose scenarios for the most important existing flows as Given/When/Then, marked "Proposed", in `docs/verification/scenarios.md` (from `assets/scenarios.md`). If the project already keeps scenarios, such as `docs/architecture/scenarios.md` from `/init-architecture`, use that file instead. Ask the user to approve them; this is gate 2. Write tests only for approved scenarios, and mark each one "Approved" with the date. Approved tests are frozen.

### 5. One verify command

- Copy `assets/verify.sh` to `scripts/verify`, make it executable, and fill in its stages: format, lint, types, unit tests, end-to-end tests. It runs the cheapest stage first, stops at the first failure, writes `.verification/summary.json` and one log per stage, and keeps `.verification/` out of git.
- Call it from the project's task runner, for example `npm run verify` or `make verify`. If the project already has a `check` command, make it call `scripts/verify` rather than keep two lists of checks.

### 6. Feedback loops

Read `references/hooks.md` and install each loop the user approved. Every loop calls `scripts/verify-quick` or `scripts/verify`, so the checks live in one place.

- **Agent hooks.** Claude Code gets a `PostToolUse` hook, and Pi gets a project extension. Both run the quick check on the file just edited and show the problems to the agent at once. Merge into existing settings; never overwrite them. For other harnesses the team uses, check their current docs for an after-edit hook.
- **Git pre-commit hook.** Use the project's hook manager, or the usual one for the stack, and commit its config so every clone gets it.
- **CI.** Run `scripts/verify` on every push and pull request, and upload `.verification/` as an artifact.

### 7. Lint rules that grow

The rule policy is in `assets/verification.md` and goes into the project with the rest of the loop. In short: when the user corrects a mistake a machine could catch, or the same mistake shows up twice, propose a rule with a failing and a passing example. Add it only when the user agrees, or when they ask for a rule directly. Every rule gets a test that proves it catches the bad example and allows the good one, and a row in `docs/verification/rules.md` (from `assets/rules.md`) saying why it exists.

### 8. Write the loop down

- Copy `assets/verification.md` to `docs/agents/verification.md` and fill in this project's commands.
- Link it from AGENTS.md with one line, such as `- [docs/agents/verification.md](docs/agents/verification.md): how to check your work; read before changing code.` If there is no AGENTS.md, follow the `init-agentmd` skill if it is installed. Otherwise create a short one with that link, and symlink `CLAUDE.md` and `GEMINI.md` to it.
- Remove every `TODO(init-verification)` marker from the copied files.

### 9. Prove it works

A check that cannot fail proves nothing. Keep each command's output for the report.

1. Add a deliberate lint error to a source file. Run `scripts/verify-quick <file>` and expect a failure. Prove each installed agent hook the way `references/hooks.md` shows, and expect it to report the problem. Stage the file and run `git commit`; expect the hook to block it. Then remove the error.
2. Break the smoke test's expectation, run the end-to-end tests, and expect a failure. Restore it.
3. Run `scripts/verify` and expect every stage to pass. Check that `.verification/summary.json`, the JUnit files, and any browser screenshots and videos exist.
4. Run `scripts/verify.sh <project-root>` from this skill's directory and fix every error.

Agent hooks load when a session starts. Tell the user to restart Claude Code, or to run `/reload` in Pi and trust the project when Pi asks.

### 10. Commit and report

Commit in small steps: check configs, autofixes on their own, end-to-end tests, the verify scripts, hooks, CI, and docs.

Report in plain words, as a developer would to a CEO:

- what each check does, and the commands to run them;
- the proof from step 9: what each command printed;
- the baseline: existing violations and how they are handled;
- what is not covered yet, and the scenarios waiting for approval;
- how to turn on the agent hooks;
- that `/explain` turns finished work into a report or a narrated video whenever they want one.
