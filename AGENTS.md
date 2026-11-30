# AGENTS.md

This repo holds Agent Skills for coding agents, plus the evals that test them.

- `skills/`: one directory per skill with a `SKILL.md`. Keep frontmatter names equal to directory names; `node scripts/check-skills.mjs` checks this.
- `evals/`: the A/B harness, traps, graders, and fixtures. Read `evals/README.md` before touching it.
- `docs/`: background material, not loaded by any agent.

Rules for agents working here:

- Don't change a skill's wording without eval evidence; see `CONTRIBUTING.md`. If you reword a belief after a trap fails, that trap can no longer confirm the fix.
- Running `evals/run.sh` costs real money. Ask before running more than a single trap.
- Long runs go in the background (`nohup`), so an aborted command doesn't kill them. Don't block on them; check back with a short command.
- Graders print exactly one `PASS`, `FAIL`, or `HUMAN` line. Every grader change needs a hand-made hurried outcome (FAIL) and careful outcome (PASS) before use.
