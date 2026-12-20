# Sqlit

[Sqlit](https://github.com/Maxteabag/sqlit) reads its config from
`$SQLIT_CONFIG_DIR` if set, otherwise `$XDG_CONFIG_HOME/sqlit` (defaulting to
`~/.config/sqlit`) — the same location on Windows, Linux, and Mac, so this is
laid out as a plain stow-compatible package.

Only `keymap.json` is tracked. Everything else Sqlit keeps in that directory
(`connections.json`, `settings.json`, `queries/`, `saved-queries/`) is
machine-specific: connection details, UI state, auto-saved query history, and
locally-saved query snippets. Since the directory already contains those
files, stow/`install.ps1` link in just `keymap.json` alongside them rather
than claiming the whole directory.

`keymap.json` is a pure key-remapping overlay on Sqlit's built-in defaults —
you only need to list the actions you're overriding, not the full keymap. See
`keymap.py`/`keymap_manager.py` in the Sqlit source for the full action list
and merge rules.

## Current overrides

- `results_page_up` / `results_page_down`: added `ctrl+b` / `ctrl+f` as vim-style
  aliases alongside the defaults (`ctrl+u` / `ctrl+d`).

Note: ctrl+j/ctrl+k already work for autocomplete and the results column
picker by default. The connection picker, editor picker, and file picker use
hardcoded `up`/`down`-only bindings that aren't wired into the user keymap
system at all — adding j/k there isn't a config change, it'd need a patch to
Sqlit itself.
