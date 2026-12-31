-- replaces selected text WITHOUT losing what you yanked
vim.keymap.set("x", "p", "P", { desc = "Paste over selection without losing yanked text" })

-- Delete text without saving it to any register
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

vim.keymap.set("i", "<C-c>", "<Esc>")
vim.keymap.set("n", "<C-c>", ":nohl<CR>", { desc = "Clear search highlighting", silent = true })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "moves lines down in visual selection" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "moves lines up in visual selection" })

-- Unindent/indent and keep the visual selection.
vim.keymap.set("x", "<", "<gv", { desc = "Unindent and keep selection" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent and keep selection" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines without moving cursor" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "move down in buffer with cursor centered" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "move up in buffer with cursor centered" })

vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result cursor centered" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result cursor centered" })

vim.keymap.set(
    "n",
    "<leader>s",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
    { desc = "Replace word cursor is on globally" }
)
-- NOTE: `grn` is deliberately left alone; Neovim 0.12 binds it to LSP rename by
-- default (|lsp-defaults|). Rename is also on `<leader>rn`.
vim.keymap.set("n", "<leader>X", "<cmd>!chmod +x %<CR>", { silent = true, desc = "makes file executable" })

-- native undotree
vim.keymap.set("n", "<leader>u", function()
    vim.cmd.packadd("nvim.undotree")
    require("undotree").open()
end, { desc = "Toggle Builtin Undotree" })

-- Select all
vim.keymap.set("n", "<C-a>", "gg<S-v>G", { desc = "select [a]ll lines" })

local opts = { noremap = true, silent = true }

-- split window
vim.keymap.set("n", "ss", ":split<Return>", opts)
vim.keymap.set("n", "sv", ":vsplit<Return>", opts)

-- move between windows
vim.keymap.set("n", "<C-h>", "<C-w>h", { noremap = true, silent = true })
vim.keymap.set("n", "<C-j>", "<C-w>j", { noremap = true, silent = true })
vim.keymap.set("n", "<C-k>", "<C-w>k", { noremap = true, silent = true })
vim.keymap.set("n", "<C-l>", "<C-w>l", { noremap = true, silent = true })

vim.keymap.set("n", "te", ":tabedit<Return>", { noremap = true, silent = true, desc = "new [t]ab [e]dit" })
vim.keymap.set("n", "<tab>", ":tabnext<Return>", opts)
vim.keymap.set("n", "<s-tab>", ":tabprev<Return>", opts)
-- Keep `<C-i>` (jump forward) separate from `<Tab>`. Needs a terminal that sends extended keys;
-- elsewhere both keys are the same byte and switch tabs.
vim.keymap.set("n", "<C-i>", "<C-i>", { desc = "Jump forward" })

vim.keymap.set("n", "<leader>w", "<cmd>write<CR>", { desc = "Write file" })

-- create missing parent directories instead of failing the write
vim.api.nvim_create_autocmd("BufWritePre", {
    desc = "Create missing parent directories before writing",
    callback = function(args)
        local name = vim.api.nvim_buf_get_name(args.buf)
        -- Skip non-file buffers such as oil://, which manage writing themselves.
        if name == "" or name:match("^%a+://") then
            return
        end
        pcall(vim.fn.mkdir, vim.fn.fnamemodify(name, ":p:h"), "p")
    end,
})
