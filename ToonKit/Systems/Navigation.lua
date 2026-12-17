local addonName, ns = ...
local N={}; ns.Navigation=N
local Walking=ns.WalkingNavigation
local directions={"N","NE","E","SE","S","SW","W","NW"}
local fullTurn=2*math.pi
local function arrowTexture(texture,useNativeSize)
    local atlas="UI-HUD-Minimap-Arrow-Player"
    if ns.API.Call("C_Texture","GetAtlasInfo",atlas) then
        texture:SetAtlas(atlas,useNativeSize)
    else
        texture:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
        if useNativeSize then texture:SetSize(24,24) end
    end
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end
local function waypointColor(texture,close)
    texture:SetVertexColor(close and .25 or 1,close and 1 or .8,.25,1)
end
function N.RotateCrossing(texture,angle,facing)
    -- Travel bearings start at east. The waypoint atlas points north.
    texture:SetRotation((angle or 0)-math.pi/2-(facing or 0))
end
function N.SetCrossingArrow(texture,angle,oneWay)
    arrowTexture(texture,false)
    if oneWay then texture:SetVertexColor(1,.38,.30,1) else waypointColor(texture,false) end
    N.RotateCrossing(texture,angle)
end
local function validPoint(p)
    return type(p)=="table" and type(ns.Safe(p.map))=="number" and p.map>0 and type(ns.Safe(p.x))=="number" and type(ns.Safe(p.y))=="number"
        and p.x>=0 and p.x<=1 and p.y>=0 and p.y<=1
end
function N.QuestLocation(id,lookup)
    local map,x,y=ns.API.Call("C_QuestLog","GetNextWaypoint",id)
    local point={map=ns.Safe(map),x=ns.Safe(x),y=ns.Safe(y),native=true}
    if validPoint(point) then return point end
    lookup=lookup or {}
    if lookup.map==nil then lookup.map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"),false) end
    map=lookup.map
    if type(map)=="number" and map>0 then
        x,y=ns.API.Call("C_QuestLog","GetNextWaypointForMap",id,map)
        point={map=map,x=ns.Safe(x),y=ns.Safe(y),native=true}
        if validPoint(point) then return point end
        if not lookup.points then
            lookup.points={}
            local pois=ns.Safe(ns.API.Call("C_QuestLog","GetQuestsOnMap",map))
            if type(pois)=="table" then
                for _,poi in ipairs(pois) do
                    local quest=ns.Safe(poi.questID)
                    if type(quest)=="number" and not lookup.points[quest] then
                        point={map=map,x=ns.Safe(poi.x),y=ns.Safe(poi.y),native=true}
                        if validPoint(point) then lookup.points[quest]=point end
                    end
                end
            end
        end
        return lookup.points[id]
    end
end
function N.FinalLocation(goal,lookup)
    if not ns.Rules.ForeverContent(goal) or goal.t=="hearth" then return end
    -- An en-route collection may point at its next handoff, explicitly labeled
    -- in the task. This is a travel destination, never a claimed mob position.
    if validPoint(goal.enrouteDestination) then
        local p=goal.enrouteDestination
        return {map=p.map,x=p.x,y=p.y,handoff=true}
    end
    -- A ready quest's native return marker takes precedence over old source
    -- contacts. Collection objectives still need their own identity/location.
    if goal.t=="turnin" and goal.quest and ns.Journey.ReadyToTurnIn(goal.quest) then
        local point=N.QuestLocation(goal.quest,lookup)
        if point then
            if point.map==goal.map and validPoint(goal) and type(ns.Safe(goal.z))=="number" then
                local w,h=Walking.Scale(point.map)
                if w and h and ((point.x-goal.x)*w)^2+((point.y-goal.y)*h)^2<=20^2 then point.z=goal.z end
            end
            return point
        end
    end
    -- A map/quest key cannot identify the nearest spawn after a player moves,
    -- or distinguish two contacts at the same x/y on different floors.
    local best=validPoint(goal) and goal or nil
    if not goal.fixedNavigation and goal.locations and #goal.locations>0 then
        local map,x,y=ns.API.Position()
        local w,h
        if map then w,h=Walking.Scale(map) end
        local function distance(p)
            if not p or p.map~=map then return math.huge end
            if type(x)~="number" or type(y)~="number" then return 0 end
            return ((p.x-x)*(w or 1))^2+((p.y-y)*(h or 1))^2
        end
        local nearest=distance(best)
        for _,p in ipairs(goal.locations) do
            if validPoint(p) and ns.Rules.ForeverContent(p) and ns.Journey.Applies(p.only) then
                local d=distance(p)
                if not best or d<nearest then best,nearest=p,d end
            end
        end
    end
    if best then return best end
    if ns.Travel and (goal.t=="fly" or goal.t=="getfp") then local p=ns.Travel.Point(goal);if p then return p end end
    -- Quest-wide POIs can refer to another objective.
    if goal.nativeQuestNavigation and goal.t~="turnin" and goal.quest and ns.Journey.OnQuest(goal.quest) then
        return N.QuestLocation(goal.quest,lookup)
    end
