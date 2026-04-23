-- All vim.o, vim.g settings
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.have_nerd_font = true

vim.o.number = true
vim.o.relativenumber = true

vim.o.shiftwidth = 8

vim.o.foldenable = true
vim.o.foldmethod = "marker"
vim.o.foldmarker = "{{{,}}}"
vim.o.foldlevelstart = 0

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.o.cursorline = true
vim.o.scrolloff = 10

vim.opt.clipboard = "unnamedplus"
