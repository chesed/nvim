return {
   "latex-to-markdown", -- currently just a local plugin
   virtual = true,
   config = function()
      vim.keymap.set("v", "<leader>pm", function()
         -- Force exit visual mode to update markers
         vim.cmd("normal! \27")

         -- Fetch visual selection marker arrays
         local start_pos = vim.fn.getpos("'<")
         local end_pos = vim.fn.getpos("'>")

         -- Correctly extract line [2] and column [3] values
         local start_line = start_pos[2]
         local start_col = start_pos[3]
         local end_line = end_pos[2]
         local end_col = end_pos[3]

         -- Fetch text from buffer using raw line numbers
         local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
         if #lines == 0 then
            return
         end

         -- Safely trim character-wise selections without erasing text
         if vim.fn.visualmode() == "v" then
            if #lines == 1 then
               lines[1] = string.sub(lines[1], start_col, end_col)
            else
               lines[1] = string.sub(lines[1], start_col)
               lines[#lines] = string.sub(lines[#lines], 1, end_col)
            end
         end

         local latex_text = table.concat(lines, "\n")

         -- Stop if the selected string resolved to nothing
         if #vim.trim(latex_text) == 0 then
            vim.notify("Selection is empty!", vim.log.levels.WARN)
            return
         end

         local home_dir = os.getenv("HOME")
         local bib_file = home_dir .. "/texmf/bibtex/bib/Zotero.bib"
         local has_bib = vim.fn.filereadable(bib_file) == 1

         local pandoc_args = { "-f", "latex", "-t", "markdown-citations" }
         if has_bib then
            table.insert(pandoc_args, "--citeproc")
            table.insert(pandoc_args, "--bibliography=" .. bib_file)
         end

         -- Run Pandoc with valid text strings
         local job = vim.system({ "pandoc", unpack(pandoc_args) }, { stdin = latex_text, text = true }):wait()

         if job.code == 0 and job.stdout then
            vim.fn.setreg("+", job.stdout)
            vim.notify("Copied MD with resolved citations!", vim.log.levels.INFO)
         else
            -- Fallback: Strip keys if the global database remains broken
            local fallback_text = latex_text:gsub("\\cite%{(.-)%}", "[%1]")

            local clean_job = vim.system(
               { "pandoc", "-f", "latex", "-t", "markdown" },
               { stdin = fallback_text, text = true }
            )
               :wait()

            if clean_job.code == 0 and clean_job.stdout then
               vim.fn.setreg("+", clean_job.stdout)
               vim.notify("Bib file syntax error. Copied MD with fallback citation tags.", vim.log.levels.WARN)
            else
               vim.notify("Pandoc completely failed: " .. (clean_job.stderr or ""), vim.log.levels.ERROR)
            end
         end
      end, { silent = true, desc = "Convert LaTeX and resolve bib data to MD clipboard" })
   end,
}
