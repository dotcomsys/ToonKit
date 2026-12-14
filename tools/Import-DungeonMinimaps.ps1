$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$revision = '10e1ba4c2b507617440a3b0a7f52ecd519f7766a'
$source = Join-Path $root ".sources/content/forever-dungeon-routes/$revision"
$minimaps = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/Minimaps.lua') -Raw -Encoding UTF8
$dungeons = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/Dungeons.lua') -Raw -Encoding UTF8
$floors = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/Floors.lua') -Raw -Encoding UTF8
$routes = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/DefaultRoutes.lua') -Raw -Encoding UTF8
$floorIDs = [Collections.Generic.HashSet[int]]::new()
foreach ($match in [regex]::Matches($minimaps, '(?m)^\s*\[(\d+)\] = \{')) {
    [void]$floorIDs.Add([int]$match.Groups[1].Value)
}
$floorArt = foreach ($match in [regex]::Matches($floors, '(?m)^\s*\[(\d+)\] = \{ name = ("[^"]+")[^\r\n]*\r?\n\s*tiles = \{ ([\d, ]+) \}')) {
    $ids = $match.Groups[3].Value -split ',\s*'
    if ($ids.Count -ne 12) { continue }
    $floor = [int]$match.Groups[1].Value
    $name = $match.Groups[2].Value
    "    [$floor] = {name=$name, tiles={"
    for ($index = 0; $index -lt $ids.Count; $index++) {
        $x = ($index % 4) * 256
        $y = [Math]::Floor($index / 4) * 256
        $w = [Math]::Min(256, 1002 - $x)
        $h = [Math]::Min(256, 668 - $y)
        $right = ($w / 256).ToString([Globalization.CultureInfo]::InvariantCulture)
        $bottom = ($h / 256).ToString([Globalization.CultureInfo]::InvariantCulture)
        "        {$($ids[$index]),$x,$y,$w,$h,0,0,0,$bottom,$right,0,$right,$bottom,0},"
    }
    '    }},'
    [void]$floorIDs.Add($floor)
}
$instances = [ordered]@{}
$knownFloors = [Collections.Generic.HashSet[int]]::new()
foreach ($match in [regex]::Matches($dungeons, 'instanceID = (\d+), floors = \{ ([\d, ]*) \}')) {
    $instance = $match.Groups[1].Value
    if (-not $instances.Contains($instance)) { $instances[$instance] = [Collections.Generic.List[int]]::new() }
    foreach ($floor in ($match.Groups[2].Value -split ',\s*')) {
        if ($floor -and -not $instances[$instance].Contains([int]$floor)) {
            $instances[$instance].Add([int]$floor)
            [void]$knownFloors.Add([int]$floor)
        }
    }
}
if (-not $instances['3039'].Contains(1030391)) { throw 'Instance 3039 is missing from the pinned source.' }
$header = @"
local addonName, ns = ...
-- Client minimap tile identities, placements and UVs from Forever Dungeon Routes (GPL-3.0-or-later).
-- Checkov23, revision $revision. See Licenses/ForeverDungeonRoutes-GPL-3.0.txt.
-- Rebuild with tools/Import-DungeonMinimaps.ps1. This table contains no artwork.
"@
$mapping = foreach ($instance in $instances.Keys) {
    if ($instances[$instance].Count) { "    [$instance] = {" + ($instances[$instance] -join ', ') + "}," }
}
# A single dungeon key may contain several complete runs with overlapping
# progress intervals. Carry the source run through every dependent row.
$runStarts = [regex]::Matches($routes, '(?m)^  id = "default(?::([a-z]+))?",')
function Get-RunField([int]$position) {
    $variant = ''
    foreach ($start in $runStarts) {
        if ($start.Index -gt $position) { break }
        $variant = $start.Groups[1].Value
    }
    if ($variant) { return "variant='$variant'," }
    return ''
}
$bosses = [ordered]@{}
foreach ($match in [regex]::Matches($routes, '(?m)^\s*\{kind="(boss|optional|rare)", floor=(\d+), x=(0(?:\.\d+)?|1), y=(0(?:\.\d+)?|1), name=("[^"\r\n]+")([^\r\n]*)')) {
    $floor = $match.Groups[2].Value
    if (-not $knownFloors.Contains([int]$floor)) { continue }
    if (-not $bosses.Contains($floor)) { $bosses[$floor] = [Collections.Generic.List[string]]::new() }
    $encounters = [regex]::Match($match.Groups[6].Value, ', encounters=\{([\d, ]+)\}')
    $ids = if ($encounters.Success) { ',ids={' + ($encounters.Groups[1].Value -replace ' ', '') + '}' } else { '' }
    $kind = $match.Groups[1].Value
    $tip = [regex]::Match($match.Groups[6].Value, ', note=("(?:[^"\\]|\\.)*")')
    $note = if ($tip.Success) { ',note=' + $tip.Groups[1].Value } else { '' }
    $bosses[$floor].Add("{$(Get-RunField $match.Index)kind='$kind'$note,name=$($match.Groups[5].Value),x=$($match.Groups[3].Value),y=$($match.Groups[4].Value)$ids}")
}
$pins = foreach ($floor in $bosses.Keys) { "    [$floor] = {" + ($bosses[$floor] -join ',') + "}," }
$sketches = [ordered]@{}
$routeStarts = [regex]::Matches($routes, '(?m)^DR\.DefaultRoutes\["[^"]+"\] = \{')
$routeIndex = 0
foreach ($match in [regex]::Matches($routes, '(?m)^\s*\{kind="(?:main|side)", floor=(\d+), [^\r\n]*?\bpts=\{([0-9.,]+)\}')) {
    $floor = $match.Groups[1].Value
    if (-not $knownFloors.Contains([int]$floor)) { continue }
    if (-not $sketches.Contains($floor)) { $sketches[$floor] = [Collections.Generic.List[string]]::new() }
    while ($routeIndex -lt $routeStarts.Count -and $routeStarts[$routeIndex].Index -lt $match.Index) { $routeIndex++ }
    $meta = 'side=true,'
    if ($match.Value -match 'kind="main"') {
        $meta = ''
        if ($match.Value -match 't0=([0-9.]+), t1=([0-9.]+)') {
            $meta = "route=$routeIndex,first=$($Matches[1]),last=$($Matches[2]),"
        }
    }
    $sketches[$floor].Add('{' + (Get-RunField $match.Index) + $meta + $match.Groups[2].Value + '}')
}
$paths = foreach ($floor in $sketches.Keys) { "    [$floor] = {" + ($sketches[$floor] -join ',') + "}," }
# The coordinates in the route file use MinimapArt, never MinimapArtNorth.
$tiles = "ns.Data.dungeonMinimapTiles = {" + ($minimaps.Split([string[]]@('DR.MinimapArt = {'),[StringSplitOptions]::None)[1] -split '(?m)^}')[0] + '}'
$pictures = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/Pictures.lua') -Raw -Encoding UTF8
$rooms = Get-Content -LiteralPath (Join-Path $source 'ForeverDungeonRoutes/Data/Rooms.lua') -Raw -Encoding UTF8
$annotations = [ordered]@{}
function Add-FloorAnnotation([string]$id,[string]$row) {
    if (!$knownFloors.Contains([int]$id)) { return }
    if (!$annotations.Contains($id)) { $annotations[$id]=[Collections.Generic.List[string]]::new() }
    if (!$annotations[$id].Contains($row)) { $annotations[$id].Add($row) }
}
foreach ($m in [regex]::Matches($routes,'(?m)^\s*\{floor=(\d+), x=([.\d]+), y=([.\d]+), (text="(?:[^"\\]|\\.)*"|to=\d+, label="[^"]+")')) {
    $field = if ($m.Index -lt $routes.IndexOf('DR.MapNotes =')) { Get-RunField $m.Index } else { '' }
    Add-FloorAnnotation $m.Groups[1].Value ('{'+$field+'x='+$m.Groups[2].Value+',y='+$m.Groups[3].Value+','+$m.Groups[4].Value+'}')
}
foreach ($m in [regex]::Matches(($rooms+"`n"+$pictures),'(?m)^\s*\{ name = ("(?:[^"\\]|\\.)*").*?boxes = \{ (.+) \} \},?')) {
    foreach ($b in [regex]::Matches($m.Groups[2].Value,'\{ (\d+), ([-.\d]+), ([-.\d]+), ([.\d]+), ([.\d]+), ([-.\d]+) \}')) {
        Add-FloorAnnotation $b.Groups[1].Value ('{room='+$m.Groups[1].Value+',x='+$b.Groups[2].Value+',y='+$b.Groups[3].Value+',w='+$b.Groups[4].Value+',h='+$b.Groups[5].Value+',angle='+$b.Groups[6].Value+'}')
    }
}
$details = foreach ($id in $annotations.Keys) { "    [$id] = {" + ($annotations[$id] -join ',') + "}," }
$names = foreach ($m in [regex]::Matches($pictures,'DR\.Floors\[(\d+)\] = \{ name = ("[^"]+")')) {
    "    [$($m.Groups[1].Value)] = $($m.Groups[2].Value),"
}
$output = @($header,'ns.Data.dungeonMinimapFloors = {',($mapping -join "`n"),'}',
    'ns.Data.dungeonFloorArt = {',($floorArt -join "`n"),'}',
    'ns.Data.dungeonBossPins = {',($pins -join "`n"),'}',
    'ns.Data.dungeonFloorRoutes = {',($paths -join "`n"),'}','ns.Data.floorNames = {',($names -join "`n"),'}','ns.Data.floorDetails = {',($details -join "`n"),'}',$tiles) -join "`n"
[IO.File]::WriteAllText((Join-Path $root 'ToonKit/Data/DungeonMinimaps.lua'), $output + "`n", [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $source 'LICENSE') -Destination (Join-Path $root 'ToonKit/Licenses/ForeverDungeonRoutes-GPL-3.0.txt')
