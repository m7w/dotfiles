local opt = vim.opt
local api = vim.api

-- vim.env.XDG_RUNTIME_DIR = vim.fn.expand("~/.cache/nvim/")

opt.clipboard = "unnamedplus"
opt.undofile = true
opt.history = 100
opt.termguicolors = true
opt.cursorline = true
opt.mouse = "nivh"
opt.number = true
opt.relativenumber = true

opt.updatetime = 750

opt.wildignore:append({ "*.o", "*.pyc", "*.pyo", "*.class" })
opt.wildignore:append({ "*.swp", "*.swo" })
opt.wildignore:append({ "*/bin/*", "*/build/*", "*/target/*" })

opt.splitright = true
opt.colorcolumn = "100"
opt.textwidth = 100
opt.showbreak = "↳"
opt.list = true
opt.listchars = {
  tab = "⟫ ",
  trail = "▫",
  nbsp = "˽",
}
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
}

opt.keymap = "russian-jcukenwin"
opt.iminsert = 0

opt.smoothscroll = true

opt.shiftwidth = 4
opt.softtabstop = 4
opt.tabstop = 4
opt.expandtab = true

vim.wo[0][0].foldcolumn = "auto"
vim.wo[0][0].foldminlines = 2
vim.wo[0][0].foldmethod = "expr"
vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.wo[0][0].foldenable = false
vim.wo[0][0].foldtext = ""

-- Salesforce filetypes
vim.filetype.add({
  extension = {
    page = "visualforce",
    apex = "apex",
    cls = "apex",
    trigger = "apex",
    cmp = "html",
    tf = "terraform",
    tfvars = "terraform",
  },
})

vim.o.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
vim.g.skip_ts_context_commentstring_module = true

vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    if vim.treesitter.get_parser(0, vim.bo[0].filetype, { error = false }) then
      vim.treesitter.start()
    end
  end,
})

-------------------------------------------------------
-- tab size for html, css, xml, js, ts, jsx, vue, json files
-------------------------------------------------------
api.nvim_create_autocmd("FileType", {
  pattern = {
    "xml",
    "html",
    "css",
    "json",
    "javascript",
    "typescript",
    "javascriptreact",
    "typescriptreact",
    "vue",
    "svelte",
  },
  group = api.nvim_create_augroup("tabwidth-2", { clear = true }),
  command = "setlocal shiftwidth=2 softtabstop=2 tabstop=2 expandtab",
})

api.nvim_create_autocmd("FileType", {
  pattern = {
    "sql",
  },
  group = api.nvim_create_augroup("linewidth-80", { clear = true }),
  command = "setlocal colorcolumn=80 textwidth=80",
})

api.nvim_create_autocmd("FileType", {
  pattern = {
    "text",
    -- "markdown",
  },
  group = api.nvim_create_augroup("spell-check", { clear = true }),
  command = "setlocal spell spelllang=en,ru",
})

vim.cmd([[
  highlight Normal guibg=none
  highlight NonText guibg=none
  highlight Normal ctermbg=none
  highlight NonText ctermbg=none
]])
