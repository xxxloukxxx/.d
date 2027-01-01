-- Options ----------------------------------------------------------------------------------------------------

vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Affichage et fenêtres
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.list = true
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.scrolloff = 999
vim.o.listchars = "tab:..,trail:_,extends:>,precedes:<,nbsp:~"
vim.o.wrap = false
vim.o.foldlevelstart = 99
vim.o.winborder = "single"
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.laststatus = 3
vim.o.statusline = "[%{toupper(mode())}] %f %m%r%=%y  %p%%  %l:%c "

-- Indentation
vim.o.expandtab = false
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.smarttab = true

-- Recherche et édition
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = "nosplit"
vim.o.undofile = true
vim.o.confirm = true
vim.o.swapfile = false

-- Complétion et ligne de commande
vim.o.autocomplete = true
vim.o.complete = ".,w,b,o"
vim.o.completeopt = "menu,menuone,popup,noselect"
vim.o.wildoptions = "pum,fuzzy"
vim.o.wildmode = "noselect:lastused,full"

-- Système et performances
vim.o.timeoutlen = 600
vim.o.updatetime = 250
vim.opt.shortmess:append("Ic")

-- Diagnostics
vim.diagnostic.config({ virtual_text = true })

-- Variables de plugins
vim.g.vimtex_imaps_enabled = 0
vim.g.vimtex_quickfix_enabled = 0
vim.g.vimtex_view_method = "zathura"
vim.g.suda_smart_edit = 1

-- Plugins, LSP & autocmds ------------------------------------------------------------------------------------

vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/lervag/vimtex",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/mg979/vim-visual-multi",
	"https://github.com/lambdalisue/vim-suda",
	"https://github.com/folke/tokyonight.nvim",
	"https://github.com/nvim-mini/mini.nvim",
})

require("tokyonight").setup({ style = "night" })
vim.cmd.colorscheme("tokyonight")
vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE", fg = "#c0caf5" })

require("oil").setup({ view_options = { show_hidden = true } })

require("mini.surround").setup()

-- LSP
vim.lsp.config['lua_ls'] = {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			diagnostics = { globals = { "vim" } },
			workspace = {
				checkThirdParty = false,
				library = { vim.env.VIMRUNTIME },
			},
		},
	},
}

vim.lsp.config['texlab'] = {
	settings = {
		texlab = {
			latexFormatter = 'latexindent',
			latexindent = {
				modifyLineBreaks = true,
			},
		},
	},
}

vim.lsp.config["clangd"] = {}
vim.lsp.config["pyright"] = {}
vim.lsp.config["ruff"] = {}

vim.lsp.enable({ "lua_ls", "texlab", "clangd", "pyright", "ruff" })

