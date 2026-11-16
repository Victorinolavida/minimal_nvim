return {
    "stevearc/conform.nvim",
    -- Formatting has to be available on the very first `:w`, so do not lazy load it.
    lazy = false,
    ---@type conform.Config
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            -- gofumpt first, goimports/gofmt only when gofumpt is unavailable.
            go = { "gofumpt", "goimports", "gofmt" },
            python = { "black", "isort", "ruff_fix", "ruff_organize_imports" },
            javascript = { "prettierd", "prettier", stop_after_first = true },
            javascriptreact = { "prettierd", "prettier", stop_after_first = true },
            typescript = { "prettierd", "prettier", stop_after_first = true },
            typescriptreact = { "prettierd", "prettier", stop_after_first = true },
            rust = { "rustfmt" },
            sh = { "shfmt" },
            bash = { "shfmt" },
            yaml = { "prettier" },
            markdown = { "prettier" },
            html = { "prettier" },
            css = { "prettier" },
            json = { "prettier" },
            terraform = { "terraform_fmt" },
        },
        -- `lsp_format = "fallback"` lets conform format the filetypes it knows about and
        -- hands everything else back to the LSP. This is the *only* format-on-save hook
        -- in the config; lsp.lua deliberately registers no BufWritePre formatter.
        -- Formatting has to be synchronous here so the text is already formatted when it
        -- hits the disk.
        format_on_save = function(buf)
            require("conform").format({
                bufnr = buf,
                timeout_ms = 1000,
                lsp_format = "fallback",
            })
        end,
    },
}
