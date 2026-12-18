# Markdown helpers.
#
#   mds [Directory]   serve Directory's markdown files over HTTP via mdserve
#                      (the mostofa-re version) as a background job, and open
#                      a browser to it
#   mdk               stop the mdserve job started by mds
#   mdc               check whether the mdserve job is running
#   mdh <name>[.md]   convert <name>.md to <name>.html via pandoc, optionally
#                      opening it in the browser (-Open)

function Get-MarkdownJob {
    Get-Job -Name 'mdserve' -ErrorAction SilentlyContinue
}

function Serve-Markdown {
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Directory = '.'
    )

    if (-not (Get-Command mdserve -ErrorAction SilentlyContinue)) {
        Write-Error 'mdserve not found in PATH'
        return
    }

    $existing = Get-MarkdownJob
    if ($existing -and $existing.State -eq 'Running') {
        Write-Warning "mdserve is already running as job $($existing.Id). Run Stop-Markdown first."
        return
    }
    $existing | Remove-Job -ErrorAction SilentlyContinue

    # Start-Job's child session doesn't inherit $PWD, so resolve the directory
    # here and pass it in as an absolute path.
    $dir = Resolve-Path -LiteralPath $Directory -ErrorAction Stop

    $job = Start-Job -Name 'mdserve' -ScriptBlock {
        param($Dir)
        & mdserve -dir $Dir
    } -ArgumentList $dir.Path

    Start-Sleep -Milliseconds 500
    Write-Host "mdserve started as job $($job.Id)."
    Start-Process 'http://127.0.0.1:8080/'
}

function Stop-Markdown {
    [CmdletBinding(SupportsShouldProcess)]
    param()

    $job = Get-MarkdownJob
    if (-not $job) {
        Write-Host "mdserve is not running."
        return
    }

    if (-not $PSCmdlet.ShouldProcess("mdserve job $($job.Id)", 'Stop')) { return }

    $job | Stop-Job
    $job | Remove-Job
    Write-Host "mdserve stopped."
}

function Test-Markdown {
    [CmdletBinding()]
    param()

    $job = Get-MarkdownJob
    if (-not $job) {
        Write-Host "mdserve is not running."
        return $false
    }

    if ($job.State -ne 'Running') {
        Write-Host "mdserve is not running (job $($job.Id) state: $($job.State))."
        return $false
    }

    Write-Host "mdserve is running (job $($job.Id))."
    return $true
}

function ConvertTo-MarkdownHtml {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,

        [switch]$Open
    )

    if (-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
        Write-Error 'pandoc not found in PATH'
        return
    }

    if ($Path -notmatch '\.md$') {
        $Path = "$Path.md"
    }
    $resolved = Resolve-Path -LiteralPath $Path -ErrorAction Stop
    $htmlPath = [System.IO.Path]::ChangeExtension($resolved.Path, '.html')

    & pandoc --standalone --from=gfm --output $htmlPath $resolved.Path
    if ($LASTEXITCODE -ne 0) {
        Write-Error "pandoc failed converting $($resolved.Path)"
        return
    }

    Write-Host "Wrote $htmlPath"
    if ($Open) {
        Start-Process $htmlPath
    }
}

Set-Alias mds Serve-Markdown
Set-Alias mdk Stop-Markdown
Set-Alias mdc Test-Markdown
Set-Alias mdh ConvertTo-MarkdownHtml
