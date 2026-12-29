-- Something like Emacs' *scratch*: a buffer for notes and trying out Lua that
-- is never saved and never prompts on exit. IDE mode shows it at startup (see
-- settings/mode.lua); :Scratch brings it up in the current window any time.

local M = {}

local bufnr

-- Returns the scratch buffer, creating it if needed. Its text survives being
-- hidden, but not :bdelete or quitting.
function M.get()
  if bufnr and vim.api.nvim_buf_is_loaded(bufnr) then return bufnr end
  if bufnr and vim.api.nvim_buf_is_valid(bufnr) then
    vim.api.nvim_buf_delete(bufnr, { force = true }) -- left over from :bdelete
  end

  bufnr = vim.api.nvim_create_buf(true, false)
  vim.bo[bufnr].buftype = 'nofile'
  vim.bo[bufnr].bufhidden = 'hide'
  vim.bo[bufnr].swapfile = false
  vim.api.nvim_buf_set_name(bufnr, '*scratch*')
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, {
    '-- This buffer is for text that is not saved, and for Lua evaluation.',
    '-- <Enter> runs the current line or the selection; :source runs it all.',
    '',
    '',
  })
  vim.bo[bufnr].modified = false
  vim.bo[bufnr].filetype = 'lua'

  vim.keymap.set('n', '<CR>', '<cmd>.source<CR>', { buffer = bufnr, desc = 'Run line' })
  vim.keymap.set('x', '<CR>', ':source<CR>', { buffer = bufnr, silent = true, desc = 'Run selection' })
  return bufnr
end

-- Shows the scratch buffer in the given window, cursor below the header.
function M.show(win)
  local buf = M.get()
  vim.api.nvim_win_set_buf(win, buf)
  vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
end

vim.api.nvim_create_user_command('Scratch', function() M.show(0) end, { desc = 'Open the scratch buffer' })

return M
