return {
  'harrisoncramer/gitlab.nvim',
  -- branch = "main", -- Uncomment to use a stable version. The default, possibly unstable, but more actively maintained branch is `develop`.
  dependencies = {
    'MunifTanjim/nui.nvim',
    'dlyongemallo/diffview-plus.nvim', -- Maintained fork of "sindrets/diffview.nvim".
    'stevearc/dressing.nvim', -- Recommended but not required. Better UI for pickers.
    'nvim-tree/nvim-web-devicons', -- Recommended but not required. Icons in discussion tree.
  },
  event = 'VeryLazy', -- load after startup so the plugin's global gl* keymaps exist
  keys = {
    {
      '<leader>gm',
      function()
        require('gitlab').choose_merge_request()
      end,
      desc = '[G]itlab choose [M]erge request',
    },
    {
      '<leader>gv',
      function()
        require('gitlab').review()
      end,
      desc = '[G]itlab re[V]iew',
    },
  },
  config = function(_, opts)
    require('gitlab').setup(opts)
    -- ponytail: monkeypatch for an upstream bug: gitlab.nvim passes repo-root paths to git, which reads them
    -- relative to cwd, so from a subdir (e.g. backend/) the diff is empty and comments get a bogus position (400).
    -- `:(top)` makes git read them from the repo root. Remove once fixed upstream.
    local git = require 'gitlab.git'
    local top = function(p)
      return p and p ~= '' and (':(top)' .. p) or p
    end
    local diff_files, has_changes = git.diff_files, git.has_changes
    git.diff_files = function(old_sha, new_sha, old_path, new_path)
      return diff_files(old_sha, new_sha, top(old_path), top(new_path))
    end
    git.has_changes = function(file)
      return has_changes(top(file))
    end
  end,
  ---@type GitlabSettings
  opts = {
    discussion_tree = { draft_mode = true }, -- comments pile up as a pending review; publish with glP
    -- Reuse glab's stored token instead of a .gitlab.nvim file / GITLAB_TOKEN
    auth_provider = function()
      local host = 'gitlab.com' -- or a self-hosted host
      local out = vim.system({ 'glab', 'config', 'get', 'token', '--host', host }, { text = true }):wait()
      local token = vim.trim(out.stdout or '')
      if out.code ~= 0 or token == '' then
        return nil, nil, 'glab: no token for ' .. host
      end
      return token, 'https://' .. host, nil
    end,
  },
}
