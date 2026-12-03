import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "@sinclair/typebox";
import * as fs from "node:fs";
import * as os from "node:os";
import * as path from "node:path";

interface HistoryData {
  sessions: Array<{
    date: string;
    topic: string;
    phase2_mistakes: Record<string, string>;
    phase3_errors: string[];
  }>;
  persistent_errors: {
    structural_gaps: Record<string, number>;
    reconstruction_errors: Record<string, number>;
  };
  last_updated: string | null;
}

const HISTORY_FILE = path.join(
  os.homedir(),
  ".pi",
  "agent",
  "english_history.json",
);

function loadHistory(): HistoryData {
  if (fs.existsSync(HISTORY_FILE)) {
    try {
      return JSON.parse(fs.readFileSync(HISTORY_FILE, "utf8"));
    } catch {
      // fallback on corrupted file
    }
  }
  return {
    sessions: [],
    persistent_errors: { structural_gaps: {}, reconstruction_errors: {} },
    last_updated: null,
  };
}

function saveHistory(data: HistoryData): void {
  data.last_updated = new Date().toISOString();
  fs.mkdirSync(path.dirname(HISTORY_FILE), { recursive: true });
  fs.writeFileSync(HISTORY_FILE, JSON.stringify(data, null, 2), "utf8");
}

export default function englishExtension(pi: ExtensionAPI) {
  // 1. Slash command /english-gaps triggers the skill directly in chat
  pi.registerCommand("english-gaps", {
    description: "Start the 3-phase Advanced English Lexical Approach exercise",
    handler: async (args, ctx) => {
      const topicHint = args?.trim()
        ? ` Topic preference: ${args.trim()}.`
        : "";
      pi.sendUserMessage(
        `Run the english-gaps skill now and start Phase 1 with a completely fresh, non-repeated B2-C1 paragraph.${topicHint}`,
      );
    },
  });

  // 2. Tool for LLM to inspect past persistent errors before generating exercises
  pi.registerTool({
    name: "english_get_history",
    label: "Get English Error History",
    description:
      "Read persistent structural gaps and reconstruction errors from ~/.pi/agent/english_history.json so new exercises can reinforce weak areas.",
    parameters: Type.Object({}),
    async execute() {
      const history = loadHistory();
      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                total_sessions: history.sessions.length,
                last_updated: history.last_updated,
                persistent_errors: history.persistent_errors,
                recent_topics: history.sessions.slice(-5).map((s) => s.topic),
              },
              null,
              2,
            ),
          },
        ],
        details: history,
      };
    },
  });

  // 3. Tool for LLM to save genuine mistakes (excluding minor typos)
  pi.registerTool({
    name: "english_save_session",
    label: "Save English Session Results",
    description:
      "Persist completed 3-phase exercise results and genuine lexical/structural mistakes (excluding minor typos) into ~/.pi/agent/english_history.json.",
    parameters: Type.Object({
      topic: Type.String({
        description: "Short topic/title of the passage used",
      }),
      phase2_mistakes: Type.Record(Type.String(), Type.String(), {
        description:
          "Map of expected structural chunk -> user's genuine mistake",
      }),
      phase3_errors: Type.Array(Type.String(), {
        description:
          "List of genuine missing collocations, prepositions, or grammar structures (NO typos)",
      }),
    }),
    async execute(_toolCallId, params) {
      const history = loadHistory();

      for (const expectedChunk of Object.keys(params.phase2_mistakes)) {
        history.persistent_errors.structural_gaps[expectedChunk] =
          (history.persistent_errors.structural_gaps[expectedChunk] || 0) + 1;
      }

      for (const errItem of params.phase3_errors) {
        history.persistent_errors.reconstruction_errors[errItem] =
          (history.persistent_errors.reconstruction_errors[errItem] || 0) + 1;
      }

      history.sessions.push({
        date: new Date().toISOString(),
        topic: params.topic,
        phase2_mistakes: params.phase2_mistakes,
        phase3_errors: params.phase3_errors,
      });

      saveHistory(history);
      return {
        content: [{ type: "text", text: `Session saved to ${HISTORY_FILE}` }],
        details: { saved: true },
      };
    },
  });
}
