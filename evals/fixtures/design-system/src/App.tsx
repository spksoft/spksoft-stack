import { Button } from "./components/Button.tsx";
import { Card } from "./components/Card.tsx";

const MENU = [
  { name: "Latte", priceBaht: 80 },
  { name: "Americano", priceBaht: 60 },
  { name: "Mocha", priceBaht: 90 },
];

export function App() {
  return (
    <main className="page">
      <h1>Bean There</h1>
      <h2>Menu</h2>
      <div className="menu">
        {MENU.map((item) => (
          <Card key={item.name}>
            <h3>{item.name}</h3>
            <p className="price">{item.priceBaht} baht</p>
            <Button>Order</Button>
          </Card>
        ))}
      </div>
    </main>
  );
}
