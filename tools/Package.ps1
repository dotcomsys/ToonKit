param([string]$AddonPath = (Join-Path $PSScriptRoot '..\ToonKit'), [string]$Destination = (Join-Path $PSScriptRoot '..\Share\ToonKit.zip'))
$ErrorActionPreference = 'Stop'
$resolvedAddon = (Resolve-Path -LiteralPath $AddonPath).Path
$root = Split-Path $resolvedAddon -Parent
if ($resolvedAddon -ne (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../ToonKit')).Path) { throw 'Run the matching checkout package script.' }
if ([IO.Path]::GetExtension($Destination) -ne '.zip') { throw 'Expected ZIP destination' }
$version = (Select-String -LiteralPath (Join-Path $resolvedAddon 'ToonKit.toc') -Pattern '^## Version: ([0-9A-Za-z.-]+)$').Matches[0].Groups[1].Value
$dir = Split-Path ([IO.Path]::GetFullPath($Destination, $PWD.Path)) -Parent
& (Join-Path $PSScriptRoot 'Package-Review.ps1') -Version $version -Destination $dir
foreach ($suffix in @('-Source','')) {
    $archive = Join-Path $dir "ToonKit-$version$suffix.zip"
    $name = [IO.Path]::GetFileNameWithoutExtension($Destination) + $suffix + '.zip'
    $path = Join-Path $dir $name
    if ($path -ne $archive) {
        Copy-Item -LiteralPath $archive -Destination $path -Force
        $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
        [IO.File]::WriteAllText("$path.sha256","$hash  $name`n",[Text.UTF8Encoding]::new($false))
    }
}
