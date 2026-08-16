local M = {}

local GAS_HINTS = {
	"^%s*%.globl",
	"^%s*%.global%s",
	"^%s*%.section",
	"^%s*%.intel_syntax",
	"%%[re]?[abcds][xip]",
	"%%r%d",
	"%%xmm%d",
}

local NASM_HINTS = {
	"^%s*[Bb][Ii][Tt][Ss]%s+%d",
	"^%s*%%macro",
	"^%s*%%define",
	"^%s*%%include",
	"^%s*section%s+%.",
	"^%s*segment%s+%.",
	"^%s*default%s+rel",
	"%[rel%s",
	"%f[%w]res[bwdq]%f[%W]",
	"%f[%w]d[bwdq]%f[%W]",
}

local function sniff(bufnr)
	local ok, lines = pcall(vim.api.nvim_buf_get_lines, bufnr, 0, 80, false)
	if not ok then
		return nil
	end
	for _, line in ipairs(lines) do
		for _, pat in ipairs(GAS_HINTS) do
			if line:find(pat) then
				return "asm"
			end
		end
		for _, pat in ipairs(NASM_HINTS) do
			if line:find(pat) then
				return "nasm"
			end
		end
	end
	return nil
end

vim.filetype.add({
	extension = {
		asm = function(_, bufnr)
			return sniff(bufnr) or "nasm"
		end,
		s = function(_, bufnr)
			return sniff(bufnr) or "asm"
		end,
		S = function(_, bufnr)
			return sniff(bufnr) or "asm"
		end,
		nasm = "nasm",
		inc = function(_, bufnr)
			return sniff(bufnr)
		end,
	},
})

pcall(vim.treesitter.language.register, "asm", "nasm")

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "asm", "nasm" },
	callback = function(ev)
		vim.bo[ev.buf].commentstring = ev.match == "nasm" and "; %s" or "# %s"
		vim.bo[ev.buf].expandtab = true
		vim.bo[ev.buf].shiftwidth = 8
		vim.bo[ev.buf].tabstop = 8
	end,
})

function M.root()
	return vim.fs.root(0, { ".asm-lsp.toml", ".git", "Makefile" }) or vim.uv.cwd()
end

local TEMPLATE = [[

[default_config]
version = "0.10.0"
assembler = "%s"
instruction_set = "x86-64"

[default_config.opts]
compiler = "%s"
diagnostics = true
default_diagnostics = true
]]

--- :AsmLspInit -> infer from the current buffer's filetype
--- :AsmLspInit nasm|gas -> force a flavour
function M.init(flavour)
	if flavour == nil or flavour == "" then
		flavour = vim.bo.filetype == "nasm" and "nasm" or "gas"
	end
	if flavour ~= "nasm" and flavour ~= "gas" then
		vim.notify("AsmLspInit: expected 'nasm' or 'gas'", vim.log.levels.ERROR)
		return
	end

	local compiler = flavour == "nasm" and "nasm" or "gcc"
	local root = M.root()
	local path = vim.fs.joinpath(root, ".asm-lsp.toml")

	if vim.uv.fs_stat(path) then
		local answer = vim.fn.confirm(path .. " exists. Overwrite?", "&yes\n&no", 2)
		if answer ~= 1 then
			return
		end
	end

	local fd = assert(io.open(path, "w"))
	fd:write(TEMPLATE:format(flavour, compiler))
	fd:close()

	if not vim.uv.fs_stat(vim.fs.joinpath(root, ".git")) then
		vim.notify("wrote " .. path .. "\nno .git here - asm-lsp needs one to find the root", vim.log.levels.WARN)
	else
		vim.notify("wrote " .. path)
	end

	require("core.build").restart_lsp("asm_lsp")
end

vim.api.nvim_create_user_command("AsmLspInit", function(opts)
	M.init(opts.args)
end, {
	nargs = "?",
	complete = function()
		return { "nasm", "gas" }
	end,
	desc = "Write .asm-lsp.toml for the current project",
})

return M
