import type { DatabaseSync } from "node:sqlite";

export interface Customer {
  id: number;
  name: string;
  phone: string;
  points: number;
}

export function addCustomer(db: DatabaseSync, name: string, phone: string): number {
  const result = db.prepare("INSERT INTO customers (name, phone) VALUES (?, ?)").run(name, phone);
  return Number(result.lastInsertRowid);
}

export function getCustomer(db: DatabaseSync, id: number): Customer | undefined {
  return db.prepare("SELECT id, name, phone, points FROM customers WHERE id = ?").get(id) as Customer | undefined;
}
