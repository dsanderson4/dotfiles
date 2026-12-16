# Claude Code helpers.
#
#   ccr   fuzzy-pick a past Claude Code session (by title) for the current
#         project and resume it, skipping the session-id picker

function Resume-ClaudeSession {
    [CmdletBinding()]
    param()

    if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
        Write-Error 'claude not found in PATH'
        return
    }
    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Error 'fzf not found in PATH'
        return
    }

    # Claude Code keys session transcripts by cwd, with every non-alphanumeric
    # character in the path turned into a dash.
    $encodedPath = $PWD.Path -replace '[^a-zA-Z0-9]', '-'
    $projectDir = Join-Path $HOME ".claude\projects\$encodedPath"
    if (-not (Test-Path $projectDir)) {
        Write-Error "No Claude Code sessions found for $($PWD.Path)"
        return
    }

    $entries = Get-ChildItem -Path $projectDir -Filter '*.jsonl' -File |
        ForEach-Object {
            $file = $_
            $title = $null
            $branch = $null

            # Title and branch get re-emitted as the conversation evolves (a
            # branch switch mid-session is possible); the last occurrence of
            # each is the current one.
            foreach ($line in Get-Content -Path $file.FullName) {
                if ($line -match '"type":"ai-title"') {
                    $title = (ConvertFrom-Json $line).aiTitle
                }
                elseif ($line -match '"gitBranch":"([^"]*)"') {
                    $branch = $Matches[1]
                }
            }
            if (-not $title) { return }

            [PSCustomObject]@{
                Title         = $title
                Branch        = $branch
                SessionId     = $file.BaseName
                LastWriteTime = $file.LastWriteTime
            }
        } |
        Sort-Object LastWriteTime -Descending

    if (-not $entries) {
        Write-Error "No titled Claude Code sessions found for $($PWD.Path)"
        return
    }

    $lines = $entries | ForEach-Object {
        $branchPart = if ($_.Branch) { " ($($_.Branch))" } else { '' }
        "{0}`t{1}{2}  [{3}]" -f $_.SessionId, $_.Title, $branchPart, $_.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
    }

    $fzfArgs = @(
        '--height', '40%'
        '--reverse'
        '--border'
        '--delimiter', "`t"
        '--with-nth', '2..'
        '--header', 'Resume a Claude Code session'
    )

    $selected = $lines | fzf @fzfArgs
    if (-not $selected) { return }

    $sessionId = ($selected -split "`t", 2)[0]
    claude --resume $sessionId
}

Set-Alias ccr Resume-ClaudeSession
