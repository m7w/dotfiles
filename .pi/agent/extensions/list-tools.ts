import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.registerCommand("tools", {
    description: "List of all active and available session tools",
    handler: async (_args, ctx) => {
      const allTools = pi.getAllTools();
      const activeSet = new Set(pi.getActiveTools());

      if (allTools.length === 0) {
        ctx.ui.notify("There are not registered tools.", "info");
        return;
      }

      const lines = allTools.map((tool) => {
        const status = activeSet.has(tool.name) ? "[ON] " : "[OFF]";
        const desc = tool.description
          ? tool.description.split("\n")[0].slice(0, 72)
          : "";
        return `${status} ${tool.name}${desc ? ` — ${desc}` : ""}`;
      });

      const header = `Tools (${activeSet.size}/${allTools.length} active):`;

      if (ctx.mode === "tui") {
        await ctx.ui.select(header, lines);
      } else {
        ctx.ui.notify([header, ...lines].join("\n"), "info");
      }
    },
  });
}
