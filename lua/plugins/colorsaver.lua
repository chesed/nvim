return {
   {
      -- tell LazyVim to stop messing with colorschemes
      --{ "catppuccin/nvim", name = "catppuccin", enabled = false },
      --{ "folke/tokyonight.nvim", enabled = false },
      {
         "LazyVim/LazyVim",
         opts = {
            colorscheme = "default", -- just some random built-in scheme
         },
      }, -- load/save our last used colorscheme automatically
      {
         "https://git.sr.ht/~swaits/colorsaver.nvim",
         event = "VimEnter",
         opts = {},
         dependencies = {
            -- load colorschemes as a dependency of colorsaver
            { "neanias/everforest-nvim" },
            { "AlexvZyl/nordic.nvim" },
            { "EdenEast/nightfox.nvim" },
            { "Shatur/neovim-ayu" },
            { "rebelot/kanagawa.nvim" },
            { "f4z3r/gruvbox-material.nvim" },
            { "rose-pine/neovim" },
            { "letorbi/vim-colors-modern-borland" },
            { "cmoscofian/nibble-vim" },
            { "caglartoklu/borlandp.vim" },
            { "ronisbr/nano-theme.nvim" },
            { "kadekillary/skull-vim" },
            { "karoliskoncevicius/sacredforest-vim" },
            { "shaunsingh/nord.nvim" },
            {
               "zenbones-theme/zenbones.nvim",
               -- Optionally install Lush. Allows for more configuration or extending the colorscheme
               -- If you don't want to install lush, make sure to set g:zenbones_compat = 1
               -- In Vim, compat mode is turned on as Lush only works in Neovim.
               dependencies = "rktjmp/lush.nvim",
               lazy = false,
               priority = 1000,
               -- you can set set configuration options here
               -- config = function()
               --     vim.g.zenbones_darken_comments = 45
               --     vim.cmd.colorscheme('zenbones')
               -- end
            },
         },
      },
   },
}
