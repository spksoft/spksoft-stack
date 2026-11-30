# spksoft-stack

Agent Skills that give coding agents a senior engineer's and designer's mindset, plus `/init-agentmd`, `/init-architecture`, `/init-verification`, and `/explain`, and the A/B evals that test whether the skills change behavior. Skills are plain Markdown; the eval harness is Bash, with traps in TypeScript, Python, Go, and React.

## Where to look

- [README.md](README.md): what the skills are, how to install them, and the headline results.
- [skills/](skills/): one directory per skill, each with a `SKILL.md`.
- [CONTRIBUTING.md](CONTRIBUTING.md): how to change a skill; wording changes need eval evidence.
- [evals/README.md](evals/README.md): how traps, graders, and runs work.
- [docs/agents/evals.md](docs/agents/evals.md): read before running or changing the evals.
- [CHANGELOG.md](CHANGELOG.md): what changed in each release.
- [docs/](docs/): background research, not loaded by any agent.
