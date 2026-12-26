-- nvim-treesitter `main` branch (the frozen `master` branch doesn't support
-- Neovim 0.12+). `main` is a rewrite: it only installs parsers and queries;
-- highlighting is Neovim's own `vim.treesitter.start()`. Building parsers
-- needs the `tree-sitter` CLI (0.26.1+) and a C compiler on PATH.
-- See neovim/README.md.
local parsers = { "c_sharp", "lua", "python", "rust", "typescript" }

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- main does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      if ts.install then
        ts.install(parsers)
      else
        -- Still on the old `master` checkout (e.g. lazy-lock.json not yet
        -- updated); highlighting below still works with bundled parsers.
        vim.notify("nvim-treesitter is not on the `main` branch: run :Lazy update nvim-treesitter",
          vim.log.levels.WARN)
      end

      -- Start highlighting for any filetype that has a parser available
      -- (installed above or bundled with Neovim); silently skip the rest.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("dsa-treesitter-start", { clear = true }),
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },
}
