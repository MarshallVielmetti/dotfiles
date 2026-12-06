return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    -- Prepare completion while opening a file, before the first InsertEnter.
    event = { "User FilePost", "InsertEnter" },
    dependencies = { "micangl/cmp-vimtex" },
    opts = function(_, opts)
      opts.performance = vim.tbl_deep_extend("force", opts.performance or {}, {
        debounce = 15,
        throttle = 15,
        fetching_timeout = 80,
        max_view_entries = 40,
      })

      -- Avoid requesting buffer completions too early.
      for _, source in ipairs(opts.sources or {}) do
        if source.name == "buffer" then
          source.keyword_length = 4
          source.option = source.option or {}
          source.option.keyword_length = 4
        end
      end

      -- Keep citation/label details when NvChad formats the completion menu.
      local format = opts.formatting.format
      opts.formatting.format = function(entry, item)
        local menu = item.menu
        item = format(entry, item)
        if entry.source.name == "vimtex" then
          item.menu = menu
          item.menu_hl_group = "Comment"
        end
        return item
      end
    end,
    config = function(_, opts)
      local cmp = require "cmp"
      cmp.setup(opts)
      -- Prefer project-aware LaTeX results; retain the usual sources as fallback.
      cmp.setup.filetype("tex", {
        mapping = {
          ["<Tab>"] = cmp.mapping(function(fallback)
            local ls = require "luasnip"
            if ls.expandable() then
              cmp.abort()
              ls.expand()
            elseif ls.locally_jumpable(1) then
              cmp.abort()
              ls.jump(1)
            elseif cmp.visible() then
              cmp.select_next_item()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            local ls = require "luasnip"
            if ls.locally_jumpable(-1) then
              cmp.abort()
              ls.jump(-1)
            elseif cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { "i", "s" }),
        },
        sources = cmp.config.sources({
          { name = "vimtex", trigger_characters = { "{", "," } },
        }, opts.sources),
      })
    end,
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "latex",
        "python",
      },
    },
  },
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "marksman",
        "markdownlint",
        "pyright",
      },
    },
  },
  {
    "aserowy/tmux.nvim",
    event = "VeryLazy",
    config = function()
      require("tmux").setup {
        navigation = {
          enable_default_keybindings = true,
        },
      }
    end,
  },
  {
    "lervag/vimtex",
    lazy = false,
    init = function()
      -- The simple viewer is the reliable Zathura integration on macOS.
      -- SyncTeX needs a separately configured D-Bus session, so leave it off
      -- until that is intentionally set up.
      vim.g.vimtex_view_method = "zathura_simple"
      vim.g.vimtex_view_zathura_use_synctex = 0
      -- Keep Zathura on a separate PDF that VimTeX refreshes only after a
      -- successful compile, so it never reads the PDF being written by TeX.
      vim.g.vimtex_view_use_temp_files = 1
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk = {
        out_dir = "build",
        options = {
          "-pdf",
          "-interaction=nonstopmode",
          "-synctex=1",
          "-file-line-error",
          -- Check for saved source changes every 0.1 seconds instead of the
          -- latexmk default two-second interval.
          [[-e '$sleep_time = 0.1']],
        },
      }
      -- Delimiter highlighting can block on large math expressions. Keep the
      -- built-in brace highlight; VimTeX motions and text objects remain enabled.
      vim.g.vimtex_matchparen_enabled = 0
      vim.g.vimtex_quickfix_mode = 0
      -- Equation-wrapper math regions are defined in after/syntax/tex.vim.
      vim.g.tex_no_error = 1 -- This been PMO too long
    end,
  },
  {
    "L3MON4D3/LuaSnip",
    config = function(_, opts)
      -- Update linked environment names while typing, including popup completion.
      opts.update_events = { "TextChanged", "TextChangedI", "TextChangedP" }
      require("luasnip").config.setup(opts)

      -- Load snippets from ~/.config/nvim/lua/snippets/
      require("luasnip.loaders.from_lua").lazy_load {
        paths = { vim.fn.stdpath "config" .. "/lua/snippets" },
      }
    end,
  },
}
