return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        dependencies = {
            {

                "nvim-treesitter-textobjects",
                branch = "main",
                init = function()
                    -- Disable entire built-in ftplugin mappings to avoid conflicts.
                    -- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
                    vim.g.no_plugin_maps = true

                    -- Or, disable per filetype (add as you like)
                    -- vim.g.no_python_maps = true
                    -- vim.g.no_ruby_maps = true
                    -- vim.g.no_rust_maps = true
                    -- vim.g.no_go_maps = true
                end,
            },
        },
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter-textobjects").setup({
                move = { set = "]] ", next = "]m", previous = "[m" },
                select = { next = "]m", previous = "[m" },
                swap = { enable = true },
            })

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

            vim.treesitter.language.add("gotmpl")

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
