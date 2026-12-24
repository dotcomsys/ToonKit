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
-- Survey-DungeonFloors.py --verify-links rechecks the shared terrain
-- edges against the 71427 client's triangles. The original integer grid
-- omitted chunk seams. These are point indices, never extra coordinates.
-- Invalidate the entire visit if even one point changes on regeneration.
local seams={
    {floor=233,visit=1,route=43,instance=309,check=1604436152,joins={61,286,297,421,466,504,535,600,633,668,698,885,934,1118,1130,1167,1232,1267,1304,1429,1461,1486,1542,1577,1613,1651,1713,1758}},
    {floor=233,visit=2,route=43,instance=309,check=1614392184,joins={61,286,297,421,464,501,532,595,628,664,748,930,942,979,1038,1073,1110,1265,1299,1337,1402,1447}},
    {floor=247,visit=1,route=26,instance=509,check=1298678859,joins={8,97,147,288,444,587,701,1113,1171,1222,1332,1378,1505,1542}},
    {floor=247,visit=2,route=26,instance=509,check=1781892421,joins={8,97,147,288,444,587,944}},
    {floor=320,visit=1,route=38,instance=531,check=374485387,joins={78}},
    {floor=320,visit=2,route=38,instance=531,check=374485387,joins={78}},
}
-- Short bends use progress along the original step, lateral yards and
-- rise above the endpoint slope. Both halves pass the same corridor test.
local bends={
    [233]={
        {{349,.25,-1,.375},{828,.5,-.5,.375},{1004,.75,-1,1},{1690,.5,0,-.625}},
        {{349,.25,-1,.375},{816,.75,-1,1},{1001,.5,0,-.875},{1378,.5,0,-.625}},
    },
    [247]={
        {{183,.5,4,.375},{1297,.5,0,-.75}},
        {{183,.5,4,.375}},
    },
}
R.verifiedJoins=0
local function addBends(path,turns,scale)
    if not turns then return end
    path.turns={}
    for n=#turns,1,-1 do
        local point,t,side,rise=unpack(turns[n])
        local i=point*2-1
        local dx,dy=(path[i]-path[i-2])*1002,(path[i+1]-path[i-1])*668
        local k=side*scale/math.sqrt(dx*dx+dy*dy)
        for j=#path-1,i,-2 do
            path[j+2],path[j+3],path.heights[j+2]=path[j],path[j+1],path.heights[j]
            path.turns[j+2],path.breaks[j+2]=path.turns[j],path.breaks[j]
        end
        path[i]=path[i-2]+(t*dx+k*dy)/1002
        path[i+1]=path[i-1]+(t*dy-k*dx)/668
        path.heights[i]=path.heights[i-2]*(1-t)+path.heights[i+2]*t+rise*scale
        path.breaks[i],path.breaks[i+2],path.turns[i]=nil,nil,true
    end
    R.verifiedJoins=R.verifiedJoins+#turns
end
local function joinTerrain(path,floor,visit,points)
    if ns.Data.surveyBuild~=71427 then return end
    for _,row in ipairs(seams) do
        if row.floor==floor and row.visit==visit and row.route==path.route
            and (path.instance==nil or path.instance==row.instance)
            and (ns.Data.dungeonMinimapFloors[row.instance] or {})[1] then
            if not R.Current() then return end
            local mapped=false
            for _,id in ipairs(ns.Data.dungeonMinimapFloors[row.instance]) do
                if id==floor then mapped=true;break end
            end
            if not mapped then return end
            local check=#points
            for _,value in ipairs(points) do
                check=(check*131+math.floor(value*100000+.5))%2147483647
            end
            if check~=row.check then return end
            for _,point in ipairs(row.joins) do
                if not path.breaks[point*2-1] then return end
            end
            local turns=bends[floor] and bends[floor][visit]
            local arch=ns.Data.architecture[floor]
            if not arch or not arch.scale or arch.scale<=0 then return end
            for _,turn in ipairs(turns or {}) do
                if not path.breaks[turn[1]*2-1] then return end
            end
            for _,point in ipairs(row.joins) do path.breaks[point*2-1]=nil end
            addBends(path,turns,arch.scale)
            R.verifiedJoins=R.verifiedJoins+#row.joins
            return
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
                and #row.points>=8 then
                installTrace(path,row.points)
                joinTerrain(path,floor,cursor-1,row.points)
            end
        end
    end
