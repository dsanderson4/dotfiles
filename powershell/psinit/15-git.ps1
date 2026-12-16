# Git helpers.
#
#   ghc [URL]   clone a GitHub HTTPS URL into ~/github/<user>/<repo>
#               (defaults to the clipboard contents if URL is omitted)

function Clone-GitHub {
    param(
        [string]$Url
    )

    if (-not $Url) {
        $Url = Get-Clipboard
    }

    if ($Url -notmatch '^https://github\.com/(?<user>[^/]+)/(?<repo>[^/]+?)(\.git)?/?$') {
        Write-Error "Not a GitHub HTTPS URL: $Url"
        return
    }

    $user = $Matches.user
    $repo = $Matches.repo
    $target = Join-Path (Join-Path (Join-Path $HOME 'github') $user) $repo

    $parent = Split-Path $target -Parent
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    git clone $Url $target
}

Set-Alias ghc Clone-GitHub
