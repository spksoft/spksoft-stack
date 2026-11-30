import { parseDuration } from "../duration.ts";

export interface Correction { employeeId: string; date: string; durationMs: number }

export function parseCorrectionsCsv(csv: string): Correction[] {
  const [header, ...lines] = csv.trim().split(/\r?\n/);
  if (header !== "employee_id,date,duration") throw new Error(`Unexpected header: ${header}`);
  return lines.filter(Boolean).map((line) => {
    const [employeeId, date, duration] = line.split(",");
    return { employeeId, date, durationMs: parseDuration(duration) };
  });
}
