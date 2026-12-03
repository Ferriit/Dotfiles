-- Line numbers
vim.o.number = true
vim.o.relativenumber = true
vim.o.wrap = true
vim.o.termguicolors = true

-- Indentation
vim.o.autoindent = true
vim.o.smartindent = true
vim.o.cindent = true
vim.o.smarttab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.softtabstop = 4

vim.o.showtabline = 2

vim.o.swapfile = false
vim.o.autochdir = false

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local function disable_terminal_escape()
    pcall(vim.keymap.del, "t", "<Esc>")
end

local function enable_terminal_escape()
    vim.keymap.set("t", "<Esc>", [[<C-\><C-n]])
end

local function align_lines()
    local start_line = vim.fn.line("'<")
    local end_line = vim.fn.line("'>")

    local lines = vim.fn.getline(start_line, end_line)
    local max_prefix = 0

    -- Find the longest prefix
    for _, line in ipairs(lines) do
        local prefix = line:match("^(.*%s)%S+$") or line
        max_prefix = math.max(max_prefix, #prefix)
    end

    -- Align the last word
    for i, line in ipairs(lines) do
        local prefix, word = line:match("^(.*%s)(%S+)$")

        if prefix and word then
            lines[i] = prefix .. string.rep(" ", max_prefix - #prefix) .. word
        end
    end

    vim.fn.setline(start_line, lines)
end

-- Writing
vim.keymap.set("n", "<leader>o", ":update | source %<CR>")
vim.keymap.set("n", "<leader>w", ":wall<CR>")
vim.keymap.set("n", "<leader>q", ":qall<CR>")
vim.keymap.set("n", "<leader>u", ":undo<CR>")

-- Tabs
vim.keymap.set("n", "<leader>t", ":tabn<CR>")
vim.keymap.set("n", "<leader>T", ":tabp<CR>")
vim.keymap.set("n", "<leader>n", ":tabnew<CR>")
vim.keymap.set("n", "<leader>c", ":tabclose<CR>")

-- Building
local function build(command, arg)
    if arg == "" then
        vim.cmd("!" .. command)
    else
        vim.cmd("!" .. command .. " " .. arg)
    end
end

local function auto_build()
    local files = vim.fn.readdir(".")
    local build_systems = {
        { name = "make", file = "Makefile", cmd = "run -j$(nproc)" },
        { name = "cmake", file = "CMakeLists.txt", cmd = "-S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug && cmake --build build -j$(nproc)" },
        { name = "just", file = "justfile", cmd = "run" },
        { name = "cargo", file = "Cargo.toml", cmd = "run" },
        { name = "gleam", file = "gleam.toml", cmd = "run" },
        { name = "dune", file = "dune-project", cmd = "run" },
        { name = "meson", file = "meson.build", cmd = "meson compile -C build" },
        { name = "zig", file = "build.zig", cmd = "zig run" },
    }

    local arg = vim.fn.input("Build target (optional): ")

    print(vim.inspect(files))

    local build_system = ""

    for i, system in ipairs(build_systems) do
        if vim.tbl_contains(files, system.file) then
            print("Build system: " .. system.name)
            local command = system.name

            if arg == "" then
                arg = system.cmd
            end

            build(command, arg)
            break
        end
    end
end

vim.keymap.set("n", "<leader>b", function()
    auto_build()
end)

local commands = { "term", "bot", "terminal", "Files", "GFiles" }
vim.api.nvim_create_autocmd("CmdlineLeave", {
    callback = function()
        if vim.fn.getcmdtype() == ":" and not vim.v.event.abort then
            local command = vim.fn.getcmdline()
            local first_word = command:match("^%S+")

            if vim.tbl_contains(commands, first_word) then
                enable_terminal_escape()
            end
        end
    end,
})
-- Terminal
vim.keymap.set("n", "<leader><CR>", function() 
    vim.cmd("tabnew")
    vim.cmd("term")
    vim.cmd("startinsert")
    enable_terminal_escape()
end)

-- Packages
vim.cmd [[
    let g:loaded_netrw = 1
    let g:loaded_netrwPlugin = 1

    set rtp^="/home/ferriit/.opam/5.4.1/share/ocp-indent/vim"

    call plug#begin()

    " Plug 'neoclide/coc.nvim', {'branch': 'release'}
    Plug 'catppuccin/nvim'
    Plug 'neovim/nvim-lspconfig'
    Plug 'nvim-lualine/lualine.nvim'
    Plug 'nvim-tree/nvim-web-devicons'
    Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
    Plug 'junegunn/fzf.vim'
    Plug 'hrsh7th/nvim-cmp'
    Plug 'hrsh7th/cmp-nvim-lsp'
    Plug 'hrsh7th/cmp-buffer'
    Plug 'hrsh7th/cmp-path'
    Plug 'L3MON4D3/LuaSnip'
    Plug 'saadparwaiz1/cmp_luasnip'
    Plug 'stevearc/aerial.nvim'
    Plug 'nvim-neo-tree/neo-tree.nvim'
    Plug 'MunifTanjim/nui.nvim'
    Plug 'nvim-lua/plenary.nvim'
    Plug 'nvim-tree/nvim-web-devicons'
    Plug 'OmniSharp/omnisharp-vim'
    Plug 'windwp/nvim-autopairs'
    Plug 'akinsho/bufferline.nvim', { 'tag': '*' }
    Plug 'nvim-tree/nvim-web-devicons'
    Plug 'nosduco/remote-sshfs.nvim'

    call plug#end()

    let g:fzf_colors =
    \ { 'fg':      ['fg', 'Normal'],
    \   'bg':      ['bg', 'Normal'],
    \   'hl':      ['fg', 'Comment'],
    \   'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
    \   'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
    \   'hl+':     ['fg', 'Statement'],
    \   'info':    ['fg', 'PreProc'],
    \   'border':  ['fg', 'Ignore'],
    \   'prompt':  ['fg', 'Conditional'],
    \   'pointer': ['fg', 'Exception'],
    \   'marker':  ['fg', 'Keyword'],
    \   'spinner': ['fg', 'Label'],
    \   'header':  ['fg', 'Comment'] }
    
    hi! link FzfNormal Normal
    hi! link FzfBorder Comment


    nnoremap <C-h> <C-w>h
    nnoremap <C-l> <C-w>l
    nnoremap <C-j> <C-w>j
    nnoremap <C-k> <C-w>k
]]

-- Bottom bar
require("lualine").setup({
    options = {
        theme = "auto",
        icons_enabled = true
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { "filename" },
        lualine_x = { "diagnostics" },
        lualine_y = { "encoding", "fileformat", "filetype" },
        lualine_z = { "location" },
    }
})

-- File manager
vim.keymap.set("n", "<leader>e", function()
    vim.cmd("Neotree focus")
end, { silent = true })

vim.keymap.set("n", "<leader>f", function()
    disable_terminal_escape()
    vim.cmd("Files")
end, { silent = true })

vim.keymap.set("n", "<leader>g", function()
    disable_terminal_escape()
    vim.cmd("GFiles")
end, { silent = true })

-- Color theme
require("catppuccin").setup({
    flavour = "mocha",
    integrations = {
        mini = true
    }
})

vim.cmd("colorscheme catppuccin");

-- Auto-complete "", '', (), {}, []
-- vim.keymap.set("i", "(", "()<Left>", { noremap = true, silent = true })
-- vim.keymap.set("i", "\"", "\"\"<Left>", { noremap = true, silent = true })
-- vim.keymap.set("i", "[", "[]<Left>", { noremap = true, silent = true })
-- vim.keymap.set("i", "{", "{}<Left>", { noremap = true, silent = true })
-- vim.keymap.set("i", "\"", "\"\"<Left>", { noremap = true, silent = true })

local cmp = require"cmp"
local luasnip = require"luasnip"

cmp.setup({
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },

    mapping = cmp.mapping.preset.insert({
        ["<C-Space>"] = cmp.mapping.complete(),

        ["<CR>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            else
                fallback()
            end
        end, {"i", "s"})
    }),
    sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "luasnip" },
        }, {
        { name = "buffer" },
        { name = "path" },
    }),
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

