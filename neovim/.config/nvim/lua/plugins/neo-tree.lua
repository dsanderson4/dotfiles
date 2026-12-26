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
  },
  opts = {
    close_if_last_window = true,
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = false,
    },
  },
}
