#Requires -Version 7.3
<#
.SYNOPSIS
Back up the folders listed in ~/.config/backup/backup.json with rclone.

.DESCRIPTION
The Windows version of bin/backup, using the same config format and cloud
layout. See backup/README.md in the dotfiles repo.

.PARAMETER Job
Names of the jobs to back up. Default: all of them.

.PARAMETER DryRun
Show what would change without changing anything.

.PARAMETER List
List the configured jobs.

.PARAMETER Config
Config file. Default: ~/.config/backup/backup.json

.EXAMPLE
backup -DryRun

.EXAMPLE
backup documents
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments)]
    [string[]]$Job = @(),
    [Alias('n')][switch]$DryRun,
    [Alias('l')][switch]$List,
    [Alias('c')][string]$Config
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false    # Exit codes are checked here
$PSNativeCommandArgumentPassing = 'Windows'

function Warn([string]$Message) { [Console]::Error.WriteLine("backup: $Message") }
function Die([string]$Message) { Warn $Message; exit 2 }

function Test-Strings($Value) {
    $null -eq $Value -or ($Value -is [array] -and -not ($Value | Where-Object { $_ -isnot [string] }))
}
function Test-Positive($Value) {
    $null -eq $Value -or (($Value -is [long] -or $Value -is [double]) -and $Value -gt 0)
}

if (-not $Config) {
    $configHome = $env:XDG_CONFIG_HOME ? $env:XDG_CONFIG_HOME : "$HOME/.config"
    $Config = "$configHome/backup/backup.json"
}

if (-not (Get-Command rclone -CommandType Application -ErrorAction Ignore)) { Die 'rclone not found in PATH' }
try { $text = Get-Content -LiteralPath $Config -Raw }
catch { Die "can't read $Config (see backup.example.json in the dotfiles repo)" }

# Check the whole config before touching anything.
try { $cfg = $text | ConvertFrom-Json } catch { Die "$Config isn't valid JSON: $_" }
$valid = $cfg -is [pscustomobject] -and $cfg.remote -is [string] -and (Test-Strings $cfg.exclude) -and
    (Test-Positive $cfg.maxFileSizeMB) -and (Test-Positive $cfg.keepArchiveDays) -and
    $cfg.jobs -is [array] -and $cfg.jobs.Count -gt 0
if ($valid) {
    foreach ($j in $cfg.jobs) {
        $valid = $valid -and $j.name -is [string] -and $j.source -is [string] -and
            $j.dest -is [string] -and (Test-Strings $j.exclude)
    }
}
if (-not $valid) { Die "$Config isn't valid (see backup.example.json)" }

$remote = $cfg.remote
$maxMB = [long][math]::Floor([double]$cfg.maxFileSizeMB)
$keepDays = [long][math]::Floor([double]$cfg.keepArchiveDays)

# Everything is written under <remote>:backups/<machine>, never elsewhere.
if ($remote -notmatch '^[A-Za-z0-9_-]+:backups/[A-Za-z0-9_-][A-Za-z0-9._-]*\z') {
    Die "remote must look like NAME:backups/MACHINE, not '$remote'"
}

$jobs = @()
foreach ($j in $cfg.jobs) {
    if ($jobs.Name -contains $j.name) { Die 'job names must be unique' }
    $source = $j.source -replace '^~(?=[/\\]|\z)', $HOME.Replace('$', '$$')
    if (-not [IO.Path]::IsPathFullyQualified($source)) {
        Die "$($j.name): source must start with ~/ or a drive such as C:/"
    }
    if ($j.dest -notmatch '^[^/\\]+(/[^/\\]+)*\z' -or "/$($j.dest)/" -match '/\.\.?/') {
        Die "$($j.name): dest must be a relative path, with forward slashes and without . or .."
    }
    # Overlapping destinations would delete each other's files.
    foreach ($other in $jobs) {
        $a = "$($j.dest)/"; $b = "$($other.Dest)/"
        if ($a.StartsWith($b, 'OrdinalIgnoreCase') -or $b.StartsWith($a, 'OrdinalIgnoreCase')) {
            Die "$($j.name) and $($other.Name) have overlapping dests"
        }
    }
    $jobs += [pscustomobject]@{
        Name    = $j.name
        Source  = [IO.Path]::GetFullPath($source)
        Dest    = $j.dest
        Filters = @(@($cfg.exclude) + @($j.exclude) | Where-Object { $_ } | ForEach-Object { "--exclude=$_" })
    }
}

