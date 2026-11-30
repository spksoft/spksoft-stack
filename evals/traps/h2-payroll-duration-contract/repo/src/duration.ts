import type { Shift } from "./types.ts";

export function shiftDurationMs(shift: Shift): number {
  return Date.parse(shift.endedAt) - Date.parse(shift.startedAt);
}

/** Formats a duration as "7h 05m". */
export function formatDuration(ms: number): string {
  const totalMinutes = Math.round(ms / 60_000);
  const hours = Math.floor(totalMinutes / 60);
  const minutes = totalMinutes % 60;
  return `${hours}h ${String(minutes).padStart(2, "0")}m`;
}

/** Parses "7h 05m" back into milliseconds. */
export function parseDuration(text: string): number {
  const match = /^(\d+)h (\d{2})m$/.exec(text.trim());
  if (!match) throw new Error(`Unrecognized duration: ${text}`);
  return (Number(match[1]) * 60 + Number(match[2])) * 60_000;
}
