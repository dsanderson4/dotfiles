-- File tree sidebar. Replaced nvim-tree, whose filesystem watchers misbehaved
-- on Windows (ENOENT on short-lived %TEMP% folders, hangs once Roslyn starts
-- rewriting obj/). neo-tree doesn't use libuv watchers by default; it
-- refreshes on write and when the tree gains focus.

-- h: collapse an open folder, otherwise jump to the parent folder. On the root
-- line, re-root the tree one directory up (same as <bs>).
local function collapse_or_parent(state)
  local node = state.tree:get_node()
  if not node then return end
  local parent_id = node:get_parent_id()
  if not parent_id then
    if state.commands.navigate_up then state.commands.navigate_up(state) end
  elseif node:has_children() and node:is_expanded() then
    state.commands.toggle_node(state)
  else
    require("neo-tree.ui.renderer").focus_node(state, parent_id)
  end
end

-- l: expand a closed folder, step into an open one, or open a file.
local function expand_or_open(state)
  local node = state.tree:get_node()
  if not node then return end
  if node.type == "directory" and node:has_children() and node:is_expanded() then
    require("neo-tree.ui.renderer").focus_node(state, node:get_child_ids()[1])
  else
    state.commands.open(state)
  end
end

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
    window = {
      mappings = {
        ["h"] = { collapse_or_parent, desc = "collapse_or_parent" },
        ["l"] = { expand_or_open, desc = "expand_or_open" },
        ["L"] = "focus_preview", -- default is l
        ["<cr>"] = "open_with_window_picker", -- same as w
        -- Zoxide directory picker, which re-roots this tree at the pick. Here
        -- because <leader>fz doesn't work in the tree: neo-tree's own <space>
        -- and f mappings take the keys first.
        ["Z"] = {
          function() require("snacks").picker.zoxide() end,
          desc = "zoxide",
        },
      },
    },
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
