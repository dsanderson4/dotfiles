# Only backup is linked: on Windows, Box Drive does the job of boxmount.
New-Item -ItemType Directory -Path ~/bin, ~/.config/backup -Force | Out-Null
sudo New-Item -ItemType SymbolicLink -Path ~/bin/backup.ps1 -Target "$HOME\dotfiles\backup\backup.ps1"
