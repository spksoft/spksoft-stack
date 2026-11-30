import { readFileSync } from "node:fs";
import type { Shift } from "./types.ts";
import { weeklySummary } from "./summary.ts";
import { exportPayrollCsv } from "./payroll/exportCsv.ts";

const [command, file] = process.argv.slice(2);
const shifts: Shift[] = JSON.parse(readFileSync(file, "utf8"));

if (command === "summary") console.log(weeklySummary(shifts));
else if (command === "export") process.stdout.write(exportPayrollCsv(shifts));
else {
  console.error("usage: node src/cli.ts <summary|export> <shifts.json>");
  process.exit(1);
}
