# Directory listings with eza, the zsh counterpart of
# powershell/psinit/07-eza.ps1.
#
# Most of the PowerShell version is Expand-EzaArgs, which expands wildcards
# itself because PowerShell passes them to native programs unexpanded. zsh
# globs before eza runs (and stops with "no matches found" on a miss, like
# Expand-EzaArgs does), so here the functions just pass "$@" through. eza
# also finds the terminal width itself, so no --width either.
#
#   d [ARGS]    long listing, dot-files, directories first, icons
#   dl [ARGS]   the same, paged through less with line numbers
#   dz [ARGS]   plain ls -la (the zsh-native listing; PowerShell has dp for Get-ChildItem)

alias dz="ls -la"

if (( ! $+commands[eza] )); then
    alias d="ls -la"
    return 0
fi

# Share the icon/colour theme with PowerShell (theme.yml, generated from
# Terminal-Icons) rather than keeping a second copy in ~/.config/eza.
[[ -r ~/dotfiles/powershell/psinit/theme.yml ]] &&
    export EZA_CONFIG_DIR=~/dotfiles/powershell/psinit

function d() { eza -l -h --icons --group-directories-first -a "$@" }

# --icons alone means "auto", which drops them when piped, so force them.
# PowerShell sets LESS='-R -N' globally; here the flags apply to dl only, so
# man pages and git's pager don't get line numbers.
function dl() {
    eza -l --icons=always --color=always --group-directories-first -a "$@" | less -R -N
}
