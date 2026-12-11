-- Remap VimTeX's command creation from F7 to <leader>sc (Surround Command)
vim.keymap.set(
   { "n", "x" },
   "<leader>csc",
   "<Plug>(vimtex-cmd-create)",
   { buffer = true, desc = "VimTeX: Wrap with command" }
)

vim.opt_local.wrap = true
vim.opt_local.spell = true
vim.b.autoformat = false -- disable texlab-based format-on-save

local ok, ls = pcall(require, "luasnip")
if not ok then
   return
end

-- Define the triggers and their SnipMate-formatted strings
local qcksnips = {
   { key = "<C-b>", snip = "\\textbf{$1}$0" },
   { key = "<C-e>", snip = "\\textit{$1}$0" },
   { key = "<C-u>", snip = "\\underline{$1}$0" },
   { key = "<C-k>", snip = "\\textsc{$1}$0" },
   { key = "<C-S-i>", snip = "\\item$0" },
}

for _, map in ipairs(qcksnips) do
   vim.keymap.set("i", map.key, function()
      ls.lsp_expand(map.snip)
   end, { buffer = true, desc = "LuaSnip: Instant " .. map.key })
end

-- ==============================================================================
-- Special Keymaps for Specific Actions
-- ==============================================================================

-- Press <leader>rb inside any () to instantly wrap the contents in \bref{}
vim.keymap.set("n", "<leader>rb", function()
   local current_pos = vim.api.nvim_win_get_cursor(0)

   -- Use a pcall (protected call) in case the cursor isn't inside parentheses
   local success = pcall(function()
      -- Feed the keys: visual inner parenthesis, then trigger VimTeX command creation
      vim.cmd("normal! vi(")
      -- We use nvim_feedkeys to interactively pass 'bref' to the VimTeX prompt
      vim.api.nvim_feedkeys(
         vim.api.nvim_replace_termcodes("<Plug>(vimtex-cmd-create)bref<CR>", true, false, true),
         "m",
         true
      )
   end)

   if not success then
      print("No parentheses found around cursor!")
   end
end, { desc = "LaTeX: Wrap inside () with \\bref{}" })

-- In Visual mode: press <leader>rb to wrap selection with \bref{}
vim.keymap.set("x", "<leader>rb", function()
   -- Feeds the VimTeX create command shortcut, types 'bref', and hits Enter (<CR>)
   vim.api.nvim_feedkeys(
      vim.api.nvim_replace_termcodes("<Plug>(vimtex-cmd-create)bref<CR>", true, false, true),
      "m",
      true
   )
end, { desc = "LaTeX: Wrap selection with \\bref{}" })

-- auto-insert brefs
local function insert_bref_braces()
   local left = vim.api.nvim_replace_termcodes("<Left>", true, false, true)
   vim.api.nvim_feedkeys("\\bref{}" .. left, "n", false)
end
-- Insert mode: drops straight into \bref{|} in Insert mode
vim.keymap.set("i", "<C-g>b", insert_bref_braces, { desc = "Insert \\bref{} (insert mode)" })
-- Normal mode: enters Insert mode, inserts \bref{}, and leaves cursor between {}
vim.keymap.set("n", "<C-g>b", function()
   vim.cmd("startinsert")
   vim.schedule(insert_bref_braces)
end, { desc = "Insert \\bref{} (normal mode)" })
-- Note: \bref syntax conceal is configured in lua/plugins/vimtex.lua alongside other custom commands.
