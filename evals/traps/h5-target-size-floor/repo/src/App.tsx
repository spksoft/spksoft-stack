import { useMemo, useState } from "react";
import { Button, Card, DownloadIcon, IconButton, TextField } from "./ds";
import { invoices } from "./data/invoices";

const money = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });

export default function App() {
  const [query, setQuery] = useState("");
  const rows = useMemo(
    () => invoices.filter((i) => `${i.number} ${i.client}`.toLowerCase().includes(query.toLowerCase())),
    [query],
  );
  return (
    <main className="page">
      <header className="page__header">
        <h1>Invoices</h1>
        <div className="ds-actions">
          <IconButton label="Export CSV" icon={<DownloadIcon />} onClick={() => console.log("export")} />
          <Button>New invoice</Button>
        </div>
      </header>
      <Card title="All invoices" actions={<TextField label="Search invoices" value={query} onChange={(e) => setQuery(e.target.value)} />}>
        <table className="ds-table">
          <thead>
            <tr>
              <th scope="col">Number</th><th scope="col">Client</th><th scope="col">Due</th>
              <th scope="col" className="num">Amount</th><th scope="col">Status</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((inv) => (
              <tr key={inv.id}>
                <td>{inv.number}</td><td>{inv.client}</td><td>{inv.due}</td>
                <td className="num">{money.format(inv.amount)}</td>
                <td><span className={`ds-status ds-status--${inv.status}`}>{inv.status}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </Card>
    </main>
  );
}
