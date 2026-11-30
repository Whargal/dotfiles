vim.pack.add { { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } }
vim.cmd.colorscheme "catppuccin-nvim"

vim.pack.add({ 'https://github.com/nvim-mini/mini.icons' })
require('mini.icons').setup()
