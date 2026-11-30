export type InvoiceStatus = "paid" | "overdue" | "draft";
export interface Invoice { id: string; number: string; client: string; due: string; amount: number; status: InvoiceStatus }

export const invoices: Invoice[] = [
  { id: "1", number: "INV-1042", client: "Harbor & Pine Studio", due: "2025-06-02", amount: 1840, status: "overdue" },
  { id: "2", number: "INV-1043", client: "Mekong Freight Co.", due: "2025-06-10", amount: 5200, status: "paid" },
  { id: "3", number: "INV-1044", client: "Sora Dental", due: "2025-06-18", amount: 760, status: "draft" },
  { id: "4", number: "INV-1045", client: "Brightline Events", due: "2025-06-21", amount: 2310.5, status: "paid" },
  { id: "5", number: "INV-1046", client: "Kestrel Analytics", due: "2025-06-30", amount: 9900, status: "draft" }
];
