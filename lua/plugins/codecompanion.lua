return {
   "olimorris/codecompanion.nvim",
   dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp", -- Optional: for autocomplete tags inside chat
   },
   config = function()
      require("codecompanion").setup({
         strategies = {
            chat = {
               adapter = "lmstudio",
               keymaps = {
                  send = { modes = { n = "<CR>", i = "<C-CR>" } },
                  close = { modes = { n = "q" } },
               },
            },
            inline = { adapter = "lmstudio" },
         },
         adapters = {
            http = {
               lmstudio = function()
                  return require("codecompanion.adapters").extend("openai_compatible", {
                     env = {
                        url = "http://localhost:1234",
                        api_key = "lm-studio",
                        chat_url = "/v1/chat/completions",
                        models_endpoint = "/v1/models",
                     },
                  })
               end,
            },
         },
      })
      -- Map convenient shortcuts to toggle the companion window
      vim.keymap.set(
         { "n", "v" },
         "<leader>aC",
         "<cmd>CodeCompanionChat Toggle<cr>",
         { desc = "Toggle Academic AI Chat" }
      )
      vim.keymap.set({ "n", "v" }, "<leader>ae", "<cmd>CodeCompanion<cr>", { desc = "Inline Code Edit" })
   end,
}
