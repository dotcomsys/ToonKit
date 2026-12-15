param([switch]$ThresholdsOnly)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = '1.60.1.71427'
$source = Join-Path $root ".sources/content/reagent-uses/$build"

function LuaString([string]$value) {
    '"' + $value.Replace('\','\\').Replace('"','\"').Replace("`r",'\r').Replace("`n",'\n').Replace("`t",'\t') + '"'
}

$skillLines = @(Import-Csv (Join-Path $source 'SkillLine.csv'))
$baseSkills = @(129,164,165,171,182,185,186,197,202,333,356,393,3012)
$professions = @{}
$skillNames = @{}
foreach ($skill in $skillLines) {
    $skillNames[$skill.ID] = $skill.DisplayName_lang
    if ([int]$skill.ID -in $baseSkills) { $professions[$skill.ID] = $skill.DisplayName_lang }
}
do {
    $before = $professions.Count
    foreach ($skill in $skillLines) {
        if (-not $professions.ContainsKey($skill.ID) -and $professions.ContainsKey($skill.ParentSkillLineID)) {
            $professions[$skill.ID] = $professions[$skill.ParentSkillLineID]
        }
    }
} while ($professions.Count -gt $before)
$skillsBySpell = @{}
$automaticRanks = @{}
$thresholds = @{}
$excludedSpells = [Collections.Generic.HashSet[string]]::new()
$historicalCategories = [Collections.Generic.HashSet[string]]::new()
$categories = @(Import-Csv (Join-Path $source 'TradeSkillCategory.csv'))
foreach ($category in $categories) {
    if ($category.Name_lang -eq 'SEASON OF DISCOVERY') { [void]$historicalCategories.Add($category.ID) }
}
do {
    $before = $historicalCategories.Count
    foreach ($category in $categories) {
        if ($historicalCategories.Contains($category.ParentTradeSkillCategoryID)) { [void]$historicalCategories.Add($category.ID) }
    }
} while ($historicalCategories.Count -gt $before)
foreach ($ability in (Import-Csv (Join-Path $source 'SkillLineAbility.csv'))) {
    if (-not $professions.ContainsKey($ability.SkillLine)) { continue }
    if ($historicalCategories.Contains($ability.TradeSkillCategoryID) -or $ability.AcquireMethod -eq '3') {
        [void]$excludedSpells.Add($ability.Spell)
        continue
    }
    if (-not $skillsBySpell.ContainsKey($ability.Spell)) {
        $skillsBySpell[$ability.Spell] = @{}
    }
    $skills = $skillsBySpell[$ability.Spell]
    $line = [int]$ability.SkillLine
    $low = [int]$ability.TrivialSkillLineRankLow
    $high = [int]$ability.TrivialSkillLineRankHigh
    if ($low -gt 0 -and $high -ge $low -and $ability.ClassMask -eq '0' -and
        $ability.RaceMasks_0 -eq '0' -and $ability.RaceMasks_1 -eq '0') {
        if (-not $thresholds.ContainsKey($ability.Spell)) { $thresholds[$ability.Spell] = [Collections.Generic.HashSet[string]]::new() }
        [void]$thresholds[$ability.Spell].Add("{$line,$low,$high}")
    }
    if (-not $skills.ContainsKey($line)) { $skills[$line] = [Collections.Generic.HashSet[int]]::new() }
    if ($ability.MinSkillLineRank -match '^\d+$') {
        $rank = [int]$ability.MinSkillLineRank
        [void]$skills[$line].Add($rank)
        if ($ability.AcquireMethod -eq '1' -and $rank -ge 1 -and $rank -le 300 -and
            $ability.ClassMask -eq '0' -and $ability.RaceMasks_0 -eq '0' -and $ability.RaceMasks_1 -eq '0') {
            if (-not $automaticRanks.ContainsKey($ability.Spell)) { $automaticRanks[$ability.Spell] = @{} }
            $linesBySpell = $automaticRanks[$ability.Spell]
            if (-not $linesBySpell.ContainsKey($line)) { $linesBySpell[$line] = [Collections.Generic.HashSet[int]]::new() }
            [void]$linesBySpell[$line].Add($rank)
        }
    }
}
$spellNames = @{}
foreach ($spell in (Import-Csv (Join-Path $source 'SpellName.csv'))) {
    if ($skillsBySpell.ContainsKey($spell.ID) -and $spell.Name_lang) { $spellNames[$spell.ID] = $spell.Name_lang }
}
$uses = @{}
$amounts = @{}
$batches = @{}
$ambiguous = [Collections.Generic.HashSet[string]]::new()
$recipes = [Collections.Generic.HashSet[int]]::new()
foreach ($row in (Import-Csv (Join-Path $source 'SpellReagents.csv'))) {
    $spell = $row.SpellID
    if (-not $spellNames.ContainsKey($spell)) { continue }
    $batch = @{}
    for ($slot = 0; $slot -lt 8; $slot++) {
        $item = [int]$row.("Reagent_$slot")
        $amount = [int]$row.("ReagentCount_$slot")
        if ($item -ne 0 -or $amount -ne 0) {
            if ($item -le 0 -or $amount -le 0 -or [int]$row.("ReagentSource_$slot") -ne 0) {
                [void]$ambiguous.Add($spell)
            } else { $batch[$item] = [int]$batch[$item] + $amount }
        }
        if ($item -le 0 -or $amount -le 0) { continue }
        if (-not $uses.ContainsKey($item)) { $uses[$item] = @{} }
        if (-not $amounts.ContainsKey($item)) { $amounts[$item] = @{} }
        if (-not $amounts[$item].ContainsKey([int]$spell)) { $amounts[$item][[int]$spell] = [Collections.Generic.HashSet[int]]::new() }
        [void]$amounts[$item][[int]$spell].Add($amount)
        foreach ($profession in ($skillsBySpell[$spell].Keys | ForEach-Object { $professions[[string]$_] } | Sort-Object -Unique)) {
            if (-not $uses[$item].ContainsKey($profession)) {
                $uses[$item][$profession] = [Collections.Generic.HashSet[int]]::new()
            }
            [void]$uses[$item][$profession].Add([int]$spell)
        }
        [void]$recipes.Add([int]$spell)
    }
    $signature = (($batch.Keys | Sort-Object | ForEach-Object { "[$_]=$($batch[$_])" }) -join ',')
    if ($batches.ContainsKey($spell) -and $batches[$spell] -ne $signature) { [void]$ambiguous.Add($spell) }
    $batches[$spell] = $signature
}
$difficulty = [Collections.Generic.List[string]]::new()
$difficulty.Add('local addonName, ns = ...')
$difficulty.Add("-- Forever $build SkillLineAbility. Skill line, trivial low, trivial high.")
$difficulty.Add('ns.Data.recipeThresholds={build=' + (LuaString ($build.Split('.')[-1])) + ',rows={')
foreach ($spell in ($recipes | Sort-Object)) {
    $pairs = $thresholds[[string]$spell]
    if ($pairs) { $difficulty.Add("    [$spell]={" + (($pairs | Sort-Object) -join ',') + '},') }
}
$difficulty.Add('}}')
[IO.File]::WriteAllText((Join-Path $root 'ToonKit/Data/RecipeThresholds.lua'), ($difficulty -join "`n") + "`n", [Text.UTF8Encoding]::new($false))
Write-Output ("Imported Forever difficulty records for {0} spells" -f ($difficulty.Count - 4))
if ($ThresholdsOnly) { return }
$lines = [Collections.Generic.List[string]]::new()
$lines.Add('local addonName, ns = ...')
$lines.Add("-- Forever $build reagent relationships. Prefer live recipe names when readable.")
$lines.Add('ns.Data.reagentRecipeIndex = {build=' + (LuaString ($build.Split('.')[-1])) + ', skills={')
foreach ($line in ($professions.Keys | Sort-Object { [int]$_ })) {
    $label = if ($skillNames[$line]) { $skillNames[$line] } else { $professions[$line] }
    $lines.Add("    [$line]={name=" + (LuaString $label) + ',profession=' + (LuaString $professions[$line]) + '},')
}
$lines.Add('}, ranks={')
foreach ($spell in ($recipes | Sort-Object)) {
    $requirements = foreach ($line in ($skillsBySpell[[string]$spell].Keys | Sort-Object)) {
        "[$line]={" + (($skillsBySpell[[string]$spell][$line] | Sort-Object) -join ',') + '}'
    }
    $lines.Add("    [$spell]={" + ($requirements -join ',') + '},')
}
$lines.Add('}, excluded={')
foreach ($spell in ($excludedSpells | Sort-Object { [int]$_ })) {
    if (-not $skillsBySpell.ContainsKey($spell)) { $lines.Add("    [$spell]=true,") }
}
$lines.Add('}, automatic={')
foreach ($spell in ($recipes | Sort-Object)) {
    $automatic = $automaticRanks[[string]$spell]
    if (-not $automatic) { continue }
    $entries = foreach ($line in ($automatic.Keys | Sort-Object)) {
        "[$line]={" + (($automatic[$line] | Sort-Object) -join ',') + '}'
    }
    $lines.Add("    [$spell]={" + ($entries -join ',') + '},')
}
$lines.Add('}, names={')
foreach ($spell in ($recipes | Sort-Object)) {
    $lines.Add("    [$spell]=" + (LuaString $spellNames[[string]$spell]) + ',')
}
$lines.Add('}, items={')
foreach ($item in ($uses.Keys | Sort-Object)) {
    $groups = foreach ($profession in ($uses[$item].Keys | Sort-Object)) {
        $spells = $uses[$item][$profession] | Sort-Object
        '[' + (LuaString $profession) + ']={' + ($spells -join ',') + '}'
    }
    $lines.Add("    [$item]={" + ($groups -join ',') + '},')
}
$lines.Add('}, batch={')
foreach ($spell in ($recipes | Sort-Object)) {
    $key = [string]$spell
    if ($ambiguous.Contains($key)) { $lines.Add("    [$key]=false,") }
    elseif ($batches[$key]) { $lines.Add("    [$key]={"+$batches[$key]+'},') }
}
$lines.Add('}, amounts={')
foreach ($item in ($amounts.Keys | Sort-Object)) {
    $entries = foreach ($spell in ($amounts[$item].Keys | Sort-Object)) {
        "[$spell]={" + (($amounts[$item][$spell] | Sort-Object) -join ',') + '}'
    }
    $lines.Add("    [$item]={" + ($entries -join ',') + '},')
}
$lines.Add('}}')
[IO.File]::WriteAllText((Join-Path $root 'ToonKit/Data/ReagentUses.lua'), ($lines -join "`n") + "`n", [Text.UTF8Encoding]::new($false))

$manifestPath = Join-Path $root 'ToonKit/SOURCE-MANIFEST.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$prefixes = @('1.60.1.70959', $build)
$inputRecords = foreach ($version in $prefixes) {
    $tables = @('SkillLine', 'SkillLineAbility', 'SpellName', 'SpellReagents')
    if ($version -eq $build) { $tables += 'TradeSkillCategory' }
    foreach ($table in $tables) {
        $relative = "reagent-uses/$version/$table.csv"
        $path = Join-Path $root ".sources/content/$relative"
        [ordered]@{
            url = "https://wago.tools/db2/$table/csv?build=$version"
            localFile = $relative
            sha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
            purpose = 'Forever recipe and skill identities'
        }
    }
}
$paths = @($inputRecords | ForEach-Object { $_.localFile })
$manifest.sources = @($manifest.sources | Where-Object { $_.localFile -notin $paths }) + @($inputRecords)
$manifestJson = ConvertTo-Json -InputObject $manifest -Depth 48
[IO.File]::WriteAllText($manifestPath, $manifestJson + "`n", [Text.UTF8Encoding]::new($false))
"$($uses.Count) reagents, $($recipes.Count) crafting spells"
