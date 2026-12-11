-- ~/.config/nvim/after/ftplugin/typst.lua

-- Buffer Local Options for Academic Writing
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.spell = true

-- Helper: Path calculations
local function get_paths()
   local file = vim.fn.expand("%:p")
   local pdf = vim.fn.expand("%:p:r") .. ".pdf"
   return file, pdf
end

-- Helper: Open Zathura viewer safely
local function open_zathura(pdf)
   vim.fn.jobstart({ "zathura", pdf }, { detach = true })
end

-- Helper: Stop any active live update-on-type autocommand
local function disable_update_on_type()
   pcall(vim.api.nvim_del_augroup_by_name, "TypstUpdateOnType")
end

-- ==============================================================================
-- 1. c : One-Shot Compile
-- ==============================================================================
vim.keymap.set("n", "<localleader>c", function()
   disable_update_on_type()

   local file, pdf = get_paths()
   vim.notify("Compiling " .. vim.fn.expand("%:t") .. "...", vim.log.levels.INFO)

   vim.fn.jobstart({ "typst", "compile", file, pdf }, {
      on_exit = function(_, exit_code)
         if exit_code == 0 then
            open_zathura(pdf)
            vim.notify("Compiled successfully: " .. vim.fn.expand("%:t:r") .. ".pdf", vim.log.levels.INFO)
         else
            vim.notify("Typst compilation failed!", vim.log.levels.ERROR)
         end
      end,
   })
end, { buffer = true, desc = "Typst: Compile once to PDF" })

-- ==============================================================================
-- 2. w : Watch & Update on Write (Manual Save / :w)
-- ==============================================================================
vim.keymap.set("n", "<localleader>w", function()
   disable_update_on_type()

   local file, pdf = get_paths()

   -- Initial single compile to create physical PDF
   vim.fn.system({ "typst", "compile", file, pdf })

   -- Spawn typst watch daemon targeting PDF on disk
   vim.fn.jobstart({ "typst", "watch", file, pdf }, { detach = true })

   open_zathura(pdf)
   vim.notify("Typst Watch active (Updates in Zathura on :w)", vim.log.levels.INFO)
end, { buffer = true, desc = "Typst: Watch & Update on Write" })

-- ==============================================================================
-- 3. l : Watch & Update on Type (Live Continuous)
-- ==============================================================================
vim.keymap.set("n", "<localleader>l", function()
   local file, pdf = get_paths()

   -- Initial single compile to create physical PDF
   vim.fn.system({ "typst", "compile", file, pdf })

   -- Spawn typst watch daemon targeting PDF on disk
   vim.fn.jobstart({ "typst", "watch", file, pdf }, { detach = true })

   -- Auto-save on edits for continuous live preview
   local group = vim.api.nvim_create_augroup("TypstUpdateOnType", { clear = true })
   vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
      group = group,
      buffer = vim.api.nvim_get_current_buf(),
      callback = function()
         vim.cmd("silent! write")
      end,
   })

   open_zathura(pdf)
   vim.notify("Typst Live Watch active (Updates in Zathura on type)", vim.log.levels.INFO)
end, { buffer = true, desc = "Typst: Watch & Update on Type" })
