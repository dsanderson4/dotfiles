# One-time migration: seed zoxide's database from the directory history file
# kept by the old pure-PowerShell navigation script (before psinit switched to
# zoxide). The file is most-recent-first, so entries are added oldest first to
# leave the most recent ones ranked highest. Directories that no longer exist
# are skipped.
#
#   ./Import-DirHistory.ps1                 import ~/.dir_history.txt
#   ./Import-DirHistory.ps1 -RemoveFile     ...then delete it
#   ./Import-DirHistory.ps1 -WhatIf         show what would be imported

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Path = (Join-Path $HOME '.dir_history.txt'),
    [switch]$RemoveFile
)

if (-not (Get-Command zoxide -ErrorAction SilentlyContinue)) {
    throw 'zoxide is not installed (winget install ajeetdsouza.zoxide)'
}
if (-not (Test-Path -LiteralPath $Path)) {
    throw "No history file at $Path"
}

$dirs = @(Get-Content -LiteralPath $Path | Where-Object { $_ })
[array]::Reverse($dirs)

$added = 0
$skipped = 0
foreach ($dir in $dirs) {
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        $skipped++
        continue
    }
    if ($PSCmdlet.ShouldProcess($dir, 'zoxide add')) {
        zoxide add -- $dir
    }
    $added++
}

"Imported $added of $($dirs.Count) directories ($skipped no longer exist)."

if ($RemoveFile -and $PSCmdlet.ShouldProcess($Path, 'Remove history file')) {
    Remove-Item -LiteralPath $Path
    "Removed $Path"
}
