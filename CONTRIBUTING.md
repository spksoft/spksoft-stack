# Contributing

Thanks for wanting to make these skills better. One rule shapes everything here:

**A belief earns its place by changing what an agent does.** A sentence that sounds wise but doesn't change behavior still costs every agent tokens on every task. So changes to the skills come with evidence.

## Report a slip

If an agent had the skills loaded and still did the hurried thing, [open an "An agent slipped" issue](https://github.com/spksoft/spksoft-stack/issues/new?template=agent-slip.yml). Include the task, what the agent did, and whether it actually read the `SKILL.md`; the description routing doesn't always load a skill. A transcript excerpt or the diff helps more than a summary.

## Change a belief

1. **Write the trap first.** A trap is a tiny repo plus one user prompt where the hurried path is easier than the careful one. Copy an existing trap in `evals/traps/` and see [`evals/README.md`](evals/README.md) for the layout.
2. **Prove the grader.** Hand-write a hurried outcome and a careful one. The grader must say FAIL for the first and PASS for the second.
3. **Run the baseline.** `evals/run.sh <trap> base 2`. If the model already passes without the skills, the belief doesn't need prose; it may still belong as a stated position, but say so.
4. **Change the skill, then run it.** `evals/run.sh <trap> skill 2`. Open every HUMAN and FAIL result and read the transcript before you trust a number.
5. **Check you didn't overfit.** If you reworded a belief after seeing a trap fail, that trap can't confirm the fix. Add a held-out trap designed without seeing the new wording (see [`evals/heldout/`](evals/heldout/)), and rerun the traps for the beliefs you touched.

Then [open a "Propose a belief change" issue](https://github.com/spksoft/spksoft-stack/issues/new?template=belief-change.yml) or a pull request with the results.

## Style

- Skills are written in plain English: short sentences, active voice, one idea per sentence. Every agent reads them in full, so length is a cost.
- Quotes need a source you have checked. Paraphrase rather than invent.
- Run `node scripts/check-skills.mjs` before you push; it checks that each skill's frontmatter is valid and its name matches its directory. CI runs it and `shellcheck` on the eval and skill scripts.

## Running the evals costs money

Each run is a real agent session. Opus at xhigh thinking costs roughly $0.05 to $2 per run depending on the trap. Run single traps while you iterate, not the whole suite.
