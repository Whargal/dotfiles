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
