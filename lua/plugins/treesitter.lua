return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        dependencies = {
            {
                "nvim-treesitter/nvim-treesitter-textobjects",
                branch = "main",
            },
        },
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter-textobjects").setup({})
            for lhs, capture in pairs({
                af = "@function.outer",
                ["if"] = "@function.inner",
                ac = "@class.outer",
                ic = "@class.inner",
            }) do
                vim.keymap.set({ "x", "o" }, lhs, function()
                    require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
                end, { desc = "Select " .. capture })
            end
            for lhs, method in pairs({ ["]m"] = "goto_next_start", ["[m"] = "goto_previous_start" }) do
                vim.keymap.set({ "n", "x", "o" }, lhs, function()
                    require("nvim-treesitter-textobjects.move")[method]("@function.outer", "textobjects")
                end, { desc = "Move to function" })
            end
            for lhs, method in pairs({ ["]a"] = "swap_next", ["[a"] = "swap_previous" }) do
                vim.keymap.set("n", lhs, function()
                    require("nvim-treesitter-textobjects.swap")[method]("@parameter.inner")
                end, { desc = "Swap parameter" })
            end

            local treesitter = require("nvim-treesitter")
            treesitter.setup()
            -- Runs asynchronously and is a no-op once the parsers exist, so unlike
            -- `install({...}):wait(300000)` this no longer blocks startup.
            treesitter.install({
                "bash",
                "css",
                "dockerfile",
                "go",
                "gotmpl",
                "hcl",
                "html",
                "http",
                "javascript",
                "json",
                "lua",
                "markdown",
                "markdown_inline",
                "python",
                "regex",
                "rust",
                "sql",
                "terraform",
                "toml",
                "tsv",
                "tsx",
                "typescript",
                "vim",
                "vimdoc",
                "yaml",
                "zsh",
            })

            local grp = vim.api.nvim_create_augroup("treesitter-group", { clear = true })
            vim.api.nvim_create_autocmd("FileType", {
                group = grp,
                pattern = "*",
                callback = function(args)
                    local buf = args.buf
                    local ft = vim.bo[buf].filetype

                    local lang = vim.treesitter.language.get_lang(ft)
                    if not lang then
                        return
                    end

                    local ok_add = pcall(vim.treesitter.language.add, lang)
                    if not ok_add then
                        return
                    end

                    pcall(vim.treesitter.start, buf, lang)
                end,
            })
        end,
    },
}