end
function N.Destination(goal)
    if goal.quest and goal.t~="accept" and not goal.direct then
        if not ns.Journey.OnQuest(goal.quest) then return end
        local point=N.FinalLocation(goal)
        if point then return point end
        -- Generic quest completion can use the overall quest marker.
        if goal.t=="complete" and not goal.oi and ns.Rules.ForeverContent(goal) then return N.QuestLocation(goal.quest) end
        return
    end
    return N.FinalLocation(goal)
end
function N.Location(goal)
    local destination=N.Destination(goal)
    if not destination then return end
    local current=ns.API.Position()
    local kind=goal.t
    if not ns.Travel or not current or current==destination.map or kind=="fly" or kind=="boat"
        or kind=="zeppelin" or kind=="portal" then return destination,nil,destination end
    local point,hint=ns.Travel.Connection(destination,goal)
    return point,hint,destination
end
local function activePoint()
    if ns.char and validPoint(ns.char.customWaypoint) then return ns.char.customWaypoint end
    local gathering=ns.Gathering and ns.Gathering.Target()
    if gathering then return gathering end
    if ns.Guide and ns.Guide:IsShown() and ns.db.settings.guide and ns.db.settings.guideArrow
        and ns.db.settings.modules.journey then return N.point end
end
local plateTokens,plateMarkers={},{}
local function markContact(unit)
    local marker=plateMarkers[unit]
    local guid=N.contactID and ns.Safe(UnitGUID(unit))
    local kind,id
    if type(guid)=="string" then kind,id=guid:match("^([^-]+)%-[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)%-") end
    local match=(kind=="Creature" or kind=="Vehicle") and tonumber(id)==N.contactID
    local plate=match and ns.Safe(ns.API.Call("C_NamePlate","GetNamePlateForUnit",unit))
    if not plate or plate.IsForbidden and plate:IsForbidden() then
        if marker then marker:Hide() end
        return
    end
    if not marker or marker:GetParent()~=plate then
        if marker then marker:Hide() end
        if InCombatLockdown() then return end
        marker=plate.toonKitJourneyMarker
        if not marker then
            marker=CreateFrame("Frame",nil,plate)
            marker:SetSize(23,23);marker:SetPoint("BOTTOM",plate,"TOP",0,5)
            marker:SetFrameLevel(plate:GetFrameLevel()+10)
            local icon=marker:CreateTexture(nil,"OVERLAY")
            icon:SetAllPoints();arrowTexture(icon)
            icon:SetRotation(math.pi);icon:SetVertexColor(1,.8,.22,1)
            plate.toonKitJourneyMarker=marker
        end
        plateMarkers[unit]=marker
    end
    marker:Show()
end
local function refreshContacts()
    local goal=N.goal
    local point=activePoint()
    local contact=goal and point==N.point and point
        and (goal.t=="accept" or goal.t=="turnin" or goal.t=="train" or goal.t=="turninitem")
    local custom=point and point==ns.char.customWaypoint and point
    N.contactID=custom and custom.npc or contact and (point.npc or goal.npc) or nil
    N.contactName=custom and custom.npcName or contact and (point.npcName or goal.npcName) or nil
    for unit in pairs(plateTokens) do markContact(unit) end
