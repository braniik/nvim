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

o.ignorecase = true
o.smartcase = true

o.splitright = true
o.splitbelow = true

o.undofile = true
o.swapfile = false
o.updatetime = 250

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4

o.clipboard = "unnamedplus"
o.completeopt = "menu,menuone,noselect"

o.statusline = " %f %m%r%=%{&filetype}  %l:%c "
