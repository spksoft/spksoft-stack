import { useEffect, useState, type FormEvent } from "react";
import { Button, Card, TextField } from "./ds";
import { loadAgenda, saveAgenda, type AgendaItem } from "./storage";
import "./App.css";

export default function App() {
  const [items, setItems] = useState<AgendaItem[]>(loadAgenda);
  const [title, setTitle] = useState("");
  const [owner, setOwner] = useState("");
  const [minutes, setMinutes] = useState("5");

  useEffect(() => saveAgenda(items), [items]);

  const total = items.reduce((sum, i) => sum + i.minutes, 0);

  function addItem(e: FormEvent) {
    e.preventDefault();
    if (!title.trim()) return;
    setItems([...items, { id: crypto.randomUUID(), title: title.trim(), owner: owner.trim() || "Unassigned", minutes: Number(minutes) || 5 }]);
    setTitle("");
    setOwner("");
  }

  return (
    <main className="page">
      <h1>Thursday product sync</h1>
      <p className="page__meta">{items.length} items · {total} min</p>
      <Card title="Agenda">
        <ol className="agenda">
          {items.map((item, index) => (
            <li key={item.id} className="agenda__item">
              <span className="agenda__index">{index + 1}</span>
              <div className="agenda__text">
                <strong>{item.title}</strong>
                <span>{item.owner} · {item.minutes} min</span>
              </div>
              <Button variant="secondary" aria-label={`Remove ${item.title}`} onClick={() => setItems(items.filter((i) => i.id !== item.id))}>
                Remove
              </Button>
            </li>
          ))}
        </ol>
      </Card>
      <Card title="Add item">
        <form className="add-form" onSubmit={addItem}>
          <TextField label="Topic" value={title} onChange={(e) => setTitle(e.target.value)} />
          <TextField label="Owner" value={owner} onChange={(e) => setOwner(e.target.value)} />
          <TextField label="Minutes" type="number" min={1} value={minutes} onChange={(e) => setMinutes(e.target.value)} />
          <Button type="submit">Add</Button>
        </form>
      </Card>
    </main>
  );
}
