return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = { -- opts is automatically used when LazyVim loads the plugin
      flavour = "mocha",
      transparent_background = true,
      float = {
        transparent = false, -- enable transparent floating windows
        solid = false, -- use solid styling for floating windows, see |winborder|
      },

      -- Integrations
      auto_integrations = true,
      integrations = {
        blink_cmp = true,
        gitsigns = true,
        mini = true,
        snacks = true,
        treesitter = true,
        which_key = true,
      },
    },
  },
  {
    -- Enable the plugin
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin",
    },
  },
}
