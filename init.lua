-- ui2 is experimental and may not exist on every Neovim release.
local ok, ui2 = pcall(require, "vim._core.ui2")
if ok then
    ui2.enable({})
end

require("config.lazy")
