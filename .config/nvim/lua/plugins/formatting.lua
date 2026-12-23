return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback", stop_after_first = true })
        end,
        mode = "",
        desc = "Format buffer",
      },
    },
    config = function()
      local prettier = { "prettierd", "prettier" }
      require("conform").setup({
        formatters_by_ft = {
          java = { "google_java_format" },
          javascript = prettier,
          typescript = prettier,
          javascriptreact = prettier,
          typescriptreact = prettier,
          html = prettier,
          css = prettier,
          apex = prettier,
          visualforce = prettier,
          json = { "jq" },
          -- yaml = { "yq" },
          terraform = { "tofu_fmt" },
          sql = function(bufnr)
            if vim.fs.root(bufnr, "dbt_project.yml") then
              return { "dbt_fmt" }
            end
            return { "sqruff" }
          end,
        },
        formatters = {
          google_java_format = {
            command = "google-java-format",
            args = { "--aosp", "-" },
          },
          dbt_fmt = {
            command = "dbt",
            args = { "fmt", "$RELATIVE_FILEPATH" },
            cwd = require("conform.util").root_file({ "dbt_project.yml" }),
            stdin = false,
            tmpfile_format = "conform_$RANDOM_$FILENAME",
          },
        },
        format_on_save = function(bufnr)
          if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
          else
            return {
              timeout_ms = 5000,
              lsp_fallback = true,
            }
          end
        end,
        log_level = vim.log.levels.DEBUG,
      })

      vim.api.nvim_create_user_command("FormatToggle", function(args)
        if args.bang then
          vim.b[0].disable_autoformat = not vim.b[0].disable_autoformat
          local action = vim.b[0].disable_autoformat and "Disabled" or "Enabled"
          vim.notify(action .. " format-on-save for this buffer", vim.log.levels.INFO, { title = "Formatting" })
        else
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          local action = vim.g.disable_autoformat and "Disabled" or "Enabled"
          vim.notify(action .. " format-on-save", vim.log.levels.INFO, { title = "Formatting" })
        end
      end, {
        desc = "Toggle format-on-save",
        bang = true,
      })
    end,
  },
}
