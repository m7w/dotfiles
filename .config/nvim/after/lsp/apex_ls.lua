local mason = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
return {
  apex_jar_path = mason .. "/packages/apex-language-server/extension/dist/apex-jorje-lsp.jar",
}
