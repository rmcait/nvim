-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- netrw無効化（nvim-treeを使うため）
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- 基本設定
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.termguicolors = true
vim.opt.clipboard = "unnamedplus"
vim.opt.splitright = true  -- 常に右に分割
vim.opt.fillchars:append({ vert = "▏", vertleft = "▏", vertright = "▏", verthoriz = "▏" })

-- 現在のバッファを右に分割
vim.keymap.set("n", "<leader>v", "<cmd>vsplit<CR>", { desc = "右に分割" })

-- ウィンドウ操作
vim.keymap.set("n", "<leader>c", "<C-w>c", { desc = "現在のウィンドウを閉じる" })
vim.keymap.set("n", "<leader>o", "<C-w>o", { desc = "他のウィンドウを全て閉じる" })


-- nvim . でVSCode風レイアウト（左: ファイルツリー、右: 空バッファ）
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
      require("nvim-tree.api").tree.open()
    end
  end,
})

require("lazy").setup({
  -- Fuzzy Finder
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>",  desc = "ファイル検索" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>",   desc = "文字列検索" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>",     desc = "バッファ一覧" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>",   desc = "ヘルプ検索" },
      { "<leader>fr", "<cmd>Telescope oldfiles<CR>",    desc = "最近のファイル" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          prompt_prefix = "  ",
          selection_caret = " ",
          sorting_strategy = "ascending",
          layout_config = { prompt_position = "top" },
        },
      })
      telescope.load_extension("fzf")
    end,
  },

  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    keys = {
      { "<leader>e",  "<cmd>NvimTreeToggle<CR>",   desc = "Toggle NvimTree" },
      { "<leader>hh", "<cmd>NvimTreeFocus<CR>",    desc = "Focus NvimTree" },
    },
    config = function()
      require("nvim-tree").setup({
        hijack_netrw = true,
        filesystem_watchers = {
          enable = true,   -- ブランチ切り替えを自動検知して即時更新
        },
        git = {
          enable = true,
          ignore = false,
          timeout = 400,
        },
        renderer = {
          highlight_git = true,
          icons = {
            show = { git = true },
            glyphs = {
              git = {
                unstaged  = "✹",
                staged    = "✚",
                unmerged  = "═",
                renamed   = "➜",
                untracked = "✭",
                deleted   = "✖",
                ignored   = "☒",
              },
            },
          },
        },
        view = {
          width = 30,
          side = "left",
        },
      })

      -- git ステータスの色設定（VSCode風）
      vim.api.nvim_set_hl(0, "NvimTreeGitDirtyIcon",    { fg = "#f7c948" })
      vim.api.nvim_set_hl(0, "NvimTreeGitStagedIcon",   { fg = "#73c991" })
      vim.api.nvim_set_hl(0, "NvimTreeGitUntrackedIcon",{ fg = "#73c991" })
      vim.api.nvim_set_hl(0, "NvimTreeGitDeletedIcon",  { fg = "#f14c4c" })
      vim.api.nvim_set_hl(0, "NvimTreeGitRenamedIcon",  { fg = "#f7c948" })
      vim.api.nvim_set_hl(0, "NvimTreeGitMergeIcon",    { fg = "#f14c4c" })
    end,
  },

  -- シンタックスハイライト強化
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()
      require("nvim-treesitter").install({
        "lua", "python", "javascript", "typescript", "tsx",
        "go", "rust", "json", "yaml", "markdown",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })
    end,
  },

  -- タブバー
  {
    "akinsho/bufferline.nvim",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("bufferline").setup({
        highlights = {
          -- 全背景透明、文字色のみで WezTerm カラーを踏襲
          --   inactive fg = #5c6d74, active fg = #ae8b2d
          fill                  = { bg = "NONE" },
          background            = { fg = "#5c6d74", bg = "NONE" },
          buffer_selected       = { fg = "#ae8b2d", bg = "NONE", bold = true },
          buffer_visible        = { fg = "#6e8088", bg = "NONE" },
          separator             = { fg = "#5c6d74", bg = "NONE" },
          separator_selected    = { fg = "#ae8b2d", bg = "NONE" },
          separator_visible     = { fg = "#6e8088", bg = "NONE" },
          indicator_selected    = { sp = "#ae8b2d", underline = true },
          modified              = { fg = "#eed49f", bg = "NONE" },
          modified_selected     = { fg = "#eed49f", bg = "NONE" },
          close_button          = { fg = "#5c6d74", bg = "NONE" },
          close_button_selected = { fg = "#ae8b2d", bg = "NONE" },
          numbers               = { fg = "#5c6d74", bg = "NONE" },
          numbers_selected      = { fg = "#ae8b2d", bg = "NONE", bold = true },
          tab                   = { fg = "#5c6d74", bg = "NONE" },
          tab_selected          = { fg = "#ae8b2d", bg = "NONE", bold = true },
          tab_separator         = { fg = "#5c6d74", bg = "NONE" },
          tab_separator_selected= { fg = "#ae8b2d", bg = "NONE" },
          diagnostic            = { fg = "#5c6d74", bg = "NONE" },
          diagnostic_selected   = { fg = "#ae8b2d", bg = "NONE", bold = true },
          offset_separator      = { fg = "#5c6d74", bg = "NONE" },
        },
        options = {
          separator_style = "slant",
          always_show_bufferline = true,
          show_buffer_close_icons = true,
          show_close_icon = false,
          color_icons = true,
          diagnostics = "nvim_lsp",
          diagnostics_indicator = function(count, level)
            local icon = level:match("error") and "  " or "  "
            return icon .. count
          end,
          indicator = { style = "underline" },
          custom_filter = function(buf_number)
            local name = vim.fn.bufname(buf_number)
            if name:match("neo_tree") then return false end
            return true
          end,
          offsets = {
            {
              filetype = "NvimTree",
              text = "  Explorer",
              highlight = "Directory",
              separator = true,
            },
          },
        },
      })
      -- タブ移動
      vim.keymap.set("n", "<S-l>", "<cmd>BufferLineCycleNext<CR>", { desc = "次のタブ" })
      vim.keymap.set("n", "<S-h>", "<cmd>BufferLineCyclePrev<CR>", { desc = "前のタブ" })
      vim.keymap.set("n", "<leader>w", "<cmd>bd<CR>", { desc = "タブを閉じる" })
    end,
  },

  -- インデントスコープ
  {
    "echasnovski/mini.indentscope",
    version = false,
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("mini.indentscope").setup({
        symbol = "│",
        options = { try_as_border = true },
      })
      -- ターミナルやNERDTreeでは無効化
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "NvimTree", "help", "terminal", "lazy", "mason" },
        callback = function()
          vim.b.miniindentscope_disable = true
        end,
      })
    end,
  },

  -- チャンクハイライト
  {
    "shellRaining/hlchunk.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("hlchunk").setup({
        chunk = {
          enable = true,
          style = { { fg = "#9d6fd4" } },
        },
        indent = { enable = false },
        line_num = { enable = false },
        blank = { enable = false },
      })
    end,
  },

  -- エディタ内Mermaidレンダリング（ズーム・インライン表示）
  {
    "3rd/image.nvim",
    build = false,
    opts = {
      processor = "magick_cli",
      backend = "sixel", -- WezTerm対応
      max_height_window_percentage = 50,
      integrations = {},
    },
  },
  {
    "3rd/diagram.nvim",
    dependencies = { "3rd/image.nvim" },
    ft = { "markdown" },
    keys = {
      {
        "<leader>md",
        function() require("diagram").show_diagram_hover() end,
        desc = "ダイアグラムを別タブで表示",
      },
    },
    config = function()
      require("diagram").setup({
        integrations = {
          require("diagram.integrations.markdown"),
        },
        events = {
          render_buffer = { "InsertLeave", "BufWinEnter" },
          clear_buffer  = { "BufLeave" },
        },
        renderer_options = {
          mermaid = {
            theme = "dark",
            scale = 2,
          },
        },
      })
    end,
  },

  -- Mermaid対応 Markdownプレビュー（旧: mermaid-playground.nvim）
  {
    "selimacerbas/markdown-preview.nvim",
    dependencies = { "selimacerbas/live-server.nvim" },
    ft = { "markdown" },
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreview<CR>",        desc = "Markdownプレビュー開始" },
      { "<leader>ms", "<cmd>MarkdownPreviewStop<CR>",    desc = "Markdownプレビュー停止" },
      { "<leader>mr", "<cmd>MarkdownPreviewRefresh<CR>", desc = "Markdownプレビュー更新" },
    },
    config = function()
      require("markdown_preview").setup({
        instance_mode = "takeover",
        port = 0,
        open_browser = true,
        debounce_ms = 300,
      })
    end,
  },

  -- Markdownプレビュー
  {
    "toppair/peek.nvim",
    build = "deno task --quiet build:fast",
    ft = "markdown",
    config = function()
      require("peek").setup({
        auto_load = false,
        theme = "dark",
      })
      vim.api.nvim_create_user_command("PeekOpen",  require("peek").open,  {})
      vim.api.nvim_create_user_command("PeekClose", require("peek").close, {})
    end,
  },

  -- Git差分表示（追加:緑 / 削除:赤 / 変更:黄）
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("gitsigns").setup({
        signs = {
          add          = { text = "▎" },
          change       = { text = "▎" },
          delete       = { text = "" },
          topdelete    = { text = "" },
          changedelete = { text = "▎" },
        },
        -- 行ハイライト（デフォルトはサインのみ）
        linehl = false,
        -- 行番号にも色を付ける
        numhl = true,
        -- キーマップ
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local map = function(mode, l, r, desc)
            vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
          end
          -- ハンクナビ
          map("n", "]h", gs.next_hunk,          "次のhunk")
          map("n", "[h", gs.prev_hunk,          "前のhunk")
          -- 変更をステージ／リセット
          map("n", "<leader>gs", gs.stage_hunk,  "hunkをstage")
          map("n", "<leader>gr", gs.reset_hunk,  "hunkをreset")
          -- 差分プレビュー
          map("n", "<leader>gp", gs.preview_hunk, "hunkをプレビュー")
          -- blame
          map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "行blame")
        end,
      })
    end,
  },

  -- LSPサーバー管理
  {
    "williamboman/mason.nvim",
    lazy = false,
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = false,
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        -- 使う言語に応じて追加する
        ensure_installed = {
          "lua_ls",        -- Lua
          "ts_ls",         -- TypeScript / JavaScript
          "pyright",       -- Python
        },
        automatic_installation = true,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = { "williamboman/mason-lspconfig.nvim" },
    config = function()
      local lspconfig = require("lspconfig")
      local capabilities = vim.lsp.protocol.make_client_capabilities()

      -- キーマップ（LSPがアタッチされたバッファのみ有効）
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(key, fn, desc)
            vim.keymap.set("n", key, fn, { buffer = ev.buf, desc = desc })
          end
          map("gd",         vim.lsp.buf.definition,      "定義へジャンプ")
          map("gD",         vim.lsp.buf.declaration,     "宣言へジャンプ")
          map("gr",         vim.lsp.buf.references,      "参照一覧")
          map("gi",         vim.lsp.buf.implementation,  "実装へジャンプ")
          map("K",          vim.lsp.buf.hover,           "ホバードキュメント")
          map("<leader>rn", vim.lsp.buf.rename,          "リネーム")
          map("<leader>ca", vim.lsp.buf.code_action,     "コードアクション")
          map("[d",         vim.diagnostic.goto_prev,    "前のdiagnostic")
          map("]d",         vim.diagnostic.goto_next,    "次のdiagnostic")
        end,
      })

      -- 各サーバーのセットアップ
      lspconfig.lua_ls.setup({ capabilities = capabilities })
      lspconfig.ts_ls.setup({ capabilities = capabilities })
      lspconfig.pyright.setup({ capabilities = capabilities })
    end,
  },

  -- シンボルアウトライン（class / function を辿る）
  {
    "stevearc/aerial.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<leader>a",  "<cmd>AerialToggle!<CR>", desc = "アウトライン トグル" },
      { "[[",         "<cmd>AerialPrev<CR>",     desc = "前のシンボルへ" },
      { "]]",         "<cmd>AerialNext<CR>",     desc = "次のシンボルへ" },
      { "<leader>fs", "<cmd>Telescope aerial<CR>", desc = "シンボル検索" },
    },
    config = function()
      require("aerial").setup({
        backends = { "treesitter", "lsp" },
        layout = {
          width = 35,
          default_direction = "right",
        },
        show_guides = true,
        -- nvim-tree が開いているときも bufferline offset と被らないよう右に出す
        attach_mode = "window",
        -- 対応フィルタ（不要なら削除可）
        filter_kind = {
          "Class", "Constructor", "Enum", "Function",
          "Interface", "Method", "Module", "Struct",
        },
      })
      -- telescope 連携（未ロード時のエラーを回避）
      pcall(function()
        require("telescope").load_extension("aerial")
      end)
    end,
  },

  -- Catppuccin（Pastel Powerline風カラースキーム）
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "macchiato",         -- pastel dark: macchiato / frappe
        transparent_background = true,
        term_colors = true,
        integrations = {
          treesitter = true,
          mini = { enabled = true },
        },
        styles = {
          comments    = { "italic" },
          keywords    = { "bold" },
          functions   = {},
          variables   = {},
          conditionals = { "bold" },
        },
        custom_highlights = function(c)
          return {
            -- Keywords: 明るい紫（制御構文・最も目立つ）
            Keyword      = { fg = "#d4aaff", bold = true },
            Statement    = { fg = "#d4aaff", bold = true },
            Conditional  = { fg = "#d4aaff", bold = true },
            Repeat       = { fg = "#d4aaff", bold = true },
            Exception    = { fg = "#ff6e7a", bold = true },
            Include      = { fg = "#d4aaff", bold = true },
            Define       = { fg = "#d4aaff", bold = true },

            -- Functions: 明るいブルー
            Function           = { fg = "#7dc8ff" },
            ["@function"]      = { fg = "#7dc8ff" },
            ["@function.call"] = { fg = "#5bc8ef" },
            ["@method"]        = { fg = "#7dc8ff" },
            ["@method.call"]   = { fg = "#5bc8ef" },

            -- Strings: 明るいグリーン
            String             = { fg = "#a8ed8c" },
            ["@string"]        = { fg = "#a8ed8c" },
            ["@string.escape"] = { fg = "#50e0c0" },

            -- Numbers / Constants: 明るいオレンジ
            Number   = { fg = "#ffb347" },
            Float    = { fg = "#ffb347" },
            Boolean  = { fg = "#ffb347", bold = true },
            Constant = { fg = "#ffb347" },

            -- Types: 明るいピンク
            Type              = { fg = "#ff79c6" },
            ["@type"]          = { fg = "#ff79c6" },
            ["@type.builtin"]  = { fg = "#ffaacc", italic = true },

            -- Variables / Parameters
            ["@variable"]           = { fg = c.text },
            ["@variable.parameter"] = { fg = "#c8d8ff" },
            ["@variable.builtin"]   = { fg = "#d4aaff", italic = true },

            -- Properties / Fields: 明るいシアン
            ["@property"] = { fg = "#6be5ff" },
            ["@field"]    = { fg = "#6be5ff" },

            -- Operators: 明るいティール
            Operator      = { fg = "#40e8c0" },
            ["@operator"]  = { fg = "#40e8c0" },

            -- Punctuation: やや明るめ（視認性アップ）
            ["@punctuation.bracket"]   = { fg = "#a0b0cc" },
            ["@punctuation.delimiter"] = { fg = "#a0b0cc" },

            -- Comments: 透過背景でも見えやすい明るめのトーン
            Comment      = { fg = "#a0aec8", italic = true },
            ["@comment"]  = { fg = "#a0aec8", italic = true },

            -- Identifiers / PreProc
            Identifier = { fg = c.text },
            PreProc    = { fg = "#c8d8ff" },
            Macro      = { fg = "#d4aaff" },

            -- LSP Semantic highlights
            ["@lsp.type.function"]   = { fg = "#7dc8ff" },
            ["@lsp.type.method"]     = { fg = "#5bc8ef" },
            ["@lsp.type.variable"]   = { fg = c.text },
            ["@lsp.type.parameter"]  = { fg = "#c8d8ff" },
            ["@lsp.type.property"]   = { fg = "#6be5ff" },
            ["@lsp.type.type"]       = { fg = "#ff79c6" },
            ["@lsp.type.class"]      = { fg = "#ff79c6", bold = true },
            ["@lsp.type.interface"]  = { fg = "#ff79c6", italic = true },
            ["@lsp.type.keyword"]    = { fg = "#d4aaff", bold = true },
            ["@lsp.type.macro"]      = { fg = "#d4aaff" },
            ["@lsp.type.namespace"]  = { fg = "#c8d8ff", italic = true },

            -- Visual / Search / CursorLine
            Visual     = { bg = c.surface1 },
            Search     = { fg = c.base, bg = "#d4aaff", bold = true },
            IncSearch  = { fg = c.base, bg = "#7dc8ff", bold = true },
            CursorLine = { bg = c.surface0 },

            -- mini.indentscope
            MiniIndentscopeSymbol = { fg = c.overlay1 },

            -- ウィンドウ分割線: 蛍光紫
            WinSeparator = { fg = "#d4aaff", bg = "NONE" },
          }
        end,
      })
      vim.cmd("colorscheme catppuccin-macchiato")
    end,
  },
})

