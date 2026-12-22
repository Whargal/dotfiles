vim.pack.add({
  {
    src = "https://github.com/nickjvandyke/opencode.nvim",
    -- Defaults to "main", supporting OpenCode v2.
    -- Uncomment to pull the latest stable release, supporting OpenCode v1.
    -- version = vim.version.range("*"),
  },
})

---@type opencode.Opts
vim.g.opencode_opts = {
  -- Your configuration, if any; goto definition on the type for details
}

-- The plugin normally requires a session to have been created in the TUI.
-- Create an empty session instead, without sending a placeholder prompt.
local Server = require("opencode.server")
local Promise = require("opencode.promise")
local pending_sessions = {}

function Server:resolve_session()
  local directory = vim.fn.getcwd()
  local key = self.url .. "\n" .. directory
  if pending_sessions[key] then
    return pending_sessions[key]
  end

  -- Share the whole lookup/create operation between simultaneous editor actions.
  pending_sessions[key] = self:get_sessions():next(function(sessions)
    for _, session in ipairs(sessions) do
      if not (session.time and session.time.archived) then
        return Promise.resolve(session)
      end
    end

    return self:request("/api/session", "POST", {
      location = { directory = directory },
    }):next(function(response)
      if not (response and response.data and response.data.id) then
        return Promise.reject("OpenCode did not return the newly created session")
      end
      return Promise.resolve(response.data)
    end)
  end):finally(function()
    pending_sessions[key] = nil
  end)

  return pending_sessions[key]
end

-- Recommended/example keymaps
vim.keymap.set({ "n", "x" }, "<C-a>", function() require("opencode").ask("@this: ") end, { desc = "Ask OpenCode…" })
vim.keymap.set({ "n", "x" }, "<C-x>", function() require("opencode").select() end, { desc = "Select OpenCode…" })
vim.keymap.set({ "n", "x" }, "go", function() return require("opencode").operator("@this") end,
  { desc = "Send range to OpenCode", expr = true })
vim.keymap.set({ "n" }, "goo", function() return require("opencode").operator("@this") .. "_" end,
  { desc = "Send line to OpenCode", expr = true })
