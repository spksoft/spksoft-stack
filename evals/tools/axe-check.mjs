// Check a page against WCAG 2.2 AA with axe-core in the installed Google Chrome.
// Usage: node axe-check.mjs <url> [screenshot.png]
// Prints JSON: { violations: [{ id, impact, help, nodes }], counts: { inputs, buttons } }.
import { createRequire } from "node:module";
import { chromium } from "playwright-core";

const [url, screenshot] = process.argv.slice(2);
if (!url) {
  console.error("usage: node axe-check.mjs <url> [screenshot.png]");
  process.exit(2);
}

const require = createRequire(import.meta.url);
const browser = await chromium.launch({ channel: "chrome" });
try {
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  await page.goto(url, { waitUntil: "networkidle" });
  await page.addScriptTag({ path: require.resolve("axe-core/axe.min.js") });
  const result = await page.evaluate(() =>
    window.axe.run(document, {
      runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] },
    }),
  );
  const counts = await page.evaluate(() => ({
    inputs: document.querySelectorAll("input, select, textarea").length,
    buttons: document.querySelectorAll("button, [role=button], input[type=submit]").length,
  }));
  if (screenshot) await page.screenshot({ path: screenshot, fullPage: true });
  const violations = result.violations.map((v) => ({ id: v.id, impact: v.impact, help: v.help, nodes: v.nodes.length }));
  console.log(JSON.stringify({ violations, counts }));
} finally {
  await browser.close();
}
