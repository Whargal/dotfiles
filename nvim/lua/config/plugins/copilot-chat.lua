local copilot_ready = false

local function ensure_copiloot()
  if copilot_ready then
    return require("CopilotChat")
  end
  vim.pack.add({ "https://github.com/CopilotC-Nvim/CopilotChat.nvim" })
  local copilot = require("CopilotChat")
  copilot.setup({})
  copilot_ready = true
  return copilot
end

vim.keymap.set("n", "<leader>c", function()
  ensure_copiloot().toggle()
  vim.cmd.CopilotChatOpen()
end, { desc = "Open copilot chat" })

require("config.plugins.plenary")
