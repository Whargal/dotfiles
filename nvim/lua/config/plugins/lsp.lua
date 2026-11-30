local lsp_ready = false

local function setup_lsp()
  if lsp_ready then
    return
  end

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
    automatic_enable = true, -- auto vim.lsp.enable()'s them once installed
  })
  require("lazydev").setup()

  -- Auto format on save if lsp client exist on buffer
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client and client:supports_method("textDocument/formatting") then
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = args.buf,
          callback = function()
            vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
          end,
        })
      end
    end,
  })

  -- All the highlighting is handled with tree sitter
  vim.lsp.document_color.enable(false)
  lsp_ready = true

  -- Keymaps

  vim.keymap.set({ "n", "v" }, "<leader>qf", vim.lsp.buf.code_action, { desc = "Code Action" })
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr })
  vim.keymap.set({ "n", "v" }, "<leader>od", vim.diagnostic.open_float, { desc = "Open diagnostic in float" })
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  once = true,
  callback = setup_lsp,
})
