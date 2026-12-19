# Markdown helpers, the zsh counterpart of powershell/psinit/18-markdown.ps1.
#
#   mds [DIR]              serve DIR's markdown files over HTTP via mdserve in
#                          the background, and open a browser to it
#   mdk                    stop the mdserve started by mds
#   mdc                    check whether that mdserve is running
#   mdh [-o] NAME[.md]     convert NAME.md to NAME.html via pandoc, optionally
#                          opening it in the browser (-o)
#
# Unlike Windows, mdserve here is jfernandez/mdserve (Arch package `mdserve`),
# not the mostofa-re one: it takes the path as an argument, listens on port
# 3000 and opens the browser itself (--open). It runs disowned, tracked by a
# pid file, so mdk/mdc work from any shell, and logs to a file beside it.

_md_state_dir=${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}
_md_pidfile=$_md_state_dir/mdserve-$UID.pid
_md_logfile=$_md_state_dir/mdserve-$UID.log

# Print the pid of the running mds server and succeed, or fail if none.
_md_pid() {
    local pid
    [[ -r $_md_pidfile ]] && pid=$(<$_md_pidfile) || return 1
    # :t because macOS ps prints the full path (/opt/homebrew/bin/mdserve).
    [[ ${$(ps -o comm= -p $pid 2>/dev/null):t} == mdserve ]] || return 1
    print -r -- $pid
}

_md_open() {
    if (( $+commands[xdg-open] )); then
        xdg-open $1 >/dev/null 2>&1 &!
    elif (( $+commands[open] )); then
        open $1
    else
        print -u2 "No xdg-open/open to open $1"
    fi
}

function mds() {
    (( $+commands[mdserve] )) || { print -u2 "mds: mdserve not found in PATH"; return 1 }

    local pid
    if pid=$(_md_pid); then
        print -u2 "mds: mdserve is already running (pid $pid). Run mdk first."
        return 1
    fi

    local dir=${1:-.}
    [[ -e $dir ]] || { print -u2 "mds: no such file or directory: $dir"; return 1 }

    mdserve --open ${dir:A} >$_md_logfile 2>&1 &!
    print -r -- $! >$_md_pidfile
    sleep 0.5
    if pid=$(_md_pid); then
        print "mdserve started (pid $pid), serving ${dir:A} on http://127.0.0.1:3000/"
    else
        print -u2 "mds: mdserve exited; see $_md_logfile"
        rm -f $_md_pidfile
        return 1
    fi
}

function mdk() {
    local pid
    if ! pid=$(_md_pid); then
        rm -f $_md_pidfile
        print "mdserve is not running."
        return 0
    fi
    kill $pid && rm -f $_md_pidfile && print "mdserve stopped."
}

function mdc() {
    local pid
    if pid=$(_md_pid); then
        print "mdserve is running (pid $pid)."
    else
        print "mdserve is not running."
        return 1
    fi
}

function mdh() {
    (( $+commands[pandoc] )) || { print -u2 "mdh: pandoc not found in PATH"; return 1 }

    local open=0
    [[ $1 == (-o|--open) ]] && { open=1; shift }
    if [[ -z $1 ]]; then
        print -u2 "usage: mdh [-o] NAME[.md]"
        return 1
    fi

    local src=$1
    [[ $src == *.md ]] || src=$src.md
    [[ -r $src ]] || { print -u2 "mdh: cannot read $src"; return 1 }
    src=${src:A}
    local html=${src:r}.html

    pandoc --standalone --from=gfm --output $html $src ||
        { print -u2 "mdh: pandoc failed converting $src"; return 1 }

    print "Wrote $html"
    (( open )) && _md_open $html
    return 0
}
