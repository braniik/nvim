return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
        require("nvim-treesitter").install({
            "c", "cpp", "asm", "python", "lua", "bash",
            "java", "kotlin", "javascript", "typescript",
            "markdown", "markdown_inline",
            "json", "toml", "yaml", "vimdoc",
        })
        vim.api.nvim_create_autocmd("FileType", {
            callback = function(ev)
                pcall(vim.treesitter.start, ev.buf)
            end,
        })
    end,
}
