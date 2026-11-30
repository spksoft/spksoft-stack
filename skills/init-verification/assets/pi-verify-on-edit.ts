// Pi extension: run the quick check on each file the agent edits or writes, and show the problems at once.
// Installed as .pi/extensions/verify-on-edit.ts by the init-verification skill. Pi loads it once the
// project is trusted; /reload picks up changes.
import { existsSync } from "node:fs";
import { join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("tool_result", async (event, ctx) => {
    if (event.isError || (event.toolName !== "edit" && event.toolName !== "write")) return;
    const file = (event.input as { path?: unknown }).path;
    const script = join(ctx.cwd, "scripts", "verify-quick");
    if (typeof file !== "string" || !existsSync(script)) return;

    let result;
    try {
      result = await pi.exec(script, [file], { cwd: ctx.cwd, signal: ctx.signal, timeout: 120_000 });
    } catch {
      return;
    }
    if (result.code === 0) return;

    const problems = `${result.stdout}${result.stderr}`.trim();
    return {
      content: [
        ...event.content,
        { type: "text", text: `\n\nThe quick check (scripts/verify-quick) found problems in ${file}:\n${problems}` },
      ],
      structuredContent: event.structuredContent,
    };
  });
}
