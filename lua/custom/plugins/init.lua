return {
  {
    'rmagatti/auto-session',
    lazy = false,

    -- Remove 'folds' from sessionoptions before auto-session loads
    -- Treesitter computes folds dynamically - saving them creates stale state
    init = function()
      vim.opt.sessionoptions:remove 'folds'
    end,

    ---enables autocomplete for opts
    ---@module "auto-session"
    ---@type AutoSession.Config
    opts = {
      suppressed_dirs = { '~/', '~/Projects', '~/Downloads', '~/Code', '/' },
      -- log_level = 'debug',

      pre_save_cmds = {
        function()
          return require('custom.plugins.auto-session.helpers').cleanup_scratch_buffers()
        end,
        -- Close all diffview tabs before saving session
        function()
          vim.cmd 'silent! DiffviewClose'
        end,
      },
    },
  },
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      terminal = {
        enabled = true,
        auto_insert = false, -- Don't auto-enter insert mode when focusing terminal
        start_insert = false, -- Don't start in insert mode when opening terminal
        interactive = false, -- Disable all auto-behaviors for manual control
      },
      styles = {
        terminal = {
          keys = {
            term_normal_ctrl_n = {
              '<C-n>',
              function()
                vim.cmd 'stopinsert'
              end,
              mode = 't',
              desc = 'Ctrl+N to normal mode',
            },
          },
        },
      },
    },
  },
  {
    'catgoose/nvim-colorizer.lua',
    config = function()
      require('colorizer').setup()
    end,
  },
  {
    'ruifm/gitlinker.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    opts = {
      mappings = '<leader>gyy',
    },
  },
  {
    'NeogitOrg/neogit',
    dependencies = {
      'nvim-lua/plenary.nvim', -- required
      'sindrets/diffview.nvim', -- optional - Diff integration
      'nvim-telescope/telescope.nvim',
    },
    config = true,
    keys = {
      { '<leader>gG', '<cmd>Neogit cwd=%:p:h<cr>', desc = 'Neogit (cwd)' },
      { '<leader>gg', '<cmd>Neogit<cr>', desc = 'Neogit (project)' },
      { '<leader>gl', '<cmd>Neogit log<cr>', desc = 'Neogit Log (project)' },
    },
  },
  {
    'fabridamicelli/cronex.nvim',
    config = function()
      require('cronex').setup {
        -- file_patterns = { '*.yaml', '*.yml', '*.tf', '*.cfg', '*.config', '*.conf', '*.crontab' },
        file_patterns = { '*.crontab' },
        extractor = {
          cron_from_line = require('cronex.cron_from_line').cron_from_line_crontab,
          extract = require('cronex.extract').extract,
        },
      }
    end,
  },
  {
    'rachartier/tiny-code-action.nvim',
    -- name = 'tiny-code-action.nvim',
    -- dir = '/Users/kyle/Code/meta-claude/tiny-code-action.nvim',
    -- dev = true,
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope.nvim',
    },
    event = 'LspAttach',
    opts = {
      -- Use delta since you have it installed - much better than vim default
      backend = 'delta',

      -- Use telescope since it's your primary picker throughout config
      picker = 'telescope',

      backend_opts = {
        delta = {
          -- Keep delta headers minimal for cleaner output
          header_lines_to_remove = 4,
          args = {
            '--line-numbers',
            '--side-by-side', -- Good for code actions
            '--width',
            '120', -- Reasonable width
          },
        },
      },

      -- Your config uses Nerd Fonts, so keep the nice icons
      signs = {
        quickfix = { '󰁨', { link = 'DiagnosticWarn' } },
        others = { '󰌶', { link = 'DiagnosticHint' } },
        refactor = { '󱖣', { link = 'DiagnosticInfo' } },
        ['refactor.move'] = { '󰪹', { link = 'DiagnosticInfo' } },
        ['refactor.extract'] = { '󰄵', { link = 'DiagnosticError' } },
        ['source.organizeImports'] = { '󰒺', { link = 'DiagnosticWarn' } },
        ['source.fixAll'] = { '󰃢', { link = 'DiagnosticError' } },
        ['source'] = { '󰏖', { link = 'DiagnosticError' } },
        ['rename'] = { '󰑕', { link = 'DiagnosticWarn' } },
        ['codeAction'] = { '󰌵', { link = 'DiagnosticInfo' } },
      },
    },
  },
  {
    'github/copilot.vim',
    event = 'InsertEnter',
    init = function()
      vim.g.copilot_no_tab_map = true
    end,
    config = function()
      vim.keymap.set('i', '<S-Tab>', 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        desc = 'Accept Copilot suggestion',
      })
    end,
  },
  {
    'nvim-pack/nvim-spectre',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    keys = {
      { '<leader>S', '<cmd>lua require("spectre").toggle()<CR>', desc = 'Toggle [S]pectre' },
      { '<leader>sw', '<cmd>lua require("spectre").open_visual({select_word=true})<CR>', desc = '[S]earch current [w]ord with Spectre' },
      { '<leader>sw', '<cmd>lua require("spectre").open_visual()<CR>', mode = 'v', desc = '[S]earch selection [w]ith Spectre' },
      { '<leader>sp', '<cmd>lua require("spectre").open_file_search({select_word=true})<CR>', desc = '[S]earch in current file with S[p]ectre' },
    },
    opts = {
      color_devicons = true,
      live_update = false, -- Performance: don't auto-update on every keystroke
      open_cmd = 'vnew', -- Open in vertical split
      find_engine = {
        -- Use ripgrep (which you already have for Telescope)
        ['rg'] = {
          cmd = 'rg',
          args = {
            '--color=never',
            '--no-heading',
            '--with-filename',
            '--line-number',
            '--column',
          },
          options = {
            ['ignore-case'] = {
              value = '--ignore-case',
              icon = '[I]',
              desc = 'ignore case',
            },
            ['hidden'] = {
              value = '--hidden',
              desc = 'hidden file',
              icon = '[H]',
            },
          },
        },
      },
      replace_engine = {
        ['sed'] = {
          cmd = 'sed',
          args = nil,
        },
      },
      default = {
        find = {
          cmd = 'rg',
          options = { 'ignore-case' },
        },
        replace = {
          cmd = 'sed',
        },
      },
    },
  },
  {
    '3rd/image.nvim',
    config = function()
      -- Skip image.nvim setup in headless mode (like when running tests)
      if #vim.api.nvim_list_uis() == 0 then
        return
      end
      require('image').setup {
        -- Kitty graphics protocol - native support in Ghostty, best performance
        backend = 'kitty',
        -- Placeholder mode sends the pixels once and marks their position with
        -- ordinary text cells, which is the only Kitty mode that draws through tmux.
        kitty_method = 'unicode-placeholders',
        -- magick_cli uses ImageMagick CLI tools (convert, identify) instead of the Lua rock
        -- This avoids the luarocks.nvim dependency which has broken shebangs on Apple Silicon
        processor = 'magick_cli',

        -- Optimized for direct image viewing
        -- Cell sizes arrive in Retina device pixels, so 1.0 draws an image at half
        -- its point size; 2.0 gives one image pixel per screen point.
        scale_factor = 2.0,
        max_width_window_percentage = nil, -- Allow full width
        max_height_window_percentage = 80, -- Increased from 50% for better viewing

        -- File patterns for direct image opening
        hijack_file_patterns = { '*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.avif' },

        -- Disable features not needed for direct viewing
        window_overlap_clear_enabled = false, -- Prevents clearing images when windows overlap
        editor_only_render_when_focused = false, -- Keep images visible when not focused

        -- Disable integrations since you're not using markdown/html
        integrations = {
          markdown = { enabled = false },
          neorg = { enabled = false },
          typst = { enabled = false },
          html = { enabled = false },
          css = { enabled = false },
        },
      }
    end,
  },
  {
    -- Renders a mermaid block into a picture. markview labels such a block but
    -- draws nothing, so a plan or document that explains itself with a diagram
    -- otherwise has to be read as source.
    '3rd/diagram.nvim',
    enabled = false,
    dependencies = { '3rd/image.nvim' },
    ft = { 'markdown', 'norg' },
    opts = {
      -- Drawn on request rather than as you type. Inline pictures are placed over
      -- the code block they came from, which is the same screen space markview
      -- conceals and re-draws, so the two fight over it; a picture in its own tab
      -- does not.
      events = {
        render_buffer = {},
        clear_buffer = { 'BufLeave' },
      },
      renderer_options = {
        mermaid = { background = 'transparent', theme = 'dark', scale = 2 },
      },
    },
    keys = {
      {
        '<leader>md',
        function()
          require('diagram').show_diagram_hover()
        end,
        ft = { 'markdown', 'norg' },
        desc = '[M]ermaid [d]iagram under the cursor',
      },
    },
  },
  -- {
  --   'ravitemer/mcphub.nvim',
  --   enabled = false,
  --   dependencies = {
  --     'nvim-lua/plenary.nvim',
  --   },
  --   build = 'npm install -g mcp-hub@latest', -- Installs `mcp-hub` node binary globally
  --   config = function()
  --     require('mcphub').setup()
  --   end,
  -- },
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000,
    opts = {
      flavour = 'latte',
      italic_comments = true,
    },
  },
  {
    dir = '/Users/kyle/Code/my-projects/cobalt-neon.nvim',
    priority = 1000,
    config = function()
      require('cobalt-neon').setup {
        italic = { comments = true },
      }
      vim.cmd.colorscheme 'cobalt-neon'
    end,
  },
  {
    dir = '/Users/kyle/Code/my-projects/tekapo-sunset.nvim',
    priority = 1000,
    config = function()
      require('tekapo-sunset').setup {
        italic = { comments = true },
      }
    end,
  },
  {
    dir = '/Users/kyle/Code/my-projects/claude-inline.nvim',
    config = function()
      require('claude-inline').setup {
        debug = true,
      }
    end,
  },
  {
    dir = '/Users/kyle/Code/my-projects/rustless/nvim',
    config = true,
  },
  {
    -- Belafonte Day/Night; pinned because the plugin is new and untagged
    'tuanemuy/belafonte.nvim',
    commit = '3131a4869ce34095f9f912a76211edaccc2e292e',
    priority = 1000,
    config = function()
      require('belafonte').setup {
        variant = 'light',
      }
    end,
  },
  {
    'zaldih/themery.nvim',
    lazy = false,
    config = function()
      require('themery').setup {
        themes = {
          'belafonte',
          'bleu',
          'catppuccin-latte',
          'dawnfox',
          'dayfox',
          'nightfox',
          'cobalt',
          'cobalt-neon',
          'tekapo-sunset-dark',
          'tekapo-sunset-light',
        },
        livePreview = true,
      }
    end,
  },
  {
    dir = '/Users/kyle/Code/my-projects/nerdfont-preview.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      filetypes = { 'go', 'typescript', 'typescriptreact', 'javascript', 'javascriptreact' },
    },
  },
  {
    dir = '/Users/kyle/Code/my-projects/ansi-color-preview.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = { filetypes = { 'go' } },
  },
  {
    '2KAbhishek/nerdy.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    cmd = 'Nerdy',
    keys = {
      { '<leader>si', '<cmd>Telescope nerdy<cr>', desc = '[S]earch [I]cons (Nerd Font)' },
    },
    config = function()
      require('telescope').load_extension 'nerdy'
    end,
  },
  { 'RRethy/nvim-treesitter-endwise' },
  {
    'windwp/nvim-ts-autotag',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      opts = {
        enable_close = true, -- Auto close tags
        enable_rename = true, -- Auto rename pairs of tags
        enable_close_on_slash = false, -- Auto close on trailing </
      },
      aliases = {
        ['eruby'] = 'html', -- Support for .html.erb files
      },
    },
  },
  {
    'MSmaili/wiremux.nvim',
    dependencies = {
      'ibhagwan/fzf-lua', -- optional, for better picker UI
    },
    opts = {},
  },
  {
    -- Previews markdown in the browser and follows the cursor, so the buffer
    -- stays plain text and moves line by line. Needs the `viv` binary
    -- (brew install jannis-baum/tap/vivify).
    'jannis-baum/vivify.vim',
    ft = 'markdown',
    keys = {
      { '<leader>mp', '<cmd>Vivify<cr>', ft = 'markdown', desc = '[M]arkdown [p]review in Vivify' },
    },
  },
  {
    'OXY2DEV/markview.nvim',
    enabled = false,
    -- Upstream self-lazy-loads; wrapping it in lazy.nvim's loader delays previews.
    lazy = false,
    opts = {
      -- Rendered in normal mode, raw source in insert mode (upstream default:
      -- `preview.modes` is n/no/c with no hybrid modes).
      -- Leave frontmatter as plain `--- key: value ---` text: no property icons
      -- from the YAML module, no code-block frame from the markdown module.
      yaml = { enable = false },
      markdown = {
        metadata_minus = { enable = false },
        metadata_plus = { enable = false },
      },
      renderers = {
        markdown_table = function(buffer, item)
          require('markview-smart-tables').render(buffer, item)
        end,
      },
    },
  },
  {
    'gunasekar/markview-smart-tables.nvim',
    enabled = false,
    dependencies = { 'OXY2DEV/markview.nvim' },
    opts = {
      wrap_width = 0.9, -- fraction of window width (>1 means absolute columns)
      wrap_minwidth = 5, -- narrowest a column shrinks to before words hard-break
    },
  },
}
