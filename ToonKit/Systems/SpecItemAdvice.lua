local addonName, ns = ...
local A={};ns.SpecItemAdvice=A
local schoolBits={2,4,8,16,32,64}
local schoolSpecs={MAGE={Arcane={64},Fire={4},Frost={16}},WARLOCK={Affliction={32},Demonology={4,32},Destruction={4}},PRIEST={Shadow={32},Holy={2},Discipline={2}},DRUID={Balance={8,64}},SHAMAN={Elemental={4,8,16}}}
local levelingTrees={WARRIOR=1,PALADIN=3,HUNTER=1,ROGUE=1,PRIEST=3,SHAMAN=2,MAGE=3,WARLOCK=1,DRUID=2}
local function has(mask,bit) return type(mask)=="number" and math.floor(mask/bit)%2==1 end
local function clean(text) return type(text)=="string" and text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","") or "" end
local function nativeTree(index)
    local ok,tree=pcall(ns.Talents.GearTree,index)
    if ok and type(tree)=="table" then return tree end
end
local function profile(stormstrikeKnown)
    local T=ns.Talents;local top,total,second=1,0,0
    for index,value in ipairs(T.totals or {}) do total=total+value;if value>(T.totals[top] or 0) then top=index end end
    for index,value in ipairs(T.totals or {}) do if index~=top then second=math.max(second,value) end end
    local ok,definitions=pcall(T.Definitions)
    local tree=ok and type(definitions)=="table" and definitions[top]
    local identity=nativeTree(top)
    local role=identity and identity[2]
    local valid=T.available and T.nativeDefinitions and T.mismatches==0 and total>0 and identity~=nil and not not tree
    local manual=ns.char and ns.char.playstyle
    manual=ns.Data.priorities[manual] and manual or nil
    local schools={}
    local name=tree and tree.name
    for _,bit in ipairs(schoolBits) do
        local label=ns.Safe(ns.API.Call("C_Spell","GetSchoolString",bit))
        if type(label)=="string" and name and label:lower()==name:lower() then schools={bit};break end
    end
    if #schools==0 then schools=(schoolSpecs[ns.State.class] or {})[identity and identity[1] or ""] or {} end
    local hybrid=total>0 and second>0 and (T.totals[top] or 0)==second
    -- A clear primary tree stays primary even with utility points elsewhere.
    -- Only equal leading allocations require multi-school/tied-role handling.
    if hybrid then
        local union={};for _,bit in ipairs(schools) do union[bit]=true end
        for index,value in ipairs(T.totals) do if value==T.totals[top] and value>0 then
            local other=nativeTree(index)
            if not other or other[2]~=role then valid=false end
            local found=(schoolSpecs[ns.State.class] or {})[other and other[1] or ""]
            for _,bit in ipairs(found or {}) do union[bit]=true end
        end end
        schools={};for _,bit in ipairs(schoolBits) do if union[bit] then schools[#schools+1]=bit end end
    end
    local detected=valid
    if manual then
        if not detected or manual~=role then
            schools={}
            name=({melee="Melee damage",ranged="Ranged damage",caster="Spell damage",healer="Healing",tank="Tanking"})[manual]
        end
        valid=true;role=manual
    end
    local spellbookFallback=not valid and not manual and stormstrikeKnown==true
    if spellbookFallback then
        valid=true;role="melee";schools={};hybrid=false
        name="Enhancement (Stormstrike learned)"
    end
    local fallback
    if not valid then
        local trees=ns.Data.gearTrees[ns.State.class]
        fallback=total>0 and T.available and T.mismatches==0 and identity or trees and trees[levelingTrees[ns.State.class] or 1]
        if fallback then
            name,role=fallback[1],fallback[2]
            schools=(schoolSpecs[ns.State.class] or {})[name] or {}
            valid=true;hybrid=false
        end
    end
    local treeKey=detected and tostring(top) or "unresolved"
    local spec=fallback or identity
    local gearSpec=spec and not hybrid and spec[2]==role and spec[1] or nil
    if ns.State.class=="DRUID" and role=="tank" then gearSpec="Feral (Bear)" end
    local enhancement=ns.State.class=="SHAMAN" and role=="melee"
        and (spellbookFallback or manual=="melee" or name=="Enhancement" and not hybrid)
    if enhancement and manual then name="Enhancement" end
    return {role=role,tree=treeKey,gearSpec=gearSpec,name=hybrid and not manual and "Hybrid "..(name or "") or name,schools=schools,
        valid=valid,manual=manual~=nil,fallback=fallback~=nil,enhancement=enhancement,stormstrikeKnown=stormstrikeKnown,
        live=true,nativeOnly=true,withoutModels=true,level=ns.State.level}
end
function A.BuildChoices()
    local choices={}
    for _,tree in ipairs(ns.Data.gearTrees[ns.State.class] or {}) do
        choices[#choices+1]={tree[1],tree[1]}
    end
    if ns.State.class=="DRUID" then choices[#choices+1]={"Feral (Bear)","Feral (Bear)"} end
    return choices
end
function A.ProfileForSpec(name)
    local native=A.Profile()
    if not name then return native end
    local isBear=ns.State.class=="DRUID" and name=="Feral (Bear)"
    local spec=isBear and "Feral Combat" or name
    for index,tree in ipairs(ns.Data.gearTrees[ns.State.class] or {}) do
        if tree[1]==spec then
            local treeKey=tostring(index)
            for nativeIndex=1,3 do
                if nativeTree(nativeIndex)==tree then treeKey=tostring(nativeIndex);break end
            end
            return {role=isBear and "tank" or tree[2],gearSpec=name,tree=treeKey,name=name,manual=true,
                schools=(schoolSpecs[ns.State.class] or {})[spec] or {},valid=true,
                enhancement=ns.State.class=="SHAMAN" and spec=="Enhancement",stormstrikeKnown=native.stormstrikeKnown,
                live=true,nativeOnly=true,withoutModels=true,level=ns.State.level}
        end
    end
    return native
end
function A.Profile()
    local stormstrikeKnown
    if ns.State.class=="SHAMAN" then
        local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
        if bank then stormstrikeKnown=ns.Safe(ns.API.Call("C_SpellBook","IsSpellKnown",17364,bank)) end
    end
    local T=ns.Talents
    local key=table.concat({T.revision or 0,tostring(T.available),tostring(T.nativeDefinitions),T.mismatches or -1,table.concat(T.totals or {},","),ns.State.level or 0,ns.State.class or "",ns.char and ns.char.playstyle or "",tostring(stormstrikeKnown)},":")
    if A.profileKey~=key then A.profileKey=key;A.profile=profile(stormstrikeKnown) end
    return A.profile
end
local function snapshot()
    return ns.Forever.Effects()
end
-- Weapon subclasses use the SkillLine identities in the pinned Forever tables.
local function weaponSkill(subclass)
    local id=ns.Gear.weaponSkillLines[subclass]
    local info=id and ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",id))
    if type(info)~="table" then return end
    local rank=ns.Safe(info.rank)
    local bonus=ns.Safe(info.modifier)
    local temporary=ns.Safe(info.tempPoints)
    if type(rank)=="number" and rank>0 and type(bonus)=="number" and type(temporary)=="number" then
        return rank+bonus+temporary
    end
end
local function schoolLine(text)
    local lower=clean(text):lower()
    local names,amount=lower:match("^equip: increases damage done by ([%a ]+) spells and effects by up to (%d+)%.?$")
    if not names then amount,names=lower:match("^equip: %+(%d+) ([%a ]+) damage%.?$") end
    if not names then return end
    local mask=0
    for _,bit in ipairs(schoolBits) do
        local label=ns.Safe(ns.API.Call("C_Spell","GetSchoolString",bit))
        if type(label)=="string" and names:find(label:lower(),1,true) then mask=mask+bit end
    end
    if mask>0 then return mask,tonumber(amount) end
end
local function represented(text,stats)
    local map={strength="ITEM_MOD_STRENGTH_SHORT",agility="ITEM_MOD_AGILITY_SHORT",stamina="ITEM_MOD_STAMINA_SHORT",intellect="ITEM_MOD_INTELLECT_SHORT",spirit="ITEM_MOD_SPIRIT_SHORT",["attack power"]="ITEM_MOD_ATTACK_POWER_SHORT",["spell power"]="ITEM_MOD_SPELL_POWER_SHORT",["damage and healing done by magical spells and effects"]="ITEM_MOD_SPELL_POWER_SHORT"}
    local lower=clean(text):lower()
    local enchant=lower:match("^enchanted: (.+)$")
    if enchant then
        local known={strength="ITEM_MOD_STRENGTH_SHORT",agility="ITEM_MOD_AGILITY_SHORT",stamina="ITEM_MOD_STAMINA_SHORT",intellect="ITEM_MOD_INTELLECT_SHORT",spirit="ITEM_MOD_SPIRIT_SHORT",armor="RESISTANCE0_NAME"}
        local count=0;local remaining=enchant
        while remaining do
            local piece,tail=remaining:match("^(.-) and (.+)$")
            piece=piece or remaining;remaining=tail
            local name,amount=piece:match("^([%a ]+) %+(%d+)$")
            if not name then amount,name=piece:match("^%+(%d+) ([%a ]+)$") end
            local key=name and known[name];local native=key and ns.Safe(stats[key])
            if not key or type(native)~="number" or native<tonumber(amount) then return false end
            count=count+1
        end
        return count>0
    end
    local checks={
        {"^equip: improves your chance to get a critical strike with spells by (%d+%.?%d*)%%%.?$",{"ITEM_MOD_CRIT_SPELL_RATING_SHORT","ITEM_MOD_CRIT_RATING_SHORT"}},
        {"^equip: increases your chance to get a critical strike with spells by (%d+%.?%d*)%%%.?$",{"ITEM_MOD_CRIT_SPELL_RATING_SHORT","ITEM_MOD_CRIT_RATING_SHORT"}},
        {"^equip: improves your chance to get a critical strike by (%d+%.?%d*)%%%.?$",{"ITEM_MOD_CRIT_RATING_SHORT"}},
        {"^equip: improves your chance to hit with spells by (%d+%.?%d*)%%%.?$",{"ITEM_MOD_HIT_SPELL_RATING_SHORT","ITEM_MOD_HIT_RATING_SHORT"}},
        {"^equip: improves your chance to hit by (%d+%.?%d*)%%%.?$",{"ITEM_MOD_HIT_RATING_SHORT"}},
        {"^equip: restores (%d+) mana per 5 sec%.?$",{"ITEM_MOD_MANA_REGENERATION_SHORT"}},
        {"^equip: increases healing done by spells and effects by up to (%d+)%.?$",{"ITEM_MOD_SPELL_HEALING_DONE_SHORT"}},
    }
    for _,check in ipairs(checks) do
        local amount=lower:match(check[1])
        if amount then for _,key in ipairs(check[2]) do if ns.Safe(stats[key])==tonumber(amount) then return true end end end
    end
    for name,key in pairs(map) do
        local amount=lower:match("^equip: increases "..name.." by up to (%d+)%.?$") or lower:match("^equip: increases "..name.." by (%d+)%.?$") or lower:match("^equip: increases your "..name.." by (%d+)%.?$")
        local value=ns.Safe(stats[key])
        if value==nil and name=="damage and healing done by magical spells and effects" then
            value=ns.Safe(stats.ITEM_MOD_SPELL_DAMAGE_DONE_SHORT)
        end
        if amount and type(value)=="number" and value>=tonumber(amount) then return true end
    end
    return false
end
-- Item 280604 / spell 1309422. Prefer the current tooltip because server
-- hotfixes can change effect values without changing the executable build.
local function stormstrikeBonus(id,facts)
    if id~=280604 then return end
    for _,line in ipairs(facts.effects or {}) do
        local text=clean(line):lower():match("^%s*(.-)%s*$")
        local amount=text:match("^equip: increases the damage dealt by your stormstrike ability by (%d+%.?%d*)%%%.?$")
            or text:match("^equip: increases stormstrike damage by (%d+%.?%d*)%%%.?$")
        if amount then return tonumber(amount)/100,line end
    end
    local name=ns.Safe(ns.API.Call("C_Spell","GetSpellName",17364))
    if type(name)=="string" and name~="" then
        for _,line in ipairs(facts.effects or {}) do
            local text=clean(line)
            if text:find(name,1,true) then
                local amount,rest=text:match("(%d+[.,]?%d*)%%(.*)")
                if amount and not rest:find("%",1,true) then return tonumber((amount:gsub(",",".")))/100,line end
            end
        end
    end
    if facts.useSpell==1309422 and type(facts.useDescription)=="string" then
        local description=clean(facts.useDescription)
        local amount,rest=description:match("(%d+[.,]?%d*)%%(.*)")
        if amount and not rest:find("%",1,true) then return tonumber((amount:gsub(",",".")))/100 end
    end
end
local function native(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b,c=pcall(fn,...)
    if ok then return ns.Safe(a),ns.Safe(b),ns.Safe(c) end
end
local function buffUptime(rate,icd,duration)
    if not duration or duration<=0 then return 0 end
    if duration<=icd then return duration*rate/(1+rate*icd) end
    return (rate*icd+1-math.exp(-rate*(duration-icd)))/(1+rate*icd)
end
local function ownBuffPower(model,index,models,atTime,liveBuffs)
    local spell,attack=0,0
    for otherIndex,buff in ipairs(models or {}) do
        if buff.activation==model.activation and buff.trigger==model.trigger and (buff.kind=="stat" or buff.kind=="schoolDamage") and buff.trigger~="passive" then
            local active=0
            if atTime>0 then active=atTime<(buff.duration or 0) and 1 or 0
            elseif otherIndex<index then active=1
            elseif model.trigger=="proc" and (model.ppm or 0)>0 then active=1-math.exp(-(model.ppm/60)*math.max(0,(buff.duration or 0)-(model.icd or 0)))
            elseif model.trigger=="use" and (buff.duration or 0)>math.max(model.cooldown or math.huge,model.group and (model.sharedCooldown or 0) or 0) then active=1 end
            -- Native character power already includes any currently active copy.
            active=active-(liveBuffs and liveBuffs[buff.spell] and 1 or 0)
            if model.kind=="damage" and buff.kind=="schoolDamage" and has(buff.mask,model.school) or buff.stat=="ITEM_MOD_SPELL_POWER_SHORT" or model.kind=="healing" and buff.stat=="ITEM_MOD_SPELL_HEALING_DONE_SHORT" then spell=spell+buff.amount*active end
            if buff.stat=="ITEM_MOD_ATTACK_POWER_SHORT" then attack=attack+buff.amount*active end
            if (model.apCoefficient or 0)~=0 and (buff.stat=="ITEM_MOD_STRENGTH_SHORT" or buff.stat=="ITEM_MOD_AGILITY_SHORT") then
                liveBuffs=liveBuffs or {};liveBuffs.attackConversions=liveBuffs.attackConversions or {}
                local key=buff.stat..":"..buff.amount;local value=liveBuffs.attackConversions[key]
                if value==nil then value=native(GetAttackPowerForStat,buff.stat=="ITEM_MOD_STRENGTH_SHORT" and 1 or 2,buff.amount);liveBuffs.attackConversions[key]=type(value)=="number" and value or false end
                if type(value)~="number" then return nil,nil,"Native temporary attribute conversion is unreadable" end
                attack=attack+value*active
            end
        end
    end
    return spell,attack
end
local function output(model,events,index,models,liveBuffs)
    local amount=model.amount;local spRate,apRate=0,0
    local terms=model.period and type(model.period)=="number" and model.period>0 and math.floor((model.duration or 0)/model.period+.00000001) or 1
    if (terms+(model.period and 1 or 0))*(#(models or {}))^2>4096 then return nil,"Correlation exceeds the bounded item-advice budget" end
    if (model.projectileSpeed or 0)>0 and ((model.spellCoefficient or 0)~=0 or (model.apCoefficient or 0)~=0) then
        for _,buff in ipairs(models or {}) do if buff.activation==model.activation and buff.trigger==model.trigger and (buff.kind=="stat" or buff.kind=="schoolDamage") and buff.trigger~="passive" then
            return nil,"Projectile/buff correlation needs the impact timing"
        end end
    end
    local launch=model.launchDelay or 0
    local ticks=1;local spellBuff,attackBuff,buffError=ownBuffPower(model,index,models,launch,liveBuffs)
    if buffError then return nil,buffError end
    if model.period then
        if type(model.period)~="number" or model.period<=0 then return nil,"Periodic timing is invalid" end
        ticks=math.floor((model.duration or 0)/model.period+.00000001)
        if model.trigger=="proc" and (model.icd or 0)<(model.duration or 0) then
            if (model.icd or 0)>0 then return nil,"Periodic refresh needs a non-overlap model" end
            local rate=model.ppm and model.ppm/60
            if not rate then return nil,"Periodic refresh rate is unavailable" end
            if ticks>256 then return nil,"Periodic refresh exceeds the bounded advice budget" end
            ticks=0
            for i=1,math.floor((model.duration or 0)/model.period+.00000001) do ticks=ticks+math.exp(-rate*i*model.period) end
        end
    end
    if model.period and ticks>0 then
        if ticks>256 then return nil,"Periodic correlation exceeds the bounded advice budget" end
        local sumSpell,sumAttack,weight=0,0,0
        local rate=model.trigger=="proc" and (model.ppm or 0)/60 or 0
        for i=1,math.floor((model.duration or 0)/model.period+.00000001) do
            local at=i*model.period;local chance=model.trigger=="proc" and (model.icd or 0)==0 and math.exp(-rate*at) or 1
            local sp,ap,why=ownBuffPower(model,index,models,launch+at,liveBuffs)
            if why then return nil,why end
            sumSpell=sumSpell+sp*chance;sumAttack=sumAttack+ap*chance;weight=weight+chance
        end
        if weight>0 then spellBuff=sumSpell/weight;attackBuff=sumAttack/weight end
    end
    if (model.spellCoefficient or 0)~=0 then
        local power
        if model.kind=="healing" then power=native(GetSpellBonusHealing)
        else for index,bit in ipairs({1,2,4,8,16,32,64}) do if model.school==bit then power=native(GetSpellBonusDamage,index);break end end end
        if type(power)~="number" then return nil,"Native spell scaling is unreadable" end
        amount=amount+(power+spellBuff)*model.spellCoefficient;spRate=model.spellCoefficient*events*ticks
    end
    if (model.apCoefficient or 0)~=0 then
        local base,positive,negative=native(UnitAttackPower,"player")
        if type(base)~="number" or type(positive)~="number" or type(negative)~="number" then return nil,"Native attack-power scaling is unreadable" end
        amount=amount+(base+positive+negative+attackBuff)*model.apCoefficient;apRate=model.apCoefficient*events*ticks
    end
    return amount*events*ticks,nil,{kind=model.kind,school=model.school,spell=spRate,attack=apRate}
end
function A.SharedClear(group,slot,model,id,removeOffhand)
    if not slot or not C_Item or type(C_Item.GetItemSpell)~="function" then return false end
    local revision=tostring(ns.State.inventoryRevision or 0)..":"..tostring(ns.State.itemRevision or 0)
    if A.useRevision~=revision then A.useRevision=revision;A.useCache={} end
    local key=table.concat({slot,group,id or 0,tostring(removeOffhand==true)},":")
    if A.useCache[key]~=nil then return A.useCache[key] end
    local data=snapshot();local actors,seen={},{}
    local function add(owner,entry)
        if not entry or #(entry.unknown or {})>0 or #(entry.models or {})>64 then return false end
        for _,effect in ipairs(entry.models or {}) do if effect.trigger=="use" and effect.group==group then
            local scaling=(effect.spellCoefficient or 0)~=0 or (effect.apCoefficient or 0)~=0
            local actorKey=owner..":"..tostring(effect.activation or effect.spell)
            local cooldown=math.max(effect.cooldown or 0,effect.sharedCooldown or 0)
            local lock=effect.sharedCooldown
            if cooldown<=0 or type(lock)~="number" or lock<=0 then return false end
            local previous=seen[actorKey]
            if previous and (previous.cooldown~=cooldown or previous.lock~=lock) then return false end
            if not previous then
                local actor={cooldown=cooldown,lock=lock,scaling=scaling};seen[actorKey]=actor;actors[#actors+1]=actor
                if #actors>2 then return false end
            elseif scaling then previous.scaling=true end
        end end
        return true
    end
    if not add(slot,data and data.items[id]) then return false end
    for otherSlot,item in pairs(ns.State.equipment) do if otherSlot~=slot and not (removeOffhand and otherSlot==17) and item.id then
        local name,spell=ns.API.Call("C_Item","GetItemSpell",item.link or item.id)
        if type(issecretvalue)=="function" and (issecretvalue(name) or issecretvalue(spell)) then return false,true end
        name,spell=ns.Safe(name),ns.Safe(spell)
        if name and not spell or ns.API.errors["C_Item.GetItemSpell"] then return false,true end
        if spell and not add(otherSlot,data and data.items[item.id]) then return false end
    end end
    local feasible=#actors==1
    if #actors==2 then
        local first,second=actors[1],actors[2]
        if first.scaling or second.scaling then return false end
        local x,y=math.floor(first.cooldown*1000+.5),math.floor(second.cooldown*1000+.5)
        for i=1,32 do if y==0 then break end;x,y=y,x%y end
        -- Two periodic uses can be phased without reducing either frequency
        -- when their lock windows fit between the common activation lattice.
        feasible=y==0 and x>=math.ceil((first.lock+second.lock)*1000-.00001)
    end
    A.useCache[key]=feasible;return feasible
end
function A.Effects(id,link,profile,slot)
    local revision=table.concat({ns.State.inventoryRevision or 0,ns.State.itemRevision or 0,ns.Talents.revision or 0},":")
    if A.effectRevision~=revision then A.effectRevision=revision;A.effectCache={};A.effectCount=0 end
    local effectKey=link..":"..tostring(slot or "")..":"..ns.Gear.ProfileKey(profile)..":"..(profile.gearSpec or "")
    local cached=A.effectCache[effectKey];if cached then return cached end
    local facts=ns.Gear.Facts(link)
    local values=ns.Safe(ns.API.Call("C_Item","GetItemStats",link))
    local result={schools={},stat=0,damage=0,healing=0,mana=0,stormstrike=0,unknown={},notes={},scaling={},pending=facts.pending}
    if type(values)~="table" then
        result.pending=true;result.unknown[1]="Native item stats are unreadable"
        return result
    end
    local weights=ns.Gear.Weights(profile);local data=snapshot();local entry=data and data.items[id]
    result.healingFocused=ns.Safe(values.ITEM_MOD_SPELL_HEALING_DONE_SHORT,0)>ns.Gear.PowerValue(values,"caster")
    local itemInfo=ns.API.Item(link);local removeOffhand=slot==16 and itemInfo and itemInfo.equip=="INVTYPE_2HWEAPON"
    local nativeSchool=false;local other={}
    local stormstrike,stormstrikeLine=stormstrikeBonus(id,facts)
    local stormstrikeEvidence=stormstrike and "native tooltip" or nil
    if not stormstrike and id==280604 and data and data.rageOfTheStormBonus and not facts.pending then
        stormstrike=data.rageOfTheStormBonus
        stormstrikeEvidence="Forever build "..data.build
    end
    result.stormstrike=profile.enhancement and stormstrike or 0
    result.stormstrikeEvidence=profile.enhancement and stormstrikeEvidence or nil
    for _,text in ipairs(facts.effects or {}) do
        -- Split bonuses explicitly distinguish the healing amount from the damage amount.
        local healing,damage=clean(text):lower():match("increases healing done by up to (%d+) and damage done by up to (%d+)")
        if healing then result.healingFocused=tonumber(healing)>tonumber(damage) end
        local mask,amount=schoolLine(text)
        if mask then
            nativeSchool=true
            for _,bit in ipairs(schoolBits) do if has(mask,bit) then result.schools[bit]=(result.schools[bit] or 0)+amount end end
        elseif text~=stormstrikeLine
            and not clean(text):lower():match("^%s*%(%d+%)%s*set:") and not clean(text):lower():match("^set:") and not represented(text,values) then other[#other+1]=text end
    end
    if facts.pending then result.unknown[#result.unknown+1]="Native effect details are loading" end
    -- Set membership and threshold changes are compared across equipped slots below.
    local models=entry and entry.models or {}
    if #models>64 then result.unknown[1]="Effect bundle exceeds the bounded advice budget";return result end
    if entry then
        for _,why in ipairs(entry.unknown or {}) do
            local spell=why:match("^Spell #(%d+) effect 6/aura %d+ needs a specific model$")
            local description=spell and ns.Safe(ns.API.Call("C_Spell","GetSpellDescription",tonumber(spell)))
            -- Numeric import omissions for ordinary passive stats are covered only
            -- by a full native description and matching native stat units.
            local covered=type(description)=="string" and represented("Equip: "..description,values)
            if not covered and not (stormstrike and spell=="1309422") then result.unknown[#result.unknown+1]=why end
        end
        if #result.unknown==0 and #other>0 and #models==0 then
            result.unknown[#result.unknown+1]="Live tooltip has an effect beyond the modeled stats"
        end
        if facts.useSpell and not (stormstrike and facts.useSpell==1309422) and #models>0 then
            local matched=false
            for _,model in ipairs(models) do
                if model.activation==facts.useSpell or model.spell==facts.useSpell then matched=true;break end
            end
            if not matched then result.unknown[#result.unknown+1]="Live item spell differs from the snapshot effects" end
        end
    elseif #other>0 or facts.useSpell and not (stormstrike and facts.useSpell==1309422) then
        result.unknown[#result.unknown+1]="No complete numeric effect model for this item on your Forever build"
    end
    if id==280604 and profile.enhancement and not stormstrike then
        result.unknown[#result.unknown+1]="The Stormstrike modifier could not be verified on this client"
    end
    local hasTemporaryStats,hasScaling=false,false
    for _,model in ipairs(models) do
        if (model.kind=="stat" or model.kind=="schoolDamage") and model.trigger~="passive" then hasTemporaryStats=true end
        if (model.spellCoefficient or 0)~=0 or (model.apCoefficient or 0)~=0 then hasScaling=true end
    end
    local liveBuffs={}
    if hasScaling then result.volatile=true end
    if hasTemporaryStats and hasScaling then
        result.volatile=true
        if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID)~="function" then
            result.unknown[#result.unknown+1]="Native temporary-buff state is unavailable"
        else for _,buff in ipairs(models) do if (buff.kind=="stat" or buff.kind=="schoolDamage") and buff.trigger~="passive" and buff.spell and liveBuffs[buff.spell]==nil then
            local aura=ns.API.Call("C_UnitAuras","GetPlayerAuraBySpellID",buff.spell)
            if type(issecretvalue)=="function" and issecretvalue(aura) or ns.API.errors["C_UnitAuras.GetPlayerAuraBySpellID"] then
                result.unknown[#result.unknown+1]="Native temporary-buff state is unreadable";result.pending=true
            else liveBuffs[buff.spell]=aura~=nil end
        end end end
        for _,outputModel in ipairs(models) do if (outputModel.spellCoefficient or 0)~=0 or (outputModel.apCoefficient or 0)~=0 then
            for _,buff in ipairs(models) do if (buff.kind=="stat" or buff.kind=="schoolDamage") and buff.trigger~="passive" and buff.activation~=outputModel.activation then
                result.unknown[#result.unknown+1]="Cross-activation buff correlation is not specified";break
            end end
        end end
    end
    for modelIndex,model in ipairs(models) do
        local active,events=1,0;local covered=true
        if (model.kind=="stat" or model.kind=="schoolDamage") and model.trigger~="passive" and (model.duration or 0)<=0 then
            covered=false;result.unknown[#result.unknown+1]="Temporary stat duration is not specified"
        end
        if model.trigger=="use" then
            local clear,waiting=true,false
            if model.group then clear,waiting=A.SharedClear(model.group,slot,model,id,removeOffhand) end
            if waiting then result.pending=true end
            if model.cooldown and model.cooldown>0 and clear then
                local cooldown=math.max(model.cooldown,model.group and (model.sharedCooldown or 0) or 0)
                active=math.min(1,(model.duration or 0)/cooldown);events=1/cooldown
            else covered=false;result.unknown[#result.unknown+1]="Shared on-use cooldown needs a loadout schedule" end
        elseif model.trigger=="proc" then
            -- Never invent a swing/cast/hit rate from specialization alone.
            local rate=model.ppm and model.ppm/60
            local compatible=model.event=="melee" and (profile.role=="melee" or profile.role=="tank") or model.event=="ranged" and (profile.role=="ranged" or profile.role=="caster" and slot==18) or model.event=="spell" and (profile.role=="caster" or profile.role=="healer")
            if model.rateCondition then
                covered=false;result.unknown[#result.unknown+1]=model.rateCondition
            elseif model.rateExcludeFeral and ns.State.class=="DRUID" and (profile.role=="melee" or profile.role=="tank") then
                covered=false;result.unknown[#result.unknown+1]="The published weapon-rate measurement excludes feral forms"
            elseif rate and rate>0 and compatible then
                local icd=model.icd or 0;events=rate/(1+rate*icd)
                active=buffUptime(rate,icd,model.duration or 0)
            elseif model.event=="melee" and (profile.role=="caster" or profile.role=="healer") then
                covered=false;result.notes[#result.notes+1]="Melee-only proc excluded from the casting/healing comparison"
            else covered=false;result.unknown[#result.unknown+1]="Proc rate needs eligible events for this build; no hit/cast cadence is invented" end
        end
        if model.kind=="schoolDamage" then
            if model.trigger=="passive" then
                if not nativeSchool then covered=false;result.unknown[#result.unknown+1]="School damage is not corroborated by the native item tooltip" end
            elseif covered then
                for _,bit in ipairs(schoolBits) do if has(model.mask,bit) then result.schools[bit]=(result.schools[bit] or 0)+model.amount*active end end
            end
        elseif model.kind=="stat" then
            if model.trigger=="passive" then
                if type(ns.Safe(values[model.stat]))~="number" or ns.Safe(values[model.stat])<model.amount then
                    covered=false;result.unknown[#result.unknown+1]="Passive stat is not corroborated by native item stats"
                end
            elseif covered then result.stat=result.stat+model.amount*active*(weights[model.stat] or 0) end
        elseif covered then
            if model.kind=="damage" or model.kind=="healing" or model.kind=="mana" then
                local value,why,scaling=output(model,events,modelIndex,models,liveBuffs)
                if value then result[model.kind]=result[model.kind]+value;result.scaling[#result.scaling+1]=scaling
                else covered=false;result.unknown[#result.unknown+1]=why;if why:find("unreadable",1,true) then result.pending=true end end
            else covered=false;result.unknown[#result.unknown+1]="Unsupported effect model" end
        end
        if model.rateConfidence then result.rateConfidence=result.rateConfidence=="observed" and "observed" or model.rateConfidence end
        if covered and model.trigger~="passive" then result.notes[#result.notes+1]=string.format("Spell #%d: sourced %s, expected sustained contribution",model.spell or 0,model.trigger) end
    end
    if not result.pending and not result.volatile then
        if A.effectCount>=96 then A.effectCache={};A.effectCount=0 end
        A.effectCount=A.effectCount+1;A.effectCache[effectKey]=result
    end
    return result
end
function A.SetDelta(info,slot,profile,offhand)
    local current=ns.State.equipment[slot];local oldSet=current and current.info and current.info.setID or 0;local newSet=info.setID or 0
    local result={points=0,schools={},unknown={}}
    if current and current.id and not current.info then result.unknown[1]="Equipped set metadata is loading";return result end
    local offSet=offhand and offhand.info and offhand.info.setID or 0
    if offhand and offhand.id and not offhand.info then result.unknown[1]="Off-hand set metadata is loading";return result end
    if oldSet==newSet and offSet==0 then return result end
    local counts={};local complete=true
    for _,item in pairs(ns.State.equipment) do if item.id then
        if not item.info then complete=false else local set=item.info.setID;if set and set~=0 then counts[set]=(counts[set] or 0)+1 end end
    end end
    if not complete then result.unknown[1]="Equipped set membership is loading";return result end
    local data=snapshot();local weights=ns.Gear.Weights(profile);local seen={}
    for _,set in ipairs({oldSet,newSet,offSet}) do if set~=0 and not seen[set] then
        seen[set]=true;local before=counts[set] or 0;local after=before+(set==newSet and 1 or 0)-(set==oldSet and 1 or 0)-(set==offSet and 1 or 0)
        local bonuses=data and data.sets[set]
        if not bonuses then result.unknown[#result.unknown+1]="Set thresholds are unavailable for this Forever build"
        else for _,bonus in ipairs(bonuses) do
            local change=(after>=bonus.threshold and 1 or 0)-(before>=bonus.threshold and 1 or 0)
            if change~=0 then
                for _,why in ipairs(bonus.unknown or {}) do result.unknown[#result.unknown+1]=why end
                for _,model in ipairs(bonus.models or {}) do
                    if model.trigger=="passive" and model.kind=="stat" then result.points=result.points+change*model.amount*(weights[model.stat] or 0)
                    elseif model.trigger=="passive" and model.kind=="schoolDamage" then for _,bit in ipairs(schoolBits) do if has(model.mask,bit) then result.schools[bit]=(result.schools[bit] or 0)+change*model.amount end end
                    else result.unknown[#result.unknown+1]="Set effect needs its trigger model" end
                end
            end
        end end
    end end
    return result
end
function A.Compare(id,link,wantedSlot,profile,preview)
    profile=profile or A.Profile()
    if not profile.valid or not ns.Gear.RoleKnown(profile) then
        return {kind="pending",text="Waiting for character information"}
    end
    local info=ns.API.Item(link or id);if not info then return {kind="pending",text="Loading item data"} end
    link=link or info.link
    if not link then return {kind="pending",text="Loading exact item variant"} end
    local removedOffhand=info.equip=="INVTYPE_2HWEAPON" and ns.State.equipment[17]
    if removedOffhand and removedOffhand.id then
        local stats=removedOffhand.link and ns.Safe(ns.API.Call("C_Item","GetItemStats",removedOffhand.link))
        if not removedOffhand.info or type(stats)~="table" then
            return {kind="pending",text="Loading off-hand comparison data"}
        end
    end
    local best,comparisonPending,slotRestriction
    local fitting=ns.Data.equipSlots[info.equip]
    local selectedSlot=wantedSlot or fitting and #fitting==1 and fitting[1]
    local checkSlot=preview and ns.Gear.SlotCheck or ns.Gear.EquipCheck
    local preferredArmor=ns.Gear.LighterArmorPreference(info,profile,preview)
    local equipped=selectedSlot and ns.State.equipment[selectedSlot]
    if equipped and equipped.id==id and equipped.link==link then
        return {kind="noUpgrade",text="This exact item variant is already equipped",delta=0,slot=selectedSlot,info=info}
    end
    for _,slot in ipairs(ns.Data.equipSlots[info.equip] or {}) do if not wantedSlot or wantedSlot==slot then
        local record={id=id,info=info,link=link}
        local canEquip,restriction=checkSlot(record,slot,preview)
        if canEquip==true then
            local proposed=A.Effects(id,link,profile,slot)
            local current=ns.State.equipment[slot]
            local currentLink=current and (current.link or current.info and current.info.link)
            local base=ns.Gear.Compare(record,slot,profile)
            if not base then comparisonPending=true end
            if base then
                local prior=current and current.id and currentLink and A.Effects(current.id,currentLink,profile,slot) or {schools={},stat=0,damage=0,healing=0,mana=0,unknown={},notes={},scaling={}}
                if removedOffhand and removedOffhand.id then
                    prior=ns.Copy(prior)
                    local lost=A.Effects(removedOffhand.id,removedOffhand.link,profile,17)
                    for _,key in ipairs({"stat","damage","healing","mana"}) do prior[key]=(prior[key] or 0)+(lost[key] or 0) end
                    for bit,value in pairs(lost.schools) do prior.schools[bit]=(prior.schools[bit] or 0)+value end
                    for _,why in ipairs(lost.unknown) do prior.unknown[#prior.unknown+1]="Off-hand: "..why end
                    prior.pending=prior.pending or lost.pending;prior.volatile=prior.volatile or lost.volatile
                    if lost.rateConfidence=="observed" then prior.rateConfidence="observed" end
                end
                local setChange=A.SetDelta(info,slot,profile,removedOffhand)
                local delta=base.delta+proposed.stat-prior.stat+setChange.points
                local currentInfo=current and (current.info or currentLink and ns.API.Item(currentLink))
                local basicPair=type(info.quality)=="number" and info.quality<=1
                    and (not (current and current.id) or currentInfo and type(currentInfo.quality)=="number" and currentInfo.quality<=1)
                local oldArmorAdjustment=0
                local starterArmorDelta
                if basicPair and info.classID==4 then
                    local new=ns.Gear.Facts(link)
                    local old=currentLink and ns.Gear.Facts(currentLink)
                    local gained,lost=new.armor,old and old.armor or not currentLink and 0
                    if type(gained)=="number" and type(lost)=="number" then
                        starterArmorDelta=gained-lost
                        local newStats=ns.API.Call("C_Item","GetItemStats",link)
                        local oldStats=currentLink and ns.API.Call("C_Item","GetItemStats",currentLink)
                        local newArmor=type(newStats)=="table" and ns.Safe(newStats.RESISTANCE0_NAME,0) or 0
                        local oldArmor=type(oldStats)=="table" and ns.Safe(oldStats.RESISTANCE0_NAME,0) or 0
                        local weight=ns.Gear.Weights(profile).RESISTANCE0_NAME or 0
                        oldArmorAdjustment=lost*(weight>0 and weight or .08)-oldArmor*weight
                        delta=delta+starterArmorDelta*(weight>0 and weight or .08)-(newArmor-oldArmor)*weight
                    end
                end
                local low,high=delta,delta;local schoolNotes={}
                local schoolUnknown=false
                if profile.role=="caster" and #profile.schools>0 then
                    low,high=math.huge,-math.huge
                    for _,bit in ipairs(profile.schools) do
                        local change=(proposed.schools[bit] or 0)-(prior.schools[bit] or 0)+(setChange.schools[bit] or 0)
                        local value=delta+change*(ns.Gear.Weights(profile).ITEM_MOD_SPELL_POWER_SHORT or 0)
                        low=math.min(low,value);high=math.max(high,value)
                        schoolNotes[#schoolNotes+1]=string.format("%s damage %+.0f",ns.Safe(ns.API.Call("C_Spell","GetSchoolString",bit),"School "..bit),change)
                    end
                elseif next(proposed.schools) or next(prior.schools) or next(setChange.schools) then
                    schoolUnknown=profile.role=="caster"
                end
                local unknown=#proposed.unknown+#prior.unknown+#setChange.unknown+(schoolUnknown and 1 or 0)
                local replacedBuffActive=false
                if #(proposed.scaling or {})>0 then
                    local data=snapshot();local inspected={}
                    for _,old in ipairs({current or {},removedOffhand or {}}) do if old.id and old.id~=id then
                        local source=data and data.items[old.id]
                        for _,buff in ipairs(source and source.models or {}) do if buff.trigger~="passive" and (buff.kind=="stat" or buff.kind=="schoolDamage") and buff.spell and not inspected[buff.spell] then
                            inspected[buff.spell]=true
                            if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID)~="function" then replacedBuffActive=true
                            else
                                local aura=ns.API.Call("C_UnitAuras","GetPlayerAuraBySpellID",buff.spell)
                                if type(issecretvalue)=="function" and issecretvalue(aura) or aura~=nil or ns.API.errors["C_UnitAuras.GetPlayerAuraBySpellID"] then replacedBuffActive=true end
                            end
                        end end
                    end end
                    if replacedBuffActive then unknown=unknown+1 end
                end
                local scaled={damage=0,healing=0,mana=0}
                local newStats=ns.API.Call("C_Item","GetItemStats",link) or {}
                local oldStats=currentLink and ns.API.Call("C_Item","GetItemStats",currentLink) or {}
                local spellDelta=ns.Gear.PowerValue(newStats,"caster")-ns.Gear.PowerValue(oldStats,"caster")
                local healDelta=ns.Gear.PowerValue(newStats,"healer")-ns.Gear.PowerValue(oldStats,"healer")
                if removedOffhand and removedOffhand.link then
                    local offStats=ns.API.Call("C_Item","GetItemStats",removedOffhand.link) or {}
                    spellDelta=spellDelta-ns.Gear.PowerValue(offStats,"caster")
                    healDelta=healDelta-ns.Gear.PowerValue(offStats,"healer")
                    oldStats=ns.Copy(oldStats);for key,value in pairs(offStats) do
                        value=ns.Safe(value);if type(value)=="number" then oldStats[key]=ns.Safe(oldStats[key],0)+value end
                    end
                end
                local apDelta=ns.Safe(newStats.ITEM_MOD_ATTACK_POWER_SHORT,0)-ns.Safe(oldStats.ITEM_MOD_ATTACK_POWER_SHORT,0)
                for index,key in ipairs({"ITEM_MOD_STRENGTH_SHORT","ITEM_MOD_AGILITY_SHORT"}) do
                    local after=native(GetAttackPowerForStat,index,ns.Safe(newStats[key],0))
                    local before=native(GetAttackPowerForStat,index,ns.Safe(oldStats[key],0))
                    if type(after)=="number" and type(before)=="number" then apDelta=apDelta+after-before end
                end
                for _,term in ipairs(proposed.scaling or {}) do
                    local power=spellDelta+(proposed.schools[term.school] or 0)-(prior.schools[term.school] or 0)
                    if term.kind=="healing" then power=healDelta end
                    scaled[term.kind]=scaled[term.kind]+power*term.spell+apDelta*term.attack
                end
                local dps=profile.role~="healer" and proposed.damage-prior.damage+scaled.damage or 0
                local healing=profile.role=="healer" and proposed.healing-prior.healing+scaled.healing or 0
                local mana=(profile.role=="caster" or profile.role=="healer") and proposed.mana-prior.mana+scaled.mana or 0
                local weaponUnknown=false;local comparableWeapon=false
                local weaponDelta,stormstrikeDelta=0,0
                local oldWeapon=0
                local enhancementWeaponDelta,offhandWeaponDPS
                local removesOffhandWeapon=removedOffhand and removedOffhand.info and removedOffhand.info.classID==2
                local weaponNote,skillNote
                local equalWeaponSkill=false
                local feralWeapon=ns.State.class=="DRUID" and slot==16 and (profile.role=="melee" or profile.role=="tank")
                local weaponInRole=slot==18 and profile.role=="ranged"
                    or (slot==16 or slot==17) and (profile.role=="melee" or profile.role=="tank")
                    or basicPair and (ns.State.level or 0)<10 and (slot==16 or slot==18)
                if info.classID==2 and weaponInRole then
                    local new=ns.Gear.Facts(link);local old=currentLink and ns.Gear.Facts(currentLink)
                    comparableWeapon=type(new.dps)=="number" and (not currentLink or old and type(old.dps)=="number")
                    local enhancementMain=profile.enhancement and slot==16
                    local known=profile.stormstrikeKnown
                    if old and type(old.dps)=="number" then
                        oldWeapon=old.dps
                        if enhancementMain and known and old.minimum and old.maximum then
                            oldWeapon=oldWeapon+(old.minimum+old.maximum)*(1+(prior.stormstrike or 0))/16
                        end
                    end
                    if not old then
                        if current and current.id then weaponUnknown=true
                        elseif type(new.dps)=="number" then weaponDelta=new.dps else weaponUnknown=true end
                        if enhancementMain and not weaponUnknown then
                            if known==true and new.minimum and new.maximum then
                                stormstrikeDelta=(new.minimum+new.maximum)/2*(1+proposed.stormstrike)
                                enhancementWeaponDelta=weaponDelta+stormstrikeDelta/8
                            elseif known~=false then weaponUnknown=true end
                        end
                    elseif feralWeapon and type(new.dps)=="number" and type(old.dps)=="number" then
                        weaponDelta=new.dps-old.dps
                    elseif enhancementMain and current.info and current.info.classID==2
                        and type(new.dps)=="number" and type(old.dps)=="number"
                        and new.minimum and new.maximum and old.minimum and old.maximum then
                        weaponDelta=new.dps-old.dps
                        if info.subID~=current.info.subID then
                            local nextSkill,currentSkill=weaponSkill(info.subID),weaponSkill(current.info.subID)
                            if nextSkill and currentSkill then
                                skillNote="Weapon skill "..nextSkill.." vs "..currentSkill.." equipped."
                                if nextSkill~=currentSkill then
                                    weaponUnknown=true
                                end
                            else
                                equalWeaponSkill=true;weaponUnknown=true
                            end
                        end
                        if known==true then
                            local after=(new.minimum+new.maximum)/2*(1+proposed.stormstrike)
                            local before=(old.minimum+old.maximum)/2*(1+(prior.stormstrike or 0))
                            stormstrikeDelta=after-before
                            -- Blizzard's November 10 Forever tuning. One base-damage
                            -- Stormstrike every eight seconds is a comparison scenario.
                            enhancementWeaponDelta=weaponDelta+stormstrikeDelta/8
                        elseif known==nil then weaponUnknown=true end
                    elseif current.info and info.subID==current.info.subID and type(new.dps)=="number" and type(old.dps)=="number" and new.speed==old.speed and type(new.speed)=="number"
                        and proposed.stormstrike==(prior.stormstrike or 0) then weaponDelta=new.dps-old.dps
                    else
                        weaponUnknown=true
                        if type(new.dps)=="number" and type(old.dps)=="number" then
                            weaponDelta=new.dps-old.dps
                        end
                        if new.minimum and new.maximum and old.minimum and old.maximum and new.speed and old.speed then
                            weaponNote=string.format("Average base hit %.1f vs %.1f equipped. Speed %.2f vs %.2f.",
                                (new.minimum+new.maximum)/2,(old.minimum+old.maximum)/2,new.speed,old.speed)
                        end
                    end
                    if removesOffhandWeapon then
                        weaponUnknown=true
                        offhandWeaponDPS=ns.Gear.Facts(removedOffhand.link).dps
                    end
                end
                if removesOffhandWeapon and type(offhandWeaponDPS)~="number" then comparableWeapon=false end
                if preview and comparableWeapon and weaponUnknown then equalWeaponSkill=true end
                if weaponUnknown then unknown=unknown+1 end
                local weights=ns.Defaults.simulation
                local weapon=enhancementWeaponDelta or weaponDelta
                if offhandWeaponDPS then weapon=weapon-offhandWeaponDPS end
                local score=(low+high)/2+weapon*weights.weaponWeight
                if profile.role=="healer" then
                    score=score+healing*weights.healingWeight
                else
                    score=score+dps*weights.damageWeight
                end
                if profile.role=="healer" or profile.role=="caster" then
                    score=score+5*mana*(ns.Gear.Weights(profile).ITEM_MOD_MANA_REGENERATION_SHORT or 0)
                end
                local healingGear=proposed.healingFocused and profile.role~="healer"
                local physicalOnlyForCaster=profile.role=="caster"
                    and (ns.Safe(newStats.ITEM_MOD_ATTACK_POWER_SHORT,0)>0 or ns.Safe(newStats.ITEM_MOD_RANGED_ATTACK_POWER_SHORT,0)>0)
                    and ns.Gear.PowerValue(newStats,"caster")<=0 and ns.Safe(newStats.ITEM_MOD_INTELLECT_SHORT,0)<=0
                    and ns.Safe(newStats.ITEM_MOD_HIT_SPELL_RATING_SHORT,0)<=0 and ns.Safe(newStats.ITEM_MOD_CRIT_SPELL_RATING_SHORT,0)<=0
                    and not next(proposed.schools) and proposed.damage<=0 and proposed.mana<=0
                local noHitScore=score-(base.hitDelta or 0)
                local schoolSpread=(high-low)/2
                local conservativeScore=math.min(score,noHitScore)-schoolSpread
                local optimisticScore=math.max(score,noHitScore)+schoolSpread
                local otherBuild=preferredArmor or healingGear or physicalOnlyForCaster
                local conditional=not otherBuild and conservativeScore<=.00001 and optimisticScore>.00001
                local schoolConditional=conditional and (
                    (score-schoolSpread<=.00001 and score+schoolSpread>.00001)
                    or (noHitScore-schoolSpread<=.00001 and noHitScore+schoolSpread>.00001))
                local hitConditional=conditional and (
                    ((score-schoolSpread>.00001)~=(noHitScore-schoolSpread>.00001))
                    or ((score+schoolSpread>.00001)~=(noHitScore+schoolSpread>.00001)))
                local kind=otherBuild and "noUpgrade" or conditional and "conditional" or conservativeScore>.00001 and "upgrade" or "noUpgrade"
                local text=(schoolConditional and "Damage-school-dependent comparison for "
                    or hitConditional and "Hit-dependent comparison for "
                    or kind=="upgrade" and "Upgrade for " or "No upgrade for ")..profile.name
                local reason=string.format("%s (%s). %+.1f to %+.1f build-weighted points. %s",profile.name,profile.role,low,high,table.concat(schoolNotes,", "))
                if starterArmorDelta and starterArmorDelta~=0 then reason=reason..string.format(" Starter armor %+.0f.",starterArmorDelta) end
                if weaponDelta~=0 then reason=reason..string.format(" Base weapon DPS %+.2f in the selected slot.",weaponDelta) end
                if feralWeapon and weaponDelta~=0 then reason=reason.." Shapeshifted attack speed follows the form." end
                if stormstrikeDelta~=0 then
                    reason=reason..string.format(" Stormstrike base weapon damage %+.1f per use, including the item modifier.",stormstrikeDelta)
                end
                if proposed.stormstrikeEvidence then
                    reason=reason..string.format(" Candidate's Stormstrike bonus: %g%% (%s).",100*proposed.stormstrike,proposed.stormstrikeEvidence)
                end
                if prior.stormstrikeEvidence then
                    reason=reason..string.format(" Equipped weapon's Stormstrike bonus: %g%% (%s).",100*prior.stormstrike,prior.stormstrikeEvidence)
                end
                if profile.stormstrikeKnown==false and (proposed.stormstrikeEvidence or prior.stormstrikeEvidence) then
                    reason=reason.." Stormstrike is not learned on this character. This verdict uses the abilities currently available."
                end
                if enhancementWeaponDelta then
                    local scope=removesOffhandWeapon and " Main hand only" or " Base weapon"
                    reason=reason..string.format("%s with one Stormstrike every 8 sec: %+.2f damage/s before other effects.",scope,enhancementWeaponDelta)
                    if not removesOffhandWeapon and weaponDelta<0 and stormstrikeDelta>0 then
                        reason=reason..string.format(" The base-weapon gain requires an average interval under %.1f sec between Stormstrikes.",stormstrikeDelta/-weaponDelta)
                    end
                end
                if equalWeaponSkill then reason=reason.." Assumes equal weapon skill." end
                if skillNote then reason=reason.." "..skillNote end
                if weaponNote then reason=reason.." "..weaponNote end
                if removedOffhand and removedOffhand.id then
                    reason=reason.." Includes off-hand weighted stats, modeled effects and set loss."
                end
                if type(offhandWeaponDPS)=="number" then
                    reason=reason..string.format(" Subtracts %.2f base DPS for the displaced off-hand weapon.",offhandWeaponDPS)
                end
                if setChange.points~=0 then reason=reason..string.format(" Set threshold change: %+.1f points.",setChange.points) end
                if proposed.rateConfidence or prior.rateConfidence then reason=reason.." Proc PPM: post-launch Forever log evidence ("..((proposed.rateConfidence=="observed" or prior.rateConfidence=="observed") and "observed" or "measured")..")." end
                if proposed.stat~=prior.stat then reason=reason..string.format(" Expected proc/on-use stat contribution: %+.1f points.",proposed.stat-prior.stat) end
                if dps~=0 or healing~=0 or mana~=0 then reason=reason..string.format(" Expected sustained effects: %+.2f damage/s, %+.2f healing/s, %+.2f mana/s.",dps,healing,mana) end
                local warnings={}
                if replacedBuffActive then warnings[#warnings+1]="A temporary equipped-item buff affects native power" end
                for _,why in ipairs(setChange.unknown) do warnings[#warnings+1]=why end
                if weaponUnknown then warnings[#warnings+1]="Weapon interactions are estimated from available weapon data" end
                if schoolUnknown then warnings[#warnings+1]="Relevant damage schools are unavailable for this build" end
                for _,why in ipairs(proposed.unknown) do warnings[#warnings+1]=why end
                for _,why in ipairs(prior.unknown) do warnings[#warnings+1]="Equipped: "..why end
                if unknown>0 then
                    local shown={};for i=1,math.min(3,#warnings) do shown[#shown+1]=warnings[i] end
                    reason=reason.." "..table.concat(shown,"; ")..(#warnings>3 and "; additional effect details unresolved" or "")
                end
                reason=reason..string.format(" Decision score: %+.2f. The score uses build-weighted stats and modeled effects.",score)
                if schoolSpread>0 then
                    reason=reason..string.format(" Across relevant damage schools and hit assumptions: %+.2f to %+.2f points.",conservativeScore,optimisticScore)
                end
                if (base.hitDelta or 0)~=0 then
                    reason=reason..string.format(" With no value for the hit change: %+.2f points. Actual hit value depends on your target and remaining miss chance.",noHitScore)
                end
                if healingGear then reason=reason.." This item's healing bonus exceeds its spell damage bonus. Upgrade advice is reserved for healer builds." end
                if physicalOnlyForCaster then reason=reason.." Physical attack power without spell damage or caster stats. Review under other builds." end
                if preferredArmor then reason=reason.." This armor is below your build's "..preferredArmor.." preference." end
                if profile.fallback then reason=reason.." Used the class or leading-tree default profile." end
                if enhancementWeaponDelta then reason=reason.." The Stormstrike comparison uses base weapon damage." end
                local result={kind=kind,text=text,reason=reason,retry=replacedBuffActive or proposed.pending or prior.pending or proposed.volatile or prior.volatile,delta=score,weaponDelta=weaponDelta,effectDamageDelta=dps,slot=slot,info=info,
                    statDelta=base.delta,hitConditional=hitConditional,schoolConditional=schoolConditional,
                    hitDelta=base.hitDelta,noHitScore=noHitScore,conservativeScore=conservativeScore,optimisticScore=optimisticScore,
                    effectsUnresolved=unknown>0,effectsPending=proposed.pending or prior.pending,
                    weaponEstimateOnly=preview and comparableWeapon and weaponUnknown and unknown==1
                        and not (profile.enhancement and profile.stormstrikeKnown==nil),
                    comparisonLimit=warnings[1],profileFallback=profile.fallback,physicalOnlyForCaster=physicalOnlyForCaster,
                    healingGearForNonHealer=healingGear,preferredArmor=preferredArmor,
                    specName=profile.name,equalWeaponSkill=equalWeaponSkill,
                    stormstrikeDelta=stormstrikeDelta,enhancementWeaponDelta=enhancementWeaponDelta,
                    removesOffhandWeapon=removesOffhandWeapon}
                -- Relative to the displaced slot(s), including the lost off-hand.
                -- Set thresholds remain marginal changes in the numerator.
                local baseline=base.baseline+oldArmorAdjustment+prior.stat+(oldWeapon+(offhandWeaponDPS or 0))*weights.weaponWeight
                if profile.role=="healer" then baseline=baseline+prior.healing*weights.healingWeight
                else baseline=baseline+prior.damage*weights.damageWeight end
                if profile.role=="caster" or profile.role=="healer" then
                    baseline=baseline+5*prior.mana*(ns.Gear.Weights(profile).ITEM_MOD_MANA_REGENERATION_SHORT or 0)
                end
                if profile.role=="caster" and #profile.schools>0 then
                    local schoolPower=0
                    for _,bit in ipairs(profile.schools) do schoolPower=math.max(schoolPower,prior.schools[bit] or 0) end
                    baseline=baseline+schoolPower*(ns.Gear.Weights(profile).ITEM_MOD_SPELL_POWER_SHORT or 0)
                end
                if currentLink and baseline>0 and not base.loadout and not result.effectsPending
                    and not result.effectsUnresolved and not result.retry
                    and not otherBuild and not conditional and not replacedBuffActive then
                    local change=(kind=="upgrade" or conservativeScore>0) and conservativeScore or optimisticScore
                    local pct=100*change/baseline
                    if math.abs(pct)<math.huge then
                        result.percent=math.abs(change)<=.00001 and "0.0%" or math.abs(pct)<.05 and (pct>0 and "+<0.1%" or "-<0.1%") or string.format("%+.1f%%",pct)
                        result.reason=result.reason..string.format(" Estimated slot change %s (%+.2f / %.2f weighted points, conservative bound).",result.percent,change,baseline)
                    end
                end
                if not best or conservativeScore>best.conservativeScore
                    or conservativeScore==best.conservativeScore and score>best.delta then best=result end
            end
        elseif canEquip==nil then comparisonPending=true
        else slotRestriction=slotRestriction or restriction end
    end end
    if best and comparisonPending and not wantedSlot and #fitting>1 then
        -- Choosing a weaker ring or trinket requires both baselines. A
        -- specific slot can still be inspected while the other one loads.
        return {kind="pending",text="Waiting for both equipped slots",retry=true}
    end
    if best then
        best.preview=preview==true
        if best.kind=="upgrade" and not ns.Forever.Upgrade(best) then
            best.kind="estimate"
            best.text=(preview and "Future estimate" or best.profileFallback and "Fallback profile estimate" or "Incomplete estimate")
                .." - higher modeled score for "..(best.specName or "selected profile")
        end
        return best
    end
    if comparisonPending then return {kind="pending",text="Waiting for readable item and equipped stats"} end
    return {kind="unusable",text=slotRestriction or "Cannot equip in this slot"}
end

ns.Listen("SETTINGS_CHANGED",function() A.effectRevision=nil;A.profileKey=nil end)
