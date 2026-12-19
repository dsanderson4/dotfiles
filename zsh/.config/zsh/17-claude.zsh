# Claude Code helpers, the zsh counterpart of powershell/psinit/17-claude.ps1.
#
#   ccr   fuzzy-pick a past Claude Code session (by title) for the current
#         project and resume it, skipping the session-id picker
#
# Needs fzf and jq at run time.
(( $+commands[claude] )) || return 0

function ccr() {
    local cmd
    for cmd in fzf jq; do
        (( $+commands[$cmd] )) || { print -u2 "ccr: $cmd not found in PATH"; return 1 }
    done

    # Claude Code keys session transcripts by cwd, with every non-alphanumeric
    # character in the path turned into a dash.
    local project_dir=~/.claude/projects/${PWD//[^a-zA-Z0-9]/-}
    if [[ ! -d $project_dir ]]; then
        print -u2 "ccr: no Claude Code sessions found for $PWD"
        return 1
    fi

    zmodload -F zsh/stat b:zstat
    local f title branch info when
    local -a lines
    # (om): newest first.
    for f in $project_dir/*.jsonl(N.om); do
        # Title and branch get re-emitted as the conversation evolves (a
        # branch switch mid-session is possible); the last occurrence of each
        # is the current one. fromjson? skips any malformed line.
        info=$(jq -Rrn '
            reduce (inputs | fromjson? | objects) as $l ({t: "", b: ""};
                if $l.type == "ai-title" then .t = ($l.aiTitle // "") else . end
                | if ($l.gitBranch // "") != "" then .b = $l.gitBranch else . end)
            | [.t, .b] | @tsv' $f 2>/dev/null)
        title=${info%%$'\t'*} branch=${info#*$'\t'}
        [[ -n $title ]] || continue
        when=$(zstat -F '%Y-%m-%d %H:%M' +mtime -- $f)
        lines+=("${f:t:r}"$'\t'"$title${branch:+ ($branch)}  [$when]")
    done

    if (( ! $#lines )); then
        print -u2 "ccr: no titled Claude Code sessions found for $PWD"
        return 1
    fi

    local selected
    selected=$(print -rl -- $lines | fzf --height 40% --reverse --border \
        --delimiter $'\t' --with-nth '2..' --header 'Resume a Claude Code session') || return
    claude --resume ${selected%%$'\t'*}
}
