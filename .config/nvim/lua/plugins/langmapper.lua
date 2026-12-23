return {
  "Wansmer/langmapper.nvim",
  lazy = false,
  priority = 10000,
  config = function()
    local function escape(value)
      return vim.fn.escape(value, [[;,."|\]])
    end

    local en = [[`qwertyuiop[]asdfghjkl;'zxcvbnm,./]]
    local ru = [[ёйцукенгшщзхъфывапролджэячсмитьбю.]]
    local en_shift = [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>?]]
    local ru_shift = [[ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ,]]

    vim.opt.langmap = vim.fn.join({
      escape(ru_shift) .. ";" .. escape(en_shift),
      escape(ru) .. ";" .. escape(en),
    }, ",")

    local lm = require("langmapper")
    lm.setup({
      hack_keymap = false,
    })

    lm.hack_get_keymap()
    lm.map("i", "jj", "<Esc>", { silent = true })

    vim.api.nvim_create_autocmd("User", {
      pattern = "LazyDone",
      once = true,
      callback = function()
        lm.automapping({ global = true, buffer = true })
      end,
    })

    local saved_langmap = vim.o.langmap

    vim.api.nvim_create_autocmd("InsertEnter", {
      callback = function()
        vim.opt.langmap = ""
      end,
    })

    vim.api.nvim_create_autocmd("InsertLeave", {
      callback = function()
        vim.opt.langmap = saved_langmap
      end,
    })
  end,
}
