-- Run HTTP requests with curl from a scratchpad, with jq-formatted output.
-- Requires the external `curl` and `jq` binaries; check with `:checkhealth curl`.
return {
    "oysandvik94/curl.nvim",
    cmd = { "CurlOpen" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
        { "<leader>h", group = "HTTP (curl)" },
        {
            "<leader>hc",
            function()
                require("curl").open_curl_tab()
            end,
            desc = "Open curl tab (cwd scope)",
        },
        {
            "<leader>hg",
            function()
                require("curl").open_global_tab()
            end,
            desc = "Open curl tab (global scope)",
        },
        {
            "<leader>hC",
            function()
                require("curl").pick_scoped_collection()
            end,
            desc = "Open curl collection (cwd scope)",
        },
        {
            "<leader>hG",
            function()
                require("curl").pick_global_collection()
            end,
            desc = "Open curl collection (global scope)",
        },
    },
}
