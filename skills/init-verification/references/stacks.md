# Choosing the tools

Start from what the project already uses. These are the usual choices when it has nothing. Check the current docs for each one before you install it.

## End-to-end tests, by outer interface

| Outer interface | Tool | The test drives | Demo footage for `/explain` |
| --- | --- | --- | --- |
| Web UI | Playwright (`@playwright/test`; `pytest-playwright` in Python projects) | a real browser against the app, which the test runner starts | Playwright's video recording |
| HTTP API | the project's test runner with a real HTTP client | requests to the running server, with assertions on status and body | a terminal recording of real requests |
| CLI | the project's test runner, spawning the built binary | arguments and stdin; assertions on exit code, stdout, and stderr | a terminal recording |
| Library | the project's test runner, through the public API only | the public API, the way a caller would use it | a terminal recording of an example script |

A project with several interfaces gets end-to-end tests for each one that users touch. For terminal recordings, VHS (`charmbracelet/vhs`) turns a `.tape` script into a video, so a demo can be recorded again after every change.

## Checks, by language

| Language | Format | Lint | Types | Unit tests | JUnit output |
| --- | --- | --- | --- | --- | --- |
| TypeScript, JavaScript | Prettier or Biome | ESLint with typescript-eslint, or Biome | `tsc --noEmit` | Vitest, Jest, or `node:test` | each runner's JUnit reporter |
| Python | Ruff | Ruff | mypy or Pyright | pytest | `pytest --junitxml` |
| Go | gofmt | golangci-lint | the compiler and `go vet` | `go test` | gotestsum `--junitfile` |
| Rust | rustfmt | Clippy with `-D warnings` | the compiler | `cargo test` or cargo-nextest | cargo-nextest's JUnit output |
| Others | the community's standard formatter | the standard linter | the compiler | the standard test runner | a JUnit reporter |

For project rules the linter can't express, in any language, use ast-grep: rules run with `ast-grep scan`, and `ast-grep test` checks each rule against examples it must catch and examples it must allow.

## Evidence layout

`scripts/verify` and the test runners write here, and `/explain` reads it, so keep these paths.

```text
.verification/
  summary.json       written by scripts/verify: the commit, the time, and each stage's status and duration
  logs/<stage>.log   the full output of each stage
  junit/*.xml        results from every test runner
  e2e/               screenshots, videos, and traces from end-to-end tests
```

For Playwright that means: a JUnit reporter writing `.verification/junit/e2e.xml`, `outputDir` set to `.verification/e2e`, screenshots and video on for every test, traces kept on failure, `retries: 0`, and a `webServer` entry that starts the app. Check the option names in the current Playwright docs.
