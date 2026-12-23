---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    if vim.fs.root(bufnr, "dbt_project.yml") then
      return
    end
    on_dir(vim.fs.root(bufnr, { ".sqruff", ".sqlfluff", ".git" }) or vim.fn.getcwd())
  end,
}
