-- Replaced by the snacks.nvim picker (see plugins/snacks.lua and
-- settings/mappings.lua). Kept installed for now, reachable only through
-- :Telescope, in case something turns out to be missing. Remove this file and
-- its line in lazy/plugins.lua once it's no longer needed.
return {
 {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    opts = {
      defaults = {
        layout_strategy = "vertical",
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
        winblend = 0,
        mappings = {
          i = {
            ["<C-j>"] = "move_selection_next",
            ["<C-k>"] = "move_selection_previous",
            ["<C-h>"] = "which_key"
          },
        },
      },
    },
  }}
