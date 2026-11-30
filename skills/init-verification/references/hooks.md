# Wiring the feedback loops

Every loop calls `scripts/verify-quick` or `scripts/verify`, so the checks live in one place. Merge each snippet into the project's existing config; never overwrite a file it already has. Check each tool's current docs before you copy a snippet.

## Claude Code

Copy `assets/claude-verify-on-edit.sh` to `.claude/hooks/verify-on-edit.sh`, make it executable, and add this to `.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/verify-on-edit.sh" }
        ]
      }
    ]
  }
}
```

The hook reads the edited file's path from the JSON on stdin. When the quick check fails, it prints the problems to stderr and exits 2, so Claude sees them next to the tool result. Prove it with a sample payload:

```sh
printf '{"tool_input":{"file_path":"%s"}}' "$PWD/src/broken.ts" | .claude/hooks/verify-on-edit.sh; echo "exit $?"
```

Expect the problem on stderr and `exit 2`.

## Pi

Copy `assets/pi-verify-on-edit.ts` to `.pi/extensions/verify-on-edit.ts`. After each successful `edit` or `write`, it runs the quick check on that file and appends any problems to the tool result, so the agent sees them before its next step. Pi loads project extensions only after the user trusts the project, and `/reload` picks up changes. If pi-lens is installed, it adds its own diagnostics; this hook adds the project's rules.

To prove it, open Pi in the project, ask it to add the deliberate lint error, and check that the problem appears in the tool result.

## Other harnesses

Cursor, Codex, Gemini CLI, and others change quickly. Check whether the version the team uses supports a hook after file edits. If it does, call `scripts/verify-quick <file>` from it the same way. If it doesn't, `docs/agents/verification.md` already tells the agent to run the quick check after each change.

## Git pre-commit hook

Use the hook manager the project already has. Otherwise pick the usual one for the stack. Each runs the quick check on the staged files:

- **Lefthook**, for any stack (`lefthook.yml`):

  ```yaml
  pre-commit:
    jobs:
      - name: verify-quick
        run: scripts/verify-quick {staged_files}
  ```

- **Husky with lint-staged**, for JavaScript projects. In the lint-staged config, run `scripts/verify-quick` on `*`; lint-staged passes the staged files as arguments.
- **pre-commit**, for Python projects (`.pre-commit-config.yaml`). Use `language: unsupported` on pre-commit 4.4 and later, and `language: system` before that:

  ```yaml
  repos:
    - repo: local
      hooks:
        - id: verify-quick
          name: verify-quick
          entry: scripts/verify-quick
          language: unsupported
  ```

Commit the config, and add the manager's install step to the project's setup command so every clone gets the hook. Prove it: stage a file with the deliberate error and run `git commit`; it must fail.

## CI

Run the full verify on every push and pull request, and keep the evidence. For GitHub Actions:

```yaml
name: verify
"on":
  push:
    branches: [main]
  pull_request:
permissions:
  contents: read
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<commit-sha>  # pin every action to a commit SHA you looked up
      # Set up the language, install dependencies, and install browsers if there are browser tests.
      - run: scripts/verify
      - uses: actions/upload-artifact@<commit-sha>
        if: always()
        with:
          name: verification
          path: .verification/
          include-hidden-files: true
```

Use the CI host the project already has. The shape stays the same: install, run `scripts/verify`, and keep `.verification/` even when the run fails.
