-- Used for closing buffers without closing their windows (<leader>bk), and as
-- the fuzzy finder for files, grep, LSP results, zoxide, etc. (see
-- settings/mappings.lua and plugins/lspconfig.lua). Its buffer picker doubles
-- as an IBuffer-like list on <leader>bl: d marks, x closes the marked buffers
-- (or the one under the cursor), o or w opens in a picked window, / or i
-- searches.

-- Windows a buffer can be opened in: not neo-tree, terminals, or floats. The
-- picker's own windows are floats, and still exist while it's hidden.
local function editor_windows(windows)
  return vim.tbl_filter(function(win)
    local bo = vim.bo[vim.api.nvim_win_get_buf(win)]
    return vim.api.nvim_win_get_config(win).relative == ""
      and bo.filetype ~= "neo-tree"
      and bo.buftype ~= "terminal"
  end, windows)
end

-- Used instead of snacks' own pick_win, which also offers neo-tree and
-- terminal windows. Returning true stops the rest of the key's actions.
local function pick_window(picker)
  picker.layout:hide()
  local win = require("window-picker").pick_window({ filter_func = editor_windows })
  if not win then
    picker.layout:unhide()
    return true
  end
  picker.main = win
end

-- Opening acts on the marked items if there are any. Marks are for closing
-- here, so drop them first to open the buffer under the cursor.
local function clear_marks(picker)
  picker.list:set_selected({})
end

local open_in_window = { { "pick_window", "clear_marks", "jump" }, desc = "Open in picked window" }

return {
  "folke/snacks.nvim",
  version = "2.*",
  lazy = true, -- loaded by the first require("snacks")
  dependencies = {
    "nvim-tree/nvim-web-devicons",
    "s1n7ax/nvim-window-picker",
  },
  opts = {
    picker = {
      ui_select = false, -- leave vim.ui.select alone
      -- Preview below the list, search box on top (as Telescope was set up).
      layout = { preset = "vertical" },
      sources = {
        zoxide = {
          -- Change directory and show it in neo-tree, instead of the default
          -- of opening a session or a file picker there.
          confirm = function(picker, item)
            picker:close()
            if not item then return end
            local dir = require("snacks").picker.util.dir(item)
            vim.fn.chdir(dir)
            require("neo-tree.command").execute({ action = "focus", dir = dir })
          end,
        },
        buffers = {
          focus = "list",
          nofile = true, -- include *scratch*
          actions = {
            pick_window = pick_window,
            clear_marks = clear_marks,
          },
          win = {
            list = {
              keys = {
                ["d"] = { "select_and_next", mode = { "n", "x" }, desc = "Mark" },
                ["dd"] = false, -- would make d wait for a second key
                ["x"] = { "bufdelete", desc = "Close marked" },
                ["o"] = open_in_window,
                ["w"] = open_in_window, -- same as in neo-tree
                ["<CR>"] = { { "clear_marks", "confirm" }, desc = "Open" },
              },
            },
          },
        },
      },
    },
  },
}
