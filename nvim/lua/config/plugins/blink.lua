local blink_ready = false

local function setup_blink()
    if blink_ready then
        return
    end

    vim.pack.add({
        { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
        "https://github.com/rafamadriz/friendly-snippets",
    })

    require("blink.cmp").setup({
        keymap = {
            preset = "super-tab",
        },
        appearance = {
            nerd_font_variant = "mono",
        },
        completion = {
            documentation = { auto_show = true },
        },
        signature = {
            enabled = true,
        },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
        },
    })

    blink_ready = true
end

vim.api.nvim_create_autocmd("InsertEnter", {
    once = true,
    callback = setup_blink,
})
