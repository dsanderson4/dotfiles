#!/bin/bash
# Save Noctalia's current settings (including changes made in the settings
# window) into this repo's config.toml. See noctalia/README.md.
#
# Usage: noctalia-save-config.sh [--clear-state]
#   --clear-state  After saving, empty ~/.local/state/noctalia/settings.toml so
#                  hand edits to config.toml aren't overridden by stale values.
set -euo pipefail

clear_state=false
case "${1:-}" in
    "")            ;;
    --clear-state) clear_state=true ;;
    -h|--help)     sed -n '5,7s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *)             echo "Unknown option: $1" >&2; exit 2 ;;
esac

# Resolve through the ~/bin symlink to find the repo copy of config.toml.
pkg_dir=$(dirname "$(dirname "$(readlink -f "$0")")")
target="$pkg_dir/.config/noctalia/config.toml"

tmp=$(mktemp --suffix=.toml)
trap 'rm -f "$tmp"' EXIT

noctalia config export merged --credentials omit > "$tmp"
noctalia config validate "$tmp"

# Overwrite in place so the file keeps its permissions.
cat "$tmp" > "$target"
echo "Saved to $target"

if $clear_state; then
    state="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/settings.toml"
    if [ -f "$state" ]; then
        # Its values are all in config.toml now, so emptying it doesn't
        # change the effective config. Noctalia accepts an empty file.
        : > "$state"
        echo "Cleared $state"
        if pgrep -x noctalia >/dev/null; then
            noctalia msg config-reload >/dev/null
        fi
    fi
fi
