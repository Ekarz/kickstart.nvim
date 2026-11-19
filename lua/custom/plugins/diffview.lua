return {
  'dlyongemallo/diffview-plus.nvim',
  config = function()
    local _diffview = require 'diffview'
    _diffview.setup {
      keymaps = {
        -- Free `gl` so gitlab.nvim's global gl* keymaps work inside diffview buffers
        view = { gl = false },
        file_panel = { gl = false },
      },
    }

    vim.keymap.set('n', '<leader>do', function()
      _diffview.open()
    end, { desc = '[O]pen local diffs' })

    vim.keymap.set('n', '<leader>db', function()
      _diffview.file_history()
    end, { desc = 'See diffs for [B]ranch' })
  end,
}
