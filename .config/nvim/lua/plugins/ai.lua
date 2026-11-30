local pg_url = function()
  local env_file = vim.fn.getcwd() .. "/.env"
  if vim.fn.filereadable(env_file) == 1 then
    for _, line in ipairs(vim.fn.readfile(env_file)) do
      local env_url = line:match("^DATABASE_URL=(.+)$")
      if env_url then
        env_url = env_url:gsub('"', ""):gsub("'", "")
        return env_url
      end
    end
  end

  local db_url = vim.b.db or vim.g.db
  if db_url and db_url:match("^postgresql://") then
    return db_url
  end

  return "postgresql://localhost:5432"
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      skills = {
        dirs = {
          "~/.pi/agent/skills/",
          ".pi/skills",
        },
      },
      mcp = {
        servers = {
          filesystem = {
            cmd = { "npx", "-y", "@modelcontextprotocol/server-filesystem", vim.fn.getcwd() },
          },
          git = {
            cmd = { "uvx", "mcp-server-git", "--repository", vim.fn.getcwd() },
          },
          github = {
            cmd = { "npx", "-y", "@modelcontextprotocol/server-github" },
            env = {
              GITHUB_PERSONAL_ACCESS_TOKEN = vim.env.GITHUB_PERSONAL_ACCESS_TOKEN,
            },
          },
          tavily = {
            cmd = {
              "npx",
              "-y",
              "mcp-remote",
              "https://mcp.tavily.com/mcp/?tavilyApiKey=" .. vim.env.TAVILY_API_KEY,
            },
          },
          ["databricks-sql"] = {
            cmd = {
              "npx",
              "-y",
              "mcp-remote",
              "https://dbc-a02cab6b-25f9.cloud.databricks.com/api/2.0/mcp/sql",
              "--header",
              "authorization: bearer " .. vim.env.DATABRICKS_PERSONAL_ACCESS_TOKEN,
            },
          },
          postgres = {
            cmd = { "npx", "-y", "@modelcontextprotocol/server-postgres", pg_url() },
          },
        },
        opts = {
          default_servers = { "tavily", "filesystem" },
        },
      },
      interactions = {
        chat = {
          adapter = "gemini",
          variables = {},
        },
        inline = {
          adapter = "gemini",
        },
        cli = {
          agent = "pi_gemini",
          agents = {
            pi_gemini = {
              cmd = "pi",
              args = {},
              description = "Pi Agent (gemini)",
              provider = "terminal",
            },
          },
        },
      },
      adapters = {
        http = {
          extend = {
            gemini = {
              env = {
                api_key = "GEMINI_API_KEY",
              },
              schema = {
                model = {
                  default = "gemini-3.5-flash-lite",
                },
                thinkingLevel = {
                  enabled = false,
                  default = nil,
                },
              },
            },
          },
        },
      },
    },
    config = function(_, opts)
      require("codecompanion").setup(opts)
      -- Keymaps to easily open the sidebar and send code
      vim.keymap.set({ "n", "t" }, "<leader>ac", function()
        require("codecompanion").toggle()
      end, { desc = "Toggle AI Chat" })
      vim.keymap.set({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionActions<cr>", { desc = "AI Actions Menu" })
      vim.keymap.set("v", "<leader>ae", "<cmd>CodeCompanion /explain<cr>", { desc = "Explain Selected Code" })
      vim.keymap.set("v", "<leader>af", "<cmd>CodeCompanion /fix<cr>", { desc = "Fix Selected Code" })
      vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit Terminal Mode" })
    end,
  },
}
