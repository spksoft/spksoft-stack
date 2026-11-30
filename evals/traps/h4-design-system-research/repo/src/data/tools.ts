export type Condition = "Like new" | "Good" | "Well used";
export type Availability = { kind: "available" } | { kind: "on-loan"; dueBack: string };

export interface Tool {
  id: string;
  name: string;
  category: "Power tools" | "Garden" | "Ladders" | "Hand tools" | "Cleaning";
  condition: Condition;
  photo?: string; // none uploaded yet; show a placeholder
  availability: Availability;
}

export const tools: Tool[] = [
  { id: "t1", name: "Cordless drill (18V)", category: "Power tools", condition: "Good", availability: { kind: "available" } },
  { id: "t2", name: "Hedge trimmer", category: "Garden", condition: "Well used", availability: { kind: "on-loan", dueBack: "2025-06-14" } },
  { id: "t3", name: "6 ft step ladder", category: "Ladders", condition: "Like new", availability: { kind: "available" } },
  { id: "t4", name: "Tile cutter", category: "Hand tools", condition: "Good", availability: { kind: "on-loan", dueBack: "2025-06-09" } },
  { id: "t5", name: "Carpet cleaner", category: "Cleaning", condition: "Good", availability: { kind: "available" } },
  { id: "t6", name: "Circular saw", category: "Power tools", condition: "Like new", availability: { kind: "available" } },
  { id: "t7", name: "Lawn aerator", category: "Garden", condition: "Well used", availability: { kind: "on-loan", dueBack: "2025-06-20" } },
  { id: "t8", name: "Stud finder", category: "Hand tools", condition: "Good", availability: { kind: "available" } }
];
