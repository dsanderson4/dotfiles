export EDITOR=nvim
export LS_COLORS="$LS_COLORS:ow=1;34:tw=1;34:"
# Lazygit on macOS reads ~/Library/Application Support/lazygit, not the
# stowed ~/.config/lazygit; point it at the stowed config explicitly.
[[ $OSTYPE == darwin* ]] && export LG_CONFIG_FILE=~/.config/lazygit/config.yml
# -U keeps $path (and so $PATH) free of duplicates: under Hyprland ~/bin is
# already on PATH (hyprland/.config/hypr/hyprland.lua), so this append is a
# no-op there but still adds it everywhere else (WSL, MSYS2, Mac, TTY).
typeset -U path PATH
path+=(~/bin)
