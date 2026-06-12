return {
    "ibhagwan/fzf-lua",
    keys = {
        { "<leader>f", "<cmd>FzfLua files<cr>" },
        { "<leader>g", "<cmd>FzfLua live_grep<cr>" },
        { "<leader>b", "<cmd>FzfLua buffers<cr>" },
        { "<leader>h", "<cmd>FzfLua helptags<cr>" },
        { "gd", "<cmd>FzfLua lsp_definitions<cr>" },
        { "grr", "<cmd>FzfLua lsp_references<cr>" },
        { "<leader>s", "<cmd>FzfLua lsp_document_symbols<cr>" },
    },
    opts = {},
}
