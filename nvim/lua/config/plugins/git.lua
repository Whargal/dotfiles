vim.pack.add({ { src = "https://github.com/CoreyKaylor/diffbandit.nvim" } })

require("diffbandit").setup({})

local gitsigns_ready = false

local function setup_gitsigns()
  if gitsigns_ready then
    return
  end

  vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
  })

  require("gitsigns").setup({
    current_line_blame = true,
  })

  gitsigns_ready = true
  vim.keymap.set({ 'n', 'v' }, '<leader>gb', '<Cmd>Gitsigns toggle_current_line_blame<CR>')
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  once = true,
  callback = setup_gitsigns,
})