end
ns.Data.nativeSurveys=nil
-- The 71427 survey follows the west aisle, past the first portal and
-- through the second. Only the step at west 57 -> 56 lacks support.
-- Keep capture endpoints separate from that narrow navigation break.
local function faldrimRoute(floor,leg)
    local a,b,c,d,e,f=unpack(ns.Data.pictureProjection[floor])
    local arch=ns.Data.architecture[floor]
    local function project(n,w,z)
        return a*n+b*w+c,d*n+e*w+f,(z-arch.base)*arch.scale
    end
    local function anchor(n,w)
        local x,y=project(n,w,0)
        for i=1,#leg-1,2 do
            if math.abs(leg[i]-x)<.000002 and math.abs(leg[i+1]-y)<.000002 then return i end
        end
    end
    local start,tail=anchor(26,73),anchor(26,13)
    if ns.Data.surveyBuild~=71427 or not start or not tail or tail<=start+4 then
        -- A replacement survey needs its own review before enabling arrows.
        while #leg>2 do leg[#leg]=nil end
        leg.heights,leg.breaks,leg.doors=nil,nil,nil
        return
    end
    leg.gates={}
    for _,id in ipairs({"skip","lower","upper"}) do
        local x,y,z=project(unpack(ns.Data.faldrimDoors[id]))
        leg.gates[id]={x=x,y=y,z=z}
    end
    local finish,turn,base,lip,top=anchor(58,15),anchor(82,73),anchor(82,57),anchor(82,56),anchor(82,40)
    if finish and turn and base and lip and top and start<turn and turn<base and base+2==lip
        and leg.breaks[lip] and lip<top and top<finish and finish<tail then
        leg.galleryStart,leg.galleryEnd=start,finish
        leg.doorGap=lip
        -- 1.86/1.87 used full precision for this recorder endpoint.
        leg.captureA={leg[start],leg[start+1],leg.heights[start]}
        leg.captureB={project(58,15,0)}
        leg.gallery={}
        for i=start,finish,2 do
            leg.gallery[#leg.gallery+1]={x=leg[i],y=leg[i+1],z=leg.heights[i],gap=i>start and leg.breaks[i]}
        end
        return
    end
    -- Earlier surveys with no measured second-door run retain the
    -- conservative handoff between recorder endpoints.
    local j=start+2
    leg.doorGap=j
    leg[j],leg[j+1],leg.heights[j]=project(58,15,0)
    leg.breaks[j]=true
    j=j+2
    leg[j],leg[j+1],leg.heights[j]=project(26,15,0)
    leg.breaks[j]=nil
    for i=tail,#leg-1,2 do
        j=j+2
        leg[j],leg[j+1],leg.heights[j]=leg[i],leg[i+1],leg.heights[i]
        leg.breaks[j],leg.doors[j]=leg.breaks[i],leg.doors[i]
    end
    for i=#leg-1,j+2,-2 do
        leg[i],leg[i+1],leg.heights[i],leg.breaks[i],leg.doors[i]=nil,nil,nil,nil,nil
    end
end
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
                if floor==1030651 and row.encounter==3493 then faldrimRoute(floor,leg) end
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
-- Some Forever dungeon quests, including 96395, have a journal listing
-- but no outdoor QuestSupport entry. A listing only warrants a prompt
-- to check with the giver. It cannot establish acceptance or completion.
local journalQuests={}
for _,dungeon in ipairs(ns.Data.liveForever and ns.Data.liveForever.dungeons or {}) do
    if dungeon.foreverLive then
        for _,q in ipairs(dungeon) do
            if q.foreverLive and q.id then journalQuests[q.id]=q end
        end
    end
end
ns.On("PLAYER_LEAVING_WORLD",function() deferred={} end)
function R.Defer(id)
    local state=R.State(id)
    deferred[id]=state=="pickup" and "skipped" or state=="return" and "deferred" or nil
end
function R.State(id)
    local function read(name) return ns.Safe(ns.API.Call("C_QuestLog",name,id)) end
    if ns.State.sessionTurnIns and ns.State.sessionTurnIns[id] or read("IsQuestFlaggedCompleted")==true then return "done" end
    local on=read("IsOnQuest")
    if on==true or ns.Journey.OnQuest(id) then
        if deferred[id]=="skipped" then deferred[id]=nil end
        if ns.Journey.ReadyToTurnIn(id) then return deferred[id]=="deferred" and "deferred" or "return" end
        return "active"
    end
    if deferred[id]=="skipped" then return "skipped" end
    if on~=false or read("IsQuestFlaggedCompleted")~=false then return "unknown" end
    local meta=ns.Forever.Quest(id)
    local listed=journalQuests[id]
    if not meta and not listed then return "unknown" end
    if listed then
        if listed.req and not ns.State.level then return "unknown" end
        if listed.req and ns.State.level<listed.req or not ns.Journal.QuestAccess(listed) then return "blocked" end
    end
    if ns.Forever.PickupRestriction(id) or ns.Journey.MissingPrerequisites({quest=id})[1] then return "blocked" end
    return "pickup"
end
function R.Instruction(path,d)
    local rule=path and ns.Data.routeInstructions[path.encounter]
    if not rule then return end
    if rule.requires and not R.Cleared(d,rule.requires) then return rule.locked,"locked" end
    local state=rule.quest and R.State(rule.quest)
    return (state and rule[state] or rule.text),state
end
function R.Cleared(d,id)
    if id>=3493 and id<=3496 and (not d or d.instanceID~=3065) then return false end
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
    if not path or not path.doors or not path.heights then return path end
    local _,state=R.Instruction(path)
    if state~="return" then return path end
    if path.backtrack then return path.backtrack end
    local endpoint
    for i,tag in pairs(path.doors) do if tag=="questRoom" then endpoint=i end end
    if not endpoint then return path end
    local reversed={route=path.route,encounter=path.encounter,leg=path.leg,heights={},breaks={},doors={},returning=true,
        floor=path.floor,instance=path.instance,visit=path.visit,variant=path.variant,first=path.first,last=path.last}
    for i=#path-1,endpoint,-2 do
        local j=#reversed+1
        reversed[j],reversed[j+1],reversed.heights[j]=path[i],path[i+1],path.heights[i]
        reversed.breaks[j]=path.breaks[i+2]
        reversed.doors[j]=path.doors[i]
        if i+2==path.doorGap then reversed.doorGap,reversed.gates,reversed.gallery=j,path.gates,path.gallery end
        if i==path.galleryEnd then reversed.galleryStart=j end
        if i==path.galleryStart then reversed.galleryEnd=j end
    end
    reversed.captureA,reversed.captureB=path.captureB,path.captureA
    path.backtrack=reversed
    ns.DungeonCrossings.Index(path.floor,reversed)
    return reversed
end
function R.Steps(paths,d)
    local rows={}
    for _,path in ipairs(paths or {}) do
        if path.leg then rows[path.leg]=R.Instruction(path,d) end
    end
    return rows
end

-- Faldrim patrols a raised tomb. His icon sits inside its collision
-- footprint, so never connect that icon to the route. The lower west
-- aisle is independently checked by Survey-DungeonFloors --review-joins.
local function aisle(x)
    local a,b,c,d,e,f=unpack(ns.Data.pictureProjection[1030651])
    return a*x+b*15+c,d*x+e*15+f,0
end
function R.Rejoin(path)
    if path and path.encounter==3493 and path.floor==1030651 and R.Current() then
        local x,y,z=aisle(58)
        return {x=x,y=y,z=z,label="West aisle",hint="Step down west of the tomb. Head north along the aisle to return via the second doors."}
    end
end
local function hallPosition(x,y)
    local a,b,c,d,e,f=unpack(ns.Data.pictureProjection[1030651])
    local det=a*e-b*d
    local north=((x-c)*e-(y-f)*b)/det
    local west=((y-f)*a-(x-c)*d)/det
    return north,west
end
local function westAisle(x,y,z,scale)
    local north,west=hallPosition(x,y)
    if north>=40.25 and north<63 and math.abs(west)<14 then return false end
    if north>=26 and north<56 and math.abs(west-15)<=.5 and math.abs(z)<.6*scale then
        local u,v,h=aisle(58)
        return u,v,h
    end
end
local function roomAt(path,i)
    local best,area
    for _,note in ipairs(ns.Data.floorDetails[path.floor] or {}) do
        if note.room and note.w and note.h and path[i] then
            local dx,dy=(path[i]-note.x)*1002,(path[i+1]-note.y)*668
            local c,s=math.cos(note.angle or 0),math.sin(note.angle or 0)
            if math.abs(dx*c+dy*s)<=note.w/2 and math.abs(dy*c-dx*s)<=note.h/2 and
                (not area or note.w*note.h<area) then best,area=note.room,note.w*note.h end
        end
    end
    return best
end
local function landing(path,index)
    path.crossingNotes=path.crossingNotes or {}
    local notes=path.crossingNotes
    if not notes[index] then
        local a,b=index-2,index
        while path.breaks[a] do a=a-2 end
        while path.breaks[b+2] do b=b+2 end
        local from,to=roomAt(path,a),roomAt(path,b)
        local label=from or ns.Data.floorNames[path.floor]
        local title=label and label.." - crossing" or "Unconfirmed crossing"
        local hint=to and ("Check the passage on foot. Resume at the mark in "..to..".")
            or "Check the passage on foot. Resume at the next marked landing."
        notes[index]={title=title,hint=hint}
    end
    return notes[index]
end
function R.CrossingHint(path,index) return landing(path,index).hint end
function R.GapName(path,index)
    if index and index==path.doorGap then
        return path.returning and "Second doors to the attendant" or "Second doors to Faldrim"
    end
    if path.leg==2 then return "Southeast stairs" end
    if path.leg==1 then
        if path.returning then return "West stairs back to the attendant" end
        return index and path[index+1] and path[index+1]>.75 and "West entrance stairs" or "West stairs to the tomb"
    end
    return landing(path,index).title
end
function R.Capture() return ns.DungeonCrossings.Status() end

-- Coalesce coplanar samples for drawing only. Rectangles never straddle
-- holes, different heights or a sloped cell. Hit testing, height lookup
-- and navigation continue to use the original survey.
function R.Facets(mesh)
    if mesh.drawCells then return mesh.drawCells end
    local a,b,c,d=unpack(mesh.axes)
    local det=a*d-b*c
    local cells,out,rows,flat=mesh.cells,{},{},{}
    local function append(x,y,z,h,k,m,w,t)
        local n=#out
        out[n+1],out[n+2],out[n+3],out[n+4]=x,y,z,h
        out[n+5],out[n+6],out[n+7],out[n+8]=k,m,w,t
    end
    for i=1,#cells,6 do
        local x,y,z,h,k,m=unpack(cells,i,i+5)
        local found=false
        if det~=0 and z==h and h==k and k==m then
            local dx,dy=x-cells[1],y-cells[2]
            local u=math.floor((dx*d-dy*c)/det+.5)
            local v=math.floor((dy*a-dx*b)/det+.5)
            -- Coordinates in the exported atlas have five decimal places.
            if math.abs(dx-u*a-v*c)<.000012 and math.abs(dy-u*b-v*d)<.000012 then
                local grid=rows[z] or {};rows[z]=grid
                local line=grid[v] or {};grid[v]=line
                if not line[u] then
                    flat[#flat+1]={grid=grid,u=u,v=v,i=i}
                    line[u]=true;found=true
                end
            end
        end
        if not found then append(x,y,z,h,k,m,1,1) end
    end
    for _,p in ipairs(flat) do
        local grid,x,y=p.grid,p.u,p.v
        if grid[y][x] then
            local w,t=1,1
            while w<32 and grid[y][x+w] do w=w+1 end
            while t<32 and grid[y+t] do
                local complete=true
                for u=x,x+w-1 do if not grid[y+t][u] then complete=false;break end end
                if not complete then break end
                t=t+1
            end
            for v=y,y+t-1 do for u=x,x+w-1 do grid[v][u]=nil end end
            local z=cells[p.i+2]
            append(cells[p.i],cells[p.i+1],z,z,z,z,w,t)
        end
    end
    mesh.drawCells=out
    return out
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
-- Liang-Barsky clipping handles spans crossing the viewport even when both
-- endpoints lie outside it. Keep coordinates in the scroll child's space.
local function axis(a,d,lo,hi,s,t)
    if d==0 then
        if a>=lo and a<=hi then return s,t end
        return
    end
    local i,j=(lo-a)/d,(hi-a)/d
    if i>j then i,j=j,i end
    s,t=math.max(s,i),math.min(t,j)
    if t>s then return s,t end
end
local function clipLine(x,y,u,v,window)
    if not window then return x,y,u,v end
    local dx,dy=u-x,v-y
    local s,t=axis(x,dx,window.left,window.right,0,1)
    if s then s,t=axis(y,dy,window.top,window.bottom,s,t) end
    if s then return x+s*dx,y+s*dy,x+t*dx,y+t*dy end
end
-- The gameplay overlay moves frequently. Index a viewed floor once, then
-- visit only bins intersecting the player's local north-up rectangle.
local function nearby(data,area,visit)
    local bins=data.edgeBins
    local e=data.edges
    if not bins then
        bins={}
        for i=1,#e,7 do
            local x,y,u,v=unpack(e,i,i+3)
            for a=math.floor(math.min(x,u)*32),math.floor(math.max(x,u)*32) do
                for b=math.floor(math.min(y,v)*32),math.floor(math.max(y,v)*32) do
                    local key=a*64+b
                    local list=bins[key] or {}
                    list[#list+1]=i;bins[key]=list
                end
            end
        end
        data.edgeBins=bins
    end
    local seen={}
    for a=math.max(0,math.floor(area.left*32)),math.min(32,math.floor(area.right*32)) do
        for b=math.max(0,math.floor(area.top*32)),math.min(32,math.floor(area.bottom*32)) do
            local list=bins[a*64+b]
            if list then
                for _,i in ipairs(list) do
                    if not seen[i] then seen[i]=true;visit(i) end
                end
            end
        end
    end
end
local function importantFirst(a,b)
    if a.rank==b.rank then return a.order<b.order end
    return a.rank>b.rank
end
-- Merge only contiguous, co-planar wall strips. The exported vertices
-- are rounded to five decimal places, so require exact shared coordinates,
-- equal sill and cut heights, and a straight continuation to within one
-- rounding step. A branch or portal endpoint always ends a contour.
-- Keep the collision and nearby overlay indices on the original survey.
local function contours(data)
    local src=data.edges
    if data.outline then return data.outline end
    local links,visited,out={},{},{}
    local function key(x,y) return math.floor(x*100000+.5)*100001+math.floor(y*100000+.5) end
    local function register(x,y,i)
        local k=key(x,y)
        local slot=links[k] or {}
        slot[#slot+1]=i;links[k]=slot
    end
    for i=1,#src,7 do
        register(src[i],src[i+1],i);register(src[i+2],src[i+3],i)
    end
    local function extend(x,y,u,v,low,high)
        while true do
            local slot=links[key(u,v)]
            if #slot~=2 then break end
            local i=visited[slot[1]] and slot[2] or slot[1]
            if visited[i] or src[i+6]>=0 or src[i+4]~=low or math.min(src[i+5],low+6*data.scale)~=high then break end
            local a,b=src[i],src[i+1]
            if a==u and b==v then a,b=src[i+2],src[i+3]
            elseif src[i+2]~=u or src[i+3]~=v then break end
            local dx,dy=u-x,v-y
            if dx*(a-u)+dy*(b-v)<=0 or math.abs(dx*(b-v)-dy*(a-u))>.00001*math.sqrt(dx*dx+dy*dy) then break end
            visited[i]=true
            u,v=a,b
        end
        return u,v
    end
    for i=1,#src,7 do
        if not visited[i] then
            visited[i]=true
            local x,y,u,v,z,h,id=unpack(src,i,i+6)
            if id<0 then
                local cut=math.min(h,z+6*data.scale)
                u,v=extend(x,y,u,v,z,cut)
                x,y=extend(u,v,x,y,z,cut)
            end
            local n=#out
            out[n+1],out[n+2],out[n+3],out[n+4],out[n+5],out[n+6],out[n+7]=x,y,u,v,z,h,id
        end
    end
    data.outline=#out<#src and out or src
    return data.outline
end
function R.Edges(layer,floor,project,limit,near,band,window)
    local data=ns.Data.architecture and ns.Data.architecture[floor]
    local edges=data and data.edges or {}
    if #edges>0 and limit>0 and window and window.contours and not band and not window.nearby then edges=contours(data) end
    local lines,items=layer.archLines or {},layer.edgeCandidates or {}
    layer.archLines,layer.edgeCandidates=lines,items
    local count,required=0,0
    local flat=window and window.flat or near~=nil
    local cx=window and (window.left+window.right)/2 or 0
    local cy=window and (window.top+window.bottom)/2 or 0
    local function offer(x,y,u,v,portal,extra)
        x,y,u,v=clipLine(x,y,u,v,window)
        if not x then return end
        local length=math.sqrt((u-x)^2+(v-y)^2)
        if length<.01 or not portal and length<.7 then return end
        local mx,my=(x+u)/2,(y+v)/2
        local priority=window and window.priority and window.priority(mx,my) or 0
        local dist=math.sqrt((mx-cx)^2+(my-cy)^2)
        count=count+1
        local item=items[count] or {}
        item.x,item.y,item.u,item.v=x,y,u,v
        item.portal,item.extra,item.order=portal,extra,count
        -- Favor doors, stair landings and occupied corridors. Spend the
        -- remaining budget on silhouettes before secondary upright seams.
        if portal or not extra then required=required+1 end
        item.rank=(portal and 6000 or 0)+(extra and -1500 or 0)
            +priority+math.min(100,length)*2-math.min(500,dist*.38)
        item.wall=nil
        items[count]=item
        return item
    end
    local function visit(i)
        local x,y,u,v,z,high,id=unpack(edges,i,i+6)
        if band then z,high=math.max(z,band.lo),math.min(high,band.hi) end
        if high<z or near and not near(x,y,u,v,z,high) then return end
        local a,b=project(x,y,z)
        local c,d=project(u,v,z)
        local portal=id>=0
        local base=offer(a,b,c,d,portal,false)
        if not flat and high>z then
            local h=math.min(high,z+6*data.scale)
            local e,f=project(x,y,h)
            local g,j=project(u,v,h)
            -- Keep the portal opening clear. Only the actual surveyed wall
            -- between the sill and cut plane can receive a shaded face.
            if base and not portal and window and window.cutaway and math.abs(a-c)>1.5
                and math.abs(b-f)>1 and (a-c)^2+(b-d)^2>=25 then
                base.wall=i
            end
            offer(e,f,g,j,portal,true)
            if portal or (a-c)^2+(b-d)^2>=30^2 then
                offer(a,b,e,f,portal,true);offer(c,d,g,j,portal,true)
            end
        end
    end
    if limit>0 and layer.CreateLine and data then
        if window and window.nearby then nearby(data,window.nearby,visit)
        else for i=1,#edges,7 do visit(i) end end
    end
    for i=count+1,#items do items[i]=nil end
    -- All clipped portal frames and base contours get first claim, even
    -- in a small viewport. Use projected detail only for secondary rims.
    -- Fixed-budget callers (the live overlay) retain their original limit.
    if window and window.detail and limit>0 then
        limit=math.min(3000,math.max(limit,required))
    end
    if count>limit or window and window.cutaway and count>300 then
        -- Give distant visible rooms a silhouette before spending the
        -- remaining line budget on dense details in the same doorway.
        local best={}
        for i=1,count do
            local row=items[i]
            if not row.extra and not row.portal then
                local cell=math.floor((row.x+row.u)/14)*65536+math.floor((row.y+row.v)/14)
                if not best[cell] or row.rank>best[cell].rank then best[cell]=row end
            end
        end
        for _,row in pairs(best) do row.rank=row.rank+1500 end
        table.sort(items,importantFirst)
    end
    local used=math.min(count,limit)
    local faces,painted,regions=layer.wallFaces or {},0,0
    layer.wallFaces=faces
    local vertex=window and window.deform and Enum and Enum.VertexIndex
    local function shade(x,y,width,height,light)
        regions=regions+1
        local face=faces[regions] or layer:CreateTexture(nil,"ARTWORK")
        faces[regions]=face
        face:ClearAllPoints();face:SetPoint("TOPLEFT",x,-y);face:SetSize(width,height)
        face:SetColorTexture(.28*light,.58*light,.82*light,.87)
        face:Show()
        return face
    end
    local function paint(i)
        local x,y,u,v,z,high=unpack(edges,i,i+5)
        if band then z,high=math.max(z,band.lo),math.min(high,band.hi) end
        local h=math.min(high,z+6*data.scale)
        local a,b=project(x,y,z)
        local c,d=project(u,v,z)
        if a>c then x,y,u,v=u,v,x,y;a,b,c,d=c,d,a,b end
        local e,f=project(x,y,h)
        local g,j=project(u,v,h)
        local t,r=math.min(f,j),math.max(b,d)
        if r-t<=1 or c-a<=1 or b<=f or d<=j then return end
        -- Opposite wall orientations catch different amounts of light.
        local light=.74+.24*(d-b)/math.sqrt((c-a)^2+(b-d)^2)
        if not vertex then
            -- Rasterize vertical strips inside the projected wall. Restrict
            -- each strip to the intersection of both ends so no pixels
            -- extend through a door or beyond the measured sill and rim.
            local left,right=math.max(a,window.left),math.min(c,window.right)
            if right<=left then return end
            local slope=(d-b)/(c-a)
            local count=math.min(12,math.ceil(math.abs(slope)*(right-left)/math.max(.5,(b-f)*.32))+1)
            local w=(right-left)/count
            local before=regions
            for part=0,count-1 do
                if regions>=1200 then break end
                local x=left+w*part
                local y=slope*(x-a)
                local top=math.max(window.top,f+y+math.max(0,slope*w))
                local bottom=math.min(window.bottom,b+y+math.min(0,slope*w))
                if bottom-top>=.5 then shade(x,top,w,bottom-top,light) end
            end
            if regions>before then painted=painted+1 end
            return
        end
        painted=painted+1
        local face=shade(a,t,c-a,r-t,light)
        face:SetVertexOffset(vertex.UpperLeft,e-a,t-f)
        face:SetVertexOffset(vertex.UpperRight,g-c,t-j)
        face:SetVertexOffset(vertex.LowerLeft,0,r-b)
        face:SetVertexOffset(vertex.LowerRight,0,r-d)
    end
    for i=1,used do
        local row=items[i]
        if row.wall and painted<300 and regions<1200 and layer.CreateTexture then paint(row.wall) end
        local l=lines[i] or layer:CreateLine(nil,"OVERLAY")
        lines[i]=l
        l:SetStartPoint("TOPLEFT",layer,row.x,-row.y);l:SetEndPoint("TOPLEFT",layer,row.u,-row.v)
        l:SetThickness(row.portal and 2 or 1)
        if row.portal then l:SetColorTexture(1,.68,.23,.97)
        elseif row.extra then l:SetColorTexture(.47,.71,.94,.42)
        else l:SetColorTexture(.62,.85,1,.83) end
        l:Show()
    end
    for i=used+1,#lines do lines[i]:Hide() end
    for i=regions+1,#faces do faces[i]:Hide() end
    layer.wallCount=painted
    return used,count,required,(data and data.edges and #data.edges or 0)/7-#edges/7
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
        cache={heights={},breaks={},indices={},turns={},revision=ns.DungeonCrossings.revision,returning=path.returning,
            floor=path.floor,leg=path.leg,encounter=path.encounter,original=path}
        local i=1
        while i<#path do
            -- A directional recording proves its own walk, not a
            -- connection to the old presumed endpoints. Substitute it
            -- once over its full span, never splice it into the stair lip.
            local gallery=path.galleryStart and i==path.galleryStart+2
            local walk
            if gallery then walk=ns.DungeonCrossings.Trace(path,path.doorGap)
            elseif not path.galleryStart or i~=path.doorGap then walk=ns.DungeonCrossings.Trace(path,i) end
            if walk then
                local last=gallery and path.galleryEnd or i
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
            cache.breaks[k]=walk and true or path.breaks[i]
            cache.turns[k]=path.turns and path.turns[i]
            i=i+2
        end
        cache.doorGap=path.doorGap and cache.indices[path.doorGap]
        path.personal=cache
    end
    if part then return cache,{first=cache.indices[part.first],last=cache.indices[part.last]} end
    return cache
end
function R.CanFollow(path,d)
    if not R.Current() then return false,"This floor needs the matching Forever build." end
    if not path or not path.heights or not path.breaks then return false,"No surveyed path on this floor." end
    local rule=ns.Data.routeInstructions[path.encounter]
    if rule and rule.requires and not R.Cleared(d,rule.requires) then return false,rule.locked end
    return true
end
-- Check the player's short offset to the path against local wall strips.
-- A nearby path on the other side of a wall cannot authorize a bearing.
local function blocked(data,x,y,z,u,v,h,closed)
    if not data.edges then return false end
    local hit=false
    nearby(data,{left=math.min(x,u),right=math.max(x,u),top=math.min(y,v),bottom=math.max(y,v)},function(i)
        local a,b,c,d,low,high,id=unpack(data.edges,i,i+6)
        if hit or id>=0 and closed~="all" and not (closed and id==0) then return end
        local dx,dy,ex,ey=u-x,v-y,c-a,d-b
        local det=dx*ey-dy*ex
        if math.abs(det)<1e-11 then return end
        local along=((a-x)*ey-(b-y)*ex)/det
        local edge=((a-x)*dy-(b-y)*dx)/det
        local at=z+(h-z)*along+data.scale
        if along>.001 and along<1 and edge>=0 and edge<=1 and at>=low and at<=high then hit=true end
    end)
    return hit
end
function R.Next(floor,x,y,z,path,part,d)
    if not path or path.floor~=floor or not R.CanFollow(path,d) then return end
    if not z then return nil,nil,nil,nil,"height" end
    if path.instance and type(UnitPosition)=="function" then
        local ok,_,_,_,instance=pcall(UnitPosition,"player")
        if not ok or ns.Safe(instance)~=path.instance then return end
    end
    path=R.Directed(path)
    if path.returning then part=nil end
    path,part=withObserved(path,part)
    local arch=ns.Data.architecture[floor]
    if not arch or not arch.scale or arch.scale<=0 then return end
    local unit=arch.scale
    if path.returning and floor==1030651 then
        local u,v,h=westAisle(x,y,z,unit)
        if u==false then return nil,nil,nil,true,"tomb" end
        if u then return u,v,h,true,"aisle" end
    end
    local nearest,score,ambiguous=nil,(path.leg and 4 or 64)*unit*unit,false
    local nearX,nearY,nearZ
    for i=part and part.first+2 or 3,part and part.last or #path-1,2 do
        if not path.breaks[i] then
            local a,b=(path[i-2]-x)*1002,(path[i-1]-y)*668
            local dx,dy=(path[i]-path[i-2])*1002,(path[i+1]-path[i-1])*668
            local k=math.max(0,math.min(1,-(a*dx+b*dy)/math.max(.000001,dx*dx+dy*dy)))
            local dz=z-path.heights[i-2]*(1-k)-path.heights[i]*k
            local cost=(a+dx*k)^2+(b+dy*k)^2+dz*dz
            if math.abs(dz)<(path.leg and 1 or 2.5)*unit then
                if nearest and math.abs(nearest-i)>6 and math.abs(cost-score)<unit*unit then ambiguous=true end
                if cost<score then
                    if score-cost>=unit*unit then ambiguous=false end
                    score,nearest=cost,i
                    nearX,nearY,nearZ=x+(a+dx*k)/1002,y+(b+dy*k)/668,z-dz
                end
            end
        end
    end
    if not nearest or ambiguous then
        local best,gap=10^2*unit^2
        for i in pairs(path.breaks) do
            if path.breaks[i] and i>1 and (not part or i>part.first and i<=part.last+2) then
                local dist=((path[i-2]-x)*1002)^2+((path[i-1]-y)*668)^2+(path.heights[i-2]-z)^2
                if dist<best then best,gap=dist,i end
            end
        end
        return nil,nil,nil,path.returning,gap and "gap" or "away",gap
    end
    if path.turns and (path.turns[nearest] or path.turns[nearest-2]) and score>unit*unit then
        return nil,nil,nil,path.returning,"away"
    end
    if score>.01*unit*unit and blocked(arch,x,y,z,nearX,nearY,nearZ,floor==1030651) then
        return nil,nil,nil,path.returning,"wall"
    end
    -- Do not snap across a close gap just because the far side is
    -- geometrically near. Stay silent until the player reaches that side.
    for i=part and part.first+2 or 3,nearest,2 do
        if path.breaks[i] then
            local dx,dy,dz=(x-path[i])*1002,(y-path[i+1])*668,z-path.heights[i]
            local a,b,c=(path[i-2]-path[i])*1002,(path[i-1]-path[i+1])*668,path.heights[i-2]-path.heights[i]
            local span=a*a+b*b+c*c
            local k=span>0 and (dx*a+dy*b+dz*c)/span or 0
            local tolerance=i==path.doorGap and .2 or 1
            if k>0 and k<=1 and (dx*dx+dy*dy+dz*dz)>(tolerance*unit)^2
                and (dx-a*k)^2+(dy-b*k)^2+(dz-c*k)^2<4*unit*unit then return nil,nil,nil,path.returning,"gap",i end
        end
    end
    while ((path[nearest]-x)*1002)^2+((path[nearest+1]-y)*668)^2<4*unit*unit do
        -- A personal trace often ends just short of the landing. Keep
        -- its last measured turn until reached, without extending it.
        if (path.original and path.breaks[nearest+2] or path.turns and (path.turns[nearest] or
            path.turns[nearest+2] or path.turns[nearest-2])) and
            ((path[nearest]-x)*1002)^2+((path[nearest+1]-y)*668)^2>.36*unit*unit then break end
        nearest=nearest+2
        if path.breaks[nearest] then return nil,nil,nil,path.returning,"gap",nearest end
        if part and nearest>part.last or not path[nearest] then return nil,nil,nil,path.returning,"end" end
    end
    if blocked(arch,x,y,z,path[nearest],path[nearest+1],path.heights[nearest],floor==1030651) then
        return nil,nil,nil,path.returning,"wall"
    end
    return path[nearest],path[nearest+1],path.heights[nearest],path.returning
end

-- The journal chooses one path. Browsing another room or height slice
-- never edits this state, and neither a quest nor a kill clears a pin.
local function status(title,hint)
    local v=ns.DungeonView
    if v.followTitle==title and v.followHint==hint then return end
    v.followTitle,v.followHint=title,hint
    if ns.Guide and ns.Main and ns.Main.UpdateGuide then ns.After("dungeonGuide",ns.Main.UpdateGuide,.15) end
end
function R.Stop()
    local v=ns.DungeonView
    v.followFloor,v.followPath,v.followPart,v.followDungeon,v.sequence=nil,nil,nil,nil,nil
    v.awaitLanding=nil
    status(nil,nil)
    ns.Navigation.UpdateTicker()
end
function R.Follow(path,floor,part,d)
    local ok,reason=R.CanFollow(path,d)
    if not ok then return nil,reason end
    if floor~=path.floor then return nil,"Choose the floor for this path." end
    local v=ns.DungeonView
    v.followFloor,v.followPath,v.followPart,v.followDungeon=floor,path,part,d
    v.awaitLanding=nil
    v.sequence=nil
    status("Following a dungeon path",R.Instruction(path,d) or "Join the selected section.")
    ns.Navigation.UpdateTicker()
    return true
end
local function pending(paths,d)
    if paths[1] and paths[1].encounter==3493 and R.State(96395)=="return" then return 1 end
    for i,path in ipairs(paths) do
        if path.leg and not R.Cleared(d,path.encounter) then return i end
    end
end
function R.FollowNext(paths,d)
    local i=pending(paths,d)
    if not i then
        if ns.DungeonView.followDungeon==d then R.Stop() end
        return nil,"All surveyed stops cleared this visit."
    end
    local ok,reason=R.Follow(paths[i],paths[i].floor,nil,d)
    if not ok then return nil,reason end
    ns.DungeonView.sequence=paths
    return i
end
ns.Listen("STATE_CHANGED",function(kind)
    local v=ns.DungeonView
    if not v or not v.followPath or not v.followPath.leg or not ns.Changed(kind,"encounters","quests","identity") then return end
    local path,d=v.followPath,v.followDungeon
    if v.sequence then
        local i=pending(v.sequence,d)
        if i~=path.leg then
            local selected=v.leg==path.leg
            local nextLeg=R.FollowNext(v.sequence,d)
            if selected then
                v.leg=nextLeg
                v.focusPoint,v.stackFocus,v.room,v.highlight=nil,nil,nil,nil
                v.zoom,v.panX,v.panY,v.stackZoom,v.stackX,v.stackY=1,0,0,1,nil,nil
            end
        end
    end
    if ns.Main and ns.Main.QueueDungeonRefresh then ns.Main.QueueDungeonRefresh() end
end)
function R.Status()
    local v=ns.DungeonView
    if not v or not v.followPath then return end
    if ns.char and ns.char.customWaypoint then return "Manual waypoint active","Clear the waypoint to resume." end
    if not R.Current() then return "Guide paused","This build lacks a matching survey." end
    return v.followTitle,v.followHint
end
-- After the hand-in use the surveyed outbound section of the west
-- gallery. Limit this handoff to that gallery and share it with capture.
function R.GuidingPath(floor,x,y)
    local view=ns.DungeonView
    local path=view and view.followFloor==floor and view.followPath
    if floor==1030651 and path and path.encounter==3495 and x and y then
        local north,west=hallPosition(x,y)
        if north>=-15 and north<=92 and west>2 and R.Cleared(view.followDungeon,3493)
            and R.State(96395)~="return" then return ns.Data.dungeonFloorRoutes[floor][1] end
    end
    return path
end
-- A gap section only provides observation bounds. Do not follow a
-- guessed point inside it or switch runs after the player crosses.
function R.LinkSections(sections)
    for i,part in ipairs(sections) do
        local nextPart=sections[i+1]
        if part.missing and nextPart and not nextPart.missing and nextPart.path==part.path
            and part.last==nextPart.first then
            part.resume=nextPart
            local before=sections[i-1]
            if before and before.path==part.path and before.last==part.first then before.resume=nextPart end
        end
    end
end
local function rejoinSection(view,path,floor,x,y,z,why)
    local part=view.followPart
    local nextPart=part and part.resume
    if not nextPart or not z or nextPart.path~=path or not path.heights or not path.breaks then return end
    if why=="gap" or part.missing then view.awaitLanding=part end
    if view.awaitLanding~=part then return end
    local i=nextPart.first
    local arch=ns.Data.architecture[floor]
    if not arch or not arch.scale or arch.scale<=0 then return end
    local scale=arch.scale
    if math.abs(z-path.heights[i])>=scale or
        ((path[i]-x)*1002)^2+((path[i+1]-y)*668)^2>4*scale*scale then return end
    if blocked(arch,x,y,z,path[i],path[i+1],path.heights[i],"all") then return end
    local u,v,h,reverse=R.Next(floor,x,y,z,path,nextPart,view.followDungeon)
    if not u then return end
    view.followPart,view.awaitLanding=nextPart,nil
    if view.trace==part then
        view.trace=nextPart
        view.focusPoint={x=path[i],y=path[i+1]}
        view.stackFocus=view.focusPoint
        view.panX,view.panY,view.stackX,view.stackY=0,0,nil,nil
        if ns.Main and ns.Main.QueueDungeonRefresh then ns.Main.QueueDungeonRefresh() end
    end
    return u,v,h,reverse
end
function R.Target(floor,x,y,z)
    local view=ns.DungeonView
    local path=view and view.followPath
    if not path or not ns.char or ns.char.customWaypoint then return end
    local d=view.followDungeon
    local ok,reason=R.CanFollow(path,d)
    if not ok then status("Path unavailable",reason);return end
    if floor~=view.followFloor or not x or not y then
        status("Find the selected floor",ns.Data.floorNames[view.followFloor] or "Waiting for floor position.")
        return
    end
    path=R.GuidingPath(floor,x,y)
    local rejoining=path~=view.followPath
    local u,v,h,returning,why,index=R.Next(floor,x,y,z,path,not rejoining and view.followPart or nil,d)
    if not u and not path.leg and view.followPart then
        local a,b,c,reverse=rejoinSection(view,path,floor,x,y,z,why)
        if a then u,v,h,returning,why=a,b,c,reverse,nil
        elseif view.followPart.missing and why=="away" then why,index="gap",view.followPart.first+2 end
    end
    local rule=ns.Data.routeInstructions[path.encounter]
    local target=returning and "Ghostly Attendant" or rule and rule.name or "Dungeon path"
    if rejoining then target="Rejoin at Faldrim's tomb" end
    if u and path.gallery and why~="aisle" then
        local n,w=hallPosition(x,y)
        if n>=23 and n<=86 and w>=14 and w<=76 then
            local hint
            if returning then
                hint=w>=70 and "Head south past the first doors to the Ghostly Attendant."
                    or n<79 and "Follow the aisle north. Turn left at the second doors."
                    or "Descend west and turn left in the gallery."
            else
                hint=w>=70 and n<79 and "Go north past the first doors. Turn right at the second opening."
                    or w>=38 and "Climb east through the second doors. Check the stair lip on foot."
                    or w>17 and "Continue east. Turn right into the aisle."
                    or "Follow the aisle south toward Faldrim's tomb."
            end
            status(target,hint)
            return u,v,h,returning
        end
    end
    if u then
        status(target,why=="aisle" and "Follow the lower west aisle north." or
            returning and "Return to the attendant's room." or R.Instruction(path,d) or "Follow the marked turns.")
    elseif why=="gap" or why=="away" and path.doorGap then
        local directed=R.Directed(path)
        local route=directed.personal or directed
        local n,w
        if path.doorGap then n,w=hallPosition(x,y) end
        if why=="away" then
            if n>=16 and n<=95 and w>=14 and w<=88 then index=route.doorGap
            else status(target,"Rejoin the marked route at the same height.");return end
        end
        if index and index==route.doorGap then
            local doors=ns.Data.faldrimDoors
            local hint=returning and doors.back or doors.outward
            if n and w and n>=70 and n<=94 then
                if returning then
                    hint=w<40 and "Head west to the upper doors. Descend to the gallery."
                        or w<66 and "Descend west through the second doors, then turn left."
                        or "Go south along the gallery to the Ghostly Attendant."
                else
                    hint=w>=62 and "Turn right at the second opening. Enter the eastbound stairs."
                        or w>=40 and "Climb east through the second doors. Watch the stair lip."
                        or w>=20 and "Continue east to the aisle, then turn right toward Faldrim."
                        or "Turn south along the aisle to Faldrim's tomb."
                end
            end
            status(R.GapName(route,index),hint)
            return
        end
        local name=R.GapName(directed.personal or directed,index)
        local up=path.leg==1 and not returning and name=="West stairs to the tomb"
        local hint=path.leg and (up and "Climb on foot. Resume on the landing by Faldrim's tomb." or
            path.leg==2 and "Descend on foot. Resume in the lower east gallery." or
            "Descend on foot. Resume in the west gallery by the attendant.") or
            R.CrossingHint(directed.personal or directed,index)
        status(name,hint)
    elseif why=="end" then
        status(target,returning and "Turn in An Ancient Grudge or defer the hand-in."
            or path.leg and "Check the room for "..target.."." or "End of this surveyed section.")
    elseif why=="height" then status("Height unavailable","Resume on the selected level.")
    elseif why=="wall" then status("Wall ahead","Return to the marked path on this side.")
    elseif returning then status("Return to the west aisle","Step down west of the tomb to the marked aisle.")
    else status(target,"Rejoin the marked route at the same height.") end
    return u,v,h,returning
end
function R.Following()
    local v=ns.DungeonView
    return v and v.followPath and ns.db and ns.db.settings.modules.dungeons~=false and R.Current() and ns.db.settings.guideArrow and ns.char and not ns.char.customWaypoint
        and type(IsInInstance)=="function" and ns.Safe(IsInInstance())==true
end
function R.Bearing()
    local floor,x,y,z=R.Player()
    local u,v,h,returning=R.Target(floor,x,y,z)
    if not u then return false,R.Status() end
    local scale=ns.Data.architecture[floor].scale
    local dx,dy=(u-x)*1002,(v-y)*668
    local angle=math.atan2(-dx,-dy)+math.rad(ns.Data.floorNorth[floor] or 0)
    local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing())
    if type(facing)~="number" then return false,"Facing unavailable","Use the floor map." end
    local rise=(h-z)/scale
    local kind=math.abs(rise)<1 and "Next turn" or rise>0 and "Climb" or "Descend"
    return angle-facing,kind.." - "..math.floor(math.sqrt(dx*dx+dy*dy)/scale+.5).." yd",
        returning and "Return to the attendant's room" or R.Status()
end
