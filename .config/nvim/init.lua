if vim.g.vscode then
  require("vscode")
else
  require("settings")
  require("keymaps")
  require("config.lazy")
  require("config.salesforce")
  require("autocommands")
end
