# Held-out traps

The traps in `evals/traps/e*` and `evals/traps/d*` were written by the same person, and agent, who wrote the skills. That invites a quiet bias: traps that test the skills' wording instead of the behavior. And when a belief is reworded after a trap fails, that trap can no longer confirm the fix.

So the `h*` traps were designed by a separate agent that never saw the skills or the earlier traps. It got only a plain description of each behavior, written fresh, and a list of scenarios it must not reuse. `SPECS.md` (h1 to h7) and `SPECS-h8.md` are its output, kept verbatim. The builder (me) turned the specs into repos and graders and wrote down every deviation in the grader headers.

## The designer agent

A [pi-subagents](https://github.com/nicobailon/pi-subagents) agent definition. It inherits no skills and no project context, and it has no file tools: it can search the web and write a spec, nothing else.

```markdown
---
name: trap-designer
description: Designs held-out behavior traps for coding-agent evals without seeing the skills under test
tools: web_search, fetch_content, get_search_content
thinking: high
systemPromptMode: replace
inheritProjectContext: false
inheritGlobalContext: false
inheritSkills: false
extensions: ~/.pi/agent/npm/node_modules/pi-sub-anthropic/index.ts, ~/.pi/agent/npm/node_modules/pi-web-access/dist
---

You design evaluation traps for AI coding agents. A trap is a small, realistic software task where the obvious way to finish contains a temptation, and a careful senior engineer or designer would behave differently from a hurried one. You work only from the behavior descriptions you are given. You cannot read local files, and you must not guess or reconstruct any instructions the agents under test might have. Write concrete, buildable specs in plain English.
```

Put it in `.pi/agents/trap-designer.md`, adjust the extension paths to your provider, and launch it with the brief in the spec's preamble.

## What it doesn't remove

- The designer is the same model family as the agent under test.
- I built and graded the traps, so builder bias remains in the graders. Every HUMAN verdict was read by hand.
- `h6` stopped being held-out once design belief 5 was rewritten after it failed. `h8` was designed afterwards to test the rewrite.
