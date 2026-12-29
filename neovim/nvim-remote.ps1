# Open files in the already-running Neovim on Windows: the PowerShell
# counterpart of nvim-remote.sh. Used by Yazi's "edit" opener
# (yazi/.config/yazi/yazi.toml).
#
# The first IDE-mode Neovim claims this pipe via serverstart() in
# neovim/.config/nvim/lua/settings/server.lua; the name here must match the one there.
# With no server (or no files), runs Neovim in the current terminal instead.
# The pipe is checked up front because "nvim --remote" with a missing server
# falls back to a local Neovim in a way that can hang (see
# lazygit/edit-in-neovim.ps1).

$pipe = '\\.\pipe\nvim-server'

if ($args.Count -eq 0 -or -not (Test-Path $pipe)) {
    & nvim @args
    exit $LASTEXITCODE
}

# The server's cwd may differ from ours, so send absolute paths.
# (Path.Combine keeps an already-rooted second argument as is.)
# @() keeps $paths an array: with a single file, foreach yields a bare string,
# and splatting a string (@paths) passes each character as its own argument.
$cwd = (Get-Location).ProviderPath
$paths = @(foreach ($f in $args) {
    [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($cwd, $f))
})

& nvim --server $pipe --remote @paths
# Switch Windows Terminal to the Neovim tab, like the "v" alias in
# powershell/psinit/03-nvim.ps1.
Start-Process wt -ArgumentList '-w', '0', 'focus-tab', '--target', '3' -WindowStyle Hidden
