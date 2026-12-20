New-Item -ItemType Directory -Path ~/.config/sqlit -Force | Out-Null
New-Item -ItemType SymbolicLink -Path ~/.config/sqlit/keymap.json -Target "$HOME\dotfiles\sqlit\.config\sqlit\keymap.json" -Force
