local oil_ready = false

local function ensure_oil()
   if oil_ready then
      return
   end

   vim.pack.add({ "https://github.com/stevearc/oil.nvim" })
   require("oil").setup({
      columns = { "icons" },
   })
   oil_ready = true
end

vim.keymap.set("n", "<leader>-", function()
   ensure_oil()
   vim.cmd("Oil")
end, { desc = "Open parent directory" })
