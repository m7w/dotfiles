import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "@sinclair/typebox";
import { execFile } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

interface AgentProfile {
  name: string;
  model?: string;
  tools?: string;
  mcp?: string;
  systemPrompt: string;
}

function loadAgentProfile(agentName: string, cwd: string): AgentProfile | null {
  const safeName = agentName.replace(/[^a-zA-Z0-9_-]/g, "");
  const candidates = [
    join(cwd, ".pi", "agents", `${safeName}.md`),
    join(homedir(), ".pi", "agent", "agents", `${safeName}.md`),
  ];

  const filePath = candidates.find((p) => existsSync(p));
  if (!filePath) return null;

  const raw = readFileSync(filePath, "utf8");
  const match = raw.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/);

  if (!match) {
    return { name: safeName, systemPrompt: raw.trim() };
  }

  const meta: Record<string, string> = {};
  for (const line of match[1].split(/\r?\n/)) {
    const idx = line.indexOf(":");
    if (idx > 0) {
      const key = line.slice(0, idx).trim();
      const val = line.slice(idx + 1).trim();
      meta[key] = val;
    }
  }

  return {
    name: meta.name || safeName,
    model: meta.model,
    tools: meta.tools,
    mcp: meta.mcp,
    systemPrompt: match[2].trim(),
  };
}

const SingleTaskSchema = Type.Object({
  agent: Type.Optional(
    Type.String({
      description:
        "Agent profile name from .pi/agents/*.md or ~/.pi/agent/agents/*.md (e.g. 'explorer', 'auditor', 'researcher')",
    }),
  ),
  task: Type.String({
    description: "Clear self-contained prompt/task for the subagent",
  }),
  model: Type.Optional(
    Type.String({
      description: "Optional model ID override",
    }),
  ),
  readOnly: Type.Optional(
    Type.Boolean({
      description: "If true, restricts subagent to read,grep,find,ls",
    }),
  ),
});

export default function subagentExtension(pi: ExtensionAPI) {
  pi.registerTool({
    name: "subagent",
    label: "Subagent",
    description:
      "Spawn one or multiple parallel isolated Pi subagents using optional role profiles from agents/*.md (e.g. explorer, auditor, researcher).",
    parameters: Type.Object({
      agent: SingleTaskSchema.properties.agent,
      task: Type.Optional(SingleTaskSchema.properties.task),
      model: SingleTaskSchema.properties.model,
      readOnly: SingleTaskSchema.properties.readOnly,
      tasks: Type.Optional(
        Type.Array(SingleTaskSchema, {
          description:
            "Optional list of independent tasks to run concurrently in parallel",
        }),
      ),
    }),
    async execute(_toolCallId, params, signal, onUpdate, ctx) {
      const items =
        params.tasks && params.tasks.length > 0
          ? params.tasks
          : params.task
            ? [
                {
                  agent: params.agent,
                  task: params.task,
                  model: params.model,
                  readOnly: params.readOnly,
                },
              ]
            : [];

      if (items.length === 0) {
        return {
          content: [
            { type: "text", text: "Error: provide 'task' or 'tasks'." },
          ],
          isError: true,
        };
      }

      onUpdate?.({
        content: [
          {
            type: "text",
            text: `Running ${items.length} subagent(s): ${items.map((i) => i.agent || "default").join(", ")}...`,
          },
        ],
      });

      const results = await Promise.all(
        items.map(async (item, index) => {
          const profile = item.agent
            ? loadAgentProfile(item.agent, ctx.cwd)
            : null;

          if (item.agent && !profile) {
            return `### [${index + 1}] Agent '${item.agent}' not found\nCheck ~/.pi/agent/agents/${item.agent}.md`;
          }

          const model = item.model ?? profile?.model;
          const tools = item.readOnly
            ? "read,grep,find,ls"
            : (profile?.tools ?? "read,bash,edit,write,grep,find,ls");

          const args = ["-p", "--no-session"];
          if (model) args.push("--model", model);
          if (tools) args.push("--tools", tools);
          if (profile?.systemPrompt) {
            args.push("--append-system-prompt", profile.systemPrompt);
          }

          args.push("--", item.task);

          try {
            const { stdout, stderr } = await execFileAsync("pi", args, {
              cwd: ctx.cwd,
              signal,
              timeout: 180_000,
              maxBuffer: 1024 * 1024 * 8,
            });

            const out =
              stdout.trim() ||
              stderr.trim() ||
              "Subagent returned empty output.";
            const label = profile ? `${profile.name}` : "default";
            return `### [${index + 1}] Subagent (${label}${model ? ` | ${model}` : ""})\n${out}`;
          } catch (err: any) {
            const msg =
              err?.stderr?.trim() || err?.message || "Execution failed.";
            return `### [${index + 1}] Subagent ERROR (${item.agent ?? "default"})\n${msg}`;
          }
        }),
      );

      return {
        content: [{ type: "text", text: results.join("\n\n---\n\n") }],
        details: { count: items.length },
      };
    },
  });
}
