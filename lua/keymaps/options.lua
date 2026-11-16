vim.g.netrw_banner = 0
vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.wrap = false
vim.opt.smartindent = true
vim.opt.inccommand = "split"

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.laststatus = 3

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = vim.fn.stdpath("data") .. "/undodir"
vim.opt.undofile = true

vim.opt.clipboard:append("unnamedplus")
vim.opt.isfname:append("@-@")
vim.opt.guicursor = ""
vim.opt.scrolloff = 8

vim.opt.colorcolumn = "0"
vim.opt.signcolumn = "yes"

vim.o.cmdheight = 0

vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    callback = function()
        vim.hl.on_yank()
    end,
})

vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
-- foldlevel/foldenable are no-ops without a foldmethod, so pick one.
vim.opt.foldmethod = "indent"
vim.opt.foldexpr = ""

vim.opt.termguicolors = true

vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.opt.cursorline = true
vim.opt.pumheight = 10
vim.opt.completeopt = "menuone,noselect"

vim.api.nvim_create_autocmd("QuitPre", {
    desc = "Close the tab instead of leaving an empty window behind",
    callback = function()
        if vim.fn.tabpagenr("$") <= 1 then
            return
        end

        local win = vim.api.nvim_get_current_win()
        local tab = vim.api.nvim_win_get_tabpage(win)
        for _, w in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            if w ~= win and vim.api.nvim_win_is_valid(w) and vim.bo[vim.api.nvim_win_get_buf(w)].buflisted then
                -- Another regular window is left in this tab, so keep the tab.
                return
            end
        end

        -- `:qa` fires QuitPre for every window it closes itself, and taking the window
        -- away from it would leave the quit-all with nothing to close. Defer the
        -- decision and check that the window really went away first. Wrapped in pcall
        -- so a failure here cannot trap the user in a loop of failing quits.
        vim.schedule(function()
            pcall(function()
                if not vim.api.nvim_tabpage_is_valid(tab) or vim.api.nvim_win_is_valid(win) then
                    return
                end
                vim.cmd("tabclose")
            end)
        end)
    end,
})

vim.api.nvim_create_autocmd("WinClosed", {
    desc = "Keep the height of the window that is left after closing a split",
    callback = function()
        -- WinClosed still reports the window that just closed as the current one, so
        -- wait until Neovim has moved on before touching the local options.
        vim.schedule(function()
            if vim.api.nvim_win_is_valid(0) then
                vim.opt_local.winfixheight = true
            end
        end)
    end,
})
