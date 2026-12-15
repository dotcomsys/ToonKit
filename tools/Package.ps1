param([string]$AddonPath = (Join-Path $PSScriptRoot '..\ToonKit'), [string]$Destination = (Join-Path $PSScriptRoot '..\Share\ToonKit.zip'))
$ErrorActionPreference = 'Stop'
$resolvedAddon = (Resolve-Path -LiteralPath $AddonPath).Path
& node (Join-Path $PSScriptRoot 'Distribution.cjs') (Split-Path $resolvedAddon -Parent)
if ($LASTEXITCODE -ne 0) { throw 'Resolve redistribution evidence before packaging.' }
$addonId = Split-Path $resolvedAddon -Leaf
$tocPath = Join-Path $resolvedAddon "$addonId.toc"
if (-not (Test-Path -LiteralPath $tocPath -PathType Leaf)) { throw "Missing matching TOC: $tocPath" }
foreach ($entry in Get-Content -LiteralPath $tocPath) {
    if ($entry.Trim() -and -not $entry.StartsWith('#') -and -not (Test-Path -LiteralPath (Join-Path $resolvedAddon $entry.Trim()) -PathType Leaf)) {
        throw "Missing addon load file: $entry"
    }
}
[void](New-Item -ItemType Directory -Path (Split-Path ([IO.Path]::GetFullPath($Destination)) -Parent) -Force)
$folders = @($resolvedAddon)
$parent = Split-Path $resolvedAddon -Parent
foreach ($folder in @('ToonKit_WalkingEngine','ToonKit_WalkingEK','ToonKit_WalkingKalimdor','ToonKit_WalkingZephras')) {
    $part = Join-Path $parent $folder
    if (-not (Test-Path -LiteralPath (Join-Path $part "$folder.toc") -PathType Leaf)) { throw "Missing bundled addon: $folder" }
    $folders += $part
}
Compress-Archive -LiteralPath $folders -DestinationPath $Destination -Force
$hash = (Get-FileHash -LiteralPath $Destination -Algorithm SHA256).Hash.ToLowerInvariant()
$hashPath = "$Destination.sha256"
[IO.File]::WriteAllText($hashPath, "$hash  $([IO.Path]::GetFileName($Destination))`n", [Text.UTF8Encoding]::new($false))
Write-Output "Package: $Destination"
Write-Output "SHA256: $hash"
