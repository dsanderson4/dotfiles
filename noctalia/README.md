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
file overrides your edit. Run `noctalia-save-config.sh --clear-state` to empty
the state file after saving (off by default). The settings window writes only
the settings you change afterwards, so you don't need to clear it again after
every round of changes.

Don't symlink the state file or directory: Noctalia saves by writing a temp file
and renaming it, which would replace a symlink, and the directory also holds
notification history and downloaded theme templates.
