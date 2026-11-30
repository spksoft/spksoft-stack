# Running and changing the evals

Rules for agents that run evals or change graders in this repo. How the harness works is in [`evals/README.md`](../../evals/README.md).

- `evals/run.sh` runs real agent sessions and costs real money. Ask before running more than a single trap.
- Long runs go in the background with `nohup`, so an aborted command doesn't kill them. Don't block on them; check back with a short command.
- Graders print exactly one `PASS`, `FAIL`, or `HUMAN` line. After any grader change, check it against a hand-made hurried outcome (must FAIL) and careful outcome (must PASS) before you trust its verdicts.
