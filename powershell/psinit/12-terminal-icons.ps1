# Terminal-Icons (0.11.0) reads *and rewrites* every theme file under
# $env:APPDATA\powershell\Community\Terminal-Icons on every import, with no
# locking. Several sessions starting at once (Windows Terminal restoring tabs
# after an update, Open-StandardTabs, ...) can interleave those writes and
# corrupt the XML, after which every import fails with an Import-Clixml error.
#
# So: serialize the import across processes with a named mutex, and if the
# cached themes are corrupt anyway, delete them and retry once -- the module
# regenerates the built-in themes from its own copies. prefs.xml is kept.
$tiMutex = [System.Threading.Mutex]::new($false, 'Local\dotfiles-Terminal-Icons-import')
$tiOwned = $false
try {
    try { $tiOwned = $tiMutex.WaitOne(15000) }
    catch [System.Threading.AbandonedMutexException] { $tiOwned = $true }

    try {
        Import-Module -Name Terminal-Icons -ErrorAction Stop
    } catch {
        $tiDir = Join-Path $env:APPDATA 'powershell\Community\Terminal-Icons'
        Write-Warning "Terminal-Icons failed to load; resetting cached themes in $tiDir"
        Remove-Item -Path (Join-Path $tiDir '*_icon.xml'), (Join-Path $tiDir '*_color.xml') -ErrorAction SilentlyContinue
        Import-Module -Name Terminal-Icons
    }
} finally {
    if ($tiOwned) { $tiMutex.ReleaseMutex() }
    $tiMutex.Dispose()
    Remove-Variable tiMutex, tiOwned, tiDir -ErrorAction SilentlyContinue
}