end
ns.On("NAME_PLATE_UNIT_ADDED",function(unit) plateTokens[unit]=true;markContact(unit) end)
ns.On("NAME_PLATE_UNIT_REMOVED",function(unit)
    plateTokens[unit]=nil
    if plateMarkers[unit] then plateMarkers[unit]:Hide();plateMarkers[unit]=nil end
end)
ns.On("PLAYER_REGEN_ENABLED",refreshContacts)
local function navigationText(f,text)
    if f.lastNavigationText==text and not f.captionChanged then return end
    f.captionChanged=nil
    f.lastNavigationText=text
    local top=math.max(72,56+math.ceil(f.arrowCaption:GetStringHeight()))
    f.navigation:ClearAllPoints();f.navigation:SetPoint("TOP",0,-top)
    f.navigation:SetText(ns.UI.DisplayText(text));f.navigation:SetHeight(0)
    local height=math.max(18,f.navigation:GetStringHeight()+4)
    f.navigation:SetHeight(height);f:SetHeight(top+2+height)
end
function N.Display()
    if N.frame then return N.frame end
    if not ns.UI or not ns.db then return end
    local f=CreateFrame("Frame",nil,UIParent);N.frame=f
    f:SetSize(320,108);f:SetPoint("TOP",UIParent,"TOP",0,-120);f:SetClampedToScreen(true);f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton");f:SetFrameStrata("MEDIUM")
    local p=ns.db.settings.positions.navigation
    if p then f:ClearAllPoints();f:SetPoint(p.point,UIParent,p.relative,p.x,p.y) end
    f:SetScript("OnDragStart",function(self) if not ns.db.settings.locked then self:StartMoving() end end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing();local point,_,relative,x,y=self:GetPoint();ns.db.settings.positions.navigation={point=point,relative=relative,x=x,y=y} end)
    f:SetScript("OnMouseUp",function(_,button)
        if button=="RightButton" and ns.char then
            if ns.char.customWaypoint then N.ClearCustomWaypoint()
            elseif ns.Gathering and ns.Gathering.Target() then ns.Gathering.Pause() end
        end
    end)
    f.arrow=f:CreateTexture(nil,"ARTWORK");f.arrow:SetPoint("CENTER",f,"TOP",0,-24);arrowTexture(f.arrow,true)
    f:SetScript("OnUpdate",function(self,elapsed)
        if not self.targetRotation or not self.arrow:IsShown() then return end
        local angle=self.drawnRotation or self.targetRotation
        local remaining=(self.targetRotation-angle+math.pi)%fullTurn-math.pi
        if math.abs(remaining)<.002 then
            if self.drawnRotation==self.targetRotation then return end
            angle=self.targetRotation
        else angle=(angle+remaining*math.min(1,elapsed*18))%fullTurn end
        self.drawnRotation=angle
        self.arrow:SetRotation(angle)
    end)
    f.elevation=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge");f.elevation:SetPoint("CENTER",f,"TOP",0,-24)
    f.arrowCaption=ns.UI.Label(f,"",0,0,320,"GameFontHighlightSmall");f.arrowCaption:ClearAllPoints();f.arrowCaption:SetPoint("TOP",0,-51);f.arrowCaption:SetJustifyH("CENTER")
    f.navigation=ns.UI.Label(f,"",0,0,320,"GameFontNormal");f.navigation:ClearAllPoints();f.navigation:SetPoint("TOP",0,-72);f.navigation:SetJustifyH("CENTER")
    ns.UI.Tooltip(f,"Waypoint navigation",{"Right-click to pause gathering or clear a custom waypoint.","Drag to move independently of the field guide.","Follow the path shows a walking route. Direct bearing points at the map coordinates."})
    return f
end
local function reachedApproach(via,destination,current)
    local here=Walking.Position(current)
    local w,h=Walking.Scale(current)
    if not here or not w or not h then return false end
    local distance=((here.x-via.x)*w)^2+((here.y-via.y)*h)^2
    local dz=Walking.HeightDelta(via)
    if distance<=(via.hint and 6 or 12)^2 and (not dz or math.abs(dz)<5) then return true end
    -- A cellar landing and a room above it can share XY. Crossing the inn
    -- threshold alone does not mean the player reached the cellar stairs.
    local goalHeight=Walking.HeightDelta(destination)
    local nearGoal=((here.x-destination.x)*w)^2+((here.y-destination.y)*h)^2<=18^2
    if via.access or via.z then return nearGoal and goalHeight and math.abs(goalHeight)<4 end
    return (distance<=80^2 or nearGoal) and type(IsIndoors)=="function" and ns.Safe(IsIndoors())==true
