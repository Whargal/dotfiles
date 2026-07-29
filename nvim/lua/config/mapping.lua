vim.g.mapleader = " "

vim.keymap.set("n", "<leader>w", ":w<CR>") -- Save
vim.keymap.set("n", "<esc><esc>", ":noh<return><esc>", { silent = true }) -- Clear search highlights with Esc+Esc
vim.keymap.set("i", "jj", "<Esc>", { silent = true }) -- Exit insert mode with jj

