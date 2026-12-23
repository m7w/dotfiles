local mason = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
local jdtls_package = mason .. "/packages/jdtls"
local java_home = "/usr/lib64/jvm/java-25-openjdk-25"
local bundles = vim.fn.glob(
  mason .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
  true,
  true
)
vim.list_extend(bundles, vim.fn.glob(mason .. "/packages/java-test/extension/server/*.jar", true, true))

local extended_capabilities = vim.deepcopy(require("jdtls").extendedClientCapabilities)
extended_capabilities.resolveAdditionalTextEditsSupport = true
extended_capabilities.onCompletionItemSelectedCommand = "editor.action.triggerParameterHints"

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("jdtls_attach", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= "jdtls" then
      return
    end

    local opts = { buffer = args.buf, silent = true }
    vim.keymap.set("n", "<leader>di", function()
      require("jdtls").organize_imports()
    end, opts)
    vim.keymap.set("n", "<leader>dt", function()
      require("jdtls").test_class()
    end, opts)
    vim.keymap.set("n", "<leader>dn", function()
      require("jdtls").test_nearest_method()
    end, opts)
    vim.keymap.set("n", "<leader>de", function()
      require("jdtls").extract_variable()
    end, opts)
    vim.keymap.set("v", "<leader>de", "<Esc><Cmd>lua require('jdtls').extract_variable(true)<CR>", opts)
    vim.keymap.set("v", "<leader>dm", "<Esc><Cmd>lua require('jdtls').extract_method(true)<CR>", opts)

    vim.api.nvim_buf_create_user_command(args.buf, "JdtPrivate", function()
      require("jdtls.util").with_classpaths(function(resp)
        local classname = require("jdtls.util").resolve_classname()
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_win_set_buf(0, buf)
        vim.fn.jobstart(
          { "javap", "-p", "--class-path", table.concat(resp.classpaths, ":"), classname },
          { term = true }
        )
      end)
    end, { force = true })

    require("jdtls").setup_dap({ hotcodereplace = "auto" })
  end,
})

return {
  filetypes = { "java" },
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "build.gradle", "pom.xml", "gradlew", "mvnw", ".git" })
    if root then
      on_dir(root)
    end
  end,
  cmd = function(dispatchers, config)
    local root = vim.fs.normalize(config.root_dir)
    local workspace = mason
      .. "/jdtls/workspace/"
      .. vim.fn.fnamemodify(root, ":t")
      .. "-"
      .. vim.fn.sha256(root):sub(1, 12)
    return vim.lsp.rpc.start({
      java_home .. "/bin/java",
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-Xmx4g",
      "-javaagent:" .. jdtls_package .. "/lombok.jar",
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-jar",
      vim.fn.glob(jdtls_package .. "/plugins/org.eclipse.equinox.launcher_*.jar"),
      "-configuration",
      jdtls_package .. "/config_linux",
      "-data",
      workspace,
    }, dispatchers)
  end,
  flags = { allow_incremental_sync = true },
  settings = {
    java = {
      configuration = {
        runtimes = {
          { name = "JavaSE-25", path = java_home, default = true },
        },
      },
      signatureHelp = { enabled = true },
      completion = {
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchers.*",
          "org.hamcrest.CoreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
      },
      sources = { organizeImports = { starThreshold = 100, staticStarThreshold = 100 } },
      inlayHints = { parameterNames = { enabled = "all" } },
      codeGeneration = {
        toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
      },
    },
  },
  init_options = {
    extendedClientCapabilities = extended_capabilities,
    bundles = bundles,
  },
}