end
local function checkpoint(trail,i,quest)
    local p=trail.steps[i]
    if not p then return end
    return {map=p.map,x=p.x,y=p.y,z=p.z,r=p.r,trailID=trail.id,trailStep=i,questEntrance=quest,
        passage=trail.name.." - "..i.."/"..#trail.steps}
end
function N.FollowTrail(trail,i,quest)
    return N.SetCustomWaypoint(checkpoint(trail,i,quest),false)
end
function N.FollowEntrance(entry,goal,openMap)
    if entry.trailID then return N.FollowTrail(ns.Travel.InteriorTrail(entry.trailID),1,goal.id) end
    return N.SetCustomWaypoint({map=entry.map,x=entry.x,y=entry.y,z=entry.z,hint=entry.hint,kind=entry.kind,access=entry.access,
        passage=entry.label,questEntrance=goal.id or true},openMap)
end
-- Stay on the surveyed road when the zone changes inside the last
-- (or first) tunnel. A new destination always discards this cursor.
local function passTarget(route,current)
    local i,step=route.index,route.step
    local target=route.road[i]
    local here=Walking.Position(current)
    local w,h=Walking.Scale(current)
    -- Resume at a surveyed mouth if the player selected the route
    -- from inside the pass. Do not skip bends based on distant bearings.
    if not route.last and here and w and h then
        local nearest=18^2
        for j,face in ipairs(route.road) do
            if face.map==current then
                local d=((face.x-here.x)*w)^2+((face.y-here.y)*h)^2
                if d<nearest then i,target,nearest=j,face,d end
            end
        end
    end
    if target.map==current and here and w and h
        and ((target.x-here.x)*w)^2+((target.y-here.y)*h)^2<=18^2 then
        i=i+step
        target=route.road[i]
        if not target then return end
        route.index=i
    end
    if route.last~=i then
        local entry=step==1 and i%2==1 or step==-1 and i%2==0
        local first=i==(step==1 and 1 or 8)
        route.hint=entry and (first and "Approach Dun Algaz" or "Follow the road to the next tunnel") or route.road[i-step].hint
        route.target={map=target.map,x=target.x,y=target.y,passStop=true,atCrossing=target.crossing~=nil,
            label=entry and target.label or "Tunnel exit toward "..(step==1 and "Loch Modan" or "Wetlands")}
        route.last=i
    end
    return route.target,route.hint
end
function N.Pulse(arrowOnly)
    local now=GetTime()
    if not arrowOnly and ns.Travel and ns.Travel.ObserveCrossing and N.moving~=false then
        if not N.crossingAt or now-N.crossingAt>=.25 then N.crossingAt=now;ns.Travel.ObserveCrossing() end
    end
    local model=ns.DungeonModel
    if model and model.Following() then
        local angle,label,caption=model.Bearing()
        if angle~=nil then
            local frame=N.Display()
            if not frame then return end
            frame:SetShown(angle~=false or label~=nil)
            local heading=angle and caption or label
            if frame.lastCaption~=heading then
                frame.arrowCaption:SetText(ns.UI.DisplayText(heading or ""))
                frame.lastCaption,frame.captionChanged=heading,true
            end
            if not angle and label then
                frame.targetRotation,frame.drawnRotation=nil,nil
                frame.arrow:Hide();frame.elevation:Hide()
                navigationText(frame,caption or "Follow the marked passage")
            elseif angle then
                frame.map=nil;frame.arrow:Show();frame.elevation:Hide()
                frame.targetRotation=angle%fullTurn
                if frame.lastClose~=false then waypointColor(frame.arrow,false);frame.lastClose=false end
                navigationText(frame,label)
            end
            return
        end
    end
    local destination=activePoint()
    local p,pathCaption,current=destination,nil,nil
    if destination then
        Walking.BeginSample()
        current=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
        if type(current)~="number" then current=nil end
        if destination.gatherIndex then
            destination=ns.Gathering.Advance(current,Walking)
            if not destination then return end
        end
        local trail=destination.trailID and ns.Travel.InteriorTrail(destination.trailID)
        -- Use the parent zone coordinates even when a micro map becomes active.
        if trail and Walking.Position(destination.map) then current=destination.map end
        if destination==ns.char.customWaypoint and (trail or destination.questEntrance) and destination.map==current then
            local here=Walking.Position(current)
            local w,h=Walking.Scale(current)
            local dz=Walking.HeightDelta(destination)
            local radius=destination.r or (trail and 5 or destination.hint and 6 or 12)
            if here and w and h and ((here.x-destination.x)*w)^2+((here.y-destination.y)*h)^2<=radius^2
                and (dz and math.abs(dz)<5 or not dz and not trail) then
                local upcoming=trail and checkpoint(trail,destination.trailStep+1,destination.questEntrance)
                if not upcoming then
                    if N.goal and N.goal.id and N.goal.id==destination.questEntrance then N.passedMouth=true end
                    N.ClearCustomWaypoint()
                    return
                end
                ns.char.customWaypoint=upcoming
                destination=upcoming
                ns.After("waypointGuide",ns.Main.UpdateGuide,.1)
            end
        end
        local leg=N.leg
        local goal=not destination.gatherIndex and destination~=ns.char.customWaypoint and N.goal or nil
        local continuing=leg and leg.pass and leg.destination==destination and leg.goal==goal
            and current==leg.point.to and leg.pass.index==(leg.pass.step==1 and 8 or 7)
        if continuing then leg.current=current end
        -- A road sign can resume Journey on actual arrival without
        -- granting an unsurveyed crossing to the automatic route planner.
        local selectedExit=destination==ns.char.customWaypoint and (destination.connection or destination.approach)
        if selectedExit and ns.Travel.ReachedExit(destination,current)
            and not (leg and leg.destination==destination and leg.pass and leg.current==current)
            and destination.started then
            N.ClearCustomWaypoint()
            ns.After("crossingResume",function() ns.Emit("STATE_CHANGED","location") end)
            return
        end
        if selectedExit and destination.from==current then
            destination.started=true
        end
        if not leg or leg.destination~=destination or leg.current~=current or leg.goal~=goal then
            local next=destination
            if current and current~=destination.map and ns.Travel and not (destination.connection and destination.from==current) then
                local connection=(goal or destination.gatherIndex) and ns.Travel.Connection or ns.Travel.GroundConnection
                next=connection(destination,goal)
            end
            leg={destination=destination,current=current,goal=goal,point=next or destination}
            if leg.point.map==current then leg.pass=ns.Travel.AlgazRoute(leg.point) end
            N.leg=leg
        end
        -- Only steer an active quest on its own map. Visiting an
        -- approach changes the arrow, never the quest or step cursor.
        if not leg.pass and goal and current==destination.map and N.mouth and N.mouth.map==current and not N.passedMouth then
            if reachedApproach(N.mouth,destination,current) then
                N.passedMouth=true
                leg.point=destination
                ns.After("mouthReached",ns.Main.UpdateGuide,.1)
            else
                leg.point=N.mouth
            end
        end
        if not leg.pass and destination==ns.char.customWaypoint and destination.via and current==destination.map then
            local via=destination.via
            if reachedApproach(via,destination,current) then
                destination.via=nil
                leg.point=destination
            else
                leg.point=via
            end
        end
        local passPoint,passHint
        if leg.pass then
            passPoint,passHint=passTarget(leg.pass,current)
            if not passPoint then
                N.leg=nil
                if destination==ns.char.customWaypoint and destination.connection and destination.to==current then
                    N.ClearCustomWaypoint()
                    ns.After("crossingResume",function() ns.Emit("STATE_CHANGED","location") end)
                end
                return
            end
        end
        if N.mapStop~=(passPoint or leg.point) then
            N.mapStop=passPoint or leg.point
            ns.World.RefreshPins()
            if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
        end
        local crossing=leg.point
        if not passPoint and crossing.arrival and crossing.map==current and crossing.to~=current and not leg.entering then
            local here=Walking.Position(current)
            local w,h=Walking.Scale(current)
            if here and w and h and ((here.x-crossing.x)*w)^2+((here.y-crossing.y)*h)^2<=22^2 then
                leg.entering=true
            end
        end
        if passPoint then
            p=Walking.Next(passPoint,current,now)
            pathCaption=passHint
        elseif trail and current==destination.map and destination.trailStep>1 then
            if Walking.route then Walking.Reset() end
            p=destination
            pathCaption=Walking.HeightDelta(p) and "Follow the passage" or "Height unavailable - Select next point in Caves and exits"
        else
            p,pathCaption=Walking.Next(leg.entering and crossing.arrival or crossing,current,now)
        end
        if leg.entering then
            pathCaption=crossing.tunnelHint or crossing.contactHint or crossing.label or crossing.passage or "Continue across the border"
        end
        if not pathCaption and leg.point==N.mouth then
            pathCaption=N.mouth.hint or N.mouth.label or "Follow the approach"
        elseif not pathCaption and leg.point~=destination then
            pathCaption=leg.point.hint or leg.point.label or "Travel to the connection"
        elseif not pathCaption and destination.entrance then
            pathCaption="Approach the entrance"
        end
    else
        N.leg=nil
    end
    local f=p and N.Display() or N.frame
    if not f then return end
    f:SetShown(p~=nil)
    if not p then return end
    if N.displayMap~=p.map or now>=(N.nextMapInfoAt or 0) and not N.displayMapInfo then
        N.displayMap=p.map;N.displayMapInfo=ns.API.Call("C_Map","GetMapInfo",p.map)
        N.nextMapInfoAt=now+1
    end
    local info=N.displayMapInfo
    local prefix=destination.gatherIndex and destination.passage.." - "
        or destination==ns.char.customWaypoint and (destination.passage and destination.passage.." - " or "Waypoint: ") or p.handoff and "Travel handoff: " or ""
    local name=info and ns.Safe(info.name) or "Map #"..p.map
    local pos=Walking.Position(p.map)
    local metric=p
    if not pos then
        local projected=Walking.BearingPoint(p,current)
        if projected then metric=projected;pos=Walking.Position(projected.map) end
    end
    local x,y=pos and pos.x,pos and pos.y
    local rise=pos and Walking.HeightDelta(p)
    local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing())
    local w,h=Walking.Scale(metric.map)
    if f.map==p.map and f.targetX==p.x and f.targetY==p.y and f.x==x and f.y==y
        and f.facing==facing and f.w==w and f.h==h and f.prefix==prefix and f.mapName==name
        and f.pathCaption==pathCaption and f.rise==rise and f.metricMap==metric.map and f.contactName==N.contactName then return end
    f.map,f.targetX,f.targetY,f.x,f.y=p.map,p.x,p.y,x,y
    f.facing,f.w,f.h,f.prefix,f.mapName=facing,w,h,prefix,name
    f.pathCaption,f.rise=pathCaption,rise
    f.metricMap=metric.map
    f.contactName=N.contactName
    local text=(N.contactName and N.contactName.."  |  " or "")..prefix..name..string.format("  %.1f, %.1f",p.x*100,p.y*100)
    local rotation,close,elevation,caption=nil,false,nil,pathCaption or "Open the map for this destination"
    if x and y and x>=0 and x<=1 and y>=0 and y<=1 then
        local dx,dy=metric.x-x,metric.y-y
        if w and h and w>0 and h>0 then
            dx,dy=dx*w,dy*h
            local yards=math.sqrt(dx^2+dy^2)
            local direction=directions[(math.floor(math.atan2(dx,-dy)*4/math.pi+.5)%8)+1]
            close=yards<(p.trailID and (p.r or 5) or p.hint and 6 or 12)
            local differentHeight=rise and math.abs(rise)>=5
            if yards>=2 then rotation=math.atan2(-dx,-dy)-(facing or 0) end
            text=math.floor(yards+.5).." yd  "..direction.." on map  |  "..text
            caption=pathCaption or (yards<60 and p==destination and destination.contactHint) or "Direct bearing"
            if rotation and facing and not close then
                local turn=(rotation+math.pi)%fullTurn-math.pi
                local degrees=math.floor(math.abs(turn)*180/math.pi+.5)
                local cue=degrees<12 and "Straight ahead" or degrees>160 and "Turn around"
                    or (turn>0 and "Left " or "Right ")..degrees.." deg"
                caption=cue.." - "..caption
            elseif not facing then caption=caption.." - Map north" end
            if differentHeight then
                caption=caption.." - "..math.floor(math.abs(rise)+.5).." yd "..(rise>0 and "above" or "below")
                if close and pathCaption~="Follow the path" then
                    elevation=rise>0 and "Up" or "Down"
                    rotation=nil
                end
                close=false
            elseif close and destination.trailID and p==destination then
                caption=rise and "Continue along the passage" or "Height unavailable - Select next point in Caves and exits"
            elseif close and destination.passage and p==destination then
                caption=destination.contactHint or "At the passage - Right-click to resume"
            elseif close and not pathCaption then
                caption="Near the waypoint"
            end
        elseif dx~=0 or dy~=0 then
            rotation=math.atan2(-dx,-dy)-(facing or 0)
            caption=pathCaption or "Approximate map bearing"
            if not facing then caption=caption.." - Map north" end
        end
    end
    f.arrow:SetShown(rotation~=nil)
    f.elevation:SetText(elevation or "")
    f.elevation:SetShown(elevation~=nil)
    f.targetRotation=rotation and rotation%fullTurn
    if not rotation then f.drawnRotation=nil end
    if rotation and f.lastClose~=close then
        waypointColor(f.arrow,close)
        f.lastClose=close
    end
    if f.lastCaption~=caption then
        f.arrowCaption:SetText(ns.UI.DisplayText(caption or ""));f.lastCaption=caption;f.captionChanged=true
    end
    navigationText(f,text)