-- Autocmds
local config_group = vim.api.nvim_create_augroup("UserConfigAutocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = config_group,
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = config_group,
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client then
			return
		end
		if client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

vim.api.nvim_create_autocmd("BufWinLeave", {
	group = config_group,
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "" and vim.api.nvim_buf_get_name(ev.buf) ~= "" then
			pcall(vim.cmd.mkview)
		end
	end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
	group = config_group,
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "" and vim.api.nvim_buf_get_name(ev.buf) ~= "" then
			pcall(vim.cmd.loadview)
		end
	end,
})

vim.api.nvim_create_autocmd("BufEnter", {
	group = config_group,
	callback = function()
		if vim.bo.buftype == "terminal" then
			vim.cmd("startinsert")
		end
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	group = config_group,
	callback = function(ev)
		local clients = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" })
		if #clients > 0 then
			vim.lsp.buf.format({ bufnr = ev.buf, async = false })
		end
	end,
})

-- Keymaps ----------------------------------------------------------------------------------------------------

-- Édition et déplacement
vim.keymap.set("i", "jk", "<Esc>", { desc = "Quitter le mode insertion" })
vim.keymap.set("i", "JK", "<Esc>", { desc = "Quitter le mode insertion" })
vim.keymap.set({ "n", "x" }, "<Del>", '"_x', { desc = "Effacer caractère (registre noir)" })

vim.keymap.set("n", "<C-k>", function()
	if vim.fn.line(".") > 1 then
		vim.cmd("silent! move .-2")
	end
end, { silent = true, desc = "Monter la ligne" })
vim.keymap.set("n", "<C-j>", function()
	if vim.fn.line(".") < vim.fn.line("$") then
		vim.cmd("silent! move .+1")
	end
end, { silent = true, desc = "Descendre la ligne" })
vim.keymap.set("x", "<C-k>", ":silent! move '<-2<cr>gv", { silent = true, desc = "Monter la sélection" })
vim.keymap.set("x", "<C-j>", ":silent! move '>+1<cr>gv", { silent = true, desc = "Descendre la sélection" })

vim.keymap.set("n", "<leader>/", "gcc", { remap = true, desc = "Commenter / décommenter la ligne" })
vim.keymap.set("x", "<leader>/", "gc", { remap = true, desc = "Commenter / décommenter la sélection" })

-- Recherche et substitutions
vim.keymap.set("n", "<leader>s", ":%s/", { desc = "Substituer dans le fichier" })
vim.keymap.set("n", "<leader>r", ":%s/<C-r><C-w>//g<Left><Left>", { desc = "Remplacer le mot sous le curseur" })
vim.keymap.set("n", "<leader>g", ":g/<C-r><C-w>/", { desc = "Filtrer sur le mot sous le curseur" })
vim.keymap.set("n", "<esc>", "<cmd>nohlsearch<cr>", { desc = "Effacer la recherche" })

-- Presse-papier et affichage local
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y', { desc = "Copier vers le presse-papier" })
vim.keymap.set({ "n", "x" }, "<leader>p", '"+p', { desc = "Coller depuis le presse-papier" })
vim.keymap.set({ "n", "x" }, "<leader>P", '"+P', { desc = "Coller avant le curseur depuis le presse-papier" })
vim.keymap.set("n", "<leader>z", function()
	vim.wo.wrap = not vim.wo.wrap
end, { desc = "Basculer wrap" })

-- Buffers, explorateur et splits
vim.keymap.set("n", "<leader>n", "<cmd>bnext<cr>", { desc = "Buffer suivant" })
vim.keymap.set("n", "<leader>e", "<cmd>Oil<cr>", { silent = true, desc = "Explorateur Oil" })

vim.keymap.set("n", "<leader>v", function()
	vim.cmd("aboveleft vsplit")
	vim.cmd("wincmd w")
end, { desc = "Split vertical" })

vim.keymap.set("n", "<leader>h", function()
	vim.cmd("botright split")
	vim.cmd("wincmd w")
end, { desc = "Split horizontal" })

-- Fichiers, quitter et build
vim.keymap.set("n", "<leader>w", "<cmd>write<cr>", { desc = "Sauvegarder le fichier" })
vim.keymap.set("n", "<leader>x", "<cmd>bdelete<cr>", { desc = "Fermer le buffer courant" })
vim.keymap.set("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quitter Neovim" })
vim.keymap.set("n", "<leader>m", "<cmd>write<cr><cmd>!make<cr>", { desc = "Sauvegarder et lancer make" })

-- Terminal
vim.keymap.set("n", "<leader>t", function()
	vim.cmd("botright split | resize 10 | terminal")
	vim.cmd("startinsert")
end, { desc = "Terminal" })
vim.keymap.set("t", "<C-q>", "<C-\\><C-n>", { desc = "Passer en mode normal (terminal)" })
vim.keymap.set("t", "<C-w>", "<C-\\><C-n><C-w>", { desc = "Commandes fenêtre depuis terminal" })

-- Ligne de commande
vim.keymap.set("c", "<Down>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Down>"
end, { expr = true, desc = "Suivant dans le menu commande" })
vim.keymap.set("c", "<Up>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<Up>"
end, { expr = true, desc = "Précédent dans le menu commande" })

-- Configuration et formatage
vim.keymap.set("n", "<localleader>v", "<cmd>edit $MYVIMRC<cr>", { desc = "Ouvrir init.lua" })
vim.keymap.set("n", "<localleader>u", "<cmd>source $MYVIMRC<cr>", { desc = "Sourcer init.lua" })

vim.keymap.set({ "n", "x" }, "<leader>f", function()
	local clients = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/formatting" })
	if #clients > 0 then
		vim.lsp.buf.format({ async = true })
	end
end, { desc = "Formater (LSP)" })

-- fzf-lua
local fzf = require("fzf-lua")
vim.keymap.set("n", "<leader><leader>f", fzf.files, { desc = "fzf: rechercher un fichier" })
vim.keymap.set("n", "<leader><leader>/", fzf.live_grep, { desc = "fzf: rechercher dans le projet" })
vim.keymap.set("n", "<leader><leader>b", fzf.buffers, { desc = "fzf: buffers ouverts" })
vim.keymap.set("n", "<leader><leader>h", fzf.helptags, { desc = "fzf: aide Neovim" })
vim.keymap.set("n", "<leader><leader>r", fzf.oldfiles, { desc = "fzf: fichiers récents" })
vim.keymap.set("n", "<leader><leader>p", fzf.registers, { desc = "fzf: registres" })
vim.keymap.set("n", "<leader><leader>n", fzf.command_history, { desc = "fzf: historique des commandes" })
vim.keymap.set("n", "<leader><leader>j", fzf.jumps, { desc = "fzf: jumplist" })
vim.keymap.set("n", "<leader><leader>g", fzf.changes, { desc = "fzf: changelist" })