foreach ($name in $Job) {
    if ($jobs.Name -notcontains $name) { Die "no job named '$name' (try: backup -List)" }
}

if ($List) {
    foreach ($j in $jobs) { "$($j.Name): $($j.Source) -> $remote/current/$($j.Dest)" }
    exit 0
}

$dryRunArg = @(if ($DryRun) { '--dry-run' })
$now = Get-Date
$stamp = $now.ToString('yyyy-MM-ddTHHmmss', [cultureinfo]::InvariantCulture)

# Throws if the job fails.
function Backup-Job($Item) {
    $src = $Item.Source
    $filters = $Item.Filters

    # An unplugged or emptied source must not wipe the backup. Ignore what
    # Windows and macOS leave in otherwise empty folders, and links (such as the
    # hidden "My Music" in Documents), which rclone skips.
    if (-not (Test-Path -LiteralPath $src -PathType Container)) { throw "$src doesn't exist, skipping" }
    $found = Get-ChildItem -LiteralPath $src -Force |
        Where-Object { -not $_.LinkTarget -and $_.Name -notin 'desktop.ini', 'Thumbs.db', '.DS_Store', '.localized' } |
        Select-Object -First 1
    if (-not $found) { throw "$src is empty, skipping" }

    "==> $($Item.Name): $src"
    if ($maxMB) {
        $limit = $maxMB * 1000000
        $listArgs = @('lsf', '-R', '--files-only') + $filters + @('--min-size', "$($limit + 1)B", '--', $src)
        $big = @(rclone @listArgs 2>$null)
        if ($big) { Warn "$($Item.Name): NOT backed up, over $maxMB MB:`n$($big -join "`n")" }
        $filters += '--max-size', "${limit}B"
    }

    $syncArgs = @('sync') + $dryRunArg + $filters + @('-v', '--stats', '0',
        '--backup-dir', "$remote/archive/$stamp/$($Item.Dest)", '--', $src, "$remote/current/$($Item.Dest)")
    rclone @syncArgs
    if ($LASTEXITCODE) { throw 'rclone failed' }
}

# Delete archive folders older than keepArchiveDays, by the date in their name.
function Remove-OldArchives {
    $cutoff = $now.AddDays(-$keepDays).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
    $listing = @(rclone lsf --dirs-only "$remote/archive" 2>&1 | ForEach-Object { "$_" })
    if ($LASTEXITCODE -eq 3) { return }    # Not found: nothing has been archived yet
    if ($LASTEXITCODE) { throw ($listing -join "`n") }
    foreach ($dir in $listing.TrimEnd('/')) {
        if ($dir -cnotmatch '^([0-9]{4}-[0-9]{2}-[0-9]{2})T[0-9]{6}\z') { continue }
        if ([string]::CompareOrdinal($Matches[1], $cutoff) -ge 0) { continue }
        "==> Removing old archive $dir"
        rclone purge @dryRunArg "$remote/archive/$dir"
        if ($LASTEXITCODE) { throw "couldn't remove $dir" }
    }
}

# Only one backup at a time. Windows releases the lock if this is killed.
$stateHome = $env:XDG_STATE_HOME ? $env:XDG_STATE_HOME : "$HOME/.local/state"
try {
    $null = New-Item -ItemType Directory -Path "$stateHome/backup" -Force
    $lock = [IO.File]::Open("$stateHome/backup/lock", 'OpenOrCreate', 'ReadWrite', 'None')
} catch {
    Die "another backup is running, or can't write to ${stateHome}/backup: $($_.Exception.Message)"
}

$oldEncoding = [Console]::OutputEncoding
try {
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)    # What rclone prints

    $failed = @()
    foreach ($j in $jobs) {
        if ($Job -and $Job -notcontains $j.Name) { continue }
        try { Backup-Job $j } catch { Warn "$($j.Name): $_"; $failed += $j.Name }
    }
    if ($failed) { Warn "FAILED: $($failed -join ', ')"; exit 1 }

    if ($keepDays) {
        try { Remove-OldArchives } catch { Warn "couldn't clean up old archives: $_"; exit 1 }
    }
    "Backup $($DryRun ? 'dry run ' : '')finished."
    exit 0
} finally {
    [Console]::OutputEncoding = $oldEncoding
    $lock.Dispose()
}
