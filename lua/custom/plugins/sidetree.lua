-- sidetree: file tree sidebar with a ranked jump filter (press / in the tree).
-- Its index program is built from index/ with the Blood compiler, which must be installed
-- (see :checkhealth sidetree). Replaces neo-tree.
local audio_extensions = { wav = true, mp3 = true, m4a = true, aac = true, ogg = true, flac = true }

local function play_audio(node)
  local command = vim.fn.has 'mac' == 1 and { 'afplay', node.path } or { 'paplay', node.path }
  vim.fn.jobstart(command, {
    detach = true,
    on_exit = function(_, exit_code)
      if exit_code ~= 0 then
        vim.notify('Failed to play audio file: ' .. node.name, vim.log.levels.ERROR)
      end
    end,
  })
  vim.notify('Playing: ' .. node.name, vim.log.levels.INFO)
end

return {
  'kylesnowschwartz/sidetree.nvim',
  build = function(plugin)
    require('sidetree.build').run(plugin.dir)
  end,
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  cmd = 'Sidetree',
  keys = {
    { '\\', '<cmd>Sidetree reveal<CR>', desc = 'File tree: reveal current file', silent = true },
  },
  opts = {
    mappings = {
      ['\\'] = 'close',
      ['y'] = function(node)
        if node then
          vim.fn.setreg('+', node.path, 'c')
          vim.notify('Copied path: ' .. node.path, vim.log.levels.INFO)
        end
      end,
      -- Open a file but keep the cursor in the tree; toggle a directory.
      ['<Tab>'] = function(node)
        if not node then
          return
        end
        local sidetree = require 'sidetree'
        sidetree.actions.open(node)
        if not node.is_dir then
          sidetree.reveal(node.path)
        end
      end,
      -- Play audio files instead of opening them.
      ['<CR>'] = function(node)
        if not node then
          return
        end
        local extension = node.name:match '%.([^.]+)$'
        if not node.is_dir and extension and audio_extensions[extension:lower()] then
          play_audio(node)
        else
          require('sidetree').actions.open(node)
        end
      end,
    },
  },
}
