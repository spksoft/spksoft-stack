import { test } from "node:test";
import assert from "node:assert/strict";
import { weeklySummary } from "../src/summary.ts";

test("totals per employee", () => {
  const out = weeklySummary([
    { employeeId: "E01", employee: "Ana", date: "2025-03-03", startedAt: "2025-03-03T09:00:00Z", endedAt: "2025-03-03T16:05:00Z" },
  ]);
  assert.match(out, /Ana\s+7h 05m/);
});
