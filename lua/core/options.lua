vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.o

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 6
o.wrap = false
o.termguicolors = true
o.winborder = "rounded"

o.mouse = ""

o.ignorecase = true
o.smartcase = true

o.splitright = true
o.splitbelow = true

o.undofile = true
o.swapfile = false
o.updatetime = 250
o.confirm = true

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
vim.g.markdown_recommended_style = 0

o.clipboard = "unnamedplus"
o.completeopt = "menu,menuone,noselect"

o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""
o.foldlevelstart = 99

o.statusline = " %f %m%r%="
	.. (vim.diagnostic.status and "%{%v:lua.vim.diagnostic.status()%}  " or "")
	.. "%{&filetype}  %l:%c "
