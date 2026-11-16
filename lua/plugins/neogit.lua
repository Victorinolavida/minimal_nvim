return {
    "NeogitOrg/neogit",
    lazy = true,
    dependencies = {
        -- Only one of these is needed for the log/status display.
        "sindrets/diffview.nvim",
    },
    cmd = "Neogit",
    keys = {
        { "<leader>gg", "<cmd>Neogit<cr>", desc = "Show Neogit UI" },
    },
}
