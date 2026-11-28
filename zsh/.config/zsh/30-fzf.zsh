# fzf integration, the zsh counterpart of powershell/psinit/06-fzf.ps1.
# Skipped on machines without fzf. `fzf --zsh` needs fzf 0.48+.
(( $+commands[fzf] )) || return 0

# Key bindings (Ctrl-T files, Ctrl-R history, Alt-C cd) and ** completion.
# PSFzf's Ctrl-T / Ctrl-R chords on Windows are the same idea.
source <(fzf --zsh)

# Prompt at the top, list growing downward (applies to every fzf invocation).
export FZF_DEFAULT_OPTS="--layout=reverse"
# The key-binding widgets already use --height=40%; add PSFzf's border.
export FZF_CTRL_T_OPTS="--border" FZF_CTRL_R_OPTS="--border" FZF_ALT_C_OPTS="--border"

# Tab: fuzzy completion through fzf-tab, the equivalent of PSFzf's
# Invoke-FzfTabCompletion. Optional: sourced only if installed
# (AUR fzf-tab-git, or `git clone https://github.com/Aloxaf/fzf-tab
# ~/.local/share/fzf-tab`). It takes over Tab, so fzf's own `**<Tab>`
# trigger stops working while it's loaded.
() {
    local f
    for f in /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh \
             /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh \
             /opt/homebrew/share/fzf-tab/fzf-tab.zsh \
             /usr/local/share/fzf-tab/fzf-tab.zsh \
             ~/.local/share/fzf-tab/fzf-tab.plugin.zsh; do
        [[ -r $f ]] && { source $f; return }
    done
}

# Preview/pager helpers. fzf runs --preview in a fresh shell that doesn't
# see our functions, so these are command strings to splice in.
# _fzf_has_delta: git-delta specifically. Arch's unrelated `delta` package (a
# test-case minimizer) installs the same command name.
_fzf_has_delta() { [[ $(delta --version 2>/dev/null) == delta\ * ]] }
_fzf_diffview() { _fzf_has_delta && print -r -- 'delta --paging=never' || print -r -- cat }
_fzf_catview() {
    (( $+commands[bat] )) && print -r -- 'bat --color=always --style=numbers --paging=never' ||
        print -r -- cat
}
_fzf_in_git() {
    git rev-parse --is-inside-work-tree &>/dev/null || { print -u2 "$1: not inside a git repository"; return 1 }
}

# --- PSFzf's git helpers. Each prints the selection(s), one per line, so
# they compose: `git switch $(fgb)`, `git show $(fgh)`, `git stash pop $(fgt)`.

# fgb: git branches (local and remote, newest first); preview = log graph.
function fgb() {
    _fzf_in_git fgb || return
    git branch --all --color=always --sort=-committerdate | grep -v '/HEAD ' |
        fzf --ansi --multi --height=50% --border --preview-window=right,65% \
            --preview 'git log --graph --color=always --date=short \
                --format="%C(auto)%cd %h%d %s" $(sed "s/^..//" <<< {} | cut -d" " -f1)' |
        sed 's/^..//' | cut -d' ' -f1 | sed 's#^remotes/##'
}

# fgh: commit hashes from the log graph; preview = the commit.
function fgh() {
    _fzf_in_git fgh || return
    git log --graph --color=always --date=short \
        --format='%C(green)%cd %C(auto)%h%d %s %C(blue)(%an)' "$@" |
        fzf --ansi --multi --no-sort --height=60% --border --preview-window=right,60% \
            --preview "git show --color=always \$(grep -oE '[a-f0-9]{7,}' <<< {} | head -1) | $(_fzf_diffview)" |
        awk 'match($0, /[a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9]+/) { print substr($0, RSTART, RLENGTH) }'
}

# fgt: stashes; preview = the stash's patch.
function fgt() {
    _fzf_in_git fgt || return
    git stash list --color=always |
        fzf --ansi --multi --height=50% --border --delimiter=: --preview-window=right,65% \
            --preview "git stash show --include-untracked -p --color=always {1} | $(_fzf_diffview)" |
        cut -d: -f1
}

