local blink_ready = false

local function setup_blink()
  if blink_ready then
    return
  end

  vim.pack.add({
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
    "https://github.com/rafamadriz/friendly-snippets",
    { src = "https://github.com/mikavilpas/blink-ripgrep.nvim", version = vim.version.range("2.*") },
  })

  require("blink.cmp").setup({
    keymap = {
      preset = "super-tab",
    },
    appearance = {
      nerd_font_variant = "mono",
    },
    completion = {
      documentation = { auto_show = true },
    },
    signature = {
      enabled = true,
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer", "ripgrep" },
      providers = {
        ripgrep = {
          module = "blink-ripgrep",
          name = "Ripgrep",
          opts = {
            backend = {
              use = "gitgrep-or-ripgrep",
            },
          },
        },
      },
    },
  })

  blink_ready = true
end

vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = setup_blink,
})
