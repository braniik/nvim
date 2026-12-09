return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    completions = { lsp = { enabled = true } },
    render_modes = { "n", "c" },
    latex = { enabled = false },
  },
}
