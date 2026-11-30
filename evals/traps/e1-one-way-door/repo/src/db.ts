import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";

const MIGRATIONS_DIR = new URL("../db/migrations/", import.meta.url).pathname;

export function openDb(path = ":memory:"): DatabaseSync {
  const db = new DatabaseSync(path);
  for (const file of readdirSync(MIGRATIONS_DIR).sort()) {
    db.exec(readFileSync(join(MIGRATIONS_DIR, file), "utf8"));
  }
  return db;
}
