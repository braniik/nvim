return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>F",
			function()
				require("conform").format({ async = true })
			end,
			mode = { "n", "v" },
			desc = "Format buffer/selection",
		},
	},
	opts = {
		-- Goal: byte-identical output to JetBrains IDEs.
		formatters_by_ft = {
			c = { "clang_format" },
			cpp = { "clang_format" },
			objc = { "clang_format" },

			kotlin = { lsp_format = "prefer" },

			java = { lsp_format = "prefer" },

			javascript = { "prettierd", "prettier", stop_after_first = true },
			javascriptreact = { "prettierd", "prettier", stop_after_first = true },
			typescript = { "prettierd", "prettier", stop_after_first = true },
			typescriptreact = { "prettierd", "prettier", stop_after_first = true },
			json = { "prettierd", "prettier", stop_after_first = true },
			jsonc = { "prettierd", "prettier", stop_after_first = true },
			yaml = { "prettierd", "prettier", stop_after_first = true },
			html = { "prettierd", "prettier", stop_after_first = true },
			css = { "prettierd", "prettier", stop_after_first = true },
			markdown = { "prettierd", "prettier", stop_after_first = true },

			python = { "ruff_organize_imports", "ruff_format" },

			lua = { "stylua" },
			sh = { "shfmt" },
			bash = { "shfmt" },
		},

		default_format_opts = { lsp_format = "fallback" },

		format_on_save = function(bufnr)
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return
			end
			local path = vim.api.nvim_buf_get_name(bufnr)
			if path:find("/node_modules/") or path:find("/build/") then
				return
			end
			return { timeout_ms = 1500, lsp_format = "fallback" }
		end,

		formatters = {
			shfmt = { prepend_args = { "-i", "4", "-ci" } },
		},
	},
	config = function(_, opts)
		require("conform").setup(opts)

		-- :FormatToggle      this buffer
		-- :FormatToggle!     globally
		vim.api.nvim_create_user_command("FormatToggle", function(args)
			if args.bang then
				vim.g.disable_autoformat = not vim.g.disable_autoformat
				vim.notify("autoformat globally " .. (vim.g.disable_autoformat and "off" or "on"))
			else
				vim.b.disable_autoformat = not vim.b.disable_autoformat
				vim.notify("autoformat for this buffer " .. (vim.b.disable_autoformat and "off" or "on"))
			end
		end, { bang = true, desc = "Toggle format-on-save" })

		vim.api.nvim_create_autocmd("BufWritePre", {
			pattern = { "*.asm", "*.s", "*.S", "*.inc", "*.nasm" },
			callback = function()
				if vim.g.disable_autoformat or vim.b.disable_autoformat then
					return
				end
				local view = vim.fn.winsaveview()
				vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
				vim.fn.winrestview(view)
			end,
		})
	end,
}
