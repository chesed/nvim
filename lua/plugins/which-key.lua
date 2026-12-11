return {
   "folke/which-key.nvim",
   opts = {
      preset = "classic", -- options modern, classic, helix
      delay = 150,
      spec = {
         -- Name unnamed or awkward groups
         { "<leader>a", group = "ai", icon = " " },
         { "<leader>p", group = "paste / yank", icon = "" },
         { "<leader>r", group = "references", icon = "" },

         -- Hide noisy single-action entries you already know by muscle memory
         { "<leader>L", hidden = true }, -- LazyVim Changelog
         { "<leader>K", hidden = true }, -- Keywordprg
         { "<leader>`", hidden = true }, -- Switch to Other Buffer
         { "<leader><space>", hidden = true }, -- Duplicate Find Files (already under <leader>ff)
         { "<leader>,", hidden = true }, -- Duplicate Buffers (already under <leader>fb)
      },
   },
}
