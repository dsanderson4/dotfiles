#!/bin/sh
# Open files in the already-running Neovim on Linux/macOS: the Unix
# counterpart of nvim-remote.ps1, powershell/psinit/03-nvim.ps1 and
# lazygit/edit-in-neovim.ps1. Used by the zsh "v"/"vr" functions
# (zsh/.config/zsh/40-nvim.zsh), vifm's "o" mapping (vifm/.vifm/vifmrc),
# Lazygit's edit command (lazygit/.config/lazygit/config.yml), and Yazi's
# edit opener (yazi/.config/yazi/yazi.toml).
#
# The first IDE-mode Neovim claims this socket via serverstart() in
# neovim/.config/nvim/lua/settings/server.lua; the path here must match the one there.
# With no server (or no files), runs Neovim in the current terminal instead;
# with files that is a quick edit, which does not become the server.

dir=${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}
sock=${dir%/}/nvim-server.sock

if [ $# -eq 0 ] || [ ! -S "$sock" ]; then
    exec nvim "$@"
fi

# The server's cwd may differ from ours, so send absolute paths.
for f in "$@"; do
    case $f in
        /*) set -- "$@" "$f" ;;
        *)  set -- "$@" "$PWD/$f" ;;
    esac
    shift
done

# If that Neovim is in WezTerm, switch to its tab, wherever it is: ask it for
# the pane ID and mux socket that WezTerm put in its environment. Done before
# opening the files so that any prompt Neovim shows (e.g. for a swap file) is
# visible. Failure here shouldn't stop the files from opening.
# --headless matters: in a terminal, --remote-expr otherwise starts the UI and
# its escape codes end up in the output.
if command -v wezterm >/dev/null 2>&1; then
    info=$(nvim --headless --server "$sock" \
        --remote-expr '$WEZTERM_PANE . " " . $WEZTERM_UNIX_SOCKET' 2>/dev/null)
    pane=${info%% *}
    if [ -n "$pane" ]; then
        WEZTERM_UNIX_SOCKET=${info#* } wezterm cli --no-auto-start \
            activate-pane --pane-id "$pane" >/dev/null 2>&1
    fi
fi

exec nvim --server "$sock" --remote "$@"
