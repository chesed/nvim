-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- lua/config/keymaps.lua

------------------------
--   remove DEFAULTS  --
------------------------
vim.keymap.del("n", "<leader>cs") --unmap outline
-- ~/.config/nvim/lua/config/keymaps.lua
--
----------------------
--   New KEYMAPS    --
----------------------
--
vim.keymap.set("n", "<leader>fz", function()
   require("telescope").load_extension("bibtex")
   require("telescope").extensions.bibtex.bibtex()
end, { desc = "Find Citation (Zotero, BibTeX)" })

---- MOVEMENT ----
vim.keymap.set({ "n", "x" }, "<Down>", "jzz", { desc = "Next Line" })
vim.keymap.set({ "n", "x" }, "<Up>", "kzz", { desc = "Previous Line" })

---- VISUALS ----
-- Toggle showbreak between " " and ""
vim.keymap.set("n", "<leader>uk", function()
   if vim.opt.showbreak:get() == "" then
      vim.opt.showbreak = " "
      print("showbreak: enabled (' ')")
   else
      vim.opt.showbreak = ""
      print("showbreak: disabled")
   end
end, { desc = "Toggle showbreak" })

-- Toggle Light / Dark background
vim.keymap.set("n", "<leader>uB", function()
   if vim.o.background == "dark" then
      vim.o.background = "light"
   else
      vim.o.background = "dark"
   end
end, { desc = "Toggle light/dark" })

------- Bible References ----
---local opts = { silent = true }
---vim.keymap.set(
---   { "n", "i" },
---   "<C-b>h",
---   "<cmd>BibleHover<cr>",
---   vim.tbl_extend("force", opts, { desc = "View reference" })
---)
---vim.keymap.set(
---   { "n", "i" },
---   "<C-b>p",
---   "<cmd>BiblePick<cr>",
---   vim.tbl_extend("force", opts, { desc = "Picker for bible references" })
---)
-- Hugo blog keymaps moved to lua/user/hugo.lua (2026-11-17):
--   <leader>fsn / fsl / fsr  global
--   <localleader>t / p / s / b  site-local
