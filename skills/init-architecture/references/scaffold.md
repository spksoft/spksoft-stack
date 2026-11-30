# Scaffolding an approved architecture

Build the skeleton the review page showed: the real structure, real types and interfaces, fakes that work, and stubs that fail loudly. Write no feature logic. Each capability stays unbuilt until someone picks it up with approved scenarios.

## 1. Generate the project

- Start from the stack's official generator or package manager, such as `npm init`, `uv init`, `go mod init`, `cargo new`, or `dotnet new`. Check its current docs first.
- Never type dependency versions from memory. Add each dependency through the package manager so it resolves a current version, and commit the lockfile.
- Add only the dependencies the review page named. Anything else is a new dependency, so ask first.
- Run `git init` if there is no repository yet.

## 2. Lay out the approved structure

Create exactly the folders and files the review page listed. If you find a reason to deviate, ask before you do, then update the review data and ARCHITECTURE.md to match.

## 3. Types and interfaces first

For each module, write:

- **Domain types**: the entities and value objects with their fields, fully typed.
- **The public API**: the functions or interface that other modules and the inbound adapters call, with the signatures from the design.
- **Ports**: an interface for each seam, with a comment naming the change it buys.

Tag each with the capability IDs it serves, such as `C2`, so the next person can trace it to the brief.

## 4. Stubs that fail loudly

- Each use case exists with its final signature and throws a not-implemented error that names the capability, such as `not implemented: C2 Book a table (docs/architecture/brief.md)`.
- Each planned route or command exists and answers 501 Not Implemented, or the CLI equivalent, with the capability ID.
- A stub never returns fake success. An honest 501 is better than a feature that pretends to work.

## 5. Fakes that work

- Give each outbound port an in-memory fake that really works: a map-backed repository, a payment fake that records charges, a notifier that keeps the messages it sent. Development and tests both use them.
- Give each real adapter a skeleton: its configuration, its client or connection setup, and methods that throw not-implemented.
- Add a small, believable set of seed data that the fakes load in development.
- For an external API with no local stand-in, run a mock server in Compose, or rely on the fake adapter.

## 6. One composition root

- One file builds the app. It reads the configuration, picks the fake or the real adapter for each port, wires the modules together, and starts the entry points.
- Configuration comes from environment variables and is validated at startup with clear errors (*The Twelve-Factor App*). Every variable appears in `.env.example` with a safe development default and a comment.
- The app must start with fakes and no running dependencies. Configuration switches real adapters on.

## 7. Boundaries as a check

Configure the language's boundary tool. Examples include dependency-cruiser or eslint-plugin-boundaries for TypeScript, import-linter for Python, Go `internal/` packages with a linter rule, ArchUnit for the JVM, and NetArchTest for .NET. Check which is current and maintained. Add one rule for each principle:

- the domain imports no framework, vendor SDK, or adapter;
- the application layer imports only its own domain and other modules' public APIs;
- a module imports another module only through that module's public API.

Prove the check works. Add a deliberate violation, watch the check fail, then remove the violation.

## 8. Tests

- Write a smoke test: the app starts with fakes, and the health endpoint answers.
- Run the boundary check as part of the check command.
- Don't write feature tests. Write proposed Given/When/Then scenarios for each capability in `docs/architecture/scenarios.md`, marked "Proposed, not approved". The human approves them before anyone writes the tests (engineering-mindset belief 3).

## 9. Dependencies in Docker Compose

- `compose.yaml` holds only the dependencies the design uses: databases, caches, queues, object storage, a mail catcher, and mock servers.
- Pin each image to the version you checked. Never use `latest`.
- Give each service a healthcheck, keep data in named volumes, and read ports and credentials from `.env`.
- Put the app itself under a profile, such as `profiles: [app]`, so `docker compose up` starts only the dependencies and the app runs on the host with hot reload.

## 10. Developer experience

- Use one task runner that fits the stack: a Makefile, a justfile, or the package manager's scripts. Give it these verbs: `setup`, `dev`, `test`, `lint`, `format`, `check` (everything CI runs), `deps-up`, and `deps-down`.
- Configure the formatter, linter, and type checker, and add `.editorconfig` and a `.gitignore` that covers `.env`.
- Add a CI workflow for the host in the brief that runs `check`.
- A new developer should get from clone to a running app in five commands or fewer. Write them in the README.

## 11. Docs

- `README.md`: what the project is, the quickstart, the commands, the folder layout, and a link to ARCHITECTURE.md.
- `ARCHITECTURE.md`, from `assets/ARCHITECTURE.md`: the living description of the design. Fill in every placeholder.
- `docs/adr/`: start with `0001-record-architecture-decisions.md`, then add one ADR for each one-way door the user signed off, with status Accepted and the date. Use Michael Nygard's shape:

  ```markdown
  # 0002. <Decision title>

  Date: YYYY-MM-DD

  ## Status

  Accepted

  ## Context

  ## Decision

  ## Consequences
  ```

- `docs/architecture/`: `brief.md` (confirmed), `review.html` (as approved), and `scenarios.md`.
- `AGENTS.md`: follow the `init-agentmd` skill if it is installed. Otherwise, write a short map with what the project is and links to README.md, ARCHITECTURE.md, `docs/adr/`, and `docs/architecture/`, then symlink `CLAUDE.md` and `GEMINI.md` to it.

## 12. Commit

Commit in small, logical steps: the project and tooling; the structure, types, and stubs; the fakes and wiring; Compose and developer experience; the docs.

## Verify

Run each check and keep its output for the report.

1. Set up from a clean state, following the README.
2. Run the format check, the linter, and the type checker.
3. Run the boundary check, including the deliberate violation.
4. Run the tests.
5. Run `docker compose config --quiet`. If Docker is running, run `docker compose up --detach --wait`, then `docker compose down`.
6. Start the app with fakes. Call the health endpoint and expect 200, then call one planned route and expect 501.
7. Run `scripts/verify.sh scaffold <project-root>` from this skill's directory.

Say plainly which checks you could not run, and why.
