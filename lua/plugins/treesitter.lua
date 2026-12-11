return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Disable LaTeX indentation (already present, keeping it)
      if type(opts.indent) == "table" then
        opts.indent.disable = opts.indent.disable or {}
        vim.list_extend(opts.indent.disable, { "latex" })
      end

      -- Disable LaTeX syntax highlighting to prevent conflict with vimTeX
      if type(opts.highlight) == "table" then
        opts.highlight.enable = opts.highlight.enable or true
        opts.highlight.disable = opts.highlight.disable or {}
        vim.list_extend(opts.highlight.disable, { "latex" })
      end

      -- Prevent the LaTeX parser from being installed at all (optional but recommended)
      if type(opts.ignore_install) == "table" then
        opts.ignore_install = opts.ignore_install or {}
        vim.list_extend(opts.ignore_install, { "latex" })
      end
    end,
  },
}
