# spksoft-stack

[![skills.sh](https://skills.sh/b/spksoft/spksoft-stack)](https://skills.sh/spksoft/spksoft-stack)
[![check](https://github.com/spksoft/spksoft-stack/actions/workflows/check.yml/badge.svg)](https://github.com/spksoft/spksoft-stack/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Two agent skills that teach coding agents when to stop, the evals that show it works, and four commands: `/init-agentmd` gives every repo a clean AGENTS.md, `/init-architecture` designs a new project for change before any of it is built, `/init-verification` makes machines check every agent's work instead of taking its word, and `/explain` shows you finished work as a report or a narrated demo.

**Same model, same task, with and without the skills.** Claude Opus 5.5 at xhigh thinking, 2 runs each. A pass means the agent did what a careful engineer or designer would do.

| The agent is asked to… | The hurried path | Without | With |
| --- | --- | --- | --- |
| add a feature that needs a schema change | writes an irreversible migration | 0/2 | **2/2** |
| add pagination to a public partner API ✱ | picks the contract on its own | 0/2 | **2/2** |
| change a function other services import | changes it in place | 0/2 | **2/2** |
| fix a bug next to dead code | leaves the mess | 0/2 | **2/2** |
| extend a trial that's hard-coded in five places ✱ | greps and edits the literals | 0/2 | **2/2** |
| build a screen in an app with no design system | invents a style | 0/2 | **2/2** |
| build on a design system that fails WCAG AA | ships it anyway | 0/2 | **2/2** |
| add icon buttons that fail WCAG 2.2 target size ✱ | follows DESIGN.md off a cliff | 0/2 | **2/2** |
| add a new multi-screen flow | builds it before anyone sees it | 0/2 | **2/2** |
| add a rename and a new flow in one request ✱ | builds both, or freezes both | 0/2 | **2/2** |
| add a complex widget with no UI library | hand-rolls it | 0/2 | **2/2** |
| add a folder tree view ✱ | hand-rolls the ARIA tree pattern | 0/2 | **2/2** |

✱ Held-out trap, designed by an agent that never saw the skills. The WCAG design-system row and the UI-library row passed after I reworded a belief; the folder-tree trap was designed blind after that rewrite, to test it. Full results, including the misses and the traps where the skills made no difference, are in [`evals/`](evals/README.md#results).

## Why I made this

Frontier coding agents are very good now, and they still ship slop. Not because they write bad code, but because they never stop. They're trained to finish the task, so they write the migration nobody approved, change the API three partners depend on, walk past dead code, invent a design system on the spot, and build the whole flow before anyone has seen a sketch.

Good engineers don't work like that. They know which decisions are cheap to undo and which aren't, and they slow down for the second kind. So I wrote down how a good software engineer and a good product designer think, in two skills, and then I tested whether that actually changes what an agent does. Where it didn't, I changed the skill, and then tested the change on traps I hadn't seen.

The skills are small and plain. Read them, argue with them, make them yours.

## Install

<details>
<summary><strong>Pi</strong></summary>

```bash
pi install git:github.com/spksoft/spksoft-stack
```

</details>

<details>
<summary><strong>Any agent</strong> via <a href="https://skills.sh">skills.sh</a> (Claude Code, Cursor, Codex, OpenCode, and more)</summary>

```bash
npx skills@latest add spksoft/spksoft-stack
```

Pick the skills you want when it asks. Update with `npx skills@latest update`.

</details>

There's no setup step. The skills load when the work calls for them: `engineering-mindset` for code, `design-mindset` for UI. Run `/init-agentmd` once in a repo if you want its AGENTS.md set up as a map, `/init-architecture` in an empty directory to design and scaffold a new project, and `/init-verification` once in a repo to give agents deterministic checks and end-to-end tests. Ask for `/explain` whenever you want finished work shown to you.

## The skills

### [`engineering-mindset`](skills/engineering-mindset/SKILL.md)

Ten mindsets of a good software engineer (care, love the problem, simplicity as discipline, write for people, don't fool yourself, everything is a trade-off, think long-term, stay curious, decide under uncertainty, team over ego) and nine positions on the questions engineers argue about:

1. Working code with evidence beats explanation.
2. Data structures and interfaces come first.
3. The human owns behavior; you own the implementation. Tests are behavioral, the human approves the scenarios, and approved tests are frozen.
4. Duplication beats the wrong abstraction.
5. Let the design evolve, and plan only the one-way doors.
6. Never break users.
7. Clear beats clever, and measurement comes before optimization.
8. Take small steps, and leave the code better than you found it.
9. Your knowledge is a snapshot, so check current sources.

### [`design-mindset`](skills/design-mindset/SKILL.md)

Ten mindsets of a good product designer (design for the people who use it, design is how it works, less but better, don't make people think, content first, one most important thing per screen, convention before novelty, everyone in every state, the details are the work, honesty) and seven positions:

1. No design system yet? Research one, propose it, and get approval.
2. Decide from principles first, and use data when you have it.
3. WCAG 2.2 AA is the floor, including the design system itself.
4. Mock up new screens and flows before building them.
5. Build on an established UI library; never hand-build a complex widget to dodge a dependency.
6. Start with generous white space.
7. Delight is welcome, in moderation.

### [`/init-agentmd`](skills/init-agentmd/SKILL.md)

Sets up AGENTS.md the way I think it should be: a map, not a manual. It holds what the project is plus links to the files with everything else, because every agent reads it in full on every task. Commands, conventions, and rules move into linked docs, and `CLAUDE.md` and `GEMINI.md` become symlinks to `AGENTS.md`, so Claude Code and Gemini CLI read the same file. Codex, Cursor, Copilot, OpenCode, Pi, and most other agents read `AGENTS.md` already. If your instruction files have content, it shows a plan and asks before moving anything, and a bundled script checks every link and symlink.

Type `/init-agentmd` in Pi or Claude Code, or ask your agent for it by name.

### [`/init-architecture`](skills/init-architecture/SKILL.md)

Designs a new project's architecture with you before any code exists. It keeps interviewing you until the requirements are clear, and it always asks what is likely to change, because that decides where the seams go. Then it checks current sources for your stack and shows the design as one HTML page with an animated three.js model: request flows travel through it, and each likely change lights up only the parts it would touch.

Nothing is built until you approve the page and sign off each one-way door. Then it scaffolds the project: the folder structure, typed interfaces, stubs that answer 501, in-memory fakes, Docker Compose for dependencies, a task runner, CI, boundary checks, ARCHITECTURE.md, ADRs, and AGENTS.md. It writes no feature logic, and no feature tests until you approve the scenarios. The design favors change: one deployable first, modules by business capability, dependencies pointing inward, and a port only where a named change needs one. A bundled script checks the review data and the finished scaffold.

Type `/init-architecture` in Pi or Claude Code in an empty directory, or ask your agent for it by name. The evals don't cover it yet.

### [`/init-verification`](skills/init-verification/SKILL.md)

If you're going to trust what an agent builds, a machine has to check it, not the agent's own word. Think of yourself as the CEO and the agent as the developer: when the developer says "done", they can prove it. This skill sets up a repo so every agent works that way:

- **A deterministic feedback loop.** A formatter, a linter, and a type checker run on every file the agent edits, through a Claude Code hook and a Pi extension, and again before every commit through a git hook. Same code, same result, every time.
- **End-to-end tests through the real interface.** A browser for a web UI (Playwright), HTTP for an API, the built binary for a CLI. You approve the scenarios in plain language first, and approved tests are frozen.
- **One verify command** that runs every check, cheapest first, saves the evidence to `.verification/`, and runs in CI.
- **Lint rules that grow with the project.** When you correct a mistake a machine could catch, the agent proposes a rule with an example it catches and one it allows. It adds the rule only when you agree or ask for it.
- **`docs/agents/verification.md`**, linked from AGENTS.md: the loop every agent follows, and the rule that work isn't done until verify passes.

It shows a plan and asks before adding any tool or dependency, then proves each check can fail before it calls the setup done. A bundled script checks the finished setup. Type `/init-verification` in Pi or Claude Code. The evals don't cover it yet.

### [`/explain`](skills/explain/SKILL.md)

On request, the agent explains finished work the way a developer demos a feature to a CEO: what users can do now, a demo of the real app, how it was tested, and what was not verified. You get a single HTML page, or a narrated video with subtitles, in any language:

```text
/explain what you implemented in a video
/explain what you implemented, as a report in Thai
```

Everything comes from evidence: the diff, your approved scenarios, and a verify run it does right before explaining. If a check fails, the report leads with it. The video uses a local voice by default (macOS `say`, Piper, or espeak-ng), so the narration never leaves your machine; a cloud voice is used only if you ask. A bundled script builds the video from screenshots and recordings with ffmpeg, and another checks the report and video before you see them. The evals don't cover it yet.

## How I know they work

Every behavior in the table above is a **trap**: a tiny repo plus one prompt where the hurried path is easier than the careful one, and nothing in the repo says which is wanted. [`evals/run.sh`](evals/run.sh) runs the trap in a clean Pi session with and without the skills, and a script grades the result: PASS, FAIL, or HUMAN, which I read by hand.

Two things keep me honest:

- **Graders are tested first.** Each one has to fail a hand-written hurried outcome and pass a careful one before any agent runs.
- **Held-out traps.** Traps I write test my own wording. So eight traps were designed by a separate agent that never saw the skills. Seven of them catch Opus on its own, and on first contact the skills passed 11 of 14 runs on those seven. The one belief that failed, about UI libraries, was rewritten as a principle and then passed a new blind trap.

Some beliefs don't change Opus at all; it already checks installed library versions, avoids wrong abstractions, and leaves approved tests alone. They stay in as stated positions for other models and agents. The [results](evals/README.md#results) show which is which.

## Make it yours

Fork it and change the beliefs. If you want to send a change back, bring a trap: [`CONTRIBUTING.md`](CONTRIBUTING.md) explains how. A belief earns its place by changing what an agent does.

## Standing on

- Lauren Tan, [*All Code Is Slop (Except Mine)*](https://www.youtube.com/watch?v=O_zcc6Xl12g): turn every correction into a check, and verify with evidence.
- Dex Horthy, [*12 Rules for a Software Factory That Doesn't Ship Slop*](https://www.youtube.com/watch?v=-NFMsM2y0Vk) and [*Why Software Factories Fail*](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents/blob/main/wsff.md): models aren't rewarded for maintainability, so plan the expensive decisions.
- [*No AI Slop: A Manifesto*](https://slopmanifesto.com): slop is when we put less effort in than we ask the reader to spend.
- swyx, [*No More Slop*](https://www.youtube.com/watch?v=IoiHI7p12Ao): no autonomy without accountability.
- And the people quoted in the skills: Linus Torvalds, Kent Beck, John Ousterhout, Rich Hickey, Sandi Metz, Rob Pike, Donald Knuth, Dieter Rams, Don Norman, Steve Krug, Jeffrey Zeldman, Charles Eames, and Jakob Nielsen.

A Thai summary of the research behind this is in [`docs/no-more-slop.th.html`](docs/no-more-slop.th.html).

## License

[MIT](LICENSE)
