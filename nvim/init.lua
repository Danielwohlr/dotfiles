-- Basics
vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 8
vim.opt.mouse = "a"

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.hlsearch = false
vim.opt.wrap = true
vim.opt.breakindent = true
vim.opt.autoindent = true

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = false -- hard tabs
vim.opt.termguicolors = true

vim.opt.wrapscan = false

-- Clipboard: make yanks go to system clipboard
vim.opt.clipboard = "unnamedplus"

-- Ruler
vim.opt.colorcolumn = "79"

-- Smart relative line numbers (relative in normal, absolute in insert)
vim.api.nvim_create_autocmd("InsertEnter", {
  callback = function() vim.opt.relativenumber = false end,
})
vim.api.nvim_create_autocmd("InsertLeave", {
  callback = function() vim.opt.relativenumber = true end,
})

-- Highlight yank
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank({ timeout = 250 })
  end,
})

-- Window navigation like VSCodeVim
vim.keymap.set("n", "<C-h>", "<C-w>h", { silent = true })
vim.keymap.set("n", "<C-j>", "<C-w>j", { silent = true })
vim.keymap.set("n", "<C-k>", "<C-w>k", { silent = true })
vim.keymap.set("n", "<C-l>", "<C-w>l", { silent = true })
vim.keymap.set("i", "<C-c>", "<Esc>", { noremap = true })


-- Keep cursor centered on half-page moves
vim.keymap.set("n", "<C-u>", "<C-u>zz", { silent = true })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { silent = true })

-- Tab management
vim.keymap.set("n", "<leader>tt", "<cmd>tabnew<CR>", { silent = true })
vim.keymap.set("n", "<leader>tn", "<cmd>tabnext<CR>", { silent = true })
vim.keymap.set("n", "<leader>tp", "<cmd>tabprevious<CR>", { silent = true })
vim.keymap.set("n", "<leader>to", "<cmd>tabonly<CR>", { silent = true })
vim.keymap.set("n", "<leader>tc", "<cmd>tabclose<CR>", { silent = true })

-- Your custom clipboard helpers (optional; redundant with unnamedplus, but harmless)
vim.keymap.set({ "n", "x" }, "gy", '"+y', { silent = true })
vim.keymap.set({ "n", "x" }, "gp", '"+p', { silent = true })

-- Avoid clobbering registers on delete
vim.keymap.set({ "n", "x" }, "x", '"_x', { silent = true })
vim.keymap.set({ "n", "x" }, "X", '"_d', { silent = true })

-- ============================================================================
-- lazy.nvim bootstrap
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ============================================================================
-- Plugins (minimal set; no bloat)
-- ============================================================================
require("lazy").setup({
  { import = "plugins.git" },
  -- Telescope (fuzzy search)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local telescope = require("telescope")
      local builtin = require("telescope.builtin")

      telescope.setup({})


      -- VS Code: Ctrl-P quick open
      vim.keymap.set("n", "<C-p>", builtin.find_files, { desc = "Find files" })

      -- Useful extras (optional but minimal)
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Grep" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })

			vim.keymap.set("n", "<leader>fw", function()
        builtin.grep_string({ search = vim.fn.expand("<cword>") })
      end, { desc = "Grep word under cursor" })

      vim.keymap.set("n", "<leader>fa", function()
        builtin.find_files({ hidden = true, no_ignore = true })
      end, { desc = "Find all files" })

      vim.keymap.set("n", "<leader>fG", function()
        builtin.live_grep({ additional_args = { "--hidden", "--no-ignore" } })
      end, { desc = "Grep all files" })

    end,
  },

  -- Neo-tree (file explorer)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- icons (optional but recommended)
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("neo-tree").setup({
        filesystem = {
          follow_current_file = { enabled = true },
          hijack_netrw_behavior = "open_default",
        },
        window = {
          width = 32,
        },
      })

      -- VSCodeVim: <leader>e toggles explorer
      vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<CR>", { silent = true, desc = "Toggle explorer" })
    end,
  },

  -- LSP + Mason
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        -- Keep minimal; install per-need.
        ensure_installed = { "pyright" },
      })
    end,
  },
  {
  "neovim/nvim-lspconfig",
  dependencies = { "williamboman/mason-lspconfig.nvim" },
  config = function()
    -- Capabilities for completion (nvim-cmp)
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
    if ok_cmp then
      capabilities = cmp_lsp.default_capabilities(capabilities)
    end

    -- Define LSP config (Neovim 0.11+ API)
    vim.lsp.config("pyright", {
      capabilities = capabilities,
    })

    -- Enable it
    vim.lsp.enable({ "pyright" })

		local builtin = require("telescope.builtin")

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Definition" })
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Declaration" })
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Implementation" })
		vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, { desc = "Type definition" })
		vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
		vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
		vim.keymap.set("n", "gr", builtin.lsp_references, { desc = "References" })
  end,
},

  -- Completion (nvim-cmp)
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip", -- needed by many cmp setups; kept minimal
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer" },
        }),
      })
    end,
  },
	-- markdown-preview
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = function(plugin)
      vim.opt.rtp:append(plugin.dir)
      vim.fn["mkdp#util#install_sync"](true)
    end,
    keys = {
      { "<leader>m", "<cmd>MarkdownPreviewToggle<CR>", desc = "Toggle Markdown preview" },
    },
  },
	-- Theme gruvbox
  {
  "ellisonleao/gruvbox.nvim",
  priority = 1000,
    config = function()
      require("gruvbox").setup({
        contrast = "hard",
      })
      vim.cmd.colorscheme("gruvbox")
   end,
  },
	  {
    "nvim-treesitter/nvim-treesitter",
		branch="master",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "python", "lua", "vim", "vimdoc", "query" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        char = {
          enabled = false,
        },
      },
    },
    keys = {
      {
        "<leader>s",
        mode = { "n", "x" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "<leader>r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
    },
  },
	{
	-- mini.surround:
	-- sa: add
	-- sd: delete
	-- sr: replace
	-- sf find
	-- sF: find left
	-- sh: highlight
    "echasnovski/mini.surround",
    version = false,
    config = function()
      require("mini.surround").setup()
    end,
  },



}, {rocks={enabled=false},})
