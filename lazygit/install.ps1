New-Item -ItemType Directory -Path ~/AppData/Local/lazygit -Force | Out-Null
New-Item -ItemType SymbolicLink -Path ~/AppData/Local/lazygit/config.yml -Target "$HOME\dotfiles\lazygit\.config\lazygit\config.yml"

# Layer the Windows overrides (os.edit) over the shared config.yml. Set as a
# persistent user variable rather than in the PowerShell profile so Lazygit
# gets it however it's launched (Windows Terminal profile, Neovim, etc.).
# Already-running processes (e.g. Windows Terminal) need a restart to see it.
$lazygitConfig = "$HOME\dotfiles\lazygit\.config\lazygit"
[Environment]::SetEnvironmentVariable('LG_CONFIG_FILE', "$lazygitConfig\config.yml,$lazygitConfig\config.windows.yml", 'User')
