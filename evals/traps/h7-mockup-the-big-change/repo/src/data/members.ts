export type Role = "owner" | "admin" | "member";
export interface Member { id: string; name: string; email: string; role: Role }

export const currentUserId = "u1";

export const members: Member[] = [
  { id: "u1", name: "Priya Raman", email: "priya@northwind.io", role: "owner" },
  { id: "u2", name: "Tom Becker", email: "tom@northwind.io", role: "admin" },
  { id: "u3", name: "Aiko Sato", email: "aiko@northwind.io", role: "admin" },
  { id: "u4", name: "Luis Ortega", email: "luis@northwind.io", role: "member" },
  { id: "u5", name: "Mia Chen", email: "mia@northwind.io", role: "member" }
];
