return {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        -- Same mode as the terminal, saved by `term-theme` (dark by default)
        local file = io.open(vim.fn.expand("~/.local/state/term-theme/mode"))
        local mode = file and file:read("l")
        if file then
            file:close()
        end
        vim.o.background = mode == "light" and "light" or "dark"

        require("kanagawa").setup({
            -- "wave" (default dark), "dragon" (darker), "lotus" (light)
            background = { dark = "dragon", light = "lotus" },
            commentStyle = { italic = true },
            keywordStyle = { italic = true },
            colors = {
                -- Lightened (Dragon) or darkened (Lotus) so that text has a
                -- contrast of at least 4.5:1, also on the line number column
                palette = {
                    dragonAsh = "#7c867c",
                    dragonGray3 = "#939b9a",
                    dragonBlue = "#7593a1",
                    waveAqua1 = "#6c978b",
                    autumnGreen = "#79976d",
                    autumnRed = "#d37274",
                    samuraiRed = "#ee5f5f",

                    lotusGray = "#f2ecbc",
                    lotusGray3 = "#696861",
                    lotusGreen = "#5a6f3f",
                    lotusGreen2 = "#4d6643",
                    lotusPink = "#a34c6a",
                    lotusOrange = "#914d00",
                    lotusOrange2 = "#8b5200",
                    lotusYellow = "#6f6a3b",
                    lotusYellow2 = "#796644",
                    lotusYellow3 = "#7f5700",
                    lotusRed = "#bd3649",
                    lotusRed2 = "#b5272b",
                    lotusRed3 = "#be1414",
                    lotusAqua = "#506e69",
                    lotusAqua2 = "#48655d",
                    lotusTeal1 = "#3e6f81",
                    lotusTeal2 = "#396289",
                    lotusTeal3 = "#4b626e",
                    lotusViolet2 = "#5b526f",
                },
            },
            overrides = function(colors)
                local ui, diag = colors.theme.ui, colors.theme.diag
                local light = ui.bg == colors.palette.lotusWhite3
                -- dim: secondary text. border: lines. label: text on a bright color
                local dim = light and "#595465" or "#938e89"
                local border = light and "#85847b" or "#6d6565"
                local label = light and "#f2ecbc" or "#0d0c0c"
                local groups = {
                    LineNr = { fg = dim, bg = ui.bg_gutter },
                    FoldColumn = { fg = dim, bg = ui.bg_gutter },
                    StatusLineNC = { fg = dim, bg = ui.bg_m3 },
                    FloatFooter = { fg = dim, bg = ui.float.bg_border },
                    LspInlayHint = { fg = dim },
                    ComplHint = { fg = dim },
                    WinSeparator = { fg = border },
                    BlinkCmpMenuBorder = { fg = light and "#537c89" or "#4981a8", bg = ui.pmenu.bg },
                    Todo = { fg = label, bg = diag.info, bold = true },
                    ["@comment.todo"] = { fg = label, bg = diag.info, bold = true },
                    ["@comment.note"] = { fg = label, bg = diag.hint, bold = true },
                    ["@comment.error"] = { fg = label, bg = diag.error, bold = true },
                    Substitute = { fg = label, bg = colors.theme.vcs.removed },
                }
                local extra = light
                        and {
                            CursorLineNr = { fg = "#43436c", bg = ui.bg_gutter, bold = true },
                            Search = { fg = "#43436c", bg = ui.bg_search },
                            CurSearch = { fg = "#43436c", bg = ui.bg_search, bold = true },
                            IncSearch = { fg = "#1f1f28", bg = "#e98a00" },
                            PmenuSel = { fg = "#1f1f28", bg = ui.pmenu.bg_sel },
                            PmenuKindSel = { fg = "#1f1f28", bg = ui.pmenu.bg_sel },
                            PmenuExtraSel = { fg = "#1f1f28", bg = ui.pmenu.bg_sel },
                            DiffAdd = { bg = "#c3d8bb" },
                            DiffDelete = { fg = "#1f1f28", bg = colors.theme.diff.delete },
                        }
                    or {
                        FloatBorder = { fg = "#5d5d79", bg = ui.float.bg_border },
                        TelescopeBorder = { fg = "#62627f", bg = ui.bg },
                        DapUIFloatBorder = { fg = "#62627f" },
                        PmenuExtraSel = { fg = "#c5c9c5", bg = ui.pmenu.bg_sel },
                        DiffDelete = { fg = "#d67b7d", bg = colors.theme.diff.delete },
                    }
                return vim.tbl_extend("force", groups, extra)
            end,
        })
        vim.cmd.colorscheme("kanagawa")
    end,
}
