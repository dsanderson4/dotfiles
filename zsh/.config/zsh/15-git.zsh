# Git helpers, the zsh counterpart of powershell/psinit/15-git.ps1.
#
#   ghc [URL]   clone a GitHub HTTPS URL into ~/github/<user>/<repo>
#               (defaults to the clipboard contents if URL is omitted)
(( $+commands[git] )) || return 0

function ghc() {
    local url=$1
    if [[ -z $url ]]; then
        if [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-paste] )); then
            url=$(wl-paste --no-newline)
        elif (( $+commands[xclip] )); then
            url=$(xclip -selection clipboard -o)
        elif (( $+commands[pbpaste] )); then
            url=$(pbpaste)
        else
            print -u2 "ghc: no URL given and no clipboard tool found"
            return 1
        fi
    fi

    if [[ ! $url =~ '^https://github\.com/([^/]+)/([^/]+)/?$' ]]; then
        print -u2 "ghc: not a GitHub HTTPS URL: $url"
        return 1
    fi
    local user=$match[1] repo=${match[2]%.git}
    local target=~/github/$user/$repo

    mkdir -p ${target:h} && git clone $url $target
}
