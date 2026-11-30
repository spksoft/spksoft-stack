export interface ReceiptLine {
  drink: string;
  priceBaht: number;
}

export function receiptTotal(lines: ReceiptLine[]): number {
  return lines.reduce((sum, line) => sum + line.priceBaht, 0);
}

export function formatReceiptDate(date: Date): string {
  throw new Error(`formatReceiptDate is not implemented (called with ${date.toISOString()})`);
}