end
function N.Stop()
    if N.mapStop then
        N.mapStop=nil;ns.World.RefreshPins()
        if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
    end
    if N.ticker then N.ticker:Cancel(); N.ticker=nil end
    Walking.Reset()
end
function N.UpdateTicker()
    refreshContacts()
    if not activePoint() and not (ns.DungeonModel and ns.DungeonModel.Following()) then
        if N.frame then N.frame:Hide() end
        N.Stop()
        return
    end
    if not N.ticker and C_Timer.NewTicker then
        N.ticker=C_Timer.NewTicker(.1,function() ns.Invoke("navigationPulse",N.Pulse) end)
    end
end
local function matchesWaypoint(pin,point)
    if type(pin)~="table" or not point or ns.Safe(pin.uiMapID)~=point.map then return false end
    local position=ns.Safe(pin.position)
    if not position or type(position.GetXY)~="function" then return false end
    local x,y=position:GetXY();x,y=ns.Safe(x),ns.Safe(y)
    return type(x)=="number" and type(y)=="number" and math.abs(x-point.x)<.00001 and math.abs(y-point.y)<.00001
end
function N.HasManualWaypoint()
    local pin=ns.Safe(ns.API.Call("C_Map","GetUserWaypoint"))
    return pin and not matchesWaypoint(pin,N.guidePin) and not matchesWaypoint(pin,N.customMapPin)
