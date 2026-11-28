# Z Shell Settings

I use Oh My Zsh as a framework for zsh; the ohmy.sh script installs it (with
`--keep-zshrc`, so it won't overwrite the stowed `.zshrc`).

`.zshrc` is a trimmed-down Oh My Zsh setup with the theme set to "agnoster".
The full stock template, with all its commented-out example options, is kept in
`zshrc-template.txt` for reference (not stowed).

## Layout

This directory is a GNU Stow package:

- `.zshrc` → `~/.zshrc`
- `.config/zsh/*.zsh` → `~/.config/zsh/`

After Oh My Zsh loads, `.zshrc` sources every `~/.config/zsh/*.zsh` in
alphabetical order. Environment-specific files check for that environment
themselves and return early elsewhere, so the whole package can be stowed
everywhere:

- 00-init.zsh: Environment variables (`EDITOR`, `PATH`, etc.).
- 10-aliases.zsh: Aliases and small shell functions.
- 15-eza.zsh: `d` (eza long listing with icons, dot-files and directories
  first) and `dl` (the same, in `less` with line numbers), ported from
  `powershell/psinit/07-eza.ps1`; `dz` is plain `ls -la` (the zsh
  counterpart of PowerShell's `dp`). zsh expands wildcards itself, so the
  PowerShell `Expand-EzaArgs` workaround isn't needed. Uses the PowerShell eza theme (`powershell/psinit/theme.yml`) via
  `EZA_CONFIG_DIR`. Without eza, `d` falls back to `ls -la`.
- 20-wsl.zsh: WSL only; sets `DISPLAY` differently for WSL 1 and WSL 2.
- 30-fzf.zsh: fzf, ported from `powershell/psinit/06-fzf.ps1`. Key bindings
  (Ctrl-T/Ctrl-R/Alt-C) and `**` completion, plus `fgb`/`fgh`/`fgt` (pick git
  branches/commits/stashes; prints the selection), `fkp` (kill processes),
  `fgs` (git status with diff preview) and `frg` (live ripgrep, `-e` opens in
  emacsclient). Uses `ripgrep`, `bat` and `git-delta` (Arch: `git-delta`,
  not `delta`, which is an unrelated tool) when present. If the optional
  `fzf-tab-git` (AUR) is installed, Tab does fuzzy completion like PSFzf,
  but `**<Tab>` stops working. Skipped if fzf isn't installed.
- 40-nvim.zsh: `v`/`vr` open files in the already-running Neovim (via
  `neovim/nvim-remote.sh`), like the PowerShell functions; starts Neovim
  locally if none is running. Also points Lazygit at its Unix config
  overlay. Skipped if nvim isn't installed.
- 50-navigate.zsh: Directory navigation, ported from
  `powershell/psinit/05-navigate.ps1`. zoxide stands in for the PowerShell
  MRU history file (`z`, `zi`, and `cdh` = `zi`). Also `cdp` (previous
  directory), `up [N]` (fzf picks an ancestor), `cdf` (fd + fzf), and `dn`
  (fzf directory browser). Needs `zoxide`, `fzf` and `fd` installed
  (`pacman -S zoxide fzf fd` / `brew install zoxide fzf fd`). Without
  zoxide, the other functions still work. Loaded last because zoxide's hook
  should be installed after everything else.

The numeric prefixes set the load order; leave gaps so new files can slot in.

Nothing goes in `~/.oh-my-zsh/custom` any more.

## Install

```sh
./ohmy.sh                         # if Oh My Zsh isn't installed yet
rm ~/.zshrc                       # stow won't replace a real file
cd ~/dotfiles && stow zsh
```
