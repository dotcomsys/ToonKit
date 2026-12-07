local addonName, ns = ...

-- Forever quest 4763, verified against the Forever quest listing.
-- Object locations are from the bundled Polestar Darkshore route.
local quest=ns.Data.questSupport.quests[4763]
quest.provided={[12346]="Thundris Windweaver gives you the bowl when you accept The Blackwood Corrupted."}
quest.preparation={
    [12347]="Use the Empty Cleansing Bowl at the Auberdine Moonwell.",
    [12341]="Collect from the Blackwood Fruit Stores in the northern furbolg camp.",
    [12342]="Collect from the Blackwood Grain Stores.",
    [12343]="Collect from the Blackwood Nut Stores in the northern furbolg camp.",
}
local rewards={}
for _,item in ipairs(quest.rewards) do
    if not quest.preparation[item] then rewards[#rewards+1]=item end
end
quest.rewards=rewards

ns.Data.blackwoodActions={
    fill={t="use",item=12346,itemName="Empty Cleansing Bowl",map=1439,x=.378,y=.440,
        note=quest.preparation[12347]},
    samples={
        {t="collect",item=12343,itemName="Blackwood Nut Sample",fromKind="object",from="Blackwood Nut Stores", map=1439,x=.5275,y=.3342},
        {t="collect",item=12341,itemName="Blackwood Fruit Sample",fromKind="object",from="Blackwood Fruit Stores",map=1439,x=.5275,y=.3342},
        {t="collect",item=12342,itemName="Blackwood Grain Sample",fromKind="object",from="Blackwood Grain Stores",map=1439,x=.5056,y=.3506},
    },
    summon={t="use",item=12347,itemName="Filled Cleansing Bowl",map=1439,x=.525,y=.334,
        note="Use the filled bowl by the bonfire nearest the river to summon Xabraxxis."},
    talisman={t="collect",item=12355,itemName="Talisman of Corruption",fromKind="object",from="Xabraxxis' Demon Bag",
        map=1439,x=.5233,y=.3319,note="Defeat Xabraxxis and loot his Demon Bag. If you still have your bowl, fill it at Auberdine and gather the three samples before using it by the riverside bonfire."},
}
