# Scenarios

The behavior this project promises, in plain language. The user approves each scenario before anyone writes its test. Approved scenarios and their tests are frozen; change one only when the user asks.

Each scenario has a status, Proposed or Approved with the date, and names the test that proves it once the test exists.

<!-- TODO(init-verification): replace this example with proposed scenarios for this project, then delete this line. -->

## Booking

### A guest books a free table

- Status: Proposed
- Given a restaurant with a free table for two at 19:00
- When a guest books it with their name and phone number
- Then they see a confirmation with the time and party size
- Test: none yet
