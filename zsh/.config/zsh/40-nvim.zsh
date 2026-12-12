# Open files in an already-running Neovim, the zsh counterpart of
# powershell/psinit/03-nvim.ps1. The logic (socket path, fallback to a local
# Neovim when none is running) lives in neovim/nvim-remote.sh, shared with
# vifm and Lazygit.
(( $+commands[nvim] )) || return 0

# vr FILE...: open FILE(s) in the running Neovim, or start one here.
function vr() { ~/dotfiles/neovim/nvim-remote.sh "$@" }

# v: same as vr for now. On Windows "v" also switches Windows Terminal to the
# Neovim tab; Ghostty has no CLI/IPC for focusing a tab, so there's no
# equivalent here yet.
function v() { vr "$@" }

