local addonName, ns = ...
-- Original primary-tree leveling paths. Indices refer only to the pinned
-- TalentReferences snapshot. Never apply these indices to native traits.
-- Each row holds core priorities, PvP utility, then solo priorities.
ns.Data.treePriorities={
    Arms={"17 13 12 11 8 7 5 3 10 6 2","16 4 6 2","4 6 1"},
    Fury={"17 15 13 10 11 8 9 5 2 4","14 6 7","7 11 3"},
    ProtectionWarrior={"18 17 16 15 10 8 7 6 5 2 4","13 9 3","12 11 1"},
    HolyPaladin={"17 16 14 12 11 10 8 3 4 2","6 4 9","15 5 1"},
    ProtectionPaladin={"16 15 13 11 9 8 7 5 2 1","12 4 14","14 11 3"},
    Retribution={"17 16 15 13 12 11 8 7 5 3 2","14 10 9 1","9 8 2"},
    ["Beast Mastery"]={"16 15 14 13 10 8 7 3 2 1","13 7 4","12 9 5 2"},
    Marksmanship={"16 15 13 11 10 7 6 5 3 1","14 8 2","12 7 5"},
    Survival={"18 17 16 14 11 8 7 5 4 1","12 9 6 3","5 2 1"},
    Assassination={"17 16 14 13 12 11 9 7 6 4 3","15 11 1","2 5 3"},
    Combat={"17 16 15 13 12 11 6 4 2 1","10 9 8 5","8 5 3"},
    Subtlety={"19 18 17 16 15 13 12 8 7 3 1","11 6 5 2","9 4 3"},
    Discipline={"18 17 16 15 14 11 10 9 8 6 3 1","13 12 7","10 5 2"},
    HolyPriest={"17 16 15 13 12 10 8 5 3 2","7 6 4","11 6 5 1"},
    Shadow={"17 16 15 14 12 11 9 8 5 4 1","13 7 6 2","11 8 3"},
    Elemental={"16 15 14 13 12 9 7 5 3 2 1","11 10 8","7 6 1"},
    Enhancement={"18 17 16 15 13 12 9 8 5 2 3","14 10 6 1","7 6 3"},
    RestorationShaman={"16 15 14 13 12 11 10 9 7 5 2 1","8 4 1","9 6 2"},
    Arcane={"19 18 17 16 15 14 11 10 9 7 4 2","13 12 6","8 3 1"},
    Fire={"17 16 14 13 12 10 9 7 4 3 2","15 6 5 1","13 5 3"},
    Frost={"19 18 17 16 14 13 10 9 8 4 3 2","15 7 6 5","11 12 5 2"},
    Affliction={"17 16 15 14 12 11 10 8 7 5 3 2","13 9 4","14 6 1"},
    Demonology={"19 18 17 16 14 12 10 8 7 4 3 2","15 13 5","11 6 1"},
    Destruction={"16 15 14 11 10 7 5 3 2","12 9 8 6","8 4 1"},
    Balance={"16 15 14 13 11 10 9 8 5 4 3 1","7 6 4","9 3 1"},
    Cat={"20 19 17 16 15 14 13 12 10 8 7 2 1","9 5 3","8 3 1"},
    Bear={"20 18 17 16 13 10 9 8 6 4 2 1","9 5 3","8 3 1"},
    RestorationDruid={"16 15 13 12 11 10 9 8 7 6 4 3 1","12 5 2","6 3 2"},
}
