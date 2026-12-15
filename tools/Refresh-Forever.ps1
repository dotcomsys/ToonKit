param([switch]$IndexOnly,[switch]$IncludeTravelAndRaids,[string]$Python)
# Offline refresh for the derived datasets introduced in 1.71.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -Raw -LiteralPath (Join-Path $root 'ToonKit/SOURCE-MANIFEST.json') | ConvertFrom-Json
if ($manifest.ruleset -ne 'forever' -or $manifest.interface -ne 16001 -or !$manifest.catalogRevision) {
    throw 'Missing Forever catalog identity'
}
if (($IncludeTravelAndRaids -or $Python) -and $IndexOnly) { throw 'Choose index only or a domain refresh' }
if (!$IndexOnly -and $manifest.profile -eq 'redistributable') {
    # Build only from the pinned, redistributable inputs in a fresh stage.
    if ($Python) {
        & $Python -B (Join-Path $PSScriptRoot 'Import-TrainerRanks.py')
        if ($LASTEXITCODE -ne 0) { throw 'Trainer import failed' }
    }
    & node (Join-Path $PSScriptRoot 'Import-FlightRevisions.cjs')
    if ($LASTEXITCODE -ne 0) { throw 'Flight import failed' }
    & node (Join-Path $PSScriptRoot 'Prepare-Distribution.cjs') --refresh
    if ($LASTEXITCODE -ne 0) { throw 'Redistributable refresh failed' }
    return
}
if (!$IndexOnly) {
    $inputs = @('SkillLine','SkillLineAbility','SpellName','SpellReagents','TradeSkillCategory') |
        ForEach-Object { "reagent-uses/1.60.1.71427/$_.csv" }
    $inputs += 'fresh/WoWForeverBuilds-Addon/48fc3f91610e26c94ffa8fceface176f7d332830/Guides.lua'
    foreach ($name in $inputs) {
        $entry = @($manifest.sources | Where-Object { $_.localFile -eq $name })
        $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root ".sources/content/$name")).Hash
        if ($entry.Count -ne 1 -or $entry[0].sha256 -ne $hash) { throw "Missing, ambiguous or changed source $name" }
    }
    & (Join-Path $PSScriptRoot 'Import-ReagentUses.ps1')
    if ($Python) {
        foreach ($script in @('Import-TrainerRanks.py','Import-RecipeItems.py','Import-Proficiencies.py','Import-ForeverAdvice.py','Import-EncounterOrder.py')) {
            & $Python -B (Join-Path $PSScriptRoot $script)
            if ($LASTEXITCODE -ne 0) { throw "Import failed for $script" }
        }
    }
    & node (Join-Path $PSScriptRoot 'Editorial-Forever.cjs')
    if ($LASTEXITCODE -ne 0) { throw 'Editorial import failed' }
    & node (Join-Path $PSScriptRoot 'Import-TalentGuides.cjs')
    if ($LASTEXITCODE -ne 0) { throw 'Talent import failed' }
    if ($IncludeTravelAndRaids) {
        foreach ($script in @('Import-Travel.cjs','Import-Raids.cjs')) {
            & node (Join-Path $PSScriptRoot $script)
            if ($LASTEXITCODE -ne 0) { throw "Import failed for $script" }
        }
    }
}
& node (Join-Path $PSScriptRoot 'Refresh-SourceIndex.cjs')
if ($LASTEXITCODE -ne 0) { throw 'Catalog generation failed' }
