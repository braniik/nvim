return {
	"ibhagwan/fzf-lua",
	keys = {
		{ "<leader>f", "<cmd>FzfLua files<cr>" },
		{ "<leader>g", "<cmd>FzfLua live_grep<cr>" },
		{ "<leader>b", "<cmd>FzfLua buffers<cr>" },
		{ "<leader>h", "<cmd>FzfLua helptags<cr>" },
		{ "<leader>r", "<cmd>FzfLua resume<cr>" },
		{ "gd", "<cmd>FzfLua lsp_definitions<cr>" },
		{ "grr", "<cmd>FzfLua lsp_references<cr>" },
		{ "gri", "<cmd>FzfLua lsp_implementations<cr>" },
		{ "gra", "<cmd>FzfLua lsp_code_actions<cr>" },
		{ "<leader>s", "<cmd>FzfLua lsp_document_symbols<cr>" },
		{ "<leader>S", "<cmd>FzfLua lsp_live_workspace_symbols<cr>" },
		{ "<leader>x", "<cmd>FzfLua diagnostics_workspace<cr>" },
	},
	opts = {
		winopts = { preview = { layout = "vertical" } },
	},
}
