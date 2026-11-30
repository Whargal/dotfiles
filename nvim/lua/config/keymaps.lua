vim.g.mapleader = " "

vim.keymap.set("n", "<leader>w", ":w<CR>")                                -- Save
vim.keymap.set("n", "<esc><esc>", ":noh<return><esc>", { silent = true }) -- Clear search highlights with Esc+Esc
vim.keymap.set("i", "jj", "<Esc>", { silent = true })                     -- Exit insert mode with jj
vim.keymap.set("n", "<leader>r", ":restart<CR>")                          -- Restart
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "leave terminal focus" })

-- Buffer navigation
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Next Buffer" })
vim.keymap.set("n", "<leader>bd", "<cmd>bd<cr>", { desc = "Delete Buffer" })
vim.keymap.set("n", "<leader>bda", "<cmd>%bd<cr>", { desc = "Delete all Buffer" })
