local prettier = { "prettierd", "prettier", stop_after_first = true }

local function should_format(bufnr)
	if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
		return false
	end
	local path = vim.api.nvim_buf_get_name(bufnr)
	return not (path:find("/node_modules/") or path:find("/build/"))
end

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre", "InsertLeave" },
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
		formatters_by_ft = {
			c = { "clang_format" },
			cpp = { "clang_format" },
			objc = { "clang_format" },
			kotlin = { "ktlint", lsp_format = "fallback" },
			java = { lsp_format = "prefer" },
			javascript = prettier,
			javascriptreact = prettier,
			typescript = prettier,
			typescriptreact = prettier,
			json = prettier,
			jsonc = prettier,
			yaml = prettier,
			html = prettier,
			css = prettier,
			scss = prettier,
			markdown = prettier,
			toml = { "taplo" },
			python = { "ruff_organize_imports", "ruff_format" },
			lua = { "stylua" },
			sh = { "shfmt" },
			bash = { "shfmt" },
		},

		default_format_opts = { lsp_format = "fallback" },

		format_on_save = function(bufnr)
			if should_format(bufnr) then
				local slow = vim.bo[bufnr].filetype == "kotlin"
				return { timeout_ms = slow and 4000 or 1500, lsp_format = "fallback" }
			end
		end,

		formatters = {
			ktlint = { append_args = { "--stdin-path", "$FILENAME" } },
		},
	},
	config = function(_, opts)
		local conform = require("conform")
		conform.setup(opts)

		vim.api.nvim_create_user_command("FormatToggle", function(args)
			if args.bang then
				vim.g.disable_autoformat = not vim.g.disable_autoformat
				vim.notify("autoformat globally " .. (vim.g.disable_autoformat and "off" or "on"))
			else
				vim.b.disable_autoformat = not vim.b.disable_autoformat
				vim.notify("autoformat for this buffer " .. (vim.b.disable_autoformat and "off" or "on"))
			end
		end, { bang = true, desc = "Toggle autoformat (insert-leave and save)" })

		vim.api.nvim_create_autocmd("InsertLeave", {
			group = vim.api.nvim_create_augroup("conform_live", { clear = true }),
			callback = function(ev)
				local bo = vim.bo[ev.buf]
				if bo.buftype ~= "" or not bo.modified or not bo.modifiable then
					return
				end
				if should_format(ev.buf) then
					conform.format({ bufnr = ev.buf, async = true, quiet = true })
				end
			end,
		})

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
