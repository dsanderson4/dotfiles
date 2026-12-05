# Noctalia

Desktop shell for Hyprland (bar, launcher, notifications, lock screen, session
menu). Started from `hyprland/.config/hypr/hyprland.lua`; shortcuts are listed
in `hyprland/README.md`.

## How the config is layered

Noctalia loads every `*.toml` in `~/.config/noctalia/`, then applies
`~/.local/state/noctalia/settings.toml` on top. The settings window only ever
writes that state file. This package tracks `config.toml`, so GUI changes don't
reach the repo until you export them.

## Saving GUI changes to the repo

Run `~/bin/noctalia-save-config.sh` (stowed from `bin/` in this package). It
runs:

```sh
noctalia config export merged --credentials omit
noctalia config validate
```

It checks the export before it overwrites `config.toml`, so a failed export
leaves the old file intact.

`--credentials omit` leaves out calendar server URLs, plugin secrets and the
like. The export includes per-monitor settings (e.g. lock-screen widget
positions keyed by output name such as `DP-1`), which won't match on other
machines.

Once exported, the state file just repeats `config.toml`. Leaving it in place is
harmless, but if you edit `config.toml` by hand, any value still in the state
file overrides your edit. So *before* hand-editing, run
`noctalia-save-config.sh --clear-state` (clearing is off by default): it saves
settings-window changes into `config.toml`, then empties the state file. After
the edit there's nothing to run, since `config.toml` is already the repo copy.
Don't run the script after a hand edit: it exports the merged config, so any
stale state-file value would be written back over the edit.

The settings window writes only the settings you change, so the state file stays
small between saves.

Don't symlink the state file or directory: Noctalia saves by writing a temp file
and renaming it, which would replace a symlink, and the directory also holds
notification history and downloaded theme templates.
