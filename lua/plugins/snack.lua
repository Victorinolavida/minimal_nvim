-- snacks.nvim is declared exactly once, here. Its terminal mappings used to live in
-- lua/plugins/terminal.lua as a second spec for this same plugin; lazy.nvim merged
-- them, so keeping a single declaration avoids duplicate-spec drift.
-- Telescope is the file picker for this config -- see lua/plugins/telescope.lua.
return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    keys = {
        {
            "<C-\\>",
            "<C-\\><C-n>",
            desc = "Enter terminal mode",
        },
        {
            "<C-q>",
            -- Leave terminal mode first so this also works while a job is running.
            "<C-\\><C-n>:q<CR>",
            mode = "t",
            desc = "Close terminal window",
        },
        {
            "<leader>t",
            function()
                require("snacks").terminal.toggle()
            end,
            desc = "Toggle terminal",
        },
        {
            "<leader>x",
            function()
                local path = vim.fn.expand("%:p")
                if path == "" or vim.fn.executable(path) ~= 1 then
                    vim.notify("Current file is not executable", vim.log.levels.ERROR)
                    return
                end
                vim.cmd.vnew()
                vim.fn.jobstart({ path }, { term = true })
                vim.cmd.startinsert()
            end,
            desc = "Run current file",
        },
    },
    ---@type snacks.Config
    opts = {
        -- your configuration comes here
        -- or leave it empty to use the default settings
        -- refer to the configuration section below
        bigfile = { enabled = true },
        dashboard = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = {
            enabled = true,
            timeout = 3000,
            style = "compact",
            -- Stack new notifications below the ones already on screen.
            top_down = true,
            gap = 0,
            margin = { top = 0, right = 1, bottom = 0 },
        },
        -- DO NOT enable this: telescope.nvim is the file picker for this config
        -- (lua/plugins/telescope.lua). Turning the snacks picker on gives you two
        -- competing pickers with different keys and history.
        picker = { enabled = false },
        scope = { enabled = true },
        statuscolumn = { enabled = true },
        words = { enabled = true },
        -- zen = { enable = true }
    },
    init = function()
        -- mini.notify also replaces `vim.notify` and loads after snacks.nvim (it uses
        -- the default priority), so the notifier above would never see a notification.
        -- Wait for lazy.nvim to finish loading everything before handing `vim.notify`
        -- back to snacks.
        vim.api.nvim_create_autocmd("User", {
            pattern = "LazyDone",
            once = true,
            desc = "Let the snacks notifier own vim.notify",
            callback = function()
                vim.notify = require("snacks").notifier.notify
            end,
        })

        -- snacks.nvim has no progress UI and Neovim 0.11 replaced
        -- `vim.lsp.set_progress_handler()` with this autocmd, so report progress
        -- through the notifier. `mini.notify` is not listening for `$/progress`, so a
        -- progress report never shows up twice.
        vim.api.nvim_create_autocmd("LspProgress", {
            desc = "LSP progress notifications",
            callback = function(args)
                local value = args.data.params.value or {}
                -- Pyright (>=1.1.399) sends a `$/progress` with an empty title on every
                -- keystroke. `vim.notify("")` would still paint an empty box, so bail
                -- out when there is no text to show. See microsoft/pyright#11408.
                if value.title == nil or value.title == "" then
                    return
                end
                if value.kind == "begin" then
                    vim.notify(value.title, vim.log.levels.INFO, { title = "LSP" })
                elseif value.kind == "end" then
                    vim.notify("Done: " .. value.title, vim.log.levels.INFO, { title = "LSP" })
                end
            end,
        })
    end,
}
