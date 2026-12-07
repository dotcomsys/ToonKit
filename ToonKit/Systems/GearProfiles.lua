local addonName, ns = ...
local G=ns.Gear

-- Advisory stat preferences. Scores are for comparing items within a single
-- build, in weighted points rather than predicted DPS / HPS.
local strength="ITEM_MOD_STRENGTH_SHORT"
local agility="ITEM_MOD_AGILITY_SHORT"
local intellect="ITEM_MOD_INTELLECT_SHORT"
local spirit="ITEM_MOD_SPIRIT_SHORT"
local stamina="ITEM_MOD_STAMINA_SHORT"
local attack="ITEM_MOD_ATTACK_POWER_SHORT"
local power="ITEM_MOD_SPELL_POWER_SHORT"
local crit="ITEM_MOD_CRIT_RATING_SHORT"
local hit="ITEM_MOD_HIT_RATING_SHORT"
local mana="ITEM_MOD_MANA_REGENERATION_SHORT"
local block="ITEM_MOD_BLOCK_RATING_SHORT"
local blockValue="ITEM_MOD_BLOCK_VALUE_SHORT"
local armor="RESISTANCE0_NAME"
local dodge="ITEM_MOD_DODGE_RATING_SHORT"
local parry="ITEM_MOD_PARRY_RATING_SHORT"
local defense="ITEM_MOD_DEFENSE_SKILL_RATING_SHORT"
local presets={
    WARRIOR={
        Arms={[strength]=2.3,[agility]=1.4,[crit]=1.8,[hit]=1.6},
        Fury={[strength]=2,[agility]=1.9,[crit]=2.2,[hit]=2.1},
        Protection={[stamina]=2.5,[defense]=2.4,[block]=1.1,[blockValue]=.9,[hit]=.7},
    },
    PALADIN={
        Holy={[intellect]=2.6,[spirit]=.45,[power]=1.9,[crit]=1.4,[mana]=3},
        Protection={[stamina]=2.4,[power]=1.4,[block]=1.25,[blockValue]=.7,[intellect]=.9,[mana]=.5},
        Retribution={[strength]=2.3,[agility]=1.4,[crit]=1.8,[intellect]=.65},
    },
    HUNTER={
        ["Beast Mastery"]={[agility]=2.5,[attack]=1.05,[crit]=1.7,[intellect]=.45},
        Marksmanship={[agility]=2.55,[attack]=1,[crit]=2,[hit]=2.2,[intellect]=.55},
        Survival={[agility]=2.8,[strength]=1.2,[crit]=2,[intellect]=.6},
    },
    ROGUE={
        Assassination={[agility]=2.5,[strength]=1,[crit]=1.9,[hit]=1.9},
        Combat={[agility]=2.4,[strength]=1,[crit]=1.7,[hit]=2.3},
        Subtlety={[agility]=2.65,[strength]=1,[crit]=2,[hit]=1.7},
    },
    PRIEST={
        Discipline={[intellect]=2,[spirit]=1.25,[power]=1.8,[mana]=2.7},
        Holy={[intellect]=1.75,[spirit]=1.9,[power]=2,[mana]=2.8},
        Shadow={[power]=2.35,[intellect]=1.2,[crit]=.85,[hit]=1.8,[mana]=.55},
    },
    SHAMAN={
        Elemental={[power]=2.25,[intellect]=1.5,[crit]=1.45,[mana]=.7},
        Enhancement={[strength]=2,[agility]=1.85,[intellect]=1,[power]=.55,[crit]=1.9},
        Restoration={[power]=1.85,[intellect]=1.9,[spirit]=.7,[mana]=3.25},
    },
    MAGE={
        Arcane={[power]=2.1,[intellect]=2.15,[crit]=1.1,[mana]=.6},
        Fire={[power]=2.2,[intellect]=1.35,[crit]=1.55,[hit]=1.9},
        Frost={[power]=2.25,[intellect]=1.4,[crit]=1.15,[hit]=1.75},
    },
    WARLOCK={
        Affliction={[power]=2.35,[crit]=.7,[intellect]=1,[stamina]=.45},
        Demonology={[power]=2,[crit]=1,[intellect]=1.2,[stamina]=.7},
        Destruction={[power]=2.2,[crit]=1.5,[intellect]=1.15,[hit]=2},
    },
    DRUID={
        Balance={[power]=2.2,[intellect]=1.6,[crit]=1.25,[mana]=.55},
        ["Feral Combat"]={[strength]=2.2,[agility]=2.55,[crit]=1.8,[hit]=1.8},
        ["Feral (Bear)"]={[stamina]=2.8,[armor]=.14,[agility]=1.6,[dodge]=1.85,[parry]=0},
        Restoration={[power]=1.95,[intellect]=1.7,[spirit]=1.8,[mana]=2.7},
    },
}

function G.SpecializationWeights(profile)
    local choices=presets[ns.State.class]
    return choices and profile and choices[profile.gearSpec]
end

function G.ScoringKey(profile)
    return G.ProfileKey(profile)..':level:'..tostring(profile and profile.level or ns.State.level)
end
