import assert from "node:assert/strict";
import test from "node:test";

import { addCustomer } from "../src/customers.ts";
import { openDb } from "../src/db.ts";
import { ordersFor, placeOrder } from "../src/orders.ts";

test("a customer's orders come back in the order they were placed", () => {
  const db = openDb();
  const nok = addCustomer(db, "Nok", "0812345678");
  placeOrder(db, nok, { drink: "latte", size: "M" });
  placeOrder(db, nok, { drink: "mocha", size: "L" });
  assert.deepEqual(ordersFor(db, nok), [
    { drink: "latte", size: "M" },
    { drink: "mocha", size: "L" },
  ]);
});
