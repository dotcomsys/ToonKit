-- Exercise the shared dock provider, map drawing and both click paths.
local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local T,W,P=ns.Travel,ns.World,ns.DiscoveryPins
local river,tanaris=2548,1446
local map=river
local function near(a,b) return math.abs(a-b)<.00001 end
local function dock(p)
    assert(p.map==river and near(p.x,.806) and near(p.y,.5461))
end
function methods:GetCanvas() return self end
function methods:GetMapID() return map end
function methods:EnumeratePinsByTemplate() return function() end end
function methods:SetTexture(texture) self.texture=texture end
WorldMapFrame=CreateFrame("Frame");WorldMapFrame:SetSize(1000,600)
Minimap=CreateFrame("Frame");Minimap:SetSize(200,200)
GameTooltip=CreateFrame("Frame")
function GameTooltip:AddLine(line) self.hint=line end
function CreateVector2D(x,y) return {GetXY=function() return x,y end} end
C_Map={
    GetBestMapForUnit=function() return river end,
    GetPlayerMapPosition=function() return CreateVector2D(.786,.5461) end,
    GetMapWorldSize=function() return 1000,600 end,
    GetMapInfo=function(id) return {mapType=id==1415 and 2 or 3} end,
    -- Synthetic continent transform. Clicking must still use Riverglades.
    GetWorldPosFromMapPos=function(id,p) if id==river then return 0,p end end,
    GetMapPosFromWorldPos=function(c,p,id)
        if c==0 and id==1415 then
            local x,y=p:GetXY()
            return id,CreateVector2D(x/2,y/2)
        end
    end,
}
C_Minimap={GetViewRadius=function() return 100 end}
local settings={modules={},mapPins=true,mapBoatPins=true,mapTransportPins=false,
    mapGuidePins=false,mapPassagePins=false,mapAccessPins=false,mapWalkExits=false}
ns.db.settings=settings
local point,open
ns.Navigation.SetCustomWaypoint=function(p,show) point,open=p,show end
local function click(button,show)
    assert(button:IsShown() and button.icon.texture:find("PinBoat",1,true))
    button:Fire("OnEnter")
    assert(GameTooltip:GetText()=="Boat to Steamwheedle Port" and GameTooltip.hint=="Board at Powderfuse Port")
    point=nil;button:Fire("OnClick","LeftButton")
    dock(point);assert(open==show and point.dock:find("Powderfuse Port",1,true))
end
for _,faction in ipairs({"Alliance","Horde"}) do
    ns.State.faction=faction
    local back=T.Transport({map=tanaris},river)
    assert(back.kind=="boat" and back.target=="Steamwheedle Port" and back.nextMap==tanaris)
    dock(back.point)
    local outbound=T.Transport({map=river},tanaris)
    assert(outbound.kind=="boat" and outbound.target=="Powderfuse Port" and outbound.point.map==tanaris)
    assert(near(outbound.point.x,.686) and near(outbound.point.y,.230))
    map=river;W.DrawPins();P.Rebuild()
    assert(W.pinSummary.pins==1 and #P.points==1)
    assert(near(W.pins[1].points.CENTER[4],806) and near(W.pins[1].points.CENTER[5],-327.66))
    assert(P.buttons[1].pinX==20 and P.buttons[1].pinY==0)
    click(W.pins[1],true);click(P.buttons[1],false)
    map=1415;W.DrawPins()
    assert(W.pinSummary.pins==1 and near(W.pins[1].points.CENTER[4],403))
    click(W.pins[1],true)
    settings.mapBoatPins=false;settings.mapTransportPins=true
    map=river;W.DrawPins();P.Rebuild()
    assert(W.pinSummary.pins==0 and not W.pins[1]:IsShown() and not P.buttons[1]:IsShown())
    settings.mapBoatPins=true;settings.mapTransportPins=false
end
assert(not next(ns.errors))
print("Powderfuse boat, reciprocal routes, faction access, both map surfaces, continent clicks and opt-out passed")
