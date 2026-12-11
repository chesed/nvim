return {
   "chesed/bible_ref.nvim",
   dir = "/home/tommy/Nephos/Code/neovim/bible_ref.nvim",
   dependencies = { "ibhagwan/fzf-lua" },
   dev = true,
   config = function()
      require("bible_ref").setup({
         default_version = "ESV",
      })
   end,
}
