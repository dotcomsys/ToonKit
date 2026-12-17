local addonName, ns = ...
-- Forever 16001. The unit API exposes membership only. Objective states are
-- native tooltip text or short-lived, explicitly opted-in party reports.
local P={}
ns.PartyQuests=P
local prefix="TKQuest187"
local request,sequence,lastSend,answers=nil,0,-10,{}
local function valid(id)
    return type(id)=="number" and id>0 and id<=2147483647 and id==math.floor(id)
end
local function readable(s)
    s=ns.Safe(s)
    if type(s)=="string" and s~="" then return s end
end
local function grouped()
    return type(IsInGroup)=="function" and ns.Safe(IsInGroup())==true and
        not (IsInRaid and ns.Safe(IsInRaid())~=false)
end
local function roster()
    local rows={}
    if not grouped() then return rows end
    for i=1,4 do
        local token="party"..i
        if UnitExists and ns.Safe(UnitExists(token))==true then
            local name,realm
            if UnitFullName then name,realm=UnitFullName(token) end
            name=readable(name) or (UnitName and readable(UnitName(token)))
            realm=readable(realm)
            if name then
                rows[#rows+1]={token=token,name=name,full=realm and name.."-"..realm or name,
                    connected=UnitIsConnected and ns.Safe(UnitIsConnected(token)),
                    guid=UnitGUID and readable(UnitGUID(token))}
            end
        end
    end
    return rows
end
local function enabled()
    return ns.db and ns.db.settings and ns.db.settings.partyQuestSync==true and grouped()
        and C_ChatInfo and C_ChatInfo.SendAddonMessage and not (InCombatLockdown and InCombatLockdown())
end
local function reset()
    request,lastSend,answers=nil,-10,{}
    P.status=nil
end
local function notify()
    if C_Timer then ns.After("partyQuestHover",function() ns.Emit("PARTY_QUEST_CHANGED") end,.15) end
end
ns.On("GROUP_ROSTER_UPDATE",function() reset();notify() end)
ns.On("PLAYER_ENTERING_WORLD",reset)
ns.On("QUEST_LOG_UPDATE",function() notify() end)
ns.Listen("SETTINGS_CHANGED",function(key) if not key or key=="partyQuestSync" then reset();notify() end end)
ns.On("PLAYER_LOGIN",function()
    ns.API.Call("C_ChatInfo","RegisterAddonMessagePrefix",prefix)
end)
local function ask(id,rows)
    if not enabled() or #rows==0 then return end
    local now=GetTime()
    if not request or request.id~=id or now-request.time>=5 then
        if now-lastSend<.5 then return end
        sequence=sequence%999999+1
        request={id=id,time=now,seq=sequence,byGUID={}}
        lastSend=now
        ns.API.Call("C_ChatInfo","SendAddonMessage",prefix,"Q:"..id..":"..sequence,"PARTY")
    end
    if request and request.id==id then return request.byGUID end
end
local function quest(method,id)
    return ns.Safe((ns.API.Call("C_QuestLog",method,id)))
