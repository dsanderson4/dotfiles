-- File tree sidebar. Replaced nvim-tree, whose filesystem watchers misbehaved
-- on Windows (ENOENT on short-lived %TEMP% folders, hangs once Roslyn starts
-- rewriting obj/). neo-tree doesn't use libuv watchers by default; it
-- refreshes on write and when the tree gains focus.
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  cmd = "Neotree",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
    "s1n7ax/nvim-window-picker", -- for open_with_window_picker (w)
  },
  init = function()
    -- Color gitignored files muted purple and untracked files teal, instead of
    -- gray. A folder containing any untracked file is shown as untracked, even
    -- if it also has modified files. Reapplied on ColorScheme because onedark
    -- sets these groups itself.
    local function set_highlights()
      vim.api.nvim_set_hl(0, "NeoTreeGitIgnored", { fg = "#9a7fb0" })
      vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", { fg = "#5fb3a8" })
    end
    set_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("NeoTreeCustomHighlights", { clear = true }),
      callback = set_highlights,
    })
  end,
  opts = {
    close_if_last_window = true,
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = false,
      filtered_items = {
        -- Treat dotfiles and gitignored files as normal files. Toggling them
        -- visible with H instead would leave them, and everything under a
        -- filtered folder, grayed out.
        hide_dotfiles = false,
        hide_gitignored = false,
      },
    },
  },
}