end
function N.ShowDestination(point)
    local pin=ns.Safe(ns.API.Call("C_Map","GetUserWaypoint"))
    if C_Map and type(C_Map.GetUserWaypoint)=="function" and (not pin or matchesWaypoint(pin,N.guidePin)) then
        if ns.API.MapPoint(point.map,point.x,point.y,true) then
            N.guidePin={map=point.map,x=point.x,y=point.y,goal=N.goal and N.goal.id};return true
        end
    end
    return ns.API.OpenMap(point.map)
end
function N.FollowMarker(marker,openMap)
    local p=marker.destination or marker.point
    if not validPoint(p) then return end
    local dest={map=p.map,x=p.x,y=p.y,z=p.z,passage=marker.name,contactHint=ns.Travel.ContactHint(marker.goal)}
    local entry=marker.goal and ns.Travel.QuestApproach(marker.goal)
    if entry and entry.trailID and entry.map==p.map and not ns.Travel.returnDoor then
        return N.FollowEntrance(entry,marker.goal,false)
    end
    if entry and entry.map==p.map and (entry.access or entry.z or not ns.Travel.returnDoor) then
        dest.via={map=entry.map,x=entry.x,y=entry.y,z=entry.z,label=entry.label,access=entry.access,kind=entry.kind,hint=entry.hint}
    end
    return N.SetCustomWaypoint(dest,openMap)
