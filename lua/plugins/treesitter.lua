return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
	lazy = false,
	config = function()
		require("nvim-treesitter").install({
			"c",
			"cpp",
			"asm",
			"python",
			"lua",
			"bash",
			"java",
			"kotlin",
			"javascript",
			"typescript",
			"tsx",
			"markdown",
			"markdown_inline",
			"latex",
			"json",
			"jsonc",
			"toml",
			"yaml",
			"xml",
			"properties",
			"groovy",
			"editorconfig",
			"vimdoc",
			"query",
			"cmake",
			"make",
			"diff",
			"gitcommit",
		})

		local ts_indent = {
			kotlin = true,
			asm = true,
			nasm = true,
		}

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				if not pcall(vim.treesitter.start, ev.buf) then
					return
				end
				if ts_indent[ev.match] then
					vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
