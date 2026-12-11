return {
   "chesed/latex-words-since.nvim",
   name = "latex-words-since",
   ft = "tex",
   config = function(_, opts)
      -- Just load the plugin and let it handle everything natively
      require("latex-words-since").setup(opts)
   end,
}