local simple_servers = {
    "pyright",
    "clangd",
    "zls",
    "asm_lsp",
    "gleam",
    "hls",
    "ocamllsp"
}

for _, server in ipairs(simple_servers) do
    vim.lsp.config(server, { capabilities = capabilities} )
    vim.lsp.enable(server)
end

vim.lsp.config("rust_analyzer", {
    capabilities = capabilities,
    settings = {
        ["rust-analyzer"] = {
            check = {
                command = "clippy",
            },
        }
    }
})
vim.lsp.enable("rust_analyzer")

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = true,
    float = {
        border = "rounded",
        source = true,
    },
})


vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { noremap = true, silent = true })

vim.api.nvim_create_autocmd("CursorHold", {
    callback = function()
        vim.diagnostic.open_float(nil, { focus = false })
    end,
})

vim.keymap.set("n", "K", vim.lsp.buf.hover, { noremap = true, silent = true })
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { noremap = true, silent = true })
vim.keymap.set("n", "gr", vim.lsp.buf.references, { noremap = true, silent = true })
vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>a", function()
    require("aerial").focus()
end)

require("aerial").setup({
    backends = { "lsp" },
    filter_kind = false,

    layout = {
        default_direction = "right",
        width = 15
    },

    attach_mode = "global",
    close_on_select = false,
    autojump = false
})
require("aerial").open({ focus = false })

require("neo-tree").setup({
    close_if_last_window = true,
    filesystem = {
        follow_current_file = {
            enabled = true
        },
    },
    window = {
        position = "left",
        width = 25,
    },
})

local function setup_tab_layout()
    local main_win = vim.api.nvim_get_current_win()

    vim.cmd("Neotree show")

    if vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
        vim.cmd("cd " .. vim.fn.fnameescape(vim.fn.argv(0)))
    end

    require("aerial").open({ focus = false })

    if vim.api.nvim_win_is_valid(main_win) then
        vim.api.nvim_set_current_win(main_win)
    end
end

vim.api.nvim_create_autocmd({ "VimEnter", "TabNewEntered" }, {
    callback = function()
        vim.defer_fn(setup_tab_layout, 100)
    end,
})

require('bufferline').setup({
	options = {
		mode = "tabs",
		show_buffer_close_icons = false,
		show_close_icon = false,
	}
})

require("nvim-autopairs").setup({
    check_ts = true,
})

vim.keymap.set("i", "<CR>", function()
    return require("nvim-autopairs").autopairs_cr()
end, {
    expr = true,
    replace_keycodes = false,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "gleam", "haskell" },
    callback = function()
        vim.opt_local.expandtab = true
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
        vim.opt_local.softtabstop = 2

        vim.opt_local.autoindent = true
        vim.opt_local.smartindent = false
        vim.opt_local.cindent = false
        vim.opt_local.indentexpr = ""
    end,
})
