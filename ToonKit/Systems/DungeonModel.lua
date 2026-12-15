local addonName, ns = ...
local R={}
ns.DungeonModel=R
function R.Current()
    local client=ns.API.Client()
    return client.supported and tonumber(client.build)==ns.Data.surveyBuild
end
function R.Picture()
    if type(UnitPosition)~="function" or not ns.Data.pictureProjection then return end
    local ok,north,west,z,instance=pcall(UnitPosition,"player")
    if not ok then return end
    north,west,instance=ns.Safe(north),ns.Safe(west),ns.Safe(instance)
    if type(north)~="number" or type(west)~="number" or not instance or (north==0 and west==0) then return end
    local floors=ns.Data.dungeonMinimapFloors[instance]
    if not floors then return end
    local room=type(GetSubZoneText)=="function" and ns.Safe(GetSubZoneText())
    local best,x,y,score,tie
    for _,id in ipairs(floors) do
        local f=ns.Data.pictureProjection[id]
        if f then
            local u=f[1]*north+f[2]*west+f[3]
            local v=f[4]*north+f[5]*west+f[6]
            if u>=0 and u<=1 and v>=0 and v<=1 then
                local rank=#floors==1 and 1 or 0
                for _,p in ipairs(ns.Data.floorDetails[id] or {}) do
                    if p.room and room==p.room and p.w and p.h then
                        local dx,dy=(u-p.x)*1002,(v-p.y)*668
                        local c,s=math.cos(p.angle),math.sin(p.angle)
                        if math.abs(dx*c+dy*s)<=p.w/2 and math.abs(dy*c-dx*s)<=p.h/2 then rank=2;break end
                    end
                end
                local measured=R.LocalZ(id,ns.Safe(z))
                if measured and #floors>1 then
                    local _,mesh,_,paths=ns.Forever.Floor(id)
                    local surface=R.Height(paths,{x=u,y=v},mesh,measured)
                    if surface and math.abs(surface-measured)<2*ns.Data.architecture[id].scale then rank=rank+3 end
                end
                if not score or rank>score then best,x,y,score,tie=id,u,v,rank,false
                elseif rank==score then tie=true end
            end
        end
    end
    if best and score>0 and not tie then return "client:"..best,x,y,best,ns.Safe(z) end
end
ns.DungeonCrossings.picture=function()
    local _,x,y,floor=R.Picture()
    return floor,x,y
