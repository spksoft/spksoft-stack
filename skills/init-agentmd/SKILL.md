---
name: init-agentmd
description: Create or restructure a project's AGENTS.md as a short map, the project description plus links to the files that hold everything else, and symlink CLAUDE.md and GEMINI.md to it. Use when the user runs /init-agentmd, or asks to create, set up, or clean up AGENTS.md, CLAUDE.md, or other agent instruction files for a repository.
---

# init-agentmd

AGENTS.md is a map, not a manual. Every agent reads it in full at the start of every task, so each line in it costs attention forever. It holds only two things:

- what the project is: its name, what it does, who it's for, and the main stack;
- links to the files that hold everything else, each with one line saying what's there.

Commands, conventions, rules, and architecture live in the linked files. Agents open them when a task needs them.

## Steps

1. **Work at the repository root** (`git rev-parse --show-toplevel`).

2. **Survey before writing.** Read the existing instruction files: AGENTS.md, CLAUDE.md, GEMINI.md, .cursorrules, .cursor/rules/, .windsurfrules, .clinerules, and .github/copilot-instructions.md. Then read README, CONTRIBUTING, docs/, ADRs, the package manifests and their scripts, and the CI config. Note what the project is, and which file already covers each topic an agent needs: setup, build, test, conventions, architecture.

3. **If any instruction file already has content beyond a description and links, stop and show a plan.** For each section, name where it will move: an existing doc that already covers the topic, or a new `docs/agents/<topic>.md` when nothing does. Name which files will become symlinks. Wait for approval. Move content, never delete it, and flag anything that looks stale or wrong instead of dropping it silently. Leave CLAUDE.local.md and other personal files alone.

4. **Write AGENTS.md** from the template below.

5. **Move the approved detail.** Prefer extending a doc that already exists. Create `docs/agents/<topic>.md` only for content with no other home, and start each new file with a heading and one sentence saying what it covers.

6. **Symlink the harness files** from the repository root: `ln -s AGENTS.md CLAUDE.md` and `ln -s AGENTS.md GEMINI.md`.
   - These two are needed because Claude Code ignores AGENTS.md when a CLAUDE.md or CLAUDE.local.md exists, and Gemini CLI reads only GEMINI.md by default.
   - Codex, Cursor, GitHub Copilot, OpenCode, Amp, Cline, Devin and Windsurf, Kilo, Kiro, Jules, Factory, and Pi read AGENTS.md directly. Don't add files for them.
   - If `git config core.symlinks` prints `false` (common on Windows), write a CLAUDE.md whose only line is `@AGENTS.md` instead, and set `"context": {"fileName": ["AGENTS.md"]}` in `.gemini/settings.json`.

7. **Verify** with `scripts/verify.sh <repo-root>` from this skill's directory. It checks that every link in AGENTS.md resolves, that CLAUDE.md and GEMINI.md point to AGENTS.md, and it warns when AGENTS.md has grown past a map. Fix every error.

8. **Report** the files you created or changed, where each piece of moved content went, and any gaps: topics an agent would need, such as how to run the tests, that no file covers yet. List the gaps; don't invent answers for them. Remind the user to edit AGENTS.md, not the symlinks; Claude Code's edit tools won't write through a symlink.

## Template

```markdown
# <Project name>

<What it is, what it does, and who it's for, in one to three sentences. The main language and framework.>

## Where to look

- [README.md](README.md): what it does and how to run it.
- [CONTRIBUTING.md](CONTRIBUTING.md): how to make a change and get it merged.
- [docs/agents/testing.md](docs/agents/testing.md): how to run and write the tests.
```

- Write only what you verified in the repository. Never invent commands, paths, or policies.
- Every link is relative and points to a file or directory that exists.
- Each link gets one line saying what's there, or when to read it.
- No commands, rules, code blocks, or architecture prose in AGENTS.md. If something feels too important to leave out, give it a linked doc with a clear line pointing to it.
- Aim for under 30 lines. In a monorepo, link each package's own README or docs rather than describing them.
