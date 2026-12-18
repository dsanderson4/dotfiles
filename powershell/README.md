# Powershell

## Prerequisites

Install these before running `install.ps1`. The profile scripts in `psinit/`
load the modules and oh-my-posh unconditionally, so a missing one shows up as
an error at every shell startup; the command-line tools are only needed when
the function that uses them runs.

```powershell
winget install Microsoft.PowerShell gerardog.gsudo JanDeDobbeleer.OhMyPosh
winget install junegunn.fzf BurntSushi.ripgrep.MSVC sharkdp.bat sharkdp.fd `
    dandavison.delta eza-community.eza ajeetdsouza.zoxide jftuga.less
Install-Module PSFzf, Terminal-Icons, posh-git -Scope CurrentUser
```

| Tool | Used by | Notes |
| --- | --- | --- |
| PowerShell 7 (`pwsh`) | `06-fzf.ps1` | Fzf Tab completion needs 7+; `fgs` runs its preview with `pwsh`. |
| gsudo | `install.ps1`, `02-gsudo.ps1`, `10-aliases.ps1` | `sudo` alias and `symlink`; `install.ps1` needs it to create the links. |
| oh-my-posh | `13-posh.ps1` | Uses the `cobalt2` theme from `$env:POSH_THEMES_PATH`; `install.ps1` copies `cobalt2-red.omp.json` there for admin shells. |
| A Nerd Font | oh-my-posh, Terminal-Icons, `d`/`dl` | E.g. `fonts/Lucida Console Nerd Font.ttf`; set it in Windows Terminal. |
| PSFzf module | `06-fzf.ps1` | Ctrl-T/Ctrl-R, Tab completion, `fgb`/`fgh`/`fgt`/`fkp`. |
| Terminal-Icons module | `12-terminal-icons.ps1` | |
| posh-git module | `13-posh.ps1` | |
| fzf | `06-fzf.ps1`, `50-navigate.ps1` | `fgs`, `frg`, `cdf`, `dn`, `zi`/`cdh`. |
| ripgrep (`rg`) | `frg`, `rge` | |
| bat | `b`, `fde`, `rge`, `frg`/`fgs` previews | `frg` falls back to `type`. |
| git-delta | `fgs` | Falls back to the PowerShell pager. |
| fd | `fde`, `cdf` | |
| eza | `d`, `dl` (`07-eza.ps1`) | |
| less | `dl` | |
| zoxide | `z`, `zi`, `cdh` (`50-navigate.ps1`) | |
| Git for Windows | `find` alias, `fgs`, posh-git, `ghc` (`15-git.ps1`) | `find` points at Git's `find.exe`. |
| 7-Zip | `7z` alias | |
| Emacs, Neovim | `e`, `emacs`, `frg -e`, `v`/`vr` | `v` also expects the Neovim tab layout from `14-wt-layout.ps1`. |
| rclone, WinFsp | `16-zipmount.ps1` | Optional: `choco install rclone winfsp`. |
| mdserve | `mds` (`18-markdown.ps1`) | Optional; the mostofa-re version, on PATH (e.g. `~/bin`). |
| pandoc | `mdh` (`18-markdown.ps1`) | Optional: `winget install JohnMacFarlane.Pandoc`. |
| Chocolatey | `11-chocolatey.ps1` | Optional; loaded only if installed. |

## Install

To install, first delete the existing $PROFILE, plus ~/psinit if it
exists. Then, run install.ps1. Ignore any error message complaining that
$PROFILE doesn't exist.

`psinit/50-navigate.ps1` (directory navigation) uses zoxide, fzf and fd
(`winget install ajeetdsouza.zoxide junegunn.fzf sharkdp.fd`). It has to
load after `13-posh.ps1`, because zoxide hooks itself into the prompt
function that oh-my-posh replaces.

On a machine that used the older pure-PowerShell navigation script, run
`./Import-DirHistory.ps1 -RemoveFile` once to seed zoxide from
`~/.dir_history.txt` and then delete that file (`-WhatIf` previews it).
