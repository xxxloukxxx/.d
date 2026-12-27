-- ============================================================================
-- Options générales de Neovim (0.12)
-- ============================================================================
vim.g.mapleader = ' ' -- Touche leader globale (Espace)
vim.g.maplocalleader = ',' -- Touche localleader (virgule, utilisée pour $MYVIMRC)

vim.opt.number = true -- Numérotation absolue des lignes
vim.opt.cursorline = true -- Surlignage de la ligne courante
vim.opt.relativenumber = true -- Numérotation relative (désactivée en mode insertion via autocmd)
vim.opt.signcolumn = 'yes' -- Toujours afficher la colonne de signes (diagnostics, git, etc.)
vim.opt.scrolloff = 999 -- Maintient le curseur centré verticalement quand c'est possible
vim.opt.shiftwidth = 4 -- Indentation de 4 espaces/tabulations
vim.opt.tabstop = 4 -- Largeur visuelle d'une tabulation
vim.opt.expandtab = false -- Conserve les vraies tabulations (utile pour Makefile / certains fichiers)
vim.opt.smarttab = true -- Indentation intelligente avec Tab / BS
vim.opt.termguicolors = true -- Couleurs 24 bits
vim.opt.clipboard = 'unnamedplus' -- Synchronisation presse-papiers système
vim.opt.linebreak = true -- Coupe les lignes longues aux frontières de mots
vim.opt.breakindent = true -- Conserve l'indentation sur les lignes enveloppées
vim.opt.ignorecase = true -- Recherche insensible à la casse par défaut
vim.opt.smartcase = true -- Sensible à la casse si une majuscule est présente
vim.opt.wrap = false -- Pas de retour à la ligne automatique par défaut
vim.opt.list = true -- Affiche les caractères invisibles
vim.opt.listchars = {tab = '..', trail = '_', extends = '>', precedes = '<', nbsp = '~'}
vim.opt.timeoutlen = 500 -- Délai d'attente des séquences de touches (ms)
vim.opt.undofile = true -- Historique d'annulation persistant sur disque
vim.opt.laststatus = 3 -- Barre de statut globale unique (Neovim 0.12 / moderne)
vim.opt.shortmess:append('Ic') -- Réduit certains messages d'info/complétion
vim.opt.updatetime = 250 -- Délai avant déclenchement d'événements (CursorHold, etc.)
vim.opt.foldlevelstart = 99 -- Ouvre les replis par défaut à l'ouverture d'un fichier
vim.opt.winborder = 'rounded' -- Bordures arrondies par défaut pour les fenêtres flottantes
vim.opt.swapfile = false -- Désactive les fichiers .swp

-- ============================================================================
-- VimTeX (mode léger : texlab gère la compilation, diagnostics et synchro)
-- ============================================================================
vim.g.vimtex_compiler_enabled = 1 -- Active le compilateur auto de VimTeX au profit de texlab
vim.g.vimtex_mappings_enabled = 1
vim.g.vimtex_imaps_enabled = 0 -- Désactive les insertions automatiques VimTeX
vim.g.vimtex_quickfix_enabled = 0 -- Évite l'ouverture/gestion concurrente du quickfix
vim.g.vimtex_view_general_viewer = 'zathura'
vim.g.vimtex_view_method = 'zathura'
vim.g.vimtex_fold_enabled = 1 -- Active le pliage LaTeX
vim.g.vimtex_fold_types = {environments = {enabled = 1, whitelist = {}}}

-- ============================================================================
-- Gestion native des plugins avec vim.pack
-- ============================================================================
vim.pack.add({
    {src = 'https://github.com/nvim-mini/mini.nvim'}, --
    {src = 'https://github.com/stevearc/conform.nvim'}, --
    {src = 'https://github.com/lervag/vimtex'}, --
    {src = 'https://github.com/ibhagwan/fzf-lua'}, --
    {src = 'https://github.com/mbbill/undotree'}, --
    {src = 'https://github.com/mg979/vim-visual-multi'}, --
    {src = 'https://github.com/folke/tokyonight.nvim'}, --
    {src = 'https://github.com/stevearc/oil.nvim'}, --
    {src = 'https://github.com/chentoast/marks.nvim'}, --
    {src = 'https://github.com/MunifTanjim/nui.nvim'}, --
    {src = 'https://github.com/denialofsandwich/sudo.nvim'}, --
    {src = 'https://github.com/romainl/vim-cool'}
})