end
local function snapshot(id)
    local active=quest("IsOnQuest",id)
    if active==false then
        local done=quest("IsQuestFlaggedCompleted",id)
        return done==true and "D" or "N"
    end
    if active~=true then return end
    local state=quest("ReadyForTurnIn",id)==true and "R" or quest("IsComplete",id)==true and "C" or "A"
    local goals=quest("GetQuestObjectives",id)
    if type(goals)=="table" then
        for i=1,math.min(8,#goals) do
            local goal=ns.Safe(goals[i])
            if type(goal)=="table" then
                local a,b=ns.Safe(goal.numFulfilled),ns.Safe(goal.numRequired)
                if ns.Safe(goal.finished)==true then state=state..","..i.."=done"
                elseif valid(b) and (a==0 or valid(a)) and a<=b then
                    state=state..","..i.."="..a.."/"..b
                end
            end
        end
    end
    return state
end
local states={A="On quest",N="Not on quest",D="Completed",C="Objectives complete",R="Ready to turn in"}
local function decode(payload)
    local code,tail=payload:match("^([ANDCR])(.*)$")
    if not code or (code=="N" or code=="D") and tail~="" then return end
    local labels={states[code]}
    local last=0
    while tail~="" do
        local position,value,rest=tail:match("^,([1-8])=([^,]+)(.*)$")
        local i=tonumber(position)
        if not i or i<=last then return end
        if value~="done" then
            local n,total=value:match("^(%d+)/(%d+)$")
            if not n or not valid(tonumber(total)) or tonumber(n)>tonumber(total) then return end
        end
        labels[#labels+1]="#"..i.." "..value
        last,tail=i,rest
    end
    return table.concat(labels,"  ")
end
ns.On("CHAT_MSG_ADDON",function(tag,message,channel,sender)
    if ns.Safe(tag)~=prefix or ns.Safe(channel)~="PARTY" or not enabled() then return end
    message,sender=readable(message),readable(sender)
    if not message or #message>240 or not sender then return end
    local who
    for _,unit in ipairs(roster()) do
        if unit.full==sender or unit.name==sender then
            if who then return end
            who=unit
        end
    end
    if not who or not who.guid or who.connected~=true then return end
    local kind,id,seq,body=message:match("^([QP]):(%d+):(%d+)(.*)$")
    id,seq=tonumber(id),tonumber(seq)
    if not valid(id) or not valid(seq) or seq>999999 then return end
    local now=GetTime()
    if kind=="Q" and body=="" then
        if answers[who.guid] and now-answers[who.guid]<.5 then return end
        answers[who.guid]=now
        local state=snapshot(id)
        if state then ns.API.Call("C_ChatInfo","SendAddonMessage",prefix,"P:"..id..":"..seq..":"..state,"PARTY") end
    elseif kind=="P" and request and request.id==id and seq==request.seq and now-request.time<5 then
        local detail=decode(body:match("^:(.+)$") or "")
        if detail and request.byGUID[who.guid]~=detail then
            request.byGUID[who.guid]=detail
            notify()
        end
    end
end)

local function plain(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("^%s+",""):gsub("%s+$",""))
end
local function membership(id,unit,reports)
    if not unit then return "Progress unavailable" end
    if unit.connected==false then return "Offline" end
    local report=unit.guid and reports and reports[unit.guid]
    if report then return report end
    local active=ns.Safe((ns.API.Call("C_QuestLog","IsUnitOnQuest",unit.token,id)))
    if active==true then return "On quest" end
    if active==false and unit.connected==true then return "Not on quest" end
    return "Progress unavailable"
end
-- A reply can arrive after Blizzard has displayed the log or map tooltip.
-- Update only our own right-hand fields while the original owner, text,
-- left label and roster identity are intact. Never replay a native handler.
local pending
-- Never match a shared short name to an arbitrary realm. Preserve separate
-- native objective rows for one member, ignoring identical repeats.
local function progress(id,rows,append)
    local lookup,results,seen={},{},{}
    local function alias(name,unit)
        if lookup[name]==nil then lookup[name]=unit
        elseif lookup[name]~=unit then lookup[name]=false end
    end
    for _,unit in ipairs(rows) do alias(unit.full,unit);alias(unit.name,unit) end
    local data=ns.Safe((ns.API.Call("C_TooltipInfo","GetQuestPartyProgress",id,true,true)))
    local lines=type(data)=="table" and ns.Safe(data.lines)
    if type(lines)~="table" then return results end
    for _,line in ipairs(lines) do
        if type(ns.Safe(line))=="table" then
            local left,right=readable(line.leftText),readable(line.rightText)
            local unit=left and lookup[plain(left)]
            local slot
            if unit and unit.guid and right and plain(right)~="" then
                local key=unit.guid.."\031"..plain(right)
                if not seen[key] then
                    seen[key]=true
                    local values=results[unit.guid] or {}
                    results[unit.guid]=values
                    slot=#values+1;values[slot]=right
                end
            end
            if append then append(left,right,slot and unit,slot) end
        end
    end
    return results,#lines
end
local function refresh()
    local state=pending
    if not state then return end
    local tip=state.tip
    if not tip:IsShown() or not tip:IsOwned(state.owner) then pending=nil;return end
    local rows,units=roster(),{}
    for _,unit in ipairs(rows) do if unit.guid then units[unit.guid]=unit end end
    local reports=ask(state.id,rows)
    local native=#rows>0 and progress(state.id,rows) or {}
    local edited=false
    for _,row in ipairs(state.fields) do
        if readable(row.left:GetText())==row.name and readable(row.right:GetText())==row.last
            and _G[row.region]==row.right and tip:NumLines()>=row.index then
            local unit=units[row.guid]
            local values=unit and unit.connected~=false and native[row.guid]
            local status=values and values[row.slot or 1]
            if row.peer or not row.slot and reports and reports[row.guid] then status=nil end
            status=status or membership(state.id,unit,reports)
            if status~=row.last then
                row.right:SetText(status);row.last=status;edited=true
            end
        end
    end
    if edited then tip:Show() end
    if #rows==0 then pending=nil
    elseif enabled() and C_Timer then ns.After("nativeQuestExpiry",refresh,5.1) end
end
ns.Listen("PARTY_QUEST_CHANGED",refresh)
function P.Append(tooltip,id,owner)
    id=ns.Safe(id)
    if not valid(id) or not tooltip or not IsInGroup or ns.Safe(IsInGroup())~=true then return end
    local seen,covered,added={},{},false
    if pending and pending.tip==tooltip and (pending.owner~=owner or pending.id~=id) then pending=nil end
    local title="Party quest progress"
    local name=tooltip.GetName and readable(tooltip:GetName())
    local function read(side,i)
        local region=name and _G[name.."Text"..side..i]
        return region and region.GetText and readable(region:GetText()) or ""
    end
    local rows=roster()
    local function pair(left,right,scan)
        if not left or left=="" then return end
        local l,r=plain(left),plain(right or "")
        local key=l.."\031"..r
        if seen[key] then return end
        seen[key]=true
        if not scan then
            if not added and not seen[title.."\031"] then tooltip:AddLine(title,1,.82,.42);seen[title.."\031"]=true end
            added=true
            if r~="" then tooltip:AddDoubleLine(left,right,1,.9,.66,.82,.93,1)
            else tooltip:AddLine(left,.9,.9,.85,true) end
        end
        if r~="" then covered[l]=true end
    end
    if name and tooltip.NumLines then
        for i=1,ns.Safe(tooltip:NumLines(),0) do pair(read("Left",i),read("Right",i),true) end
    end
    local fields={}
    local function owned(left,right,unit,slot,peer)
        local before=owner and name and unit and unit.guid and tooltip.NumLines and ns.Safe(tooltip:NumLines())
        pair(left,right)
        if before and tooltip.IsShown and tooltip.IsOwned then
            local i=ns.Safe(tooltip:NumLines(),0)
            local region=name.."TextRight"..i
            local l,r=_G[name.."TextLeft"..i],_G[region]
            if i>before and l and r and r.SetText then
                fields[#fields+1]={guid=unit.guid,name=left,left=l,right=r,last=right,slot=slot,peer=peer,region=region,index=i}
            end
        end
    end
    local _,lineCount=progress(id,rows,owned)
    local reports=ask(id,rows)
    P.status={id=id,units=#rows,native=lineCount,peer=reports~=nil}
    local short={}
    for _,unit in ipairs(rows) do short[unit.name]=(short[unit.name] or 0)+1 end
    for _,unit in ipairs(rows) do
        local report=unit.guid and reports and reports[unit.guid]
        if report or not covered[unit.full] and not (short[unit.name]==1 and covered[unit.name]) then
            local state=membership(id,unit,reports)
            owned(unit.full,state,unit,nil,report~=nil)
        end
    end
    if #fields>0 then
        if tooltip.HookScript and not tooltip.tkPartyHook then
            tooltip.tkPartyHook=true
            tooltip:HookScript("OnTooltipCleared",function(self)
                if pending and pending.tip==self then pending=nil end
            end)
        end
        pending={id=id,owner=owner,tip=tooltip,fields=fields}
        if enabled() and C_Timer then ns.After("nativeQuestExpiry",refresh,5.1) end
    end
    if #rows==0 and not lineCount and grouped() and not seen[title.."\031"] then
        pair("Party","Progress unavailable")
    end
    return added
end
