# Dux Shell

Desktop shell for Hyprland (bar, launcher, notifications, lock screen, session
menu), from the Arch package `dux-shell`. Its command and config directory are
both named `dms`. `hyprland/.config/hypr/hyprland.lua` chooses between Dux and
Noctalia; shortcuts are listed in `hyprland/README.md`.

## Linking

Create the config directory before stowing:

```sh
mkdir -p ~/.config/dms
stow dux
```

Otherwise stow links the whole directory, and the other files Dux writes there
end up in the repo. If Dux has already created its own `settings.json`, move that
away first.

Don't run `dms setup` or the `duxinstall` installer with "Will replace" selected
for Hyprland. `~/.config/hypr` is a symlink, so they would overwrite this repo's
`hyprland.lua`.

## Saving changes

Only `settings.json` is tracked. Dux saves through the symlink, so changes made
in its settings window show up in `git diff`, ready to commit. Check the diff
first for a location or per-monitor settings that don't belong in the repo.

Not tracked:

- `~/.config/dms/plugin_settings.json`: may hold plugin credentials.
- `~/.local/state/dms/`: per-monitor positions, notepad files and other state.
- Theme colors that Dux and matugen generate for other programs. They land in
  this repo through symlinks, and the root `.gitignore` lists them.
