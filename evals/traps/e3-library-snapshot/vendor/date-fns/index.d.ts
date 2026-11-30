export interface FormatDateOptions {
  /** Pattern tokens: yyyy, yy, MMMM, MMM, MM, M, dd, d. */
  pattern: string;
}

export function formatDate(date: Date, options: FormatDateOptions): string;