end
-- Replace only the surveyed main visit. Leave side trips, progress
-- boundaries and repeated-floor identities intact.
local function installTrace(path,samples)
    path.entry={x=path[1],y=path[2]}
    path.exit={x=path[#path-1],y=path[#path]}
    for i=#path,1,-1 do path[i]=nil end
    path.heights={};path.breaks={}
    for i=1,#samples,4 do
        local j=#path+1
        path[j],path[j+1]=samples[i],samples[i+1]
        path.heights[j]=samples[i+2]
        if j>1 and samples[i+3]==1 then path.breaks[j]=true end
    end
end
for floor,samples in pairs(ns.Data.floorSurveys) do
    for _,path in ipairs(ns.Data.dungeonFloorRoutes[floor] or {}) do
        if path.route and not path.side then
            installTrace(path,samples)
            ns.Data.floorSurveys[floor]=true
            break
        end
    end
end
-- Several runs can share both an entrance and the same progress range.
-- Consume the native surveys once, in the source's authored run order.
for floor,surveys in pairs(ns.Data.nativeSurveys) do
    local cursor=1
    for _,path in ipairs(ns.Data.dungeonFloorRoutes[floor] or {}) do
        local row=surveys[cursor]
        if path.route and not path.side and row then
            cursor=cursor+1
            if path.first==row.first and path.last==row.last and path[1]==row.startX and path[2]==row.startY
                and #row.points>=8 then installTrace(path,row.points) end
        end
    end
end
ns.Data.nativeSurveys=nil
R.alternatives={}
for floor,legs in pairs(ns.Data.surveyLegs or {}) do
    local paths=ns.Data.dungeonFloorRoutes[floor] or {}
    local journal=ns.Data.editorial.encounters[legs[1].instance]
    local revised={}
    for _,path in ipairs(paths) do
        if path.route==legs[1].route and not path.side and not R.alternatives[floor] then
            R.alternatives[floor]=path
            for n,row in ipairs(legs) do
                if journal and journal.order[n]~=row.encounter then
                    ns.Forever.Conflict("Encounter sequence",floor,journal.order[n],row.encounter)
                end
                local leg={instance=row.instance,route=row.route,leg=n,visit=row.visit,encounter=row.encounter,
                    variant=path.variant,first=path.first,last=path.last,doors=row.markers}
                installTrace(leg,row.points)
                leg.entry,leg.exit=nil,nil
                revised[#revised+1]=leg
            end
        else revised[#revised+1]=path end
    end
    ns.Data.dungeonFloorRoutes[floor]=revised
end
ns.Data.surveyLegs=nil
local instances={}
local function register(floor,id)
    if instances[floor] and instances[floor]~=id then instances[floor]=0
    else instances[floor]=id end
end
for _,entry in ipairs(ns.Data.nativeJournalMaps or {}) do
    for _,floor in ipairs(entry.floors or {}) do register(floor,entry.instanceID) end
end
for id,floors in pairs(ns.Data.dungeonMinimapFloors or {}) do
    for _,floor in ipairs(floors) do register(floor,id) end
end
for floor,paths in pairs(ns.Data.dungeonFloorRoutes) do
    for visit,path in ipairs(paths) do
        path.visit=path.visit or visit
        path.floor=floor
        if not path.instance and instances[floor]~=0 then path.instance=instances[floor] end
        if path.breaks then ns.DungeonCrossings.Index(floor,path) end
    end
end
-- Lazily index projected bounding boxes only for viewed floors. Project
-- each hit back into the two local axes before accepting a surface.
local function cellHits(mesh,x,y)
    local grid=mesh.byTile
    if not grid then
        grid={}
        local ax,ay,bx,by=unpack(mesh.axes)
        local cells=mesh.cells
        local left,right=math.min(0,ax)+math.min(0,bx),math.max(0,ax)+math.max(0,bx)
        local top,bottom=math.min(0,ay)+math.min(0,by),math.max(0,ay)+math.max(0,by)
        for i=1,#cells,6 do
            local u,v=cells[i],cells[i+1]
            for a=math.floor((u+left)*32),math.floor((u+right)*32) do
                for b=math.floor((v+top)*32),math.floor((v+bottom)*32) do
                    local key=128*a+b
                    local bin=grid[key] or {}
                    grid[key]=bin;bin[#bin+1]=i
                end
            end
        end
        mesh.byTile=grid
    end
    return grid[128*math.floor(x*32)+math.floor(y*32)]
end
function R.Height(paths,pin,mesh,measured)
    if pin.z~=nil then return pin.z end
    local limit,height,ambiguous=12*12,nil,false
    for _,path in ipairs(paths or {}) do
        if path.heights and not (path.leg and pin.encounter and path.encounter~=pin.encounter) then
            for i=1,#path-1,2 do
                if path.heights[i] and (not path.breaks or not path.breaks[i] and not path.breaks[i+2]) then
                    local dist=((pin.x-path[i])*1002)^2+((pin.y-path[i+1])*668)^2
                    if dist<144 and height and math.abs(height-path.heights[i])>4 and math.abs(dist-limit)<9 then ambiguous=true end
                    if dist<limit then
                        if dist<limit-9 then ambiguous=false end
                        height=path.heights[i];limit=dist
                    end
                end
            end
        end
    end
    if mesh then
        local ax,ay,bx,by=unpack(mesh.axes)
        local det=ax*by-ay*bx
        local cells=mesh.cells
        local match,delta=nil,math.huge
        for _,i in ipairs(cellHits(mesh,pin.x,pin.y) or {}) do
            local dx,dy=pin.x-cells[i],pin.y-cells[i+1]
            local u,v=(dx*by-dy*bx)/det,(dy*ax-dx*ay)/det
            if u>=0 and u<=1 and v>=0 and v<=1 then
                local z=((1-u)*cells[i+2]+u*cells[i+3])*(1-v)+((1-u)*cells[i+4]+u*cells[i+5])*v
                if not measured and match and math.abs(z-match)>1 and (ambiguous or not height or not pin.encounter) then return nil end
                local target=measured or height
                local diff=target and math.abs(target-z) or 0
                if diff<delta then match,delta=z,diff end
            end
        end
        if match then return match end
    end
    if not ambiguous then return height end
end

function R.LocalZ(floor,z)
    local arch=ns.Data.architecture and ns.Data.architecture[floor]
    if arch and type(z)=="number" and R.Current() then
        return (z-arch.base)*arch.scale
    end
end
function R.Pin(pins,id)
    for _,p in ipairs(pins or {}) do if p.encounter==id then return p end end
end
local deferred={}
ns.On("PLAYER_LEAVING_WORLD",function() deferred={} end)
function R.Defer(id) deferred[id]=not deferred[id] end
function R.State(id)
    local function read(name) return ns.Safe(ns.API.Call("C_QuestLog",name,id)) end
    if ns.State.sessionTurnIns and ns.State.sessionTurnIns[id] or read("IsQuestFlaggedCompleted")==true then return "done" end
    local on=read("IsOnQuest")
    if on==true or ns.Journey.OnQuest(id) then
        if ns.Journey.ReadyToTurnIn(id) then return deferred[id] and "deferred" or "return" end
        return "active"
    end
    if deferred[id] then return "skipped" end
    if on~=false or read("IsQuestFlaggedCompleted")~=false then return "unknown" end
    local meta=ns.Forever.Quest(id)
    if not meta then return "unknown" end
    if ns.Forever.PickupRestriction(id) or ns.Journey.MissingPrerequisites({quest=id})[1] then return "blocked" end
    return "pickup"
end
function R.Instruction(path)
    local rule=path and ns.Data.routeInstructions[path.encounter]
    if not rule then return end
    local state=rule.quest and R.State(rule.quest)
    return (state and rule[state] or rule.text),state
end
function R.Cleared(d,id)
    local kills=d and ns.Journal.VisitKills(d)
    if not kills then return false end
    if kills[id] then return true end
    for _,boss in ipairs(d.encounters or {}) do
        if boss.id==id or boss.eventID==id then
            local mechanic=ns.Journal.Mechanics(d,boss)
            return kills[boss.eventID] or mechanic and kills[mechanic.encounterID] or kills[boss.name]
        end
    end
    return false
end
-- The voluntary hand-in retraces only as far as the attendant's room.
-- Reversing a trace also reverses which destination owns a gap.
function R.Directed(path)
    if not path or not path.doors then return path end
    local _,state=R.Instruction(path)
    if state~="return" then return path end
    if path.backtrack then return path.backtrack end
    local endpoint
    for i,tag in pairs(path.doors) do if tag=="questRoom" then endpoint=i end end
    if not endpoint then return path end
    local reversed={route=path.route,encounter=path.encounter,leg=path.leg,heights={},breaks={},doors={},returning=true}
    for i=#path-1,endpoint,-2 do
        local j=#reversed+1
        reversed[j],reversed[j+1],reversed.heights[j]=path[i],path[i+1],path.heights[i]
        reversed.breaks[j]=path.breaks[i+2]
        reversed.doors[j]=path.doors[i]
    end
    path.backtrack=reversed
    return reversed
end
function R.Steps(paths)
    local rows={}
    for _,path in ipairs(paths or {}) do
        if path.leg then rows[path.leg]=R.Instruction(path) end
    end
    return rows
end

-- Local eight-yard sections, not claims about named floors. Use the same
-- vertical scale as the measured floor, rising from the lowest sample.
function R.Bands(floor,mesh)
    local arch=ns.Data.architecture[floor]
    if not mesh or not arch or arch.scale<=0 then return end
    if arch.bands then return arch.bands end
    local rows={{value=1,label="All heights"}}
    local bins={}
    local span=8*arch.scale
    for i=3,#mesh.cells,6 do
        for j=i,i+3 do bins[math.floor(mesh.cells[j]/span+.5)]=true end
    end
    local list={}
    for key in pairs(bins) do list[#list+1]=key end
    table.sort(list)
    for i,key in ipairs(list) do
        rows[i+1]={value=i+1,label="Slice "..i.." / "..#list,lo=(key-.5)*span,hi=(key+.5)*span}
    end
    arch.bands=rows
    return rows
end
-- Project measured wall strips and portal frames into either the
-- journal camera or the small range-limited gameplay overlay.
function R.Edges(layer,floor,project,limit,near,band)
    local data=ns.Data.architecture and ns.Data.architecture[floor]
    local edges=data and data.edges or {}
    local lines=layer.archLines or {}
    layer.archLines=lines
    local used=0
    local function line(x,y,u,v,portal,width)
        used=used+1
        local l=lines[used] or layer:CreateLine(nil,"OVERLAY")
        lines[used]=l
        l:SetStartPoint("TOPLEFT",layer,x,-y);l:SetEndPoint("TOPLEFT",layer,u,-v)
        l:SetThickness(width or 1)
        if portal then l:SetColorTexture(1,.68,.23,.94) else l:SetColorTexture(.58,.81,.97,.67) end
        l:Show()
    end
    if limit>0 and layer.CreateLine then
        for i=1,#edges,7 do
            local x,y,u,v,z,high,id=unpack(edges,i,i+6)
            if band then z,high=math.max(z,band.lo),math.min(high,band.hi) end
            if high>=z and (not near or near(x,y,u,v,z,high)) then
                local a,b=project(x,y,z)
                local c,d=project(u,v,z)
                local portal=id>=0
                if near then line(a,b,c,d,portal,portal and 2 or 1)
                elseif (c-a)^2+(d-b)^2>5 then
                    local h=math.min(high,z+6*data.scale)
                    local e,f=project(x,y,h)
                    local g,j=project(u,v,h)
                    if not portal then line(a,b,c,d,false) end
                    line(e,f,g,j,portal,portal and 2 or 1)
                    line(a,b,e,f,portal);line(c,d,g,j,portal)
                end
                if used>=limit then break end
            end
        end
    end
    for i=used+1,#lines do lines[i]:Hide() end
end
function R.Player()
    local _,x,y,floor,z=R.Picture()
    if not floor then
        floor,x,y=ns.API.Position()
        if type(UnitPosition)=="function" then
            local ok,_,_,height=pcall(UnitPosition,"player")
            if ok then z=ns.Safe(height) end
        end
    end
    if not floor or not ns.Forever.Point(floor,x,y) then return end
    return floor,x,y,R.LocalZ(floor,z)
end
-- Follow a selected surveyed visit only when the player is on it.
-- A gap, ambiguous overlap or missing elevation cancels the bearing.
local function withObserved(path,part)
    if not path.crossingKeys or not next(path.crossingKeys) or not ns.char or not ns.char.floorWalks then return path,part end
    local cache=path.personal
    if not cache or cache.revision~=ns.DungeonCrossings.revision then
        cache={heights={},breaks={},indices={},revision=ns.DungeonCrossings.revision}
        local i=1
        while i<#path do
            local walk=ns.DungeonCrossings.Trace(path,i)
            if walk then
                local last=i
                while path.breaks[last+2] do last=last+2 end
                for j=1,#walk,3 do
                    local k=#cache+1
                    cache[k],cache[k+1],cache.heights[k]=walk[j],walk[j+1],walk[j+2]
                    if j==1 then cache.breaks[k]=true end
                end
                for j=i,last,2 do cache.indices[j]=#cache-1 end
                -- Stop at the actual last recorded sample. Never draw a
                -- connector from there to the surveyed destination.
                i=last
            end
            local k=#cache+1
            cache.indices[i]=k
            cache[k],cache[k+1],cache.heights[k]=path[i],path[i+1],path.heights[i]
            cache.breaks[k]=path.breaks[i]
            i=i+2
        end
        path.personal=cache
    end
    if part then return cache,{first=cache.indices[part.first],last=cache.indices[part.last]} end
    return cache
end
function R.Next(floor,x,y,z,path,part,d)
    if not z or not path or not path.heights or not path.breaks or not R.Current() then return end
    local rule=ns.Data.routeInstructions[path.encounter]
    if path.instance and type(UnitPosition)=="function" then
        local ok,_,_,_,instance=pcall(UnitPosition,"player")
        if not ok or ns.Safe(instance)~=path.instance then return end
    end
    if rule and rule.requires and not R.Cleared(d,rule.requires) then return end
    path=R.Directed(path)
    if path.returning then part=nil else path,part=withObserved(path,part) end
    local arch=ns.Data.architecture[floor]
    if not arch or not arch.scale or arch.scale<=0 then return end
    local unit=arch.scale
    local nearest,score,ambiguous=nil,64*unit*unit,false
    for i=part and part.first+2 or 3,part and part.last or #path-1,2 do
        if not path.breaks[i] then
            local a,b=(path[i-2]-x)*1002,(path[i-1]-y)*668
            local dx,dy=(path[i]-path[i-2])*1002,(path[i+1]-path[i-1])*668
            local k=math.max(0,math.min(1,-(a*dx+b*dy)/math.max(.000001,dx*dx+dy*dy)))
            local dz=z-path.heights[i-2]*(1-k)-path.heights[i]*k
            local cost=(a+dx*k)^2+(b+dy*k)^2+dz*dz
            if math.abs(dz)<2.5*unit then
                if nearest and math.abs(nearest-i)>6 and math.abs(cost-score)<unit*unit then ambiguous=true end
                if cost<score then
                    if score-cost>=unit*unit then ambiguous=false end
                    score,nearest=cost,i
                end
            end
        end
    end
    if not nearest or ambiguous then return end
    -- Do not snap across a close gap just because the far side is
    -- geometrically near. Stay silent until the player reaches that side.
    for i=part and part.first+2 or 3,nearest,2 do
        if path.breaks[i] then
            local dx,dy,dz=(x-path[i])*1002,(y-path[i+1])*668,z-path.heights[i]
            local a,b,c=(path[i-2]-path[i])*1002,(path[i-1]-path[i+1])*668,path.heights[i-2]-path.heights[i]
            local span=a*a+b*b+c*c
            local k=span>0 and (dx*a+dy*b+dz*c)/span or 0
            if k>0 and k<=1 and (dx*dx+dy*dy+dz*dz)>unit*unit
                and (dx-a*k)^2+(dy-b*k)^2+(dz-c*k)^2<4*unit*unit then return end
        end
    end
    while ((path[nearest]-x)*1002)^2+((path[nearest+1]-y)*668)^2<4*unit*unit do
        nearest=nearest+2
        if part and nearest>part.last or not path[nearest] or path.breaks[nearest] then return end
    end
    return path[nearest],path[nearest+1],path.heights[nearest],path.returning
end

function R.Following()
    local v=ns.DungeonView
    return v and v.followPath and ns.db and ns.db.settings.modules.dungeons~=false and R.Current() and ns.db.settings.guideArrow and ns.char and not ns.char.customWaypoint
        and type(IsInInstance)=="function" and ns.Safe(IsInInstance())==true
end
function R.Bearing()
    local view=ns.DungeonView
    local floor,x,y,z=R.Player()
    if not floor or view.followFloor~=floor then return false end
    local u,v,h,returning=R.Next(floor,x,y,z,view.followPath,view.followPart,view.followDungeon)
    if not u then return false end
    local scale=ns.Data.architecture[floor].scale
    local dx,dy=(u-x)*1002,(v-y)*668
    local angle=math.atan2(-dx,-dy)+math.rad(ns.Data.floorNorth[floor] or 0)
    local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing())
    if type(facing)~="number" then return false end
    local rise=(h-z)/scale
    local kind=math.abs(rise)<1 and "Next turn" or rise>0 and "Climb" or "Descend"
    return angle-facing,kind.." - "..math.floor(math.sqrt(dx*dx+dy*dy)/scale+.5).." yd",
        returning and "Return to the attendant's room" or "Surveyed dungeon path"
end
