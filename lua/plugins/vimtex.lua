return {
   "lervag/vimtex",
   lazy = false, -- VimTeX handles lazy loading internally
   dependencies = { "L3MON4D3/LuaSnip" },
   init = function()
      -- Viewer settings
      if vim.fn.has("win32") == 1 then
         vim.g.vimtex_view_general_viewer = "SumatraPDF.exe"
         vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"
      else
         vim.g.vimtex_view_method = "zathura"
      end

      -- Indentation settings
      vim.g.vimtex_format_enabled = 1
      vim.g.vimtex_indent_enabled = 1
      vim.g.tex_indent_items = 1
      vim.g.tex_indent_brace = 1
      vim.g.vimtex_indent_bib_block = 1
      vim.g.vimtex_indent_lists = {}

      -- ToC Settings
      vim.g.vimtex_toc_config = {
         name = "Table of Contents",
         layers = { "content" },
         fold_enable = 1,
         indent_disable = 0,
         indent_levels = 1,
         todo_sorted = 0,
      }

      -- Suppression settings
      vim.g.vimtex_quickfix_mode = 1 -- Suppress quickfix on save/build
      vim.g.vimtex_log_ignore = { -- Suppress specific log messages
         "Underfull",
         "Overfull",
         "specifier changed to",
         "Token not allowed in a PDF string",
      }

      -- Mappings, Completion & Quotes
      vim.g.vimtex_mappings_enabled = 1 -- Enable default VimTeX mappings
      vim.g.vimtex_complete_enabled = 1
      -- vim.g.vimtex_mappings_prefix = "<localleader>"
      -- vim.g.vimtex_complete_labels = { %provided by texlab (according to qwen)
      --    enabled = 1,
      --    class = "vimtex",
      -- }
      vim.g.vimtex_quotes_enabled = 0
      vim.g.vimtex_imaps_snippet_engine = "luasnip"

      -- Spell checking & custom commands
      vim.g.vimtex_grammar_vlty = { lt_command = "languagetool" }
      vim.opt.spelllang = "en_us"
      vim.g.vimtex_syntax_nospell_comments = 1
      vim.g.vimtex_syntax_custom_cmds = {
         { name = "el", argspell = 0, conceal = 1 },
         { name = "he", argspell = 0, conceal = 1 },
         { name = "autocite", argspell = 0 },
         {
            name = "bref",
            cmdre = [[bref\*?]],
            mathmode = 0,
            argstyle = "normal",
            conceal = 1,
         },
      }

      -- Compiler (latexmk) settings
      vim.g.vimtex_compiler_latexmk = {
         out_dir = "build",
         aux_dir = function(file_info)
            local home = os.getenv("HOME")
            local project_name = vim.fs.basename(file_info.root)
            return home .. "/.cache/latex_aux/" .. project_name
         end,
         options = {
            "-lualatex",
            "-shell-escape",
            -- "-verbose",
            "-file-line-error",
            "-synctex=1",
            "-interaction=nonstopmode",
         },
      }
      vim.g.vimtex_quickfix_open_on_warning = 0

      -- Folding settings
      vim.g.vimtex_fold_enabled = 1
      vim.opt.foldminlines = 1
      vim.g.vimtex_fold_types = {
         { preamble = { enabled = 0 } },
         {
            sections = {
               parse_levels = 0,
               sections = {
                  "%(add)?part",
                  "%(chapter|addchap)",
                  "%(section|addsec)",
                  "subsection",
                  "subsubsection",
               },
               parts = {
                  "appendix",
                  "frontmatter",
                  "mainmatter",
                  "backmatter",
               },
            },
         },
      }
   end,

   config = function()
      local function get_compiled_pdf()
         local vt = vim.b.vimtex
         if not vt then
            vim.notify("VimTeX is not active in this buffer.", vim.log.levels.WARN)
            return nil
         end

         local pdf = type(vt.out) == "string" and vt.out ~= "" and vt.out or (vt.root .. "/build/" .. vt.name .. ".pdf")

         if vim.fn.filereadable(pdf) == 0 then
            vim.notify("No compiled PDF found at: " .. pdf, vim.log.levels.WARN)
            return nil
         end

         return vim.fn.fnamemodify(pdf, ":p")
      end

      local function open_in_okular()
         local pdf = get_compiled_pdf()
         if not pdf then
            return
         end
         local tex = vim.fn.expand("%:p")
         local line = vim.fn.line(".")
         vim.fn.jobstart({ "okular", "--unique", string.format("%s#src:%d %s", pdf, line, tex) }, { detach = true })
      end

      local function open_in_firefox()
         local pdf = get_compiled_pdf()
         if not pdf then
            return
         end
         vim.fn.jobstart({ "firefox", pdf }, { detach = true })
      end

      vim.api.nvim_create_autocmd("FileType", {
         pattern = "tex",
         callback = function(ev)
            vim.keymap.set("n", "<localleader>O", open_in_okular, {
               buffer = ev.buf,
               silent = true,
               desc = "VimTeX: View in Okular",
            })

            vim.keymap.set("n", "<localleader>F", open_in_firefox, {
               buffer = ev.buf,
               silent = true,
               desc = "VimTeX: View in Firefox",
            })
         end,
      })
   end,
}
