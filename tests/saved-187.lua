-- A pre-migration account with legacy data, explicit opt-outs and a
-- current character must survive repeated login and profile normalization.
local ns=dofile("tests/load.lua")
local account={
    characters={fixture={foreverIntegration=1,routeMode="manual",route="manual fixture",
        routes={current=11},routeReturn={id="home",mode="manual"},goalProgress={done=true},
        builds={edited={order={1,3}}},collections={found=true},equipmentSpec="manual",
        floorWalks={key={points={1,2,3},direction="return"}},offeredFlights={Horde={one=true}}},
        other={farming={abc="retain"}}},
    settings={foreverIntegration=1,questTrackerScroll=true,theme="bronze",xpDisplay=false,
        guideObjectives=3,flightMapPins=false,mapWalkExits=false,mapBookPins=true,mapAccessPins=true,
        bagRules={{id=4}},bagGroups={{name="Tools"}},positions={main={x=47}},windowScales={main=.85}},
    timedFlights={sample={seconds=131,build=71427}},profiles={saved={scale=.7}},custom="keep"
}
AdventureCompanionDB=account
ToonKitDB={settings={xpDisplay=true,bagColumns=13},timedFlights={older={seconds=27}}}
AdventureCompanionCharacterDB={identity={name="Other"},route="unrelated"}
for pass=1,3 do
    ns.LoadStore();ns.LoadCharacterStore();ns.Preferences.Normalize()
    local db,c=ns.db,ns.char
    assert(db==account and db.custom=="keep" and c==db.characters.fixture)
    assert(db.characters.other.farming.abc=="retain" and db.profiles.saved.scale==.7)
    assert(db.timedFlights.sample.seconds==131 and db.timedFlights.older.seconds==27)
    assert(c.routeMode=="manual" and c.route=="manual fixture" and c.routes.current==11)
    assert(c.routeReturn.id=="home" and c.routeReturn.mode=="manual" and c.goalProgress.done and c.builds.edited.order[2]==3)
    assert(c.equipmentSpec=="manual" and c.collections.found and c.floorWalks.key.direction=="return")
    assert(c.offeredFlights.Horde.one and AdventureCompanionCharacterDB.route=="unrelated")
    local s=db.settings
    assert(not s.xpDisplay and not s.flightMapPins and not s.mapWalkExits and s.mapBookPins and s.mapAccessPins)
    assert(s.windowScales.main==.85 and s.positions.main.x==47 and s.guideObjectives==3 and s.theme=="bronze")
    assert(s.bagColumns==13 and s.bagRules[1].id==4 and s.bagGroups[1].name=="Tools")
    assert(s.questTrackerScroll and not s.partyQuestSync)
end
print("Repeated account, character, manual route, profile, bag, layer, flight and trace migration passed")
