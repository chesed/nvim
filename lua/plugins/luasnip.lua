return {
   "L3MON4D3/LuaSnip",
   keys = function()
      return {}
   end,
   config = function(_, opts)
      -- Load the default LazyVim setup
      require("luasnip").setup(opts)

      -- Load SnipMate-style snippets from your custom folder
      require("luasnip.loaders.from_snipmate").lazy_load({
         paths = {
            vim.fn.stdpath("config") .. "/snippets",
         },
      })
   end,
}
