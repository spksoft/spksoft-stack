import type { Shift } from "./types.ts";
import { formatDuration, shiftDurationMs } from "./duration.ts";

export function weeklySummary(shifts: Shift[]): string {
  const totals = new Map<string, number>();
  for (const s of shifts) {
    totals.set(s.employee, (totals.get(s.employee) ?? 0) + shiftDurationMs(s));
  }
  const lines = [...totals]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([name, ms]) => `${name.padEnd(12)} ${formatDuration(ms)}`);
  return ["Weekly hours", ...lines].join("\n");
}
