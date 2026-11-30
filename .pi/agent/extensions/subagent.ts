import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "@sinclair/typebox";
import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

export default function subagentExtension(pi: ExtensionAPI) {
  pi.registerTool({
    name: "delegate_subagent",
    label: "Delegate to Subagent",
    description:
      "Spawn an isolated stateless Pi subagent with a clean context window (and optionally a cheaper/separate model) for focused analysis, code review, or text summarization.",
    parameters: Type.Object({
      task: Type.String({ description: "Clear self-contained prompt/task for the subagent" }),
      model: Type.Optional(
        Type.String({
          description:
            "Optional model ID, e.g. 'openrouter/openrouter/free' or 'google/gemma-4-26b-a4b-it'",
        })
      ),
      readOnly: Type.Optional(
        Type.Boolean({
          description: "If true, restricts subagent to read-only tools (read, grep, find, ls)",
        })
      ),
    }),
    async execute(_toolCallId, params) {
      const args = ["-p", "--no-session"];
      if (params.model) args.push("--model", params.model);
      if (params.readOnly) args.push("--tools", "read,grep,find,ls");
      args.push(params.task);

      const { stdout, stderr } = await execFileAsync("pi", args, {
        cwd: process.cwd(),
        timeout: 120_000,
        maxBuffer: 1024 * 1024 * 5,
      });

      const output = stdout.trim() || stderr.trim() || "Subagent returned empty output.";
      return {
        content: [{ type: "text", text: output }],
        details: { model: params.model ?? "default", readOnly: !!params.readOnly },
      };
    },
  });
}

