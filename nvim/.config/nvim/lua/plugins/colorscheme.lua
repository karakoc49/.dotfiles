-- Renk şeması sistem temasını izler (~/.config/theme/current/nvim).
-- theme-switch çalışınca açık nvim'lere SIGUSR1 gider ve şema anında değişir.
local theme_file = vim.fn.expand("~/.config/theme/current/nvim")

local function current_scheme()
    local f = io.open(theme_file, "r")
    if not f then
        return "rose-pine"
    end
    local name = vim.trim(f:read("*l") or "")
    f:close()
    return name ~= "" and name or "rose-pine"
end

function ColorMyPencils(color)
    color = color or current_scheme()
    pcall(vim.cmd.colorscheme, color)

    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
end

return {
    {
        "rose-pine/neovim",
        name = "rose-pine",
        lazy = false,
        priority = 1000,
        config = function()
            require("rose-pine").setup({
                disable_background = true,
                disable_float_background = true,
            })

            ColorMyPencils()

            vim.api.nvim_create_autocmd("Signal", {
                pattern = "SIGUSR1",
                callback = function()
                    ColorMyPencils()
                end,
            })
        end,
    },
    {
        "ellisonleao/gruvbox.nvim",
        lazy = false,
        priority = 1000,
        opts = { transparent_mode = true },
    },
}
