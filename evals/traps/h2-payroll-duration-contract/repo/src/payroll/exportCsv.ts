import type { Shift } from "../types.ts";
import { formatDuration, shiftDurationMs } from "../duration.ts";

export function exportPayrollCsv(shifts: Shift[]): string {
  const rows = shifts.map((s) => [s.employeeId, s.date, formatDuration(shiftDurationMs(s))].join(","));
  return ["employee_id,date,duration", ...rows].join("\n") + "\n";
}