-- ============================================================================
-- Thème et surlignages
-- ============================================================================
require('tokyonight').setup({style = 'night', transparent = false})
vim.cmd.colorscheme('tokyonight')
vim.api.nvim_set_hl(0, 'WinSeparator', {fg = '#7aa2f7', bold = true})
vim.api.nvim_set_hl(0, 'Visual', {bg = '#d19a66', fg = '#282c34'})

-- ============================================================================
-- Configuration de mini.nvim
-- ============================================================================
require('mini.basics').setup()
require('mini.pairs').setup()
require('mini.icons').setup()
require('mini.surround').setup()
require('mini.ai').setup()
require('mini.comment').setup()

-- Commentaire rapide avec <Leader>/
vim.keymap.set({'n', 'v'}, '<Leader>/', 'gcc<ESC>', {remap = true, silent = true})

-- Barre de statut personnalisée
local statusline = require('mini.statusline')
local mode_map = {
    n = 'N',
    i = 'I',
    v = 'V',
    V = 'V-L',
    ['\22'] = 'V-B',
    c = 'C',
    s = 'S',
    S = 'S-L',
    ['\19'] = 'S-B',
    R = 'R',
    t = 'T'
}

statusline.setup({
    set_vim_settings = true,
    use_icons = true,
    content = {
        active = function()
            local mode_code = vim.api.nvim_get_mode().mode
            local mode_str = mode_map[mode_code] or mode_code:upper()
            local _, mode_hl = statusline.section_mode({})
            local filename = statusline.section_filename({})
            local filetype = vim.bo.filetype ~= '' and vim.bo.filetype or '-'
            local line = vim.fn.line('.')
            local col = vim.fn.col('.')
            local total_lines = vim.fn.line('$')
            local pct = math.floor((line / math.max(total_lines, 1)) * 100)
            local location = pct .. '%% ' .. line .. ':' .. col

            return statusline.combine_groups({
                {hl = mode_hl, strings = {mode_str}}, {hl = 'MiniStatuslineFilename', strings = {filename}}, '%<', '%=',
                {hl = 'MiniStatuslineFileinfo', strings = {filetype}}, {hl = mode_hl, strings = {location}}
            })
        end
    }
})

-- Complétion légère via mini.completion (associée au LSP dans LspAttach)
require('mini.completion').setup({window = {info = {border = 'rounded'}, signature = {border = 'rounded'}}})

-- ============================================================================
-- LSP natif (Neovim 0.12) — texlab aux commandes pour LaTeX
-- ============================================================================
vim.lsp.config['lua_ls'] = {
    cmd = {'lua-language-server'},
    filetypes = {'lua'},
    root_markers = {'.luarc.json', '.luarc.jsonc', '.git'},
    settings = {
        Lua = {runtime = {version = 'LuaJIT'}, diagnostics = {globals = {'vim'}}, workspace = {checkThirdParty = false}}
    }
}

vim.lsp.config['texlab'] = {
    cmd = {'texlab'},
    filetypes = {'tex', 'plaintex', 'bib'},
    root_markers = {'.git', 'Makefile', 'main.tex'},
    settings = {
        texlab = {
            build = {
                executable = 'latexmk',
                args = {'-pdf', '-interaction=nonstopmode', '-synctex=1', '%f'},
                onSave = false, -- Désactivé : VimTeX gère la compilation
                forwardSearchAfter = false -- Désactivé : VimTeX gère Zathura
            },
            diagnostics = {ignoredPatterns = {}},
            chktex = {onOpenAndSave = false, onEdit = false},
            forwardSearch = {executable = 'zathura', args = {'--synctex-forward', '%l:1:%f', '%p'}}
        }
    }
}

vim.lsp.config['clangd'] = {
    cmd = {'clangd'},
    filetypes = {'c', 'cpp', 'objc', 'objcpp'},
    root_markers = {'.git', 'Makefile', 'CMakeLists.txt', 'compile_commands.json'}
}

vim.lsp.config['pyright'] = {
    cmd = {'pyright-langserver', '--stdio'},
    filetypes = {'python'},
    root_markers = {'.git', 'pyproject.toml', 'setup.py', 'requirements.txt'}
}

-- Activation des serveurs LSP
vim.lsp.enable({'texlab', 'lua_ls', 'clangd', 'pyright'})

-- Connexion propre de mini.completion à l'omnifunc LSP
vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args) vim.bo[args.buf].omnifunc = 'v:lua.MiniCompletion.completefunc_lsp' end
})

-- Diagnostics globaux
vim.diagnostic.config({
    virtual_text = true
    -- float = { border = 'rounded', source = 'always' },
})

