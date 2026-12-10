vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- Équivalent de `set noswapfile` dans Vim
vim.opt.swapfile = false

local uv = vim.uv or vim.loop
local os_info = uv.os_uname()
local sysname = string.lower(os_info.sysname)
if sysname == "windows_nt" then
    sysname = "windows"
elseif sysname == "darwin" then
    -- uv renvoie "Darwin" sur macOS, mais le dossier s'appelle "macos-*"
    sysname = "macos"
end

local machine = string.lower(os_info.machine)
local arch = machine
if arch == "x86_64" or arch == "amd64" then
    arch = "x64"
elseif arch == "aarch64" then
    arch = "arm64"
end

-- Séparateur de PATH : ";" sous Windows, ":" ailleurs
local path_sep = (sysname == "windows") and ";" or ":"

local target_bin_path = vim.fn.stdpath("config") .. "/bin/" .. sysname .. "-" .. arch
print(target_bin_path)

if vim.fn.isdirectory(target_bin_path) == 1 then
    vim.env.PATH = target_bin_path .. path_sep .. (vim.env.PATH or "")
end

-- 1. Téléchargement automatique de lazy.nvim s'il n'est pas installé
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.relativenumber = true
vim.opt.scrolloff=10
vim.opt.guicursor = "n-v-c-i:block"


vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- keep centered on navigation
vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')

-- indent
vim.keymap.set('v', '<', '<gv')
vim.keymap.set('v', '>', '>gv')

vim.keymap.set('n', '<Esc>', ':noh<CR>', { silent = true })

-- vim.opt.guicursor = ""
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c","make", "go" },
	callback = function()
		vim.opt_local.expandtab = false -- Désactive la conversion en espaces
		vim.opt_local.tabstop = 4 -- Souvent 8 en C, mais tu peux mettre 4
		vim.opt_local.shiftwidth = 4
	end,
})

-- 2. Initialisation de Lazy en lui disant de charger le dossier "lua/plugins"
require("lazy").setup("plugins")