end
function N.SetCustomWaypoint(point,openMap)
    if not ns.char or not validPoint(point) then return false end
    if N.customMapPin and matchesWaypoint(ns.Safe(ns.API.Call("C_Map","GetUserWaypoint")),N.customMapPin) then
        ns.API.Call("C_Map","ClearUserWaypoint")
    end
    N.customMapPin=nil
    if ns.Gathering then ns.Gathering.Pause() end
    ns.char.questFocus=nil;ns.char.customWaypoint=point
    ns.After("waypointGuide",ns.Main.UpdateGuide,.1)
    N.UpdateTicker();N.Pulse(true)
    if openMap and ns.char.customWaypoint==point then
        if ns.API.MapPoint(point.map,point.x,point.y,true) then
            N.customMapPin=point
            N.guidePin=nil
        else ns.API.OpenMap(point.map) end
    end
    return true
end
function N.ClearCustomWaypoint()
    if N.customMapPin and matchesWaypoint(ns.Safe(ns.API.Call("C_Map","GetUserWaypoint")),N.customMapPin) then
        ns.API.Call("C_Map","ClearUserWaypoint")
    end
    N.customMapPin=nil;ns.char.customWaypoint=nil
    ns.After("waypointGuide",ns.Main.UpdateGuide,.1)
    N.UpdateTicker();N.Pulse(true)