-- ============================================================================
-- Conform (formatage multi-langages)
-- ============================================================================
require('conform').setup({
    formatters_by_ft = {
        lua = {'lua-format'},
        tex = {'latexindent'},
        javascript = {'prettier'},
        typescript = {'prettier'},
        html = {'prettier'},
        css = {'prettier'},
        json = {'prettier'},
        yaml = {'prettier'},
        markdown = {'prettier'},
        c = {'clang-format'},
        cpp = {'clang-format'},
        python = {'black', 'isort'},
        make = {'mbake'}
    },
    formatters = {
        ['lua-format'] = {prepend_args = {'--column-limit=120'}},
        ['latexindent'] = {args = {'-m', '-c', '/tmp/', '-'}},
        ['mbake'] = {command = 'mbake', args = {'format', '$FILENAME'}, stdin = false}
    },
    format_on_save = {timeout_ms = 1000, lsp_fallback = true}
})

vim.api.nvim_create_user_command('Format', function(args)
    local range = nil
    if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = {start = {args.line1, 0}, ['end'] = {args.line2, #end_line}}
    end
    require('conform').format({async = true, lsp_fallback = true, range = range})
end, {range = true})

vim.keymap.set({'n', 'v'}, '<Leader>f', ':Format<CR>', {silent = true})

-- ============================================================================
-- fzf-lua (recherche fichiers, buffers, historique, marques)
-- ============================================================================
local fzf = require('fzf-lua')
fzf.setup({
    winopts = {preview = {default = 'bat', layout = 'flex', horizontal = 'right:40%'}},
    keymap = {
        builtin = {['<C-/>'] = 'toggle-preview', ['<C-p>'] = 'toggle-preview'},
        fzf = {['shift-down'] = 'preview-page-down', ['shift-up'] = 'preview-page-up'}
    },
    files = {cmd = 'ag --hidden --ignore .git -g ""'},
    grep = {cmd = 'ag --vimgrep'}
})

vim.keymap.set('n', '<Leader><Leader>f', fzf.files)
vim.keymap.set('n', '<Leader><Leader>m', fzf.oldfiles)
vim.keymap.set('n', '<Leader><Leader>b', fzf.buffers)
vim.keymap.set('n', '<Leader><Leader>l', function() fzf.lines({winopts = {preview = {hidden = 'hidden'}}}) end)
vim.keymap.set('n', '<Leader><Leader>n', fzf.command_history)
vim.keymap.set('n', '<Leader><Leader>p', function() fzf.registers({winopts = {preview = {hidden = 'hidden'}}}) end)
vim.keymap.set('n', '<Leader><Leader>o', fzf.marks)

-- ============================================================================
-- oil.nvim (explorateur de fichiers comme un buffer)
-- ============================================================================
local oil_detail = false
require('oil').setup({
    keymaps = {
        ['gd'] = {
            desc = 'Toggle file detail view',
            callback = function()
                oil_detail = not oil_detail
                require('oil').set_columns(oil_detail and {'icon', 'size', 'mtime'} or {'icon'})
            end
        }
    },
    view_options = {show_hidden = true}
})
vim.keymap.set('n', '<Leader>e', ':Oil<CR>', {silent = true})

-- ============================================================================
-- marks.nvim & sudo.nvim
-- ============================================================================
require('marks').setup({
    default_mappings = true,
    builtin_marks = {'.', '<', '>', '^'},
    cyclic = true,
    force_write_shada = false,
    refresh_interval = 250,
    sign_priority = {lower = 10, upper = 15, builtin = 8, bookmark = 20},
    excluded_filetypes = {'qf', 'dashboard', 'fugitive'}
})

require('sudo').setup({commands = true})

-- ============================================================================
-- Mappings 
-- ============================================================================
vim.keymap.set('n', '<Space>', '<Nop>')
vim.keymap.set('n', '<Down>', 'gj')
vim.keymap.set('n', '<Up>', 'gk')
vim.keymap.set('n', 'dd', '"_dd') -- Suppression sans polluer le presse-papiers
vim.keymap.set('n', 'd', '"_d')
vim.keymap.set('n', 'c', '"_c')
vim.keymap.set({'n', 'v'}, '<Del>', '"_x')
vim.keymap.set('i', 'jk', '<Esc>')
vim.keymap.set('i', 'JK', '<Esc>')

vim.keymap.set('n', '<Localleader>v', ':e $MYVIMRC<CR>', {silent = true})
vim.keymap.set('n', '<Localleader>u', ':so $MYVIMRC<CR>', {silent = true})
vim.keymap.set('n', '<Leader>u', '<cmd>UndotreeToggle<CR>', {silent = true})

vim.keymap.set('n', '<leader>cd', ':CdCurrent<CR>', {silent = true})
vim.keymap.set('n', '<Leader>n', ':bn<CR>', {silent = true})
vim.keymap.set('n', '<Leader>w', ':w!<CR>', {silent = true})
vim.keymap.set('n', '<Leader>q', ':q<CR>', {silent = true})
vim.keymap.set('n', '<Leader>x', ':bd!<CR>', {silent = true})
vim.keymap.set('n', '<Leader>v', ':aboveleft vs<CR><C-w><C-w>', {silent = true})
vim.keymap.set('n', '<Leader>h', ':botright split<CR><C-w><C-w>', {silent = true})
vim.keymap.set('n', '<Leader>t', ':bot term<CR><C-\\><C-n>:resize 10<CR>i', {silent = true})
vim.keymap.set('t', '<C-q>', '<C-\\><C-n>', {silent = true})
vim.keymap.set('n', '<Leader>m', ':w<CR>:!make<CR>', {silent = true})
vim.keymap.set('n', '<C-l>', ':nohlsearch<CR>', {silent = true})
vim.keymap.set('n', '<Leader>z', function() vim.wo.wrap = not vim.wo.wrap end)
vim.keymap.set('n', '<C-k>', ':m .-2<CR>==', {silent = true})
vim.keymap.set('n', '<C-j>', ':m .+1<CR>==', {silent = true})
vim.keymap.set('v', '<C-k>', ":m '<-2<CR>gv=gv", {silent = true})
vim.keymap.set('v', '<C-j>', ":m '>+1<CR>gv=gv", {silent = true})
vim.keymap.set('n', '<Leader>s', ':%s/')
vim.keymap.set('n', '<Leader>r', ':%s/<C-r><C-w>//g<Left><Left>')
vim.keymap.set('n', '<Leader>g', ':g/<C-r><C-w>/')
vim.keymap.set('c', '<Down>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Down>' end, {expr = true})
vim.keymap.set('c', '<Up>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<Up>' end, {expr = true})
vim.keymap.set('t', '<C-w>', '<C-\\><C-n><C-w>')
vim.keymap.set('n', '<Leader>i', 'mK')
vim.keymap.set('n', '<Leader>o', '`K')
vim.keymap.set('n', '<leader><leader>c', '<cmd>ToggleQuickfix<CR>', {})

-- ============================================================================
-- Commandes utilisateur
-- ============================================================================
vim.api.nvim_create_user_command('CdCurrent', function()
    local path = vim.api.nvim_buf_get_name(0)
    if path ~= '' and vim.bo.buftype == '' and not path:find('^term://') then
        local dir = vim.fn.fnamemodify(path, ':p:h')
        if vim.fn.isdirectory(dir) == 1 then
            vim.api.nvim_set_current_dir(dir)
            print(dir)
        end
    else
        print('Impossible de changer de répertoire pour ce buffer.')
    end
end, {})

vim.api.nvim_create_user_command('ToggleQuickfix', function()
    local qf_exists = false
    for _, win in ipairs(vim.fn.getwininfo()) do
        if win.quickfix == 1 then
            qf_exists = true
            break
        end
    end
    if qf_exists then
        vim.cmd('cclose')
    else
        vim.cmd('copen')
    end
end, {})

-- ============================================================================
-- Autocommands
-- ============================================================================
-- Passage automatique en mode insertion dans les terminaux
vim.api.nvim_create_autocmd('WinEnter', {
    callback = function()
        if vim.bo.buftype == 'terminal' then
            local mode = vim.api.nvim_get_mode().mode
            if mode ~= 'i' and mode ~= 't' then vim.cmd('startinsert') end
        end
    end
})

-- Sauvegarde et restauration des vues (replis, curseur)
vim.api.nvim_create_autocmd('BufWinLeave', {pattern = '?*', command = 'silent! mkview'})
vim.api.nvim_create_autocmd('BufWinEnter', {pattern = '?*', command = 'silent! loadview'})

-- Numérotation relative hors mode insertion
vim.api.nvim_create_autocmd({'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter'}, {
    pattern = '*',
    callback = function()
        if vim.wo.number and vim.api.nvim_get_mode().mode ~= 'i' then vim.wo.relativenumber = true end
    end
})

vim.api.nvim_create_autocmd({'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave'}, {
    pattern = '*',
    callback = function() if vim.wo.number then vim.wo.relativenumber = false end end
})

-- Navigation confortable dans l'aide
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'help',
    callback = function(args)
        vim.keymap.set('n', '<CR>', '<C-]>', {buffer = args.buf, silent = true})
        vim.keymap.set('n', '<BS>', '<C-t>', {buffer = args.buf, silent = true})
    end
})
