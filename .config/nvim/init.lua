if vim.g.vscode then
  require("vscode")
else
  require("settings")
  vim.g.mapleader = " "
  vim.g.maplocalleader = " "
  require("config.lazy")
  require("keymaps")
  require("autocommands")
end
