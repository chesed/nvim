-- render-markdown.nvim
--
-- Markdown-in-LaTeX injection lives in a SEPARATE file, NOT here:
--   ~/.config/nvim/after/queries/latex/injections.scm
-- That file is loaded by nvim at startup (runtimepath) — BEFORE any buffer
-- opens — so the injection query is present when the latex Tree-sitter tree is
-- first built. Defining the injection here (in the lazy-loaded plugin config)
-- is racy: it only registers when a tex buffer opens, which can be AFTER the
-- tree already exists, so the markdown silently fails to render.
--
-- To render a LaTeX environment as markdown (mdnotes, markdown, notes, ...),
-- edit the #any-of? list in that .scm file. Everything else (scripture,
-- description, tabular, ...) stays plain LaTeX.

return {
   {
      "MeanderingProgrammer/render-markdown.nvim",
      dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
      ft = { "markdown", "tex", "plaintex" },
      ---@module 'render-markdown'
      ---@type render.md.UserConfig
      opts = {
         file_types = { "markdown", "tex", "plaintex" },
         heading = {
            enabled = true,
            -- Additional modes to render headings.
            render_modes = false,
            -- Turn on / off atx heading rendering.
            atx = true,
            -- Turn on / off setext heading rendering.
            setext = true,
            -- Turn on / off sign column related rendering.
            sign = true,
            -- Replaces '#+' of 'atx_h._marker'.
            icons = { "   ", "   ", "   ", "   ", "   ", "   " },
            -- Determines how icons fill the available space.
            position = "overlay",
            -- Added to the sign column if enabled.
            signs = { "   " },
            -- Width of the heading background.
            width = "full",
            -- Amount of margin to add to the left of headings.
            left_margin = 0,
            -- Amount of padding to add to the left of headings.
            left_pad = 0,
            -- Amount of padding to add to the right of headings when width is 'block'.
            right_pad = 0,
            -- Minimum width to use for headings when width is 'block'.
            min_width = 0,
            -- Determines if a border is added above and below headings.
            border = false,
            -- Always use virtual lines for heading borders instead of attempting to use empty lines.
            border_virtual = false,
            -- Highlight the start of the border using the foreground highlight.
            border_prefix = false,
            -- Used above heading for border.
            above = "▄",
            -- Used below heading for border.
            below = "▀",
            -- Show underline under setext headings.
            show_underline = false,
            -- Highlight for the heading icon and extends through the entire line.
            backgrounds = {
               "RenderMarkdownH1Bg",
               "RenderMarkdownH2Bg",
               "RenderMarkdownH3Bg",
               "RenderMarkdownH4Bg",
               "RenderMarkdownH5Bg",
               "RenderMarkdownH6Bg",
            },
            -- Highlight for the heading and sign icons.
            foregrounds = {
               "RenderMarkdownH1",
               "RenderMarkdownH2",
               "RenderMarkdownH3",
               "RenderMarkdownH4",
               "RenderMarkdownH5",
               "RenderMarkdownH6",
            },
            custom = {},
         },
      },
      config = function(_, opts)
         require("render-markdown").setup(opts)
         -- Start the latex Tree-sitter parser on tex buffers even when VimTeX
         -- handles syntax highlighting (VimTeX backs off once Treesitter is
         -- active, which is what we want).
         vim.api.nvim_create_autocmd("FileType", {
            pattern = { "tex", "plaintex" },
            callback = function(args)
               pcall(vim.treesitter.start, args.buf, "latex")
               -- Keep VimTeX's regex syntax highlighting active alongside Tree-sitter,
               -- otherwise VimTeX warns that its syntax-dependent features are off.
               -- See :help vimtex-faq-treesitter
               vim.bo[args.buf].syntax = "ON"
            end,
         })
      end,
   },
   {
      "nvim-treesitter/nvim-treesitter",
      opts = function(_, opts)
         opts.ensure_installed = opts.ensure_installed or {}
         vim.list_extend(opts.ensure_installed, {
            "latex",
            "markdown",
            "markdown_inline",
         })
      end,
   },
}
