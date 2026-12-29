-- Decides whether this Neovim is the "IDE Lite" (scratch buffer in a
-- vertical split at startup, owns the shared server address) or a quick edit
-- from the command line. The answer is in vim.g.ide_mode, which is final once
-- VimEnter fires.
--
-- NVIM_IDE=1, set by the Windows Terminal and WezTerm Neovim entries, always
-- means IDE. Otherwise it's inferred: no arguments, or a single directory, in
-- a window at least MIN_COLUMNS wide.

local MIN_COLUMNS = 120

local function is_wide()
  return vim.o.columns >= MIN_COLUMNS
end

local function detect()
  if vim.g.vscode or #vim.api.nvim_list_uis() == 0 then return false end
  if vim.env.NVIM_IDE == '1' then return true end
  if not is_wide() or vim.tbl_contains(vim.v.argv, '-') then return false end
  local argc = vim.fn.argc()
  return argc == 0 or (argc == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1)
end

vim.g.ide_mode = detect()
-- Don't pass it on to child processes, e.g. "git commit" in a terminal split.
vim.env.NVIM_IDE = nil

local group = vim.api.nvim_create_augroup('IdeMode', { clear = true })

-- "command | nvim" has no "-" argument to detect above.
vim.api.nvim_create_autocmd('StdinReadPre', {
  group = group,
  callback = function() vim.g.ide_mode = false end,
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  nested = true,
  callback = function()
    if not vim.g.ide_mode then return end
    require('settings.server').start()

    -- An explicit NVIM_IDE=1 window can still be too narrow to split.
    if not is_wide() then return end
    -- Scratch on the left; the original window, on the right, keeps the focus.
    local main = vim.api.nvim_get_current_win()
    vim.cmd('leftabove vsplit')
    require('settings.scratch').show(0)
    vim.api.nvim_set_current_win(main)
  end,
})
