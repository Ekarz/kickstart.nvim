return {
  'folke/noice.nvim',
  event = 'VeryLazy',
  dependencies = { 'MunifTanjim/nui.nvim' },
  opts = {
    presets = { command_palette = true, long_message_to_split = true },
    lsp = { progress = { enabled = false } }, -- fidget already shows LSP progress
    messages = { view_search = 'mini' },
  },
}
