vim.pack.add({"https://github.com/stevearc/oil.nvim" })
require("oil").setup({
   colums = { "icons" }, 
})

vim.keymap.set("n", "<leader>-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
