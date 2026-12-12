# Yazi

`yazi.toml` is laid out under `.config/yazi/` so it can be stowed directly on
Linux/Mac, where Yazi reads `~/.config/yazi/`.

- **Windows**: Yazi reads its config from `%AppData%\yazi\config\`.
  `install.ps1` symlinks that directory to `.config/yazi/` in this repo.
  Verify the location with `yazi --debug` if a change doesn't take effect.

Settings use the `[mgr]` section name (renamed from `[manager]` in Yazi 25.x).
