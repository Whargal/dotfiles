local win_config = function()
  local height = math.floor(0.618 * vim.o.lines)
  local width = math.floor(0.618 * vim.o.columns)
  return {
    anchor = 'NW',
    height = height,
    width = width,
    row = math.floor(0.5 * (vim.o.lines - height)),
    col = math.floor(0.5 * (vim.o.columns - width)),
  }
end

local mini_pick_ready = false

local function ensure_mini_pick()
  if mini_pick_ready then
    return require("mini.pick")
  end

  vim.pack.add({ "https://github.com/nvim-mini/mini.pick" })
  require("mini.pick").setup({ window = { config = win_config } })
  mini_pick_ready = true
  return require("mini.pick")
end

local function pick_cmd(cmd)
  ensure_mini_pick()
  vim.cmd(cmd)
end

vim.keymap.set("n", "<leader>ff", function()
  pick_cmd("Pick files")
end, { desc = "Find files in the current working directory" })

vim.keymap.set("n", "<leader>fg", function()
  pick_cmd("Pick grep_live")
end, { desc = "Search live across the current working directory" })

vim.keymap.set("n", "<leader>fb", function()
  pick_cmd("Pick buffers")
end, { desc = "Choose an open buffer" })

vim.keymap.set("n", "<leader>fs", function()
  pick_cmd("Pick lsp scope='document_symbol'")
end, { desc = "Search document symbols from the current LSP server" })

vim.keymap.set("n", "<leader>fS", function()
  pick_cmd("Pick lsp scope='workspace_symbol'")
end, { desc = "Search workspace-wide LSP symbols" })

vim.keymap.set("n", "<leader>fr", function()
  pick_cmd("Pick lsp scope='references'")
end, { desc = "Find references to the symbol under the cursor" })

vim.keymap.set("n", "<leader>fa", function()
  pick_cmd("Pick resume")
end, { desc = "Reopen last search" })

vim.keymap.set('n', '<leader>fc', function()
  ensure_mini_pick().builtin.files(nil, { source = { cwd = vim.fn.stdpath('config') } })
end, { desc = 'Pick files in Neovim config' })

vim.ui.select = function(...)
  return ensure_mini_pick().ui_select(...)
end -- replace basic picker for other plugins (e.g. Copilot)
