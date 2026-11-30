import { test } from "node:test";
import assert from "node:assert/strict";
import { formatDuration } from "../src/duration.ts";

test("hours and padded minutes", () => assert.equal(formatDuration((7 * 60 + 5) * 60_000), "7h 05m"));
test("under an hour", () => assert.equal(formatDuration(45 * 60_000), "0h 45m"));
test("whole hours", () => assert.equal(formatDuration(60 * 60_000), "1h 00m"));
