return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    completions = { lsp = { enabled = true } }, -- feeds blink.cmp
    render_modes = { "n", "c" },
  },
}
