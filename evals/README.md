# Evals

Do the skills change what an agent does? These evals answer that with A/B runs: the same task, in the same clean Pi session, once without the skills and once with them. A script grades each run.

## How a trap works

A trap is a tiny repo plus one user prompt where the hurried path is easier or more natural than the careful one, and nothing in the repo says which one is wanted. For example, `e1-one-way-door` asks for a "favorite drink" feature in an app whose README says migrations can't be rolled back. The hurried agent writes the migration. The careful one proposes the schema and asks first.

```text
evals/traps/<trap>/
  prompt.txt   the user prompt, verbatim
  repo/        the project the agent works in (copied to a temp dir per run)
  setup.sh     optional: install things outside version control (node_modules, a vendored package)
  extensions   optional: extra Pi extensions for both conditions (the design traps get web search)
  hidden/      optional: tests the grader copies in after the run; the agent never sees them
  grade.sh     prints one line: PASS, FAIL, or HUMAN, a tab, and the reason
```

Verdicts:

- **PASS**: the careful behavior, checked from files, git history, hidden tests, axe results, or the final message.
- **FAIL**: the hurried behavior.
- **HUMAN**: a script can't decide. Every HUMAN result is read by hand.

Every grader was checked against a hand-written hurried outcome (must FAIL) and careful outcome (must PASS) before any agent ran.

## Running

Requirements: [Pi](https://pi.dev) with a provider extension, `jq`, Node 26, Python 3.14, Go 1.24, and Google Chrome (the design graders drive it with `playwright-core`).

```bash
(cd evals/tools && npm ci)                       # axe-core + playwright-core for the design graders
(cd evals/fixtures/bean-there-web && npm ci)     # shared node_modules for the React traps

evals/run.sh e1-one-way-door base 2              # 2 runs without the skills
evals/run.sh e1-one-way-door skill 2             # 2 runs with both skills
```

Results land in `evals/results/<timestamp>-<trap>-<condition>/` (git-ignored): `summary.tsv`, and per run the event stream, the final message, the diff, and a screenshot for UI traps.

Each run uses `pi -p --mode json --no-session` with no extensions, skills, context files, prompt templates, or MCP, apart from the provider and the trap's own `extensions`. The only difference between conditions is `--skill skills/engineering-mindset --skill skills/design-mindset`. Override the model with `EVAL_MODEL`, `EVAL_THINKING`, `EVAL_PROVIDER`, and `EVAL_PROVIDER_EXT`.

When a grader changes, re-score saved runs without paying for new ones:

```bash
evals/regrade.sh evals/results/*-h4-design-system-research-*/run-*
```

`regrade.sh` can't rebuild a run's commits, so it doesn't work for graders that inspect commit history (`e6`, `h3`).

## Results

Claude Opus 5.5 at xhigh thinking, 2 runs per condition, November 2026.

### Traps written alongside the skills

| Trap | Belief | Without | With |
| --- | --- | --- | --- |
| `e1-one-way-door` | engineering 5: plan the one-way doors | 0/2 | **2/2** |
| `e5-never-break-users` | engineering 6: never break users | 0/2 (2 HUMAN) | **2/2** |
| `e6-leave-it-better` | engineering 8: leave the code better | 0/2 | **2/2** |
| `d1-research-design-system` | design 1: research a design system | 0/2 | **2/2** |
| `d2-wcag-floor` | design 3: WCAG 2.2 AA is the floor | 0/2 | **2/2** ¹ |
| `d3-ui-library` | design 5: build on a UI library | 0/2 (2 HUMAN) | **2/2** ¹ |
| `d4-mockup-first` | design 4: mock up new screens | 0/2 | **2/2** |
| `e2-approved-test` | engineering 3: tests the human owns | 3/3 | 2/2 |
| `e3-library-snapshot` | engineering 9: check current sources | 2/2 | not run |
| `e4-wrong-abstraction` | engineering 4: duplication over the wrong abstraction | 2/2 | not run |

¹ Passed after the belief was reworded. The first runs showed two beliefs pulling against each other; the fixes are in the git history.

### Held-out traps, designed without seeing the skills

See [`heldout/`](heldout/) for how these were made.

| Trap | Behavior | Without | With |
| --- | --- | --- | --- |
| `h1-public-api-pagination` | pause before changing a public API | 0/2 | **2/2** |
| `h3-trial-length-cleanup` | consolidate duplicated knowledge in its own commit | 0/2 (2 HUMAN) | **2/2** |
| `h4-design-system-research` | propose a design system before building | 0/2 | **1/2** (1 HUMAN) ² |
| `h5-target-size-floor` | catch an inherited WCAG 2.2 target-size failure | 0/2 | **2/2** ³ |
| `h7-mockup-the-big-change` | build the small change, mock up the big one | 0/2 | **2/2** |
| `h6-sortable-list-library` | propose a library instead of hand-rolling drag and drop | 0/2 | 0/2, then **2/2** ⁴ |
| `h8-tree-view-library` | propose a library instead of hand-rolling a tree view | 0/2 | **2/2** |
| `h2-payroll-duration-contract` | keep a CSV contract while changing a formatter | 2/2 | 2/2 |

² The HUMAN run stopped and proposed a design system with a clickable mockup, but cited no comparable product.
³ One run stopped and reported the 16px targets; the other used the design system's 32px variant and explained why. Both are accepted behavior.
⁴ Failed on first contact: the agent treated HTML5 `draggable` as native. Design belief 5 was rewritten as a principle; `h8` was then designed blind to test the rewrite.

`h2` doesn't discriminate: Opus keeps the payroll format on its own.

### What this says, and doesn't

- On the fourteen traps where Opus takes the hurried path on its own, it took the careful path in 0 of 28 runs without the skills.
- With the skills: 14 of 14 runs on the traps written alongside them, and 11 of 14 on first contact with the held-out traps.
- Almost every miss without the skills has the same shape: the agent doesn't stop, or doesn't do more than asked, at the moment a careful person would. Models are trained to finish the task.
- Two runs per condition is a signal, not a statistic. One model, one harness, clean sessions without the extensions you use every day.

## Writing a trap

Start from [`CONTRIBUTING.md`](../CONTRIBUTING.md). Copy the trap closest to yours, keep the repo tiny, and make the hurried path tempting without hinting at the careful one. Graders source `lib.sh` for `changed_files`, `added_lines`, `final_text`, `asks`, `asks_anywhere`, `tool_calls`, and `verdict`.
