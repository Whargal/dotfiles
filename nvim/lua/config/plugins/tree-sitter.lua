-- Run TSUpdate automatically after install/update since vim.pack has no build hook
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
})

require('nvim-treesitter').setup()
require('nvim-treesitter-textobjects').setup({
  select = { lookahead = true }, -- same as your old lookahead = true
})

-- Auto-install missing parser + enable highlight/indent, replacing auto_install = true
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match) or ev.match

    if not require('nvim-treesitter.parsers')[lang] then
      return -- no parser exists for this filetype, nothing to do
    end

    require('nvim-treesitter').install(lang):wait(30000)

    pcall(vim.treesitter.start) -- highlight.enable = true
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" -- indent.enable = true
  end,
})

-- Parsers for your stack
require('nvim-treesitter').install({
  'javascript', 'typescript', 'tsx',   -- React
  'html', 'css', 'json',               -- React/Angular templates & styling
  'c_sharp',                            -- .NET
  'jsdoc', 'regex',                     -- nice-to-have, improves JS/TS injections
  'lua', 'vim', 'vimdoc', 'query',   -- for editing your own nvim config comfortably
  'json', 'yaml',   -- config files everywhere (tsconfig, angular.json, appsettings, etc.)
  'xml',                              -- .csproj, .sln-adjacent files, appsettings, web.config
  'markdown', 'markdown_inline',      -- READMEs
  'bash',                             -- shell scripts, .sh build steps
  'dockerfile',                       -- if you containerize your .NET/React apps
  'gitignore', 'gitcommit', 'diff',   -- nicer highlighting in git-related buffers
  'scss',                             -- if any of your Angular/React styling uses SCSS
})

-- textobjects.select keymaps — identical mapping to your old config
local select = require('nvim-treesitter-textobjects.select')

local function map_textobj(lhs, query)
  vim.keymap.set({ 'x', 'o' }, lhs, function()
    select.select_textobject(query, 'textobjects')
  end)
end

map_textobj('aa', '@parameter.outer')
map_textobj('ia', '@parameter.inner')
map_textobj('ac', '@class.outer')
map_textobj('ic', '@class.inner')
map_textobj('af', '@function.outer')
map_textobj('if', '@function.inner')
