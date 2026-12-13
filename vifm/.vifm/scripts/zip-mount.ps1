# Invoked by vifmrc's *.zip filetype handler and Yazi's "zipmount" opener.
# Mounts the given zip under ~\ZipMount (see powershell/psinit/16-zipmount.ps1)
# using a name derived from the zip's own filename, uniquified if that name is
# already mounted, then tells the invoking vifm or Yazi instance to cd into it.
param(
    [Parameter(Mandatory, Position = 0)]
    [string]$ZipPath,
    # Set by Yazi's opener. Explicit rather than sniffing $env:YAZI_ID, which
    # a vifm started from a Yazi shell (or vice versa) would also inherit.
    [switch]$Yazi
)

. "$HOME\dotfiles\powershell\psinit\16-zipmount.ps1"

if (-not (Get-ZipMountDaemonProcess)) {
    Start-ZipMountDaemon
}

$resolved = Resolve-Path -LiteralPath $ZipPath -ErrorAction Stop
$baseName = ConvertTo-ZipMountSafeName -Name ([System.IO.Path]::GetFileNameWithoutExtension($resolved.Path))

$name = $baseName
$suffix = 1
while (Test-Path (Join-Path $script:ZipMountRoot $name)) {
    $suffix++
    $name = "$baseName-$suffix"
}

Mount-ZipFile -Path $resolved.Path -Name $name

$mountPoint = Join-Path $script:ZipMountRoot $name
if ($Yazi) {
    # Yazi exports YAZI_ID to processes it spawns; ya emit targets that instance.
    & ya emit cd $mountPoint
} elseif ($env:VIFM_SERVER_NAME) {
    & vifm --server-name $env:VIFM_SERVER_NAME --remote "+cd '$mountPoint'"
}