end
function N.Refresh()
    if not ns.char then return end
    local goal=ns.Journey.Action()
    if not goal or not N.goal or (goal.id or goal)~=(N.goal.id or N.goal) then N.passedMouth=nil end
    N.goal=goal
    N.mouth=goal and ns.Travel.QuestApproach(goal)
    if not ns.char.customWaypoint then N.leg=nil end
    if N.guidePin and N.guidePin.goal~=(goal and goal.id) then
        if matchesWaypoint(ns.Safe(ns.API.Call("C_Map","GetUserWaypoint")),N.guidePin) and C_Map.ClearUserWaypoint then C_Map.ClearUserWaypoint() end
        N.guidePin=nil
    end
    -- A taxi arrival point is useful on the map, but it is not a walking target.
    N.point=not ns.char.journeyPaused and goal and goal.t~="fly"
        and not ns.Journey.Blocked(goal) and N.Destination(goal) or nil
    N.Pulse();N.UpdateTicker()
end
ns.On("PLAYER_STARTED_MOVING",function() N.moving=true; N.Pulse(); N.UpdateTicker() end)
ns.On("PLAYER_STOPPED_MOVING",function() N.moving=false; N.Pulse(); N.UpdateTicker() end)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"quests","identity","talents","journey","location") then ns.After("navigationRefresh",N.Refresh) end
end)
ns.Listen("SETTINGS_CHANGED",function() ns.After("navigationRefresh",N.Refresh) end)
ns.On("PLAYER_ENTERING_WORLD",function() N.displayMap=nil;N.displayMapInfo=nil end)

local function waypointCommand(message)
    if not ns.char then return end
    message=message:match("^%s*(.-)%s*$")
    if message:lower()=="clear" or message:lower()=="reset" then
        N.ClearCustomWaypoint()
        ns.Message("Waypoint cleared.")
        return
    end
    local coordinates,height=message:match("^(.-)%s+@([+-]?%d+%.?%d*)$")
    if coordinates then message=coordinates end
    local coords="(%d+%.?%d*)%s*[, ]%s*(%d+%.?%d*)$"
    local x,y=message:match("^"..coords)
    local zone,map
    if x then
        map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    else
        zone,x,y=message:match("^(.-)%s+"..coords)
        if zone then map=tonumber(zone) or ns.World.MapForZone(zone) end
    end
    if not x then
        ns.Message("Use /tkway 45.2 61.8, /tkway Zone Name 45.2 61.8, or /tkway reset. Append @height for a known world elevation.")
        return
    end
    local point={map=map,x=tonumber(x)/100,y=tonumber(y)/100,z=tonumber(height)}
    if not validPoint(point) then
        ns.Message("Use a known zone name or map ID and coordinates from 0 to 100.")
        return
    end
    local info=ns.API.Call("C_Map","GetMapInfo",map)
    if not info then
        ns.Message("No map found for that waypoint.")
        return
    end
    N.SetCustomWaypoint(point)
    ns.Message(string.format("Waypoint set in %s at %.1f, %.1f.",ns.Safe(info.name,"Map #"..map),point.x*100,point.y*100))
end
local function registerWaypointCommand()
    local available=true
    for command in pairs(SlashCmdList) do
        local i=1
        while _G["SLASH_"..command..i] do
            if _G["SLASH_"..command..i]:lower()=="/way" then available=false end
            i=i+1
        end
    end
    SLASH_TOONKITWAY1="/tkway"
    if available then SLASH_TOONKITWAY2="/way" end
    SlashCmdList.TOONKITWAY=waypointCommand
end
ns.On("PLAYER_LOGIN",registerWaypointCommand)

ns.On("QUEST_POI_UPDATE",function()
    local goal=N.goal
    if goal and goal.quest and (goal.nativeQuestNavigation or goal.t=="turnin" or goal.t=="complete" and not goal.oi)
        and ns.Guide and ns.Guide:IsShown() and ns.db.settings.guideArrow then
        ns.After("navigationRefresh",N.Refresh,.25)
    end
end)
