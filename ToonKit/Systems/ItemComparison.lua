local addonName, ns = ...
local I={};ns.ItemComparison=I
function I.Badge(texture,kind)
    texture:SetVertexColor(1,1,1)
    texture:SetTexCoord(0,1,0,1)
    if kind=="upgrade" then
        if ns.API.Call("C_Texture","GetAtlasInfo","bags-greenarrow") then
            texture:SetAtlas("bags-greenarrow",false)
        else
            texture:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Up")
            texture:SetVertexColor(.35,1,.4)
        end
    elseif kind=="noUpgrade" then
        texture:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
        texture:SetVertexColor(1,.38,.32)
    else
        texture:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    end
    texture:Show()
end
function I.Profile()
    -- Quest rewards, bag advice and the equipment journal must agree. An
    -- explicit build is character-local and must survive an unreadable tree.
    return ns.SpecItemAdvice.ProfileForSpec(ns.char and ns.char.equipmentSpec)
end
function I.Compare(id,link,wantedSlot,profile,preview)
    local info=ns.Forever.Item(link or id)
    if not info then return {kind="pending",text="Loading item data"} end
    local slots=ns.Data.equipSlots[info.equip]
    if not slots then return end
    if preview then return ns.SpecItemAdvice.Compare(id,link,wantedSlot,profile or I.Profile(),true) end
    if type(info.required)=="number" and info.required>(ns.State.level or 0) then
        return {kind="unusable",text="Requires level "..info.required}
    end
    local eligible,eligibility=ns.Forever.Equip(id,info)
    if eligible~=true then return {kind=eligible==false and "unusable" or "pending",text=eligible==false and "Cannot equip now" or "Item usability unknown",reason=eligibility} end
    return ns.SpecItemAdvice.Compare(id,link,wantedSlot,profile or I.Profile())
end

-- Tooltips and visible item badges cache exact variants
-- within the current character/build/item revisions, including manual settings.
function I.Cached(id,link,slot,profile,preview)
    if not id or not ns.char then return end
    local revision=table.concat({ns.State.inventoryRevision or 0,ns.State.itemRevision or 0,ns.State.revision or 0,ns.State.skillRevision or 0,ns.Talents.revision or 0,ns.State.spec or "",ns.char.playstyle or "",ns.State.level or 0,ns.Rules.Cap()},":")
    if I.cacheRevision~=revision then I.cache={};I.cacheRevision=revision end
    profile=profile or I.Profile()
    I.cache=I.cache or {};local key=table.concat({tostring(link or id),tostring(slot or ""),ns.Gear.ProfileKey(profile),
        profile.gearSpec or "",profile.name or "",tostring(profile.fallback),tostring(profile.stormstrikeKnown),
        ns.API.itemVersions[id] or 0,preview and "preview" or "current"},":")
    if I.cache[key] then return I.cache[key] end
    local advice=I.Compare(id,link,slot,profile,preview)
    if advice and advice.kind~="pending" and not advice.retry then I.cache[key]=advice end
    return advice
end
function I.StatusText(advice,upgrade)
    if not advice then return end
    local prefix=advice.percent and (advice.percent.." slot score - ") or ""
    if advice.kind=="estimate" then return prefix..advice.text end
    local estimated=advice.effectsUnresolved or advice.profileFallback
    if upgrade then
        local label=estimated and "Estimated upgrade" or "Upgrade"
        if advice.specName then label=label.." for "..advice.specName end
        return prefix..(advice.equalWeaponSkill and label.." at equal weapon skill" or label)
    end
    if advice.kind=="noUpgrade" then
        if advice.physicalOnlyForCaster then return "Physical attack gear for a spell damage build" end
        if advice.preferredArmor then return "Downgrade for "..advice.specName.." · Prefer "..advice.preferredArmor end
        if advice.healingGearForNonHealer then return "Healing-focused item for a non-healing build" end
        if advice.effectsPending then return "Waiting for item effect data" end
        if advice.effectsUnresolved and not advice.weaponEstimateOnly then return "Comparison incomplete: item effects or stats unresolved" end
        if type(advice.delta)~="number" or not advice.specName then return advice.text end
        local bestScore=advice.optimisticScore or math.max(advice.delta,advice.noHitScore or advice.delta)
        local worstScore=advice.conservativeScore or math.min(advice.delta,advice.noHitScore or advice.delta)
        local label
        if bestScore<-.00001 then
            label=(estimated and "Estimated downgrade for " or "Downgrade for ")..advice.specName
        elseif worstScore<-.00001 then
            label=estimated and "Estimated to tie at best with equipped gear" or "At best a tie with equipped gear"
        else
            label=estimated and "Estimated tie with equipped gear" or "Tie with equipped gear"
        end
        return prefix..(advice.equalWeaponSkill and label.." at equal weapon skill" or label)
    end
    return advice.text
end
function I.ItemDecision(id,link,info,slot,profile)
    if not info then return "Loading item data" end
    if not ns.Data.equipSlots[info.equip] then return end
    local advice=I.Cached(id,link or info.link,slot,profile)
    return I.StatusText(advice,advice and advice.kind=="upgrade"),advice
