local o = vim.o
local opt = vim.opt
local api = vim.api

o.clipboard = "unnamedplus"
o.undofile = true
o.history = 100
o.termguicolors = true
o.cursorline = true
o.mouse = "nivh"
o.number = true
o.relativenumber = true

o.updatetime = 750

opt.wildignore:append({ "*.o", "*.pyc", "*.pyo", "*.class" })
opt.wildignore:append({ "*.swp", "*.swo" })
opt.wildignore:append({ "*/bin/*", "*/build/*", "*/target/*" })

o.splitright = true
o.colorcolumn = "100"
o.textwidth = 100
o.showbreak = "↳"
o.list = true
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

o.keymap = "russian-jcukenwin"
o.iminsert = 0

o.smoothscroll = true

o.shiftwidth = 4
o.softtabstop = 4
o.tabstop = 4
o.expandtab = true

vim.wo[0][0].foldcolumn = "auto"
vim.wo[0][0].foldminlines = 2
vim.wo[0][0].foldmethod = "expr"
vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.wo[0][0].foldenable = false
vim.wo[0][0].foldtext = ""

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
