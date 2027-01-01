# Lazygit

`config.yml` is laid out under `.config/lazygit/` so it can be stowed directly
on Linux, where Lazygit reads `~/.config/lazygit/config.yml`.

- **Windows**: Lazygit (as of 0.66.0) reads its config from
  `~/AppData/Local/lazygit/config.yml`, not `~/AppData/Roaming` — verify with
  `lazygit -cd` if a config change doesn't seem to take effect. `install.ps1`
  symlinks only `config.yml` into that directory (not the whole directory),
  since `state.yml` (recent repos, custom command history) lives alongside it
  and is machine-specific runtime state, not something to track in the repo.
- **Mac**: Lazygit defaults to `~/Library/Application Support/lazygit`, not
  `~/.config`, so plain `stow` won't land in the right place. Stow as usual;
  `zsh/.config/zsh/00-init.zsh` sets `LG_CONFIG_FILE=~/.config/lazygit/config.yml`
  on macOS so Lazygit reads the stowed file, and `wezterm.lua` sets it for
  WezTerm's Lazygit tabs, which run Lazygit directly rather than through zsh.
  (Check with `echo $LG_CONFIG_FILE` in the Lazygit tab's environment.)

## Editing in Neovim

`config.yml`'s `os.edit` is the Linux/macOS command (`neovim/nvim-remote.sh`),
so a stowed config works there with no extra setup, however Lazygit is
launched. Lazygit can't branch on OS within one file, so the Windows
override (`edit-in-neovim.ps1`) lives in `config.windows.yml`, layered on top
via `LG_CONFIG_FILE` (later files in that comma-separated list win).
`install.ps1` sets that as a persistent user environment variable, so
restart Windows Terminal after running it.
