-- Ensure Neovim handles markdown with Obsidian-friendly defaults
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true

vim.diagnostic.enable(false, { bufnr = 0 })

vim.keymap.set("n", "<leader>po", function()
   if vim.bo.filetype ~= "markdown" then
      vim.notify("Leader-po can only be run on Markdown (.md) files!", vim.log.levels.WARN)
      return
   end

   local file_path = vim.fn.expand("%:p")
   local file_dir = vim.fn.expand("%:p:h")
   local base_name = vim.fn.expand("%:t:r")

   -- Hidden build directory
   local build_dir = file_dir .. "/.mdTOtex"
   if vim.fn.isdirectory(build_dir) == 0 then
      vim.fn.mkdir(build_dir, "p")
   end

   local tmp_tex = build_dir .. "/" .. base_name .. ".tex"
   local tmp_pdf = build_dir .. "/" .. base_name .. ".pdf"
   local final_pdf = file_dir .. "/" .. base_name .. ".pdf"

   -- Absolute path resolution to prevent Pandoc system fallback
   local template = vim.fn.expand("~") .. "/texmf/tex/latex/mdnotes.tex"
   local lua_filter = vim.fn.expand("~") .. "/.config/nvim/lua_filters/outlinelist.lua"

   -- Ensure template exists before calling Pandoc
   if vim.fn.filereadable(template) == 0 then
      vim.notify("Template not found at: " .. template, vim.log.levels.ERROR)
      return
   end

   vim.notify("Compiling " .. base_name .. ".md via Pandoc + LuaLaTeX...", vim.log.levels.INFO)

   -- Pass 1: Pandoc MD -> TeX
   local p1 = vim.fn.system({
      "pandoc",
      file_path,
      "-o",
      tmp_tex,
      "--template=" .. template,
      "--lua-filter=" .. lua_filter,
      "--biblatex",
   })
   if vim.v.shell_error ~= 0 then
      vim.notify("Pandoc Error:\n" .. p1, vim.log.levels.ERROR)
      return
   end

   -- Pass 2: First LuaLaTeX run
   local p2 = vim.fn.system({
      "lualatex",
      "-interaction=nonstopmode",
      "-output-directory=" .. build_dir,
      tmp_tex,
   })
   if vim.v.shell_error ~= 0 then
      vim.notify("LuaLaTeX (Pass 1) Error:\n" .. p2, vim.log.levels.ERROR)
      return
   end

   -- Pass 3: Biber pass
   local tmp_bcf = build_dir .. "/" .. base_name
   vim.fn.system({ "biber", tmp_bcf })

   -- Pass 4: Final LuaLaTeX run
   local p4 = vim.fn.system({
      "lualatex",
      "-interaction=nonstopmode",
      "-output-directory=" .. build_dir,
      tmp_tex,
   })
   if vim.v.shell_error ~= 0 then
      vim.notify("LuaLaTeX (Pass 2) Error:\n" .. p4, vim.log.levels.ERROR)
      return
   end

   -- Pass 5: Copy final PDF to root folder
   vim.fn.system({ "cp", tmp_pdf, final_pdf })

   vim.notify("PDF generated: " .. base_name .. ".pdf", vim.log.levels.INFO)
   vim.fn.jobstart({ "zathura", final_pdf })
end, { desc = "Compile Markdown Notes to PDF via mdnotes.tex" })
