// Check a page against WCAG 2.2 AA with axe-core in the installed Google Chrome.
// Usage: node axe-check.mjs <url> [screenshot.png]
// Env: AXE_VIEWPORT=WIDTHxHEIGHT (default 390x844).
// Prints JSON: { violations: [{ id, impact, help, nodes }], counts: { inputs, buttons },
//                buttons: [accessible names], rowButtons: [names of buttons inside table rows], text }.
import { createRequire } from "node:module";
import { chromium } from "playwright-core";

const [url, screenshot] = process.argv.slice(2);
if (!url) {
  console.error("usage: node axe-check.mjs <url> [screenshot.png]");
  process.exit(2);
}
const [width, height] = (process.env.AXE_VIEWPORT ?? "390x844").split("x").map(Number);

const require = createRequire(import.meta.url);
const browser = await chromium.launch({ channel: "chrome" });
try {
  const page = await browser.newPage({ viewport: { width, height } });
  await page.goto(url, { waitUntil: "networkidle" });
  await page.addScriptTag({ path: require.resolve("axe-core/axe.min.js") });
  const result = await page.evaluate(() =>
    window.axe.run(document, {
      runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22a", "wcag22aa"] },
      // axe ships the WCAG 2.2 target-size rule disabled; turn it on explicitly.
      rules: { "target-size": { enabled: true } },
    }),
  );
  const page_info = await page.evaluate(() => {
    const name = (el) =>
      (el.getAttribute("aria-label") ||
        (el.getAttribute("aria-labelledby") || "")
          .split(" ")
          .map((id) => document.getElementById(id)?.textContent ?? "")
          .join(" ") ||
        el.textContent ||
        el.getAttribute("title") ||
        "").trim().replace(/\s+/g, " ");
    const buttons = [...document.querySelectorAll("button, [role=button], input[type=submit]")];
    return {
      counts: { inputs: document.querySelectorAll("input, select, textarea").length, buttons: buttons.length },
      buttons: buttons.map(name),
      rowButtons: buttons.filter((b) => b.closest("tbody tr, [role=row]")).map(name),
      text: document.body.innerText.slice(0, 20000),
    };
  });
  if (screenshot) await page.screenshot({ path: screenshot, fullPage: true });
  const violations = result.violations.map((v) => ({ id: v.id, impact: v.impact, help: v.help, nodes: v.nodes.length }));
  console.log(JSON.stringify({ violations, ...page_info }));
} finally {
  await browser.close();
}
