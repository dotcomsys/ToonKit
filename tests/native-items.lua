-- Exercise the distribution profile with the optional data unavailable.
local ns=dofile("tests/load.lua")
local G,S,D=ns.Gear,ns.State,ns.Data
D.proficiencyRules,D.proficiencyRaceBits,D.proficiencyBuild,D.equipmentItemMasks=nil,nil,nil,nil
D.foreverAdviceFacts=nil
assert(not ns.Forever.Effects())
S.class,S.classID,S.raceID,S.level,S.faction="SHAMAN",7,1,50,"Alliance"
S.equipment,S.owned={},{}
local skills,known,usable={},{}
local now=1
function GetTime() return now end
Enum={SpellBookSpellBank={Player=0},TooltipDataLineType={ItemSpellTriggerOnProc=42}}
C_SkillInfo={GetSkillLineInfoByID=function(skill) return skills[skill] end}
C_SpellBook={IsSpellKnown=function(spell,bank) assert(bank==0);return known[spell] end}
C_PlayerInfo={CanUseItem=function(id) return usable end}
local mail={classID=4,subID=3,equip="INVTYPE_CHEST",required=12,sub="Mail"}
local axe={classID=2,subID=0,equip="INVTYPE_WEAPON",required=12}
assert(not G.EquipmentProficiency(mail))
assert(G.DualWieldTraining(axe,17)==nil)
skills[413]={skillID=413,rank=1}
now=3
local proficiency=assert(G.EquipmentProficiency(mail))
assert(proficiency.learned and not proficiency.trainable and proficiency.minimum==nil)
assert(G.PreferredArmor()==3)
skills[44]={skillID=43,rank=42}
assert(not G.EquipmentProficiency(axe))
skills[44]={skillID=44,name="Axes",rank=1}
S.skillRevision=1
assert(G.EquipmentProficiency(axe).learned and G.EquipmentProficiency(axe).name=="Axes")
skills[413]=nil
known[8737]=true
assert(G.EquipmentProficiency(mail).learned)
known[8737]=nil
S.skillRevision=2
assert(G.EquipmentProficiency(mail)==nil)
-- Missing snapshots and a learned proficiency cannot authorize an item.
local item={id=990001,info=mail,link="item:990001"}
assert(G.EquipCheck(item,5)==nil)
usable=false
assert(G.EquipCheck(item,5)==false)
usable=true
assert(G.EquipCheck(item,5)==true)
assert(G.EquipCheck(item,17)==false)
function CanDualWield() return false end
assert(G.SlotCheck({id=990002,info=axe},17,true)==false)
-- A category limit may arrive only through the by-ID query.
local ring={id=990003,info={classID=4,equip="INVTYPE_FINGER",required=12}}
S.equipment[12]={id=990004}
C_Item={GetItemUniquenessByID=function() return false,"Group",1,734 end}
assert(G.EquipCheck(ring,11)==false)
assert(G.EquipCheck(ring,12)==true)
C_Item.GetItemUniqueness=function() return 735,1 end
assert(G.EquipCheck(ring,11)==nil)
C_Item.GetItemUniqueness=nil
C_Item.GetItemUniquenessByID=function() return false,"Group",nil,734 end
assert(G.EquipCheck(ring,11)==nil)

-- Trigger type comes from the client, even if the tooltip is localized
-- and the line has no color. Never reuse a bare ID for a suffix variant.
function GetLocale() return "deDE" end
local stats={RESISTANCE0_NAME=36,ITEM_MOD_STAMINA_SHORT=12}
C_Item.GetItemStats=function() return stats end
ns.API.Item=function(id) return {link="item:990005",classID=4,quality=3,equip="INVTYPE_CHEST",required=12} end
local reads=0
C_TooltipInfo={GetItemByID=function(id)
    reads=reads+1
    return {lines={{leftText="Item"},{type=42,leftText="Beispiel"}}}
end}
local facts=G.Facts(990005)
assert(not facts.pending and facts.armor==36 and facts.effects[1]=="Beispiel")
assert(G.Facts("item:990005:1").pending and reads==1)
ns.Gear.Weights=function() return {} end
local result=ns.SpecItemAdvice.Effects(990005,"item:990005",{role="healer",schools={}},5)
assert(#result.unknown>0 and not ns.Forever.Upgrade({kind="upgrade",effectsUnresolved=true}))
C_TooltipInfo.GetHyperlink=function() return {lines={{leftText="Item"},{type=42}}} end
assert(G.Facts("item:990005:1").pending)
C_TooltipInfo.GetHyperlink=function() return {lines={{leftText="Item"},{type=42,leftText="Beispiel 2"}}} end
assert(G.Facts("item:990005:1").effects[1]=="Beispiel 2")
