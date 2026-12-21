local enable = true

return {
  "neovim/nvim-lspconfig",
  enabled = enable,
  dependencies = {
    "saghen/blink.cmp",
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
  },
  config = function()
    require("mason").setup()

    require("mason-lspconfig").setup({
      ensure_installed = { "lua_ls", "pyright", "clangd" },
    })

    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
    vim.diagnostic.config({
      virtual_text = {
        prefix = "●",
        source = "if_many",
      },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = signs.Error,
          [vim.diagnostic.severity.WARN] = signs.Warn,
          [vim.diagnostic.severity.HINT] = signs.Hint,
          [vim.diagnostic.severity.INFO] = signs.Info,
        },
      },
      underline = true,
      update_in_insert = false,
      severity_sort = true,
    })

    vim.o.winborder = "rounded"

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Aller à la définition" })
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Afficher la documentation" })
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Actions de code" })
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Renommer" })
  end,
}
