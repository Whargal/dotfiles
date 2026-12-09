-- Mini ai to extend text objects
vim.pack.add({ "https://github.com/nvim-mini/mini.ai" })
require("mini.ai").setup({})


-- Surround
vim.pack.add({ "https://github.com/kylechui/nvim-surround" })
require("nvim-surround").setup({})

-- Tabout
vim.pack.add({ "https://github.com/abecodes/tabout.nvim" })
require("tabout").setup({})

-- Mini pair to autoclose "'( etc.
vim.pack.add({ 'https://github.com/nvim-mini/mini.pairs' })
require("mini.pairs").setup({})

-- Treesj for splitting/joining blocks of code
local treesj_ready = false

local function ensure_treesj()
  if treesj_ready then
    return require('treesj')
  end

  vim.pack.add({ "https://github.com/Wansmer/treesj" })
  local treesj = require('treesj')
  treesj.setup({
    use_default_keymap = true,
    max_join_length = 9999,
  })
  treesj_ready = true
  return treesj
end

vim.keymap.set("n", "<leader>t", function()
  ensure_treesj().toggle()
end, { desc = "Treesj toggle (lazy bootstrap)" })
require("config.plugins.tree-sitter")
