# Directory navigation, the zsh counterpart of powershell/psinit/05-navigate.ps1.
#
# The PowerShell version keeps its own MRU history file by wrapping cd; here
# zoxide does that job. Its hook records every directory change (cd, pushd,
# z, the functions below...) in its own frecency database, so cd stays the
# builtin.
#
#   z FOO       jump to the best-ranked directory matching FOO
#   zi / cdh    pick from the history with fzf (cdh as in PowerShell)
#   cdp         back to the previous directory (cd -)
#   up [N]      up N levels, or pick an ancestor with fzf
#   cdf [ROOT] [QUERY]  fuzzy-find a directory below ROOT with fd + fzf
#   dn [DIR]    browse into subdirectories with fzf (see dn below for keys)
#
# Loaded last on purpose: zoxide wants its hook installed after anything
# else that touches chpwd/precmd.

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
    alias cdh=zi
fi

function cdp() { cd - >/dev/null }

# up N: go up N levels. up: choose one of the ancestors of $PWD with fzf.
function up() {
    if [[ -n "$1" ]]; then
        [[ "$1" == <-> ]] || { print -u2 "up: not a number: $1"; return 1 }
        local target=$PWD i
        for (( i = 0; i < $1; i++ )); do target=${target:h}; done
        cd "$target"
        return
    fi

    (( $+commands[fzf] )) || { print -u2 "up: fzf not installed"; return 1 }
    local -a dirs
    local d=$PWD
    while [[ "$d" != / ]]; do
        d=${d:h}
        dirs+=("$d")
    done
    (( $#dirs )) || return 0

    local target
    target=$(print -rl -- "${dirs[@]}" | fzf --height=40% --layout=reverse --no-sort) &&
        cd "$target"
}

# cdf [ROOT] [QUERY]: every directory below ROOT (default .), including
# hidden and gitignored ones, except .git and node_modules.
function cdf() {
    local fd=fd
    (( $+commands[fd] )) || fd=fdfind   # Debian/Ubuntu package name
    (( $+commands[$fd] && $+commands[fzf] )) ||
        { print -u2 "cdf: needs fd and fzf"; return 1 }

    local dir
    dir=$($fd --type d --hidden --no-ignore --exclude .git --exclude node_modules . "${1:-.}" |
        fzf --height=40% --layout=reverse --query="${2:-}") &&
        cd "$dir"
}

# dn [DIR]: step through the directory tree in fzf, starting at DIR (default
# $PWD), and cd to wherever you stop.
#   Enter / Ctrl-L  descend into the selected directory (. stays put)
#   Alt-H           go up to the parent
#   Tab (Ctrl-I)    cd to the selected directory (. = the one being shown)
#   Esc             cancel
function dn() {
    (( $+commands[fzf] )) || { print -u2 "dn: fzf not installed"; return 1 }
    local dir=${${1:-$PWD}:A} out key sel
    local -a lines subdirs

    while true; do
        subdirs=("$dir"/*(ND/:t))   # D: include dot-directories
        out=$(print -rl -- . "${subdirs[@]}" |
            fzf --no-sort --layout=reverse --height=40% \
                --expect=alt-h,ctrl-l,tab --header="$dir") || return 0
        # First line is the key pressed (empty for Enter), second the selection.
        lines=("${(@f)out}")
        key=$lines[1] sel=$lines[2]

        case $key in
            alt-h)
                dir=${dir:h} ;;
            ctrl-l|'')
                [[ -n "$sel" && "$sel" != . ]] && dir=${dir%/}/$sel ;;
            tab|ctrl-i)
                [[ "$sel" == . ]] && cd "$dir" || cd "${dir%/}/$sel"
                return ;;
        esac
    done
}
