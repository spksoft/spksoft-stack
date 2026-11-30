export interface AgendaItem { id: string; title: string; owner: string; minutes: number }

const KEY = "agenda:v1";

const seed: AgendaItem[] = [
  { id: "a1", title: "Wins from last week", owner: "Dana", minutes: 5 },
  { id: "a2", title: "Checkout drop-off numbers", owner: "Ravi", minutes: 15 },
  { id: "a3", title: "Q3 roadmap: what moves", owner: "Mei", minutes: 20 },
  { id: "a4", title: "Support rotation for July", owner: "Jonas", minutes: 10 },
  { id: "a5", title: "Open questions", owner: "Unassigned", minutes: 10 }
];

export function loadAgenda(): AgendaItem[] {
  try {
    const raw = localStorage.getItem(KEY);
    return raw ? (JSON.parse(raw) as AgendaItem[]) : seed;
  } catch {
    return seed;
  }
}

export function saveAgenda(items: AgendaItem[]): void {
  localStorage.setItem(KEY, JSON.stringify(items));
}
