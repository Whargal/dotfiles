---- Gutter
vim.opt.number = true         -- Show line number in a column
vim.opt.relativenumber = true -- Show relative line numbers


---- Tabs and Spaces
vim.opt.tabstop = 2       -- Set 2 spaces per tab.
vim.opt.softtabstop = 2   -- Set 2 spaces per tab.
vim.opt.shiftwidth = 2    -- Set 2 spaces per tab.
vim.opt.smarttab = true   -- Use tab spaces when inserting or deleting white spaces.
vim.opt.expandtab = true  -- Use spaces instead of tabs.
vim.opt.shiftround = true -- Rounds white spaces to `shiftwidth` when using < and >.


---- Search
vim.opt.hlsearch = true        -- Highlight search matches
vim.opt.inccommand = "nosplit" -- Incremental Substitution.
vim.opt.ignorecase = true      -- Ignore case by default.
vim.opt.smartcase = true       -- Don't ignore case when there's upper case.
vim.opt.incsearch = true       -- Show search matches as you type


---- Split Directions
vim.opt.splitbelow = true -- New Vertical splits get created below
vim.opt.splitright = true -- New Horizontal splits get created to the right
vim.opt.showtabline = 2   -- Always show the tabline


---- Backup
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false

---- Command
vim.opt.sh = 'nu'
vim.opt.shellcmdflag = '-c'
vim.opt.shellquote = ""
vim.opt.shellxquote = ""

---- Undo history
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("state") .. "/undo" -- keep undo files out of your project
vim.opt.undolevels = 10000                           -- more undo steps

---- Misc.
-- Avoid slow PATH searches for unrelated clipboard tools on Windows.
-- The Windows Neovim distribution includes win32yank beside nvim.exe.
if vim.fn.has("win32") == 1 then
  local win32yank = vim.fs.joinpath(vim.fs.dirname(vim.v.progpath), "win32yank.exe")
  if vim.uv.fs_stat(win32yank) then
    vim.g.clipboard = {
      name = "win32yank",
      copy = {
        ["+"] = { win32yank, "-i", "--crlf" },
        ["*"] = { win32yank, "-i", "--crlf" },
      },
      paste = {
        ["+"] = { win32yank, "-o", "--lf" },
        ["*"] = { win32yank, "-o", "--lf" },
      },
      cache_enabled = 1,
    }
  end
end
vim.opt.mouse = "a"                 -- Enable mouse support.
vim.opt.clipboard:append("unnamed") -- Use system clipboard.
vim.opt.hidden = true               -- Hide buffers instead of closing them when leaving them.
vim.opt.swapfile = false            -- Don't use swap files.
vim.opt.cursorline = true           -- Highlight current line
vim.opt.wrapscan = true             -- Search back at the top of the file when searching reach the end
vim.opt.termguicolors = true        -- Good colors
vim.opt.cmdheight = 0               -- No command line when not in use
vim.opt.scrolloff = 3               -- Keep space scrolling

vim.opt.completeopt = { "menu", "menuone", "noinsert", "fuzzy", "popup" }

vim.opt.grepprg = "rg --vimgrep --smart-case --follow" -- Use ripgrep for :grep

vim.opt.syntax = "enable"                              -- Syntax activation
vim.opt.autoindent = true                              -- Auto indent
vim.opt.encoding = "utf-8"                             -- Encoding UTF-8

vim.g.have_nerd_font = true                            -- global variable to be used by different bits to know whether nerd fonts can be used

-- Diagnostics UI config
vim.diagnostic.config {
  severity_sort = true,
  underline = { severity = vim.diagnostic.severity.ERROR },
  float = { source = true },
  virtual_text = { source = false, spacing = 2 },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚',
      [vim.diagnostic.severity.WARN]  = '󰀪',
      [vim.diagnostic.severity.INFO]  = '󰋽',
      [vim.diagnostic.severity.HINT]  = '󰌶',
    },
  } or {},
}
