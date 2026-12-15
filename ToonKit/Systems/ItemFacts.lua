local addonName, ns = ...
local G=ns.Gear
function G.TalentAdjustments(stats,profile)
    local adjusted,notes={},{}
    for stat,value in pairs(stats) do local safe=ns.Safe(value);if type(safe)=="number" then adjusted[stat]=safe end end
    local T=ns.Talents
    local ranks=profile and profile.ranks and profile.valid and profile.ranks or T.actual
    if not (profile and profile.ranks and profile.valid) and (not T.available or T.mismatches>0) then return adjusted,notes end
    local conversions={}
    for _,rule in ipairs((ns.Data.talentEffects or {})[ns.State.class] or {}) do
        local definition=T.Definition(rule.key);local rank=ranks[rule.key] or 0
        local percent=rule.percent[rank]
        if definition and definition.name==rule.name and percent and rank<=definition.max then
            local value=adjusted[rule.stat] or 0
            if rule.kind=="multiply" and value~=0 then
                adjusted[rule.stat]=value*(1+percent/100)
                notes[#notes+1]=rule.name..": +"..percent.."% "..(_G[rule.stat] or definition.name).." (source-based talent adjustment)"
            elseif rule.kind=="intellectArmor" then conversions[#conversions+1]={name=rule.name,percent=percent} end
        end
    end
    for _,rule in ipairs(conversions) do
        local armor=(adjusted.ITEM_MOD_INTELLECT_SHORT or 0)*rule.percent/100
        if armor~=0 then adjusted.RESISTANCE0_NAME=(adjusted.RESISTANCE0_NAME or 0)+armor;notes[#notes+1]=rule.name..": +"..string.format("%.1f",armor).." armor from item Intellect (source-based)" end
    end
    return adjusted,notes
end
local function plain(text)
    if type(text)~="string" then return "" end
    return text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|T.-|t","")
end
local function localizedPattern(template,first,second)
    if type(template)~="string" then return end
    local ok,sample=pcall(string.format,template,first,second)
    if not ok or not sample:find(tostring(first),1,true) or second and not sample:find(tostring(second),1,true) then return end
    local pattern=sample:gsub("([^%w%s])","%%%1"):gsub("%s+","%%s+")
    for _,number in ipairs({first,second}) do
        pattern=pattern:gsub(tostring(number),function() return "([0-9]+[.,]?[0-9]*)" end)
    end
    return "^%s*"..pattern.."%s*$"
end
local weaponNumberPatterns
local armorNumberPattern
local function weaponNumbers(facts,left,right,english)
    if not weaponNumberPatterns then
        weaponNumberPatterns={
            damage=localizedPattern(_G.DAMAGE_TEMPLATE,314159,271828),
            dps=localizedPattern(_G.DPS_TEMPLATE,314159),
            speed=localizedPattern(type(_G.SPEED)=="string" and (_G.SPEED.." %s"),314159),
        }
    end
    local patterns=weaponNumberPatterns
    local low,high
    if patterns.damage then low,high=left:match(patterns.damage) end
    if not low and english then low,high=left:match("^%s*(%d+%.?%d*)%s*%-%s*(%d+%.?%d*)%s+Damage") end
    local speed=patterns.speed and (right:match(patterns.speed) or left:match(patterns.speed))
    local dps=patterns.dps and left:match(patterns.dps)
    if english then
        speed=speed or right:match("Speed%s+(%d+%.?%d*)") or left:match("^Speed%s+(%d+%.?%d*)")
        dps=dps or left:match("(%d+%.?%d*)%s+damage per second")
    end
    if low and high and not facts.minimum then
        local a,b=tonumber((low:gsub(",","."))),tonumber((high:gsub(",",".")))
        if a and b then facts.minimum=math.min(a,b);facts.maximum=math.max(a,b);facts.damageText=left end
    end
    if speed then facts.speed=tonumber((speed:gsub(",",".")));facts.speedText=right~="" and right or left end
    if dps then facts.dps=tonumber((dps:gsub(",","."))) end
end
function G.Facts(link)
    if not link then return {lines={},effects={},gems={},sockets=0} end
    if type(link)=="number" then link="item:"..link end
    local info=ns.API.Item(link)
    if not info then return {lines={},effects={},gems={},sockets=0,pending=true} end
    if G.factRevision~=ns.State.inventoryRevision or not G.factCache or G.factCount>=256 then
        G.factCache={};G.factCount=0;G.factRevision=ns.State.inventoryRevision
    end
    local id=tonumber(link:match("item:(%d+)"))
    local key=tostring(id and ns.API.itemVersions[id] or 0)..":"..link
    if G.factCache[key] then return G.factCache[key] end
    local data=ns.Safe(ns.API.Call("C_TooltipInfo","GetHyperlink",link))
    local facts={lines={},effects={},gems={},setID=info.setID}
    local locale=type(GetLocale)=="function" and GetLocale() or "enUS"
    local english=locale=="enUS" or locale=="enGB"
    armorNumberPattern=armorNumberPattern or localizedPattern(_G.ARMOR_TEMPLATE,314159)
    local lines=type(data)=="table" and ns.Safe(data.lines)
    for index,line in ipairs(type(lines)=="table" and lines or {}) do
        local left=plain(ns.Safe(line.leftText));local right=plain(ns.Safe(line.rightText))
        if left~="" or right~="" then facts.lines[#facts.lines+1]=left..(right~="" and "  |  "..right or "") end
        local color=ns.Safe(line.leftColor);local red,green
        if color then
            if color.GetRGB then red,green=color:GetRGB() else red,green=color.r,color.g end
            red,green=ns.Safe(red),ns.Safe(green)
        end
        if info.classID==2 then weaponNumbers(facts,left,right,english) end
        if info.classID==4 and not facts.armor then
            local amount=armorNumberPattern and left:match(armorNumberPattern)
            if not amount and english then amount=left:match("^%s*(%d+)%s+Armor%s*$") end
            facts.armor=amount and tonumber(amount)
        end
        -- Item quality colors the title green too; the title is never an effect.
        if index>1 and ((english and (left:match("^Equip:") or left:match("^Use:") or left:match("^Chance on hit:") or left:find("Set:",1,true))) or (red and green and green>.7 and green>red*1.3)) then
            facts.effects[#facts.effects+1]=left..(right~="" and "  "..right or "")
        end
    end
    local stats=ns.Safe(ns.API.Call("C_Item","GetItemStats",link))
    local nativeArmor=type(stats)=="table" and ns.Safe(stats.RESISTANCE0_NAME)
    if type(nativeArmor)=="number" and nativeArmor>0 then facts.armor=nativeArmor end
    local nativeDPS=type(stats)=="table" and ns.Safe(stats.ITEM_MOD_DAMAGE_PER_SECOND_SHORT)
    if type(nativeDPS)=="number" and nativeDPS>0 then facts.dps=nativeDPS end
    if not facts.dps and facts.minimum and facts.maximum and facts.speed and facts.speed>0 then
        facts.dps=(facts.minimum+facts.maximum)/(2*facts.speed)
    end
    facts.useName,facts.useSpell=ns.API.Call("C_Item","GetItemSpell",link)
    facts.useName,facts.useSpell=ns.Safe(facts.useName),ns.Safe(facts.useSpell)
    if facts.useSpell then facts.useDescription=ns.Safe(ns.API.Call("C_Spell","GetSpellDescription",facts.useSpell)) end
    if facts.setID then facts.setName=ns.Safe(ns.API.Call("C_Item","GetItemSetInfo",facts.setID)) end
    local sockets=ns.Safe(ns.API.Call("C_Item","GetItemNumSockets",link))
    facts.sockets=type(sockets)=="number" and sockets>0 and sockets<math.huge and math.floor(sockets) or 0
    for i=1,math.min(8,facts.sockets) do
        local name,gem=ns.API.Call("C_Item","GetItemGem",link,i)
        facts.gems[#facts.gems+1]=ns.Safe(gem) or ns.Safe(name) or "Empty socket"
    end
    if type(lines)~="table" or #lines==0 then facts.pending=true end
    if not facts.pending then G.factCache[key]=facts;G.factCount=G.factCount+1 end
    return facts
end
function G.SetCounts(candidate,slot)
    local set=candidate.info and candidate.info.setID
    if not set then return end
    local before,after=0,1
    for _,entry in ipairs(ns.Data.slots) do
        local equipped=ns.State.equipment[entry[1]];local info=equipped and (equipped.info or equipped.link and ns.API.Item(equipped.link))
        if info and info.setID==set then
            before=before+1
            if entry[1]~=slot and not (candidate.info.equip=="INVTYPE_2HWEAPON" and entry[1]==17) then after=after+1 end
        end
    end
    return before,after
end
G.weaponSkillLines={[0]=44,[1]=172,[2]=45,[3]=46,[4]=54,[5]=160,[6]=229,[7]=43,[8]=55,
    [10]=136,[13]=473,[15]=173,[16]=176,[18]=226,[19]=228}
local armorSkillLines={[1]=415,[2]=414,[3]=413,[4]=293,[6]=433}
local armorSpells={[415]=9078,[414]=9077,[413]=8737,[293]=750,[433]=9116}
local function maskContains(mask,bit)
    return math.floor(mask/2^bit)%2==1
end
function G.ItemClassRaceAllowed(id)
    if tonumber(ns.API.Client().build)~=ns.Data.proficiencyBuild then return true end
    local masks=ns.Data.equipmentItemMasks[id]
    if not masks then return true end
    local classID=ns.State.classID
    if type(classID)=="number" and not maskContains(masks[1],classID-1) then return false end
    local raceBit=ns.Data.proficiencyRaceBits[ns.State.raceID]
    return raceBit==nil or maskContains(raceBit<32 and masks[2] or masks[3],raceBit%32)
end
function G.DualWieldTraining(info,slot)
    if info.equip~="INVTYPE_WEAPONOFFHAND" and (slot~=17 or info.equip~="INVTYPE_WEAPON") then return end
    if tonumber(ns.API.Client().build)~=ns.Data.proficiencyBuild then return end
    local minimum
    for _,rule in ipairs(ns.Data.proficiencyRules[118] or {}) do
        if ns.Rules.MaskAllows(rule[1],ns.State.classID) then minimum=math.min(minimum or rule[4],rule[4]) end
    end
    if minimum and (ns.State.level or 0)<minimum then return minimum end
end
function G.EquipmentProficiency(info)
    if tonumber(ns.API.Client().build)~=ns.Data.proficiencyBuild then return end
    local skill=info.classID==2 and G.weaponSkillLines[info.subID] or info.classID==4 and armorSkillLines[info.subID]
    local rules=skill and ns.Data.proficiencyRules[skill]
    local raceBit=ns.Data.proficiencyRaceBits[ns.State.raceID]
    local classID=ns.State.classID
    if not rules or raceBit==nil or type(classID)~="number" then return end
    local revision=table.concat({classID,raceBit,ns.State.level or 0,ns.State.skillRevision or 0,ns.Talents.revision or 0},":")
    if G.proficiencyRevision~=revision then G.proficiencyRevision=revision;G.proficiencies={} end
    local cached=G.proficiencies[skill]
    if cached~=nil then return cached end
    local allowed,minimum,trainable=false,nil,false
    for _,row in ipairs(rules) do
        local raceMask=raceBit<32 and row[2] or row[3]
        if maskContains(row[1],classID-1) and maskContains(raceMask,raceBit%32) then
            allowed=true
            minimum=math.min(minimum or row[4],row[4])
            trainable=trainable or row[5]==0
        end
    end
    if not allowed then G.proficiencies[skill]=false;return false end
    local proficiency=ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",skill))
    local rank=type(proficiency)=="table" and ns.Safe(proficiency.rank)
    local learned=type(rank)=="number" and rank>0
    local playerBank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    if not learned and armorSpells[skill] and playerBank then
        learned=ns.Safe(ns.API.Call("C_SpellBook","IsSpellKnown",armorSpells[skill],playerBank))==true
    end
    local result={learned=learned,trainable=trainable,minimum=minimum,name=info.sub or "Equipment"}
    G.proficiencies[skill]=result
    return result
end
-- Slot and loadout checks also apply to prospective comparisons.
function G.SlotCheck(candidate,slot,preview)
    local fits=false
    for _,allowed in ipairs(ns.Data.equipSlots[candidate.info.equip] or {}) do if allowed==slot then fits=true;break end end
    if not fits then return false,"This item does not fit the selected slot" end
    if slot==17 then
        if candidate.info.equip=="INVTYPE_WEAPON" or candidate.info.equip=="INVTYPE_WEAPONOFFHAND" then
            local dual
            if type(CanDualWield)=="function" then dual=ns.Safe(CanDualWield()) end
            if dual~=true and not (preview and G.DualWieldTraining(candidate.info,slot)) then
                return dual,dual==false and "Requires dual wield" or "Waiting for dual-wield eligibility"
            end
        end
        local main=ns.State.equipment[16]
        if main and main.id and not main.info then return nil,"Waiting for main-hand item data" end
        if main and main.info and main.info.equip=="INVTYPE_2HWEAPON" then return false,"Equip a compatible main-hand weapon before comparing this off-hand" end
    end
    local category,maximum=ns.API.Call("C_Item","GetItemUniqueness",candidate.link or candidate.id)
    category,maximum=ns.Safe(category),ns.Safe(maximum)
    category=type(category)=="number" and category>0 and category or nil
    maximum=type(maximum)=="number" and maximum>0 and maximum or 1
    local unique=ns.Safe(ns.API.Call("C_Item","GetItemUniquenessByID",candidate.id))==true
    if not unique and not category then return true end
    local count=0
    for equippedSlot,item in pairs(ns.State.equipment) do
        if item.id and equippedSlot~=slot and not (candidate.info.equip=="INVTYPE_2HWEAPON" and equippedSlot==17) then
            if unique and item.id==candidate.id then return false,"A unique copy is already equipped in another slot" end
            if category and ns.Safe(ns.API.Call("C_Item","GetItemUniqueness",item.link or item.id))==category then count=count+1 end
        end
    end
    if category and count>=maximum then return false,"Unique-equipped category limit reached" end
    return true
end
function G.EquipCheck(candidate,slot)
    local usable,reason=ns.Forever.Equip(candidate.id,candidate.info)
    if usable~=true then return usable,reason end
    return G.SlotCheck(candidate,slot)
end
function G.StatDeltas(candidate,slot)
    local function stats(item)
        if not item or not (item.id or item.link) then return {} end
        local link=item.link or item.info and item.info.link
        local values=link and ns.Safe(ns.API.Call("C_Item","GetItemStats",link))
        local info=item.info
        if type(values)=="table" and info and info.classID==4 and type(info.quality)=="number" and info.quality<=1
            and ns.Safe(values.RESISTANCE0_NAME,0)==0 then
            local armor=G.Facts(link).armor
            if armor then values=ns.Copy(values);values.RESISTANCE0_NAME=armor end
        end
        return values
    end
    local before,after=stats(ns.State.equipment[slot]),stats(candidate)
    local off=candidate.info.equip=="INVTYPE_2HWEAPON" and ns.State.equipment[17]
    local lost=stats(off)
    if type(before)~="table" or type(after)~="table" or type(lost)~="table" then
        return {},"Waiting for readable item stats"
    end
    local keys={};for key in pairs(before) do keys[key]=true end;for key in pairs(after) do keys[key]=true end
    for key in pairs(lost or {}) do keys[key]=true end
    local rows={}
    for key in pairs(keys) do if type(key)=="string" then
        local baseline,displaced,new=ns.Safe(before[key],0),ns.Safe(lost[key],0),ns.Safe(after[key],0)
        if type(baseline)=="number" and type(displaced)=="number" and type(new)=="number" then
            local old=baseline+displaced
            if old~=new then rows[#rows+1]={key=key,name=_G[key] or key:gsub("ITEM_MOD_",""):gsub("_SHORT",""):gsub("_"," "),before=old,after=new,delta=new-old} end
        end
    end end
    table.sort(rows,function(a,b) return a.name<b.name end);return rows
end
