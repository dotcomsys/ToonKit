local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local A,H=assert(ns.ActiveTotems),ns.TotemHUD
local hidden={}
function issecretvalue(v) return v==hidden end
local function forbidden() error("active strip must be read-only") end
DestroyTotem,TargetTotem,CastSpellByID,methods.SetAttribute=forbidden,forbidden,forbidden,forbidden
function methods:EnableMouse(v) self.mouse=v end
function methods:SetMouseMotionEnabled(v) self.motion=v end
function methods:SetTexture(id) assert(id~=hidden);self.texture=id end
function methods:Clear() self.timer=nil;self.span=nil end
function methods:SetCooldownFromDurationObject(timer,clear)
    assert(clear and timer~=hidden);self.timer=timer
end
function methods:SetCooldown(start,duration,rate)
    assert(start~=hidden and duration~=hidden and rate~=hidden)
    self.span={start,duration,rate}
end
local hud=CreateFrame("Frame",nil,UIParent)
hud:SetSize(222,67)
H.frame,H.live=hud,true
ns.TotemGuide.frame=CreateFrame("Frame",nil,UIParent)
local layouts,changes,reads,tickers=0,0,0,0
ns.TotemBadges.Draw=function(panel)
    assert(panel==ns.TotemGuide.frame);layouts=layouts+1
end
ns.TotemCast={UpdateActive=function() changes=changes+1 end}
local function event(which)
    for _,fn in ipairs(ns.events[which] or {}) do
        if debug.getinfo(fn,"S").source:find("ActiveTotems.lua",1,true) then fn(hidden) end
    end
end
local t
function C_Timer.NewTicker(delay,fn)
    assert(delay>=.25 and not (t and not t.cancelled))
    t={run=fn,Cancel=function(self) self.cancelled=true end}
    tickers=tickers+1
    return t
end
-- A disabled or unavailable totem API must not leave an empty row.
ns.State.class="MAGE";A.Show(hud)
ns.State.class="SHAMAN";A.Show(hud)
assert(A.offset==0 and not A.frame and not A.Matches(8075) and not t)
local slots,left,timers={},{},{}
function GetTotemInfo(slot)
    reads=reads+1
    if slots[slot]=="unavailable" then error("slot unavailable") end
    return unpack(slots[slot] or {false})
end
function GetTotemTimeLeft(slot) return left[slot] end
function GetTotemDuration(slot) return timers[slot] end
C_Spell={
    GetSpellTexture=function(id) return 90000+id end,
    GetSpellName=function(id) return ({[8512]="Totem du vent",[8170]=hidden})[id] end,
    GetSpellInfo=function(id) if id==5394 then return {name="Source de soins"} end end,
}
slots[2]={true,"Earth",10,120,718,1,8160}
slots[1]={true,"Fire",10,60,882,1,3599}
slots[3]={true,"Source de soins",10,120,542,1,0}
slots[4]={true,"Totem du vent",10,120,420,1,0}
left[1],left[2],left[3],left[4]=3.1,91.2,hidden,60
timers[2]={}
timers[3]={GetRemainingDuration=forbidden}
event("PLAYER_TOTEM_UPDATE")
local f=assert(A.frame)
local cells=f.cells
local hovered
GameTooltip={SetOwner=function() end,SetText=function(_,text) hovered=text end,AddLine=function() end,Show=function() end,Hide=function() end}
cells[3]:Fire("OnEnter")
assert(cells[3].motion and hovered=="Source de soins")
assert(f:IsShown() and f:GetParent()==hud and f:GetWidth()==222 and f:GetHeight()<=36)
assert(hud:GetHeight()==67 and f.points.TOP[3]=="BOTTOM" and A.offset==f:GetHeight()-f.points.TOP[5])
assert(layouts==1 and changes==1 and tickers==1 and not f.mouse)
assert(cells[2].points.LEFT[4]<cells[1].points.LEFT[4] and cells[2].label:GetText()=="Earth")
assert(cells[2].art.texture==718 and cells[2].time:GetText()=="92s" and cells[2].cooldown.timer==timers[2])
assert(cells[1].art.texture==882 and cells[1].time:GetText()=="4s" and cells[1].cooldown.span[2]==60)
assert(cells[3].time:GetText()=="?" and cells[3].cooldown.timer==timers[3])
assert(A.Matches(8160) and A.Matches(8075) and A.Matches(8512) and A.Matches(5394))
assert(not A.Matches(8170) and not A.Matches(8143) and not A.Matches(hidden) and not A.Matches(0))
for _,b in pairs(cells) do assert(not b.mouse and not b.cooldown.mouse and not b:GetScript("OnClick")) end
local before=reads
A.Show(hud);left[1]=2;t.run()
assert(reads==before and changes==1 and layouts==1 and cells[1].time:GetText()=="2s")
-- A replacement clears the old sweep. Private and broken slots are isolated.
slots[2]={true,"Tremor",12,30,0,1,8143}
slots[1]={hidden,"Fire",10,60,882,1,3599}
slots[3]={true,hidden,hidden,hidden,hidden,hidden,hidden}
slots[4]="unavailable"
timers[2]=nil
event("PLAYER_TOTEM_UPDATE")
assert(not A.Matches(8160) and A.Matches(8143) and not A.Matches(3599))
cells[2]:Fire("OnEnter")
assert(hovered=="Tremor" and not cells[3].motion)
assert(cells[2].art.texture==98143 and not cells[2].cooldown.timer and cells[2].cooldown.span[1]==12)
assert(not cells[1].art:IsShown() and not cells[3].art:IsShown() and not cells[4].art:IsShown())
assert(changes==2 and layouts==1 and tickers==1)
left[2]=0;t.run()
assert(not A.Matches(8143) and not f:IsShown() and t.cancelled and A.offset==0)
assert(layouts==2 and changes==3)
-- Use the duration object when numeric time is unavailable. No secret math.
slots={[2]={true,"Tremor",hidden,hidden,810,hidden,8143}}
left={}
timers[2]={GetRemainingDuration=function() return 8.6 end}
event("PLAYER_TOTEM_UPDATE")
assert(A.frame==f and cells[2].time:GetText()=="9s" and f:IsShown())
timers[2].GetRemainingDuration=function() return hidden end
t.run();assert(cells[2].time:GetText()=="?")
timers[2]=hidden
event("PLAYER_REGEN_DISABLED")
assert(not cells[2].cooldown:IsShown() and A.Matches(8143))
-- Test the plain real-time fallback and reject an empty zero-duration slot.
function GetTime() return 72 end
slots[2]={true,"Tremor",60,30,810,1,8143}
slots[4]={true,"Empty",0,0,123,1,8512}
event("PLAYER_REGEN_ENABLED")
assert(cells[2].time:GetText()=="18s" and not A.Matches(8512))
A.Hide()
assert(not f:IsShown() and t.cancelled and A.offset==0 and not A.Matches(8143))
before=reads
event("PLAYER_TOTEM_UPDATE");t.run()
H.positioning=true;A.Show(hud)
assert(not f:IsShown() and reads==before)
H.positioning=false;A.Show(hud)
assert(f:IsShown() and A.Matches(8143))
event("PLAYER_LEAVING_WORLD")
assert(not f:IsShown() and t.cancelled and not A.Matches(8143))
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Active Shaman elements, ranks, native sweeps, timers, replacements, privacy and exit passed")