# fkp [SIGNAL]: pick processes and kill them (SIGTERM unless told otherwise,
# like Stop-Process without -Force).
function fkp() {
    local -a pids
    pids=(${(f)"$(ps -eo pid,user,%cpu,%mem,command |
        fzf --multi --header-lines=1 --height=60% --border | awk '{ print $1 }')"})
    (( $#pids )) && kill -${1:-TERM} $pids
}

# fgs: git status in a lazygit-style layout: colored status list on the left,
# diff against HEAD (via delta) on the right; Enter shows the full diff of
# the selected file(s) in delta, Tab multi-selects. Replaces PSFzf's plain
# Invoke-FuzzyGitStatus on Windows (and its git-diff-preview.ps1 helper).
function fgs() {
    _fzf_in_git fgs || return
    local root=$(git rev-parse --show-toplevel)

    # -z: NUL-separated, no quoting of odd paths. Renames/copies are followed
    # by an extra field holding the old path, which we skip.
    local -a fields entries
    fields=(${(0)"$(git -C $root status --porcelain=v1 -z --untracked-files=all)"})
    if (( ! $#fields )); then print -P '%F{green}Working tree clean%f'; return; fi
    local i xy color
    for (( i = 1; i <= $#fields; i++ )); do
        xy=${fields[i][1,2]}
        case $xy in
            '??')  color=35 ;;   # untracked - magenta
            *A*)   color=32 ;;   # added - green
            *D*)   color=31 ;;   # deleted - red
            *R*)   color=34 ;;   # renamed - blue
            *)     color=33 ;;   # modified etc. - yellow
        esac
        entries+=($'\e['${color}m$xy$'\e[0m\t'${fields[i][4,-1]})
        [[ $xy == [RC]* ]] && (( i++ ))
    done

    local preview="if git status --porcelain=v1 -- {2} | grep -q '^??'; then $(_fzf_catview) -- {2}; \
else git diff --no-ext-diff --color=always HEAD -- {2} | head -2000 | $(_fzf_diffview); fi"

    local -a paths
    paths=(${(f)"$(cd $root && print -rl -- $entries |
        fzf --ansi --height=100% --border --multi --delimiter=$'\t' \
            --preview=$preview --preview-window=right,70%,border-left \
            --bind='ctrl-f:preview-page-down,ctrl-b:preview-page-up,ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up,ctrl-e:preview-down,ctrl-y:preview-up,home:preview-top,end:preview-bottom' \
            --header='Enter: full diff in delta  |  Tab: select  |  ^F/^B page ^D/^U half-page ^E/^Y line Home/End top/bottom (preview)' |
        cut -f2-)"})
    (( $#paths )) || return 0

    if _fzf_has_delta; then
        git -C $root diff --no-ext-diff --color=always HEAD -- $paths | delta
    else
        git -C $root diff --no-ext-diff --color=always HEAD -- $paths | ${=PAGER:-less -R}
    fi
}

# frg [-e] [QUERY] [RG-ARGS...]: live ripgrep with fzf. Ctrl-F switches to
# fzf filtering of the current results, Ctrl-R back to ripgrep. Opens the
# chosen match at its line in $EDITOR, or with -e in emacsclient.
function frg() {
    (( $+commands[rg] )) || { print -u2 "frg: rg (ripgrep) not installed"; return 1 }
    local -a use_emacs
    zparseopts -D -E e=use_emacs
    local query=$1; (( $# )) && shift
    # --hidden: search dot-directories like .config too (rg skips them by
    # default), but not the .git directory itself.
    local rg_base="rg --column --line-number --no-heading --color=always --smart-case --hidden --glob='!.git/' ${(j: :)${(q)@}}"
    local preview='cat {1}'
    (( $+commands[bat] )) && preview='bat --color=always --highlight-line {2} -- {1}'

    local result
    result=$(fzf --ansi --disabled --query=$query --prompt='rg> ' --delimiter=: \
        --bind="start:reload:$rg_base {q}" \
        --bind="change:reload:sleep 0.1; $rg_base {q} || true" \
        --bind='ctrl-f:unbind(change,ctrl-f)+change-prompt(fzf> )+enable-search+clear-query+rebind(ctrl-r)' \
        --bind="ctrl-r:unbind(ctrl-r)+change-prompt(rg> )+disable-search+reload($rg_base {q})+rebind(change,ctrl-f)" \
        --preview=$preview --preview-window='down,40%,border-top,+{2}+3/3,~3' \
        --header='CTRL-F: fzf filter mode | CTRL-R: ripgrep mode') || return 0

    # file:line:col:text
    local file=${result%%:*} rest=${result#*:}
    local line=${rest%%:*}
    [[ -n $file ]] || return 0
    if (( $#use_emacs )); then
        emacsclient -n +$line $file
    else
        ${=EDITOR:-vi} +$line $file
    fi
}
