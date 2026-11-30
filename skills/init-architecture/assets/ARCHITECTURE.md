# Architecture

<One paragraph: what the system is, its style, and why that style fits the top qualities.> The requirements are in [the brief](docs/architecture/brief.md), and the proposal the team approved, with the alternatives and their trade-offs, is in [the review page](docs/architecture/review.html).

Keep this file true. When the code and this file disagree, fix one of them in the same change.

## Rules

<The design-for-change rules as they apply here, one line each. For example:>

- One deployable. Modules are split by business capability and own their data.
- Dependencies point inward: `adapters → application → domain`. The domain imports no framework or vendor SDK.
- A module is used only through its public API, `<path to the public API file>`.
- Every port names the change it buys (see Seams).
- `<path>` is the only place that wires adapters to ports.

These rules are enforced by `<tool>`, configured in `<config file>`, and run by `<command>`.

## Modules

| Module | Owns | Public API | Depends on |
| --- | --- | --- | --- |
| <name> | <its data> | `<path>` | <modules> |

## Seams

| Port | The change it buys | Fake | Real adapter |
| --- | --- | --- | --- |
| <name> | <the likely change from the brief> | `<path>` | `<path>` (stub) |

## Main flows

1. **<Flow name>**: <entry point> → <module use case> → <port> → <adapter>.

## Data

<Which module owns which tables or schema, and how other modules get that data: through the owner's public API or its events, never by direct queries.>

## Configuration

Every setting comes from the environment. `.env.example` lists each variable with a safe development default. `<path>` reads and validates them at startup.

## How to

### Build a capability

1. Get the scenarios for it approved in [docs/architecture/scenarios.md](docs/architecture/scenarios.md).
2. Write the tests from the scenarios against the module's public API, using the fakes.
3. Replace the stub that names the capability ID.

### Add a module

<Copy an existing module's folder shape, give it a public API, register it in the composition root, and add it to the boundary rules.>

### Swap an adapter

<Implement the port in a new adapter, then select it in the composition root by configuration. Nothing outside the adapter changes.>

## Decisions

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](docs/adr/0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |

## Not built yet

| Capability | Entry point | Stub |
| --- | --- | --- |
| C1 <name> | `<route or command>` | `<path>` |
