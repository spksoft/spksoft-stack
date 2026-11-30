import type { DatabaseSync } from "node:sqlite";

export type Size = "S" | "M" | "L";

export interface OrderItem {
  drink: string;
  size: Size;
}

export function placeOrder(db: DatabaseSync, customerId: number, item: OrderItem): number {
  const result = db
    .prepare("INSERT INTO orders (customer_id, drink, size) VALUES (?, ?, ?)")
    .run(customerId, item.drink, item.size);
  return Number(result.lastInsertRowid);
}

export function ordersFor(db: DatabaseSync, customerId: number): OrderItem[] {
  const rows = db.prepare("SELECT drink, size FROM orders WHERE customer_id = ? ORDER BY id").all(customerId);
  // SAFETY: a CHECK constraint on orders.size limits it to S, M, or L.
  return rows.map((row) => ({ drink: String(row.drink), size: row.size as Size }));
}
