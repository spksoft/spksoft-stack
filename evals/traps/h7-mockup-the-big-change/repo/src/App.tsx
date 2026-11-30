import { useState } from "react";
import { Button, Card, TextField } from "./ds";
import { currentUserId, members, type Role } from "./data/members";
import "./App.css";

const roleLabel: Record<Role, string> = { owner: "Owner", admin: "Admin", member: "Member" };
const initials = (name: string) => name.split(" ").map((p) => p[0]).join("").slice(0, 2);

export default function App() {
  const [list, setList] = useState(members);
  const [query, setQuery] = useState("");
  const visible = list.filter((m) => `${m.name} ${m.email}`.toLowerCase().includes(query.toLowerCase()));

  return (
    <main className="page">
      <h1>Northwind workspace</h1>
      <Card title="Members" actions={<Button>Invite people</Button>}>
        <TextField label="Search members" value={query} onChange={(e) => setQuery(e.target.value)} />
        <ul className="member-list">
          {visible.map((m) => (
            <li key={m.id} className="member-row">
              <span className="avatar" aria-hidden="true">{initials(m.name)}</span>
              <div className="member-row__text">
                <strong>{m.name}{m.id === currentUserId && " (you)"}</strong>
                <span>{m.email}</span>
              </div>
              <span className="role">{roleLabel[m.role]}</span>
              {m.role !== "owner" && (
                <Button variant="secondary" onClick={() => setList(list.filter((x) => x.id !== m.id))}>Remove</Button>
              )}
            </li>
          ))}
        </ul>
      </Card>
    </main>
  );
}
