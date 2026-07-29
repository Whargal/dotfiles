vim.pack.add({
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/mason-org/mason-lspconfig.nvim",
    "https://github.com/folke/lazydev.nvim",
})

require("mason").setup({
    registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
    },
})
require("mason-lspconfig").setup({
  ensure_installed = {
    "lua_ls",
    "ts_ls",
    "angularls",
    "html",
    "cssls",
    "eslint",
    "roslyn_ls",
    "jsonls",
    "yamlls",
    "emmet_ls"
  },
  automatic_enable = true, -- auto vim.lsp.enable()'s them once installed
})
require("lazydev").setup()

-- All the highlighting is handled with tree sitter
vim.lsp.document_color.enable(false)
