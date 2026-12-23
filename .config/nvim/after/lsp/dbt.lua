---@type vim.lsp.Config
return {
  cmd = {
    "dbt",
    "lsp",
    "--target",
    "dev",
  },

  filetypes = { "sql", "yaml", "markdown" },
  root_markers = { "dbt_project.yml" },
}
