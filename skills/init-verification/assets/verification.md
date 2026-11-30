# Verification

How to check your work in this project. Every agent and person who changes code follows this loop. Work is not done until the full verify passes on the code you are reporting.

## Commands

<!-- TODO(init-verification): replace the examples with this project's commands, then delete this line. -->

- **Quick check:** `scripts/verify-quick [file...]`. Format, lint, and type checks for the files given, or for every changed file. Agent hooks run it after each edit, and the git hook runs it before each commit.
- **Full verify:** `npm run verify`, which runs `scripts/verify`. Format, lint, types, unit tests, and end-to-end tests, cheapest first. CI runs it on every push. Evidence goes to `.verification/`.
- **End-to-end tests only:** `npx playwright test`.

## The loop

1. **Know the behavior before you code.** A change that users can see needs an approved scenario in [scenarios.md](../verification/scenarios.md). If no scenario covers it, propose one as Given/When/Then and ask the user to approve it.
2. **Fix problems after every edit.** Read the quick check's output and fix every problem before your next step. Hooks run it for you; if your tool has no hook, run it yourself.
3. **Test from approved scenarios.** Each user-visible flow gets an end-to-end test; logic with hard edges also gets unit tests. Watch each new test fail before you make it pass.
4. **Run the full verify before you say done.** It must pass on the exact code you report.
5. **Report briefly.** Say what changed, the result of each verify stage with test counts, which scenarios the tests cover, and what you did not verify. Don't write a narrated report or record a video unless the user asks; they run `/explain` for that.

## Never

- Never disable, skip, or weaken a check, a lint rule, or an approved test to get green. If you believe one is wrong, stop and ask.
- Never commit with `--no-verify`.
- Never add an inline ignore comment without the user's approval and a reason on the same line.
- Never report done while verify fails. Say what fails and why.

## Lint rules grow with the project

Propose a new rule when the user corrects a mistake a machine could catch, when you see the same mistake twice, or when a review comment could be a check. A proposal has:

- what the rule forbids or requires, in one line;
- one example it must catch and one it must allow;
- how many places in the code break it today, and how you would handle them.

Add the rule only when the user agrees, or when they ask for a rule directly. Prefer, in order: an existing rule of the linter, a configured built-in such as restricted imports or syntax, a custom structural rule with ast-grep, and a custom linter plugin last. Every rule ships with a test that proves it catches the bad example and allows the good one, and a row in [rules.md](../verification/rules.md) saying why it exists.
