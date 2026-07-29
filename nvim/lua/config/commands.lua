---- Commands
vim.cmd.colorscheme "catppuccin-nvim"


---- Auto commands
vim.api.nvim_create_autocmd("BufWinLeave", {
  pattern = "*.txt",
  callback = function()
    vim.cmd("mkview") -- Save view (folds, cursor position) when leaving a text buffer
  end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  pattern = "*.txt",
  callback = function()
    vim.cmd("silent loadview") -- Restore view when entering a text buffer
  end,
})

