---@module "neominimap.config.meta"
return {
   "Isrothy/neominimap.nvim",
   version = "v3.x.x",
   lazy = false, -- NOTE: NO NEED to Lazy load
   keys = {
      -- Global Minimap Controls
      { "<leader>umt", "<cmd>Neominimap Toggle<cr>", desc = "Toggle global minimap" },
      { "<leader>umo", "<cmd>Neominimap Enable<cr>", desc = "Enable global minimap" },
      { "<leader>umc", "<cmd>Neominimap Disable<cr>", desc = "Disable global minimap" },
      { "<leader>umr", "<cmd>Neominimap Refresh<cr>", desc = "Refresh global minimap" },

      -- Focus Controls
      { "<leader>umf", "<cmd>Neominimap ToggleFocus<cr>", desc = "Switch focus on minimap" },
   },
   init = function()
      ---@type Neominimap.UserConfig
      vim.g.neominimap = {
         auto_enable = false,
         layout = "split", -- Reserves a dedicated column so wrapped text never overlaps
         split = {
            minimap_width = 10, -- Narrower than the default 20 (adjust to 8-12 as preferred)
            fix_width = true, -- Prevents window resizing commands from widening the minimap
         },
         click = {
            enabled = true, -- Click anywhere on the minimap to jump there
            auto_switch_focus = false, -- Keeps your cursor in your main document after clicking
         },
      }
   end,
}