end
function I.GearDecision(item,info,slot,profile)
    if not info or not ns.Data.equipSlots[info.equip] then
        return I.ItemDecision(item.id,item.link,info,slot,profile)
    end
    if not ns.Gear.SourceConditions(item) or not ns.Gear.ItemClassRaceAllowed(item.id) then
        return "Restricted for this class or race"
    end
    if info.requiredUnknown or type(info.required)~="number" then
        return "Level requirement unknown",{kind="pending",text="Level requirement unknown"}
    end
    local access=ns.Forever.Acquisition(item)
    if not access.reachable and (item.sourceKnown~=nil or item.sourceKind or item.quest or item.referenceOnly) then
        -- A source gate belongs to this acquisition, never to the cached
        -- exact-link comparison shared with bags and native reward choices.
        local advice=I.Cached(item.id,item.link or info.link,slot,profile,true)
        return I.StatusText(advice,false) or "Check source",advice,item.accessReason or access.reason
    end
    local level=ns.State.level or 0
    local trainer=ns.Gear.EquipmentProficiency(info)
    local futureLevel=info.required>level
    if trainer==false then
        if futureLevel then return "Proficiency unavailable for your class and race" end
        return I.ItemDecision(item.id,item.link,info,slot,profile)
    end
    local training=trainer and trainer.trainable and not trainer.learned
        and (futureLevel or ns.Forever.Equip(item.id,info)~=true)
    local dualWieldLevel=ns.Gear.DualWieldTraining(info,slot)
    if not futureLevel and not training and not dualWieldLevel then return I.ItemDecision(item.id,item.link,info,slot,profile) end
    local requirements={}
    if futureLevel then requirements[#requirements+1]="Requires level "..info.required end
    if training then
        requirements[#requirements+1]="Requires "..trainer.name.." proficiency"..(trainer.minimum>level
            and (" (level "..trainer.minimum..")") or "")
    end
    if dualWieldLevel then requirements[#requirements+1]="Requires dual wield (level "..dualWieldLevel..")" end
    local advice=I.Cached(item.id,item.link or info.link,slot,profile,true)
    return I.StatusText(advice,advice and advice.kind=="upgrade"),advice,table.concat(requirements," · ")
end
function I.VendorValue(info,quantity)
    local price=info and ns.Safe(info.sellPrice)
    if not info or info.sellPriceKnown~=true or type(price)~="number" or price<0 or price>1000000000000
        or price~=math.floor(price) or type(quantity)~="number" or quantity<1 or quantity>1000000
        or quantity~=math.floor(quantity) or price*quantity>9007199254740991 then return end
    return price*quantity
end

-- This is an alternative way to acquire a copy, never evidence of a drop,
-- availability, proficiency or a reason to increase the item's rank.
function I.AuctionCandidate(item)
    local bind=Enum and Enum.ItemBind and Enum.ItemBind.OnEquip
    local info=item and item.info
    if bind==nil or not info or info.bind~=bind or not ns.Data.equipSlots[info.equip]
        or item.bound or item.auctionable==false then return false end
    if item.source=="In your bags" or item.bag~=nil then
        if not item.boundKnown or item.bound~=false then return false end
    end
    local link=ns.Safe(item.link or info.link)
    return type(link)=="string" and tonumber(link:match("|Hitem:(%d+)[:|]"))==item.id and ns.API.Client().supported
end
function I.AuctionCost(item)
    if not I.AuctionCandidate(item) then return end
    local market=ns.Market
    local link=item.link or item.info.link
    -- The equipment slot is NOT the bag slot. Use the original location
    -- only for carried items so suffix keys can be checked by the client.
    local sample=market.BagPrice({id=item.id,link=link,bag=item.bag,slot=item.bagSlot})
    if not sample or not sample.exact or sample.commodity or not ns.Forever.BuildMatches(sample)
        or not market.Key(sample.key) or sample.key.itemID~=item.id then
        return nil,"No exact buyout recorded"
    end
    if not sample.complete or sample.browse then return nil,"Incomplete search" end
    local age,recent=market.Age(sample.time)
    if not recent then return nil,"Refresh stale prices" end
    local cost,problem,units=market.PurchaseCost(sample.key,link,1)
    if not cost or problem or not units then return nil,problem or "No exact buyout recorded" end
    return cost,nil,units,age
end
function I.AppendStatus(tooltip,advice,upgrade)
    local text=I.StatusText(advice,upgrade)
    if not text then return end
    tooltip:AddLine(text,upgrade and .3 or .9,upgrade and 1 or .85,upgrade and .3 or .65,true)
    if ns.TooltipDetails() and advice.enhancementWeaponDelta and advice.enhancementWeaponDelta~=0 then
        local scope=advice.removesOffhandWeapon and "Main hand only" or "Base weapon damage"
        tooltip:AddLine(string.format("%s with Stormstrike every 8 sec: %+.2f/s",scope,advice.enhancementWeaponDelta),.8,.8,.7,true)
    end
end
function I.Append(tooltip,id,link)
    if not tooltip or not ns.char or ns.db.settings.gearItemAdvice==false or ns.db.settings.modules.gear==false then return end
    local info=ns.Forever.Item(link or id)
    if not info or not ns.Data.equipSlots[info.equip] then return end
    local key=link or id
    if tooltip.tkBuildComparison==key then return end
    if ns.QuestRewards and ns.QuestRewards.TooltipOwner(tooltip) then return end
    local advice=I.Cached(id,link)
    if not advice then return end
    tooltip.tkBuildComparison=key
    I.AppendStatus(tooltip,advice,advice.kind=="upgrade")
    if advice.percent and ns.TooltipDetails() then
        local profile=I.Profile()
        tooltip:AddLine((profile.name or profile.gearSpec or "Current build").." - weighted stats vs equipped slot. Not DPS.",.82,.82,.73,true)
    end
    if advice.reason and type(IsShiftKeyDown)=="function" and IsShiftKeyDown() then
        tooltip:AddLine(advice.reason,.8,.8,.7,true)
    end
end
ns.Listen("SETTINGS_CHANGED",function() I.cache=nil;I.cacheRevision=nil end)
ns.Listen("EQUIPMENT_WEIGHTS_CHANGED",function() I.cache=nil;I.cacheRevision=nil end)
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipCleared",function(self) self.tkBuildComparison=nil end)
end
