local hl = vim.hl or vim.highlight

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function(ev)
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		for _, key in ipairs({ "j", "k" }) do
			vim.keymap.set({ "n", "x" }, key, function()
				return vim.v.count == 0 and "g" .. key or key
			end, { buffer = ev.buf, expr = true })
		end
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
