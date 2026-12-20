# Yazi on Windows reads %AppData%\yazi\config, not ~/.config/yazi.
New-Item -ItemType Directory -Path ~/AppData/Roaming/yazi -Force | Out-Null
sudo New-Item -ItemType SymbolicLink -Path ~/AppData/Roaming/yazi/config -Target "$HOME\dotfiles\yazi\.config\yazi"
