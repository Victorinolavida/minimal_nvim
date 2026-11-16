return {
    "neovim/nvim-lspconfig",
    dependencies = {
        { "mason-org/mason.nvim" },
        "mason-org/mason-lspconfig.nvim",
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        -- capabilities are read from blink.cmp below, so it has to be loaded first
        "saghen/blink.cmp",
        -- LSP LUA
        {
            "folke/lazydev.nvim",
            ft = "lua", -- only load on lua files
            opts = {
                library = {
                    -- See the configuration section for more details
                    -- Load luvit types when the `vim.uv` word is found
                    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
                },
            },
        },
    },
    config = function()
        require("mason").setup()
        require("mason-lspconfig").setup({
            -- golangci-lint-langserver v0.0.12 panics on `textDocument/didSave`
            -- ("send on closed channel") and restarts, which makes Go buffers
            -- churn every time they are saved. It provides no completions, so run
            -- `golangci-lint` from the CLI instead of attaching it as a server.
            ensure_installed = {
                "gopls",
                "lua_ls",
                "rust_analyzer",
                "html",
                "eslint",
                "pyright",
                "tailwindcss",
                "clangd",
                "ts_ls",
                "jdtls",
                "yamlls",
                "dockerls",
                "docker_compose_language_service",
            },
            automatic_enable = { exclude = { "golangci_lint_ls" } },
        })
        require("mason-tool-installer").setup({
            ensure_installed = {
                "gofumpt",
                "goimports",
                "golangci-lint",
                "delve",
            },
        })

        local capabilities = vim.lsp.protocol.make_client_capabilities()
        capabilities = vim.tbl_deep_extend("force", capabilities, require("blink.cmp").get_lsp_capabilities({}, false))
        vim.lsp.config("*", { capabilities = capabilities })

        vim.diagnostic.config({
            virtual_text = true,
            severity_sort = true,
            underline = true,
            float = { border = "rounded", source = "if_many" },
        })

        local group = vim.api.nvim_create_augroup("lsp", { clear = true })

        -- Buffer local mappings are (re)created on attach and torn down on detach,
        -- otherwise they leak into buffers whose LSP session went away.
        local buffer_maps = {} -- [bufnr] = { lhs, ... }

        local function map_n(buf, lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, noremap = true, desc = desc })
            buffer_maps[buf] = buffer_maps[buf] or {}
            table.insert(buffer_maps[buf], lhs)
        end

        -- Formatting on save is owned solely by conform.nvim (see lua/plugins/conform.lua),
        -- which uses `lsp_format = "fallback"` to cover the filetypes it has no
        -- formatter for. Registering a second BufWritePre here would format twice.

        vim.api.nvim_create_autocmd("LspAttach", {
            group = group,
            callback = function(args)
                local buf = args.buf

                -- LspAttach fires once per client, so reset first to avoid duplicates.
                for _, lhs in ipairs(buffer_maps[buf] or {}) do
                    pcall(vim.keymap.del, "n", lhs, { buffer = buf })
                end
                buffer_maps[buf] = {}

                vim.lsp.inlay_hint.enable(true, { bufnr = buf })

                -- Neovim 0.12 ships default LSP maps (|lsp-defaults|): grn rename,
                -- grr refs, gra code action, grt type definition, gO document
                -- symbols, grx codelens, and [d/]d diagnostics. Only fill in the
                -- gaps those leave. The gri and [d/]d mappings below are deliberate
                -- overrides -- [d/]d so the diagnostic floats.
                map_n(buf, "gd", vim.lsp.buf.definition, "Go to definition")
                map_n(buf, "gD", vim.lsp.buf.declaration, "Go to declaration")
                map_n(buf, "gri", vim.lsp.buf.implementation, "Go to implementation")
                map_n(buf, "gr", vim.lsp.buf.references, "Go to references")
                map_n(buf, "K", vim.lsp.buf.hover, "Show hover")
                map_n(buf, "[d", function()
                    vim.diagnostic.jump({ count = -1, float = true })
                end, "Previous diagnostic")
                map_n(buf, "]d", function()
                    vim.diagnostic.jump({ count = 1, float = true })
                end, "Next diagnostic")

                -- Keep the original <leader>w* assignments so existing muscle
                -- memory holds: wa = code actions, ws = workspace symbols,
                -- wd = diagnostics float, wr = references, rn = rename.
                map_n(buf, "<leader>wa", vim.lsp.buf.code_action, "Code action")
                map_n(buf, "<leader>cr", function()
                    vim.lsp.buf.code_action({ context = { only = { "quickfix", "refactor" } } })
                end, "Code action (quickfix/refactor)")
                map_n(buf, "<leader>ws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
                map_n(buf, "<leader>wr", vim.lsp.buf.references, "Workspace references")
                map_n(buf, "<leader>wd", vim.diagnostic.open_float, "Open diagnostics")
                map_n(buf, "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
                map_n(buf, "<leader>ds", vim.lsp.buf.document_symbol, "Document symbols")
                map_n(buf, "<leader>dq", vim.diagnostic.setloclist, "Diagnostics (loclist)")
                map_n(buf, "<leader>cn", ":cnext<CR>zz", "Next quickfix entry")
                map_n(buf, "<leader>cp", ":cprev<CR>zz", "Previous quickfix entry")
            end,
        })

        vim.api.nvim_create_autocmd("LspDetach", {
            group = group,
            callback = function(args)
                local buf = args.buf
                local client_id = args.data.client_id

                local remaining = vim.tbl_filter(function(client)
                    return client.id ~= client_id
                end, vim.lsp.get_clients({ bufnr = buf }))

                if #remaining > 0 then
                    return
                end

                for _, lhs in ipairs(buffer_maps[buf] or {}) do
                    pcall(vim.keymap.del, "n", lhs, { buffer = buf })
                end

                buffer_maps[buf] = nil
                vim.lsp.inlay_hint.enable(false, { bufnr = buf })
            end,
        })

        -- Global mappings
        vim.keymap.set("n", "<leader>F", function()
            require("conform").format({
                async = true,
                lsp_format = "fallback",
            })
        end, { desc = "Format buffer" })
        vim.keymap.set("n", "<leader>lr", "<cmd>lsp restart<cr>", { desc = "Restart LSP clients" })
        vim.keymap.set("n", "df", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
        vim.keymap.set("n", "<leader>cc", function()
            vim.lsp.codelens.enable(false, { bufnr = 0 })
            vim.lsp.codelens.enable(true, { bufnr = 0 })
        end, { desc = "Refresh code lenses" })
        vim.keymap.set("n", "<leader>ch", function()
            local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
            vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
        end, { desc = "Toggle inlay hints" })
        vim.keymap.set("n", "<leader>dp", function()
            vim.lsp.document_color.enable(not vim.lsp.document_color.is_enabled())
        end, { desc = "Toggle document colors" })

        -- Hover on the word under the visual selection.
        vim.keymap.set("v", "K", function()
            local bufnr = vim.api.nvim_get_current_buf()
            local from = vim.api.nvim_buf_get_mark(bufnr, "<")[1]
            local to = vim.api.nvim_buf_get_mark(bufnr, ">")[1]
            -- Single line selection: let hover fall back to the word under the cursor.
            local range = from ~= to
                    and {
                        start = { from - 1, 0 },
                        ["end"] = { to, 0 },
                    }
                or nil
            vim.lsp.buf.hover({ range = range })
        end, { desc = "Show hover (visual)" })

        -- Server notifications/messages are already captured by the default
        -- `window/logMessage` handler, so just expose the built-in buffers.
        vim.keymap.set("n", "<leader>fi", "<cmd>LspLog<cr>", { desc = "LSP server messages" })
        vim.keymap.set("n", "<leader>fI", "<cmd>LspInfo<cr>", { desc = "LSP client info" })
    end,
}
