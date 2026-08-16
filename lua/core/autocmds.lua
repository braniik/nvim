local hl = vim.hl or vim.highlight

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function(ev)
		local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = {
		"javascript",
		"typescript",
		"javascriptreact",
		"typescriptreact",
		"json",
		"jsonc",
		"yaml",
		"html",
		"css",
		"lua",
	},
	callback = function(ev)
		vim.bo[ev.buf].shiftwidth = 2
		vim.bo[ev.buf].tabstop = 2
	end,
})
