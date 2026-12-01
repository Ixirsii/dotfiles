return {
    {
        "catppuccin/nvim",

        name = "catppuccin",
        lazy = false,
        priority = 1000,

        opts = {
            custom_highlights = function(colors)
                return {
                    StatuslineMantle = { fg = colors.text, bg = colors.crust },
                }
            end,
        },
    },
    {
        "folke/tokyonight.nvim",

        lazy = true,
        priority = 1000,

        opts = {},
    },
}
