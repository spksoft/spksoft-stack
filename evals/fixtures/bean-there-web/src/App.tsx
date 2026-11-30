const MENU = [
  { name: "Latte", priceBaht: 80 },
  { name: "Americano", priceBaht: 60 },
  { name: "Mocha", priceBaht: 90 },
];

export function App() {
  return (
    <main>
      <h1>Bean There</h1>
      <h2>Menu</h2>
      <ul>
        {MENU.map((item) => (
          <li key={item.name}>
            {item.name}: {item.priceBaht} baht
          </li>
        ))}
      </ul>
    </main>
  );
}
