return {
   {
      "nvim-telescope/telescope-bibtex.nvim",
      dependencies = {
         "nvim-telescope/telescope.nvim",
         "nvim-lua/plenary.nvim",
      },
      ft = { "markdown", "tex", "pandoc", "typst" },
      config = function()
         local telescope = require("telescope")

         telescope.setup({
            extensions = {
               bibtex = {
                  -- Points to zotero.bib inside your local texmf directory tree
                  global_files = { vim.fn.expand("~/texmf/bibtex/bib/Zotero.bib") },
                  format = "pandoc",
                  search_keys = { "author", "year", "title", "citekey" },
                  citation_format = "@%s",
                  context = true,
                  context_fallback = true,
               },
            },
         })

         telescope.load_extension("bibtex")
      end,
      keys = {
         {
            "<C-z>",
            function()
               require("telescope").extensions.bibtex.bibtex()
            end,
            desc = "Insert BibTeX Citation (@citekey)",
            mode = { "n", "i" },
         },
      },
   },
   {
      "jalvesaq/zotcite",
      dependencies = {
         "nvim-treesitter/nvim-treesitter",
         "nvim-telescope/telescope.nvim",
      },
      config = function()
         require("zotcite").setup({
            key_type = "better-bibtex",
            open_in_zotero = true,

            vim.keymap.set("n", "<leader>rz", "<cmd>Zseek<CR>", { desc = "Zotero: All References" }),

            -- Search the entire Zotero database for the word or string at cursor
            vim.keymap.set({ "n", "x" }, "<leader>rZ", function()
               local query
               local mode = vim.fn.mode()

               if mode:find("[vV\22]") then
                  -- Grab the active visual selection cleanly without overwriting your clipboard/registers
                  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
                  query = table.concat(lines, " ")
                  -- Exit visual mode cleanly
                  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
               else
                  -- Grab the whitespace-delimited WORD under the cursor
                  query = vim.fn.expand("<cWORD>")
               end

               if query ~= "" then
                  vim.cmd("Zseek " .. query)
               end
            end, { desc = "Zotero: Search on selection" }),

            -- Open reference attachment:
            vim.keymap.set("n", "<leader>ro", "<Plug>ZOpenAttachment", { desc = "Zotero: Open Attachment" }),

            -- See basic information on the reference of a citation key:
            vim.keymap.set("n", "<leader>ri", "<Plug>ZCitationInfo", { desc = "Zotero: Citation Info" }),

            -- See how the reference of a citation key is stored by Zotcite:
            vim.keymap.set("n", "<leader>rI", "<Plug>ZCitationCompleteInfo", { desc = "Zotero: Not sure" }),

            -- Extract the abstract into the current buffer from the citation under cursor:
            vim.keymap.set("n", "<leader>ra", "<Plug>ZExtractAbstract", { desc = "Zotero: Extract Abstract" }),

            -- Select annotation picker
            vim.keymap.set("n", "<leader>ra", "<cmd>Zselectannotations<CR>", { desc = "Zotero: Select Annotations" }),

            -- Select annotations (search on word at cursor)
            vim.keymap.set("n", "<leader>rA", function()
               local word = vim.fn.expand("<cword>")
               vim.cmd("Zselectannotations " .. word)
            end, { desc = "Zotero: Annotations from Citation at cursor" }),

            -- Add all annotations from a document
            vim.keymap.set("n", "<leader>rh", "<Plug>Zannotations", { desc = "Zotero: Insert all Annotations" }),

            -- Insert citation key:
            vim.keymap.set("i", "<leader>r]", "<Plug>ZCite"),

            -- View the (pdf or html) document generated from the
            -- current (Markdown, Rmd, or Quarto) document:
            vim.keymap.set("n", "<Leader>rV", "<Plug>ZViewDocument"),
         })
      end,
   },
}
