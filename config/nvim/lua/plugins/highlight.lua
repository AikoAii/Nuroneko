return {
  {
    "catppuccin/nvim",
    opts = function(_, opts)
      opts.custom_highlights = function()
        return {
          Normal = {
            fg = "#f5e0dc",
          },

          LineNr = {
            fg = "#cdd6f4",
          },

          CursorLineNr = {
            fg = "#f5c2e7",
            bold = true,
          },

          CursorLine = {
            bg = "#313244",
          },

          SignColumn = {
            bg = "NONE",
          },

          CursorLineSign = {
            bg = "#313244",
          },

          Comment = {
            fg = "#a6adc8",
            italic = true,
          },
        }
      end
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin",
    },
  },

  {
    "folke/snacks.nvim",
    opts = {},
  },
}
