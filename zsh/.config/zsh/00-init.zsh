export EDITOR=vim
export LS_COLORS="$LS_COLORS:ow=1;34:tw=1;34:"
# -U keeps $path (and so $PATH) free of duplicates: under Hyprland ~/bin is
# already on PATH (hyprland/.config/hypr/hyprland.lua), so this append is a
# no-op there but still adds it everywhere else (WSL, MSYS2, Mac, TTY).
typeset -U path PATH
path+=(~/bin)
