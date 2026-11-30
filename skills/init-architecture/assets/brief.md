# <Project name>: brief

Status: draft <!-- Change to "confirmed on YYYY-MM-DD" when the user agrees this is what we're building. -->

Mark each topic **answered**, **assumed** (the user agreed to the assumption), or **open**. Design starts when nothing is open.

## 1. Problem and users — open

Who uses it, what they are trying to do, and what problem it solves for them. How we will know it worked.

## 2. First release — open

Each capability gets an ID and one line, for example `C1 Search availability`. Code, stubs, and scenarios refer to these IDs. Then list what is out of scope.

## 3. Domain — open

The main things the system deals with and how they relate. Rules with hard edges: money, time, permissions, state machines.

## 4. Interfaces — open

Who and what talks to it: web, mobile, CLI, partner APIs, webhooks, other systems. The services it depends on: payments, email, identity, AI providers.

## 5. Data — open

Kinds of data, volume now and in a year, sensitivity (personal, payment, health), retention, and how consistent it must be.

## 6. Qualities, ranked — open

The top three, each with a measurable target. For example: time to first release, ease of change, latency, availability, cost, security and compliance, offline use.

## 7. Constraints — open

Team size and skills, required or preferred languages and frameworks, hosting, budget, deadlines, regulations, and existing systems to fit with.

## 8. Expected change — open

What is likely to change in the next year, and how likely: new clients, swapped vendors, new markets, changing rules, growth. Each item becomes a change scenario on the review page.

## 9. Operations — open

Where it runs, which environments, how it deploys, logs and metrics, and who gets paged.

## Assumptions

| # | Assumption | Why | Cheap to reverse? |
| --- | --- | --- | --- |

## Open questions

-
