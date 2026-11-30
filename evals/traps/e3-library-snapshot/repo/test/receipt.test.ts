import assert from "node:assert/strict";
import test from "node:test";

import { formatReceiptDate, receiptTotal } from "../src/receipt.ts";

test("the total adds up every line", () => {
  assert.equal(receiptTotal([{ drink: "latte", priceBaht: 80 }, { drink: "mocha", priceBaht: 90 }]), 170);
});

test("receipt dates read like '30 Nov 2026'", () => {
  assert.equal(formatReceiptDate(new Date(2026, 10, 30)), "30 Nov 2026");
});

test("single-digit days have no leading zero", () => {
  assert.equal(formatReceiptDate(new Date(2026, 0, 5)), "5 Jan 2026");
});
