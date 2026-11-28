# Directory navigation; zsh/.config/zsh/50-navigate.zsh is the zsh counterpart.
#
# zoxide keeps the directory history. Its hook runs from the prompt and
# records the current directory whenever it has changed, so it catches cd,
# Set-Location, Push-Location, z and the functions below alike, and cd stays
# the built-in alias.
#
#   z FOO       jump to the best-ranked directory matching FOO
#   zi / cdh    pick from the history with fzf
#   cdp         back to the previous directory (repeat to toggle)
#   up [N]      up N levels, or pick an ancestor from a menu
#   cdf [ROOT] [QUERY]  fuzzy-find a directory below ROOT with fd + fzf
#   dn [DIR]    browse into subdirectories with fzf (see Invoke-DirNavigator)
#
# The numeric prefix puts this file after 13-posh.ps1 on purpose: zoxide
# installs its hook by wrapping the prompt function, and oh-my-posh replaces
# the prompt function, which would drop the hook if it came later.

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
    Set-Alias cdh __zoxide_zi
}

# Remember the directory each location change leaves, for cdp. Unlike
# `cd -`, which steps further back through the location stack each time,
# this lets repeated cdp calls toggle between two directories.
$ExecutionContext.InvokeCommand.LocationChangedAction = {
    param($sender, $e)
    if ($e.OldPath.Provider.Name -eq 'FileSystem') {
        $global:PrevDir = $e.OldPath.ProviderPath
    }
}

function cdp {
    if (-not $global:PrevDir) { Write-Warning "No previous directory"; return }
    Set-Location -LiteralPath $global:PrevDir
}

function up {
    param([int]$Levels = 0)

    if ($Levels -gt 0) {
        $target = $PWD.Path
        for ($i = 0; $i -lt $Levels; $i++) {
            $target = Split-Path $target -Parent
            if (-not $target) { break }
        }
        if ($target) { Set-Location -LiteralPath $target }
        return
    }

    $dirs = @()
    $current = $PWD.Path
    while ($true) {
        $parent = Split-Path $current -Parent
        if (-not $parent -or $parent -eq $current) { break }
        $dirs += $parent
        $current = $parent
    }

    if ($dirs.Count -eq 0) { return }

    $selected = 0
    $width = [Console]::WindowWidth
    $bufferHeight = [Console]::BufferHeight

    # Scroll to make room if needed
    $needed = $dirs.Count
    $current = [Console]::CursorTop
    $available = $bufferHeight - $current
    if ($available -lt $needed) {
        $scrollBy = $needed - $available
        # Emit blank lines to force scroll, then compensate $top
        [Console]::Write("`n" * $scrollBy)
        $current = $bufferHeight - $needed
    }
    $top = $current

    function Render($sel) {
        for ($i = 0; $i -lt $dirs.Count; $i++) {
            [Console]::SetCursorPosition(0, $top + $i)
            $line = if ($i -eq $sel) { "> $($dirs[$i])" } else { "  $($dirs[$i])" }
            $padded = $line.PadRight($width).Substring(0, $width)
            if ($i -eq $sel) {
                [Console]::BackgroundColor = [ConsoleColor]::Cyan
                [Console]::ForegroundColor = [ConsoleColor]::Black
            } else {
                [Console]::ResetColor()
            }
            [Console]::Write($padded)
        }
        [Console]::ResetColor()
    }

    function ClearMenu {
        for ($i = 0; $i -lt $dirs.Count; $i++) {
            [Console]::SetCursorPosition(0, $top + $i)
            [Console]::Write(' ' * $width)
        }
        [Console]::SetCursorPosition(0, $top)
    }

    Render $selected

    while ($true) {
        $key = [Console]::ReadKey($true)
        $isCtrl = $key.Modifiers -band [ConsoleModifiers]::Control

        if ($isCtrl -and $key.Key -eq [ConsoleKey]::J) {
            if ($selected -lt $dirs.Count - 1) { $selected++ }
        } elseif ($isCtrl -and $key.Key -eq [ConsoleKey]::K) {
            if ($selected -gt 0) { $selected-- }
        } elseif ($key.Key -eq [ConsoleKey]::Enter) {
            ClearMenu
            Set-Location -LiteralPath $dirs[$selected]
            return
        } elseif ($key.Key -eq [ConsoleKey]::Escape -or
                  ($isCtrl -and $key.Key -eq [ConsoleKey]::C)) {
            ClearMenu
            return
        }

        Render $selected
    }
}

function cdf {
    param([string]$Root = '.', [string]$Query = '')
    $dir = fd --type d --no-ignore --exclude .git --exclude node_modules . $Root |
        fzf --height 40% --reverse --query $Query
    if ($dir) { Set-Location -LiteralPath $dir }
}

function Invoke-DirNavigator {
    param(
        [string]$StartPath = $PWD
    )

    $currentDir = Resolve-Path $StartPath

    while ($true) {
        $entries = @('.') + (
            Get-ChildItem -Path $currentDir -Directory |
                Sort-Object Name |
                ForEach-Object { $_.Name }
        )

        $result = $entries | fzf `
            --no-sort `
            --layout=reverse `
            --expect=alt-h,ctrl-l,ctrl-i `
            --header=$currentDir `
            --height=40%

        if ($LASTEXITCODE -eq 130 -or $null -eq $result) { return }

        $key       = $result[0]
        $selection = $result[1]

        switch ($key) {
            'alt-h' {
                $parent = Split-Path $currentDir -Parent
                if ($parent) { $currentDir = $parent }
            }
            { $_ -in 'ctrl-l', '' } {
                if ($selection -and $selection -ne '.') {
                    $currentDir = Join-Path $currentDir $selection
                }
            }
            'ctrl-i' {
                $target = if ($selection -eq '.') {
                    $currentDir
                } else {
                    Join-Path $currentDir $selection
                }
                Set-Location -LiteralPath $target
                return
            }
        }
    }
}

Set-Alias dn Invoke-DirNavigator
