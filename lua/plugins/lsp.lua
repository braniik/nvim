return {
    "neovim/nvim-lspconfig",
    config = function()
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = { diagnostics = { globals = { "vim" } } },
            },
        })

        local servers = { "clangd", "pyright", "ruff", "lua_ls", "marksman" }
        if vim.fn.executable("asm-lsp") == 1 then
            table.insert(servers, "asm_lsp")
        end
        vim.lsp.enable(servers)

        vim.diagnostic.config({
            virtual_text = true,
            severity_sort = true,
        })
    end,
}
