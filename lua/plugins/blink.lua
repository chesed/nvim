return {
  "saghen/blink.cmp",
  dependencies = {
    "saghen/blink.compat",
    "micangl/cmp-vimtex",
  },
  opts = {
    keymap = {
      preset = "default",
      ["<S-CR>"] = { "select_and_accept", "fallback" },
    },
    completion = {
      ghost_text = {
        enabled = false,
      },
    },
    sources = {
      compat = { "vimtex" },
      default = { "lsp", "path", "snippets", "buffer", "vimtex" },
    },
  },
}
