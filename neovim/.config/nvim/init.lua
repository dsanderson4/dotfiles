vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.keymap.set("", "<Space>", "<Nop>", { silent = true })

require 'settings.settings'
require 'settings.mode'
require 'settings.scratch'
require 'lazy.bootstrap'
require 'lazy.plugins'
require 'settings.mappings'
