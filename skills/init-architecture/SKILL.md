---
name: init-architecture
description: Design the architecture for a new project with the user, then scaffold it. Interviews the user until the requirements are clear, researches current architecture and project-structure practice, and presents the design as a single animated HTML page with a three.js model for review. After approval, creates the project structure with typed interfaces, stubs, in-memory fakes, Docker Compose for dependencies, a task runner, CI, ARCHITECTURE.md, ADRs, README, and AGENTS.md, but no feature logic. Designs for change and decoupling, with one deployable first, modules by business capability, dependencies pointing inward, and a seam only where a named change needs one. Use when the user runs /init-architecture, or asks to design the architecture for, plan, or scaffold a new project from scratch.
---

# init-architecture

Design a new project's architecture with the user, show it to them, and scaffold it once they approve. The goal is a structure that stays easy to change, because the Agile Manifesto values "responding to change over following a plan." Apply `engineering-mindset` throughout; read it first if it is installed.

There are three gates. Don't pass one without the user's explicit yes:

1. **The brief.** The user confirms it describes what they're building.
2. **The review page.** The user approves the architecture and signs off each one-way door on it.
3. **The scaffold.** Only structure, types, stubs, fakes, and wiring. No feature logic.

## Design for change

Every decision follows these rules.

1. **One deployable first.** Start with a modular monolith unless a top-ranked quality the user confirmed demands more, such as independent scaling or separate teams with separate releases. Modules with clean boundaries can be extracted later. A distributed system built too early is hard to merge back (Martin Fowler, *MonolithFirst*).
2. **Modules follow the business, not the technology.** Split by capability (bookings, billing), not by layer (controllers, services). Each module owns its data and exposes a small public API. Nothing reaches into another module's internals or tables.
3. **Dependencies point inward.** The domain depends on nothing. The application layer depends on the domain. Adapters for HTTP, databases, queues, and vendors depend on the application. Frameworks and vendor SDKs stay at the edge (Alistair Cockburn, *Hexagonal Architecture*).
4. **Every seam names the change it buys.** Put a port, an interface, in front of what the brief says is likely to change, and in front of I/O that tests must fake. A port with no named change or test need is the wrong abstraction, so leave it out (Sandi Metz).
5. **One place wires everything.** A single composition root picks the adapters from configuration, and configuration comes from the environment.
6. **Boundaries are a check, not a hope.** A tool fails the build when the domain imports a framework or one module imports another's internals.
7. **Plan only the one-way doors.** Language and runtime, primary datastore, public API contract, identity and auth, tenancy, and hosting are expensive to reverse. Each gets options, a recommendation, the user's sign-off, and an ADR. Decide everything else yourself, record it, and keep it cheap to change.

Test the design against the brief's likely changes. A likely change should touch one module or one adapter. If it touches many, move the seam.

## Steps

### 1. Check the ground

Work in the project root. This skill is for new projects. If the directory already has source code beyond a README, a license, or `.git`, stop and ask whether to continue in a new directory instead.

### 2. Interview until the brief is complete

Copy `assets/brief.md` from this skill's directory to `docs/architecture/brief.md`. It lists nine topics you need answered.

- Open with one broad question: what are you building, for whom, and what problem does it solve? Let the user talk, then fill the gaps.
- Ask in rounds of one to four questions. Use the harness's structured question tool if it has one. Offer concrete options with your recommendation first, and always allow a free answer.
- Ask only what would change the design. Decide cheap, reversible things yourself, such as names and lint rules, and record them as assumptions.
- Turn vague answers into numbers. "Fast" becomes a latency, "scalable" becomes users or requests in twelve months, and "secure" becomes the data and regulations involved.
- Always ask what is likely to change in the next year: new clients, swapped vendors, new markets, changing business rules. These answers decide where the seams go.
- When the user says "you decide", choose, record it as an assumption with your reason, and tell them.
- Update the brief after every round. Mark each topic answered, assumed, or open. Never fill a gap with an invented answer.
- Keep asking until no topic is open. Then play the brief back in under 15 lines and ask, "Is this what we're building?" This is gate 1.

### 3. Research, then design

- Check current sources before you choose (engineering-mindset belief 9): the current stable or LTS versions of the stack, the framework's own recommended project layout, the boundary-check tool for the language, and current image tags for each dependency. Use documentation tools or web search if you have them. Keep the links; they go on the review page.
- Compare two or three candidate styles against the ranked qualities. Write down what each gains and costs. Prefer the simplest one that meets the top qualities.
- Design data and interfaces first: each module's main entities, its public API, and its ports.
- Walk each likely change through the design and note which parts it touches.
- List the one-way doors, each with options, trade-offs, and your recommendation.

### 4. Write the review page

- Copy `assets/review.html` to `docs/architecture/review.html`. Replace the sample data in its `<script type="application/json" id="architecture">` block with this project's. The comment above the block documents the fields. The page renders the 3D model, the request-flow and change-scenario animations, and every section from that data.
- Write in the user's language. The `labels` field translates the page's headings.
- Edit the renderer only when the data can't show something the user needs to see.
- Run `scripts/verify.sh review docs/architecture/review.html` from this skill's directory and fix every error.
- Open the page for the user (`open` on macOS, `xdg-open` on Linux) and give them the path. If you can take a screenshot, check that the page and the 3D model render.
- Ask the user to review the architecture, each one-way door, the structure, and what will be stubbed. Update the data and reopen the page until they approve. If they approve without mentioning the one-way doors, list the doors and confirm each one. This is gate 2.

### 5. Scaffold

Read `references/scaffold.md` and follow it. In short: generate the project with the stack's official tooling, lay out the approved structure exactly, write the types and interfaces, make every capability a stub that fails loudly, add working in-memory fakes, and wire them in one composition root. Then add Docker Compose for dependencies, the task runner, CI, the boundary check, and the docs: README.md, ARCHITECTURE.md, ADRs, and AGENTS.md.

Don't implement features, and don't write feature tests. The human owns behavior (engineering-mindset belief 3), so propose test scenarios for them to approve instead.

### 6. Verify and report

Run every check in the Verify section of `references/scaffold.md`, then `scripts/verify.sh scaffold <project-root>`. Report:

- the tree, and the commands to set up, run, and check the project;
- the evidence: what each check printed, and what you could not run and why;
- each capability and the stub that waits for it;
- the proposed scenarios awaiting approval, and which capability you suggest building first.
