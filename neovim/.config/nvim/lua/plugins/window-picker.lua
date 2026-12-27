-- Window picker, used by <C-w>p (see settings/mappings.lua) and by neo-tree's
-- open_with_window_picker. Replaced winpick.nvim, which neo-tree doesn't support.

-- Custom hint: a centered box in each window showing "A: path/to/file".
local hint = { wins = {} }

function hint:set_config(config)
  self.chars = config.chars
end

function hint:draw(windows)
  for i, win in ipairs(windows) do
    local label = self.chars[i]
    if not label then break end -- more windows than selection_chars

    local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))
    if name ~= "" then
      label = label .. ": " .. vim.fn.fnamemodify(name, ":~:.")
    end

    local text = "    " .. label .. "    "
    local width = vim.fn.strdisplaywidth(text)
    local height = 3

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "", text, "" })

    table.insert(self.wins, vim.api.nvim_open_win(buf, false, {
      relative = "win",
      win = win,
      width = width,
      height = height,
      col = math.floor((vim.api.nvim_win_get_width(win) - width) / 2),
      row = math.floor((vim.api.nvim_win_get_height(win) - height) / 2),
      focusable = false,
      style = "minimal",
      border = "double",
    }))
  end
end

function hint:clear()
  for _, win in ipairs(self.wins) do
    pcall(vim.api.nvim_win_close, win, true)
  end
  self.wins = {}
end

return {
  "s1n7ax/nvim-window-picker",
  version = "2.*",
  lazy = true, -- loaded by the first require("window-picker")
  opts = {
    hint = hint,
    selection_chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
    prompt_message = "Pick a window: ",
  },
  config = function(_, opts)
    require("window-picker").setup(opts)
  end,
}
