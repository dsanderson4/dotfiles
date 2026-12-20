# Link only settings.json: ~/.claude also holds sessions, credentials, history
# and other machine-specific runtime state that doesn't belong in the repo.
New-Item -ItemType Directory -Path ~/.claude -Force | Out-Null

# Claude Code creates settings.json itself, so keep any existing real file.
$settings = "$HOME\.claude\settings.json"
$item = Get-Item $settings -ErrorAction SilentlyContinue
if ($item -and -not $item.LinkType) {
    Move-Item $settings "$settings.bak" -Force
    Write-Host "Backed up existing settings.json to settings.json.bak"
}

sudo New-Item -ItemType SymbolicLink -Path $settings -Target "$HOME\dotfiles\claude\.claude\settings.json"

# Put the original back if the link wasn't created (e.g. UAC declined).
if (-not (Get-Item $settings -ErrorAction SilentlyContinue).LinkType -and (Test-Path "$settings.bak")) {
    Move-Item "$settings.bak" $settings
    Write-Warning "Symlink not created; restored original settings.json"
}
