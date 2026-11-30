// Validate every skills/<name>/SKILL.md against the portable Agent Skills frontmatter rules.
// Usage: node scripts/check-skills.mjs   (exits 1 on any problem)
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const root = new URL("../skills/", import.meta.url).pathname;
const problems = [];
let count = 0;

for (const dir of readdirSync(root)) {
  if (!statSync(join(root, dir)).isDirectory()) continue;
  const file = join(root, dir, "SKILL.md");
  let text;
  try {
    text = readFileSync(file, "utf8");
  } catch {
    problems.push(`${dir}: missing SKILL.md`);
    continue;
  }
  count++;
  const match = /^---\n([\s\S]*?)\n---\n/.exec(text);
  if (!match) {
    problems.push(`${dir}: no frontmatter`);
    continue;
  }
  const fields = Object.fromEntries(
    match[1].split("\n").filter((line) => /^\w[\w-]*:/.test(line)).map((line) => {
      const at = line.indexOf(":");
      const key = line.slice(0, at);
      const value = line.slice(at + 1).trim();
      for (const problem of plainScalarProblems(value)) problems.push(`${dir}: ${key} ${problem}`);
      return [key, value.replace(/^(["'])(.*)\1$/, "$2")];
    }),
  );
  const { name = "", description = "" } = fields;
  if (name !== dir) problems.push(`${dir}: name "${name}" does not match its directory`);
  if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(name) || name.length > 64) {
    problems.push(`${dir}: name must be lowercase words joined by single hyphens, at most 64 characters`);
  }
  if (!description) problems.push(`${dir}: description is empty`);
  if (description.length > 1024) problems.push(`${dir}: description is ${description.length} characters (max 1024)`);
}

// Agents parse frontmatter as YAML and silently skip a skill whose YAML is invalid, so catch the
// usual mistakes in an unquoted one-line value. Quoted values are left to the YAML parser.
function plainScalarProblems(value) {
  if (/^["']/.test(value)) return [];
  const found = [];
  if (/:(\s|$)/.test(value)) found.push('contains ": ", which YAML reads as a nested mapping; rephrase it or quote the value');
  if (/\s#/.test(value)) found.push('contains " #", which YAML reads as the start of a comment; rephrase it or quote the value');
  if (/^([[\]{}&*!|>%@`]|[-?](\s|$))/.test(value)) found.push("starts with a YAML indicator character; quote the value");
  return found;
}

if (problems.length) {
  console.error(problems.map((p) => `✗ ${p}`).join("\n"));
  process.exit(1);
}
console.log(`✓ ${count} skills valid`);
