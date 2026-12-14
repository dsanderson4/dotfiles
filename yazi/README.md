# Yazi

`yazi.toml` is laid out under `.config/yazi/` so it can be stowed directly on
Linux/Mac, where Yazi reads `~/.config/yazi/`.

- **Windows**: Yazi reads its config from `%AppData%\yazi\config\`.
  `install.ps1` symlinks that directory to `.config/yazi/` in this repo.
  Verify the location with `yazi --debug` if a change doesn't take effect.

Settings use the `[mgr]` section name (renamed from `[manager]` in Yazi 25.x).

## Editing in Neovim

The `edit` opener (Yazi's default for text files) sends files to the
already-running Neovim server, the same way the shell `v`/`vr` commands and
Lazygit do: `neovim/nvim-remote.sh` on Linux/Mac and `neovim/nvim-remote.ps1`
on Windows (which also switches Windows Terminal to the Neovim tab). With no
server running, Neovim opens in Yazi's terminal instead. Both paths assume the
repo is cloned to `~/dotfiles`.

## Zip files

Same idea as Vifm's zip handling: enter a zip and browse it like a folder.

### Linux/Mac: Zippity

[Zippity](https://github.com/hawkff/zippity) browses archives (zip, 7z, RAR,
tar, ISO, ...) as folders inside Yazi, with no mounting. It can also create
and edit archives. `keymap.toml`, `vfs.toml` and the `[plugin]` section of
`yazi.toml` come from its `examples/`. Every Zippity keybinding is
`for = "unix"`. Yazi still drops its default for any key that a prepended
entry uses, whatever that entry's `for` says. So `keymap.toml` also has
`for = "windows"` entries that restore the defaults for those keys (`h`, `l`,
`q`, `p`, `x`, ...). Copy those from Yazi's `keymap-default.toml` if a Yazi
upgrade changes them. Outside archives the bindings fall back to Yazi's normal actions. `l`/`→`
enters an archive, `h`/`←` leaves it, and `Alt-a` opens the archive action
menu.

Setup after stowing:

1. `ya pkg install` restores the plugin listed in `package.toml`.
   `plugins/` is gitignored.
2. Run `yazi/zippity-install.sh`. It downloads the latest
   [Zippity release](https://github.com/hawkff/zippity/releases) for this
   platform (Linux x86_64 or macOS Apple Silicon), checks it against the
   release's `SHA256SUMS`, and installs only `bin/zippity` into `~/bin`,
   since `ya pkg` already installed the plugin. Pass a tag (e.g. `v0.0.6`)
   to get a specific release. It does nothing if that version is already
   installed. It also links `~/bin/7zz` to `7z`: Zippity runs only a program
   named `7zz`, and Arch's `7zip` package installs it as `7z`. The helper
   and the plugin must match, so after `ya pkg upgrade` run the script
   again.

   `~/bin` is on `PATH` through zsh (`zsh/.config/zsh/00-init.zsh`) and,
   for programs started without a shell (such as WezTerm launch-menu
   entries), through Hyprland (`hyprland/.config/hypr/hyprland.lua`).

Zippity supports Yazi 26.9.1 and recent nightlies only. Its filesystem API is
experimental, so check Zippity before upgrading Yazi.

### Windows: ZipMount

Zippity doesn't run on Windows. Opening a `.zip` (`Enter`) runs the
`zipmount` opener instead. It calls the same `vifm/.vifm/scripts/zip-mount.ps1`
that Vifm uses: the zip is mounted read-only under `~\ZipMount` through
rclone (see `powershell/psinit/16-zipmount.ps1`, which needs rclone and
WinFsp), then `ya emit cd` moves Yazi into the mount. Unlike Vifm, Yazi
doesn't start the mount daemon in advance, so the first mount takes about a
second longer. On Linux/Mac the `zipmount` opener is empty, so `Enter` on a
zip falls through to Yazi's usual `extract`.
