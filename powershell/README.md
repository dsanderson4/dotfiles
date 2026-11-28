# Powershell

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
