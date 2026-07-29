vim.pack.add({ "https://github.com/Wansmer/treesj" })
require('treesj').setup({ use_default_keymap=false })
vim.keymap.set("n", "<leader>s", require("treesj").toggle)
require("config.plugins.tree-sitter")
