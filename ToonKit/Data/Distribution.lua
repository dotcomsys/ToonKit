local addonName, ns = ...
-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71346. Reuse requires this credit: see NOTICE.txt (GPL-3.0 section 7(b)).
-- Adapted by ToonKit. Catalog links only. See Licenses/ForeverDB.net/NOTICE.txt.
-- Polestar profession routes (GPL-3.0-only). See SOURCE-MANIFEST.json.
local data=ns.Data
data.distributionProfile=true
data.encounterOrder={}
for instance,guide in pairs(data.editorial.encounters) do
    local order={}
    for i,id in ipairs(guide.order) do order[id]=i end
    data.encounterOrder[instance]=order
end
data.recipeThresholds={rows={}}
data.recipeTeachingItems={spells={}}
data.recipeReferences={}
data.recipeTrainerAliases={}
data.recipeUnverifiedOutputs={}
data.reagentRecipeIndex={native=true,items={},amounts={},references={},names={},ranks={},batch={},automatic={},excluded={},skills={
    [129]={name="First Aid",profession="First Aid"},
    [164]={name="Blacksmithing",profession="Blacksmithing"},
    [165]={name="Leatherworking",profession="Leatherworking"},
    [171]={name="Alchemy",profession="Alchemy"},
    [182]={name="Herbalism",profession="Herbalism"},
    [185]={name="Cooking",profession="Cooking"},
    [186]={name="Mining",profession="Mining"},
    [197]={name="Tailoring",profession="Tailoring"},
    [202]={name="Engineering",profession="Engineering"},
    [333]={name="Enchanting",profession="Enchanting"},
    [356]={name="Fishing",profession="Fishing"},
    [393]={name="Skinning",profession="Skinning"},
    [3012]={name="Comprehension",profession="Comprehension"},
}}
data.publishedProfessionPlans={
    [171]={
        {first=1,last=10,polestar=true,spell=1245250,crafts=9,materials={[765]=9,[3371]=9}},
        {first=10,last=55,polestar=true,spell=7183,crafts=45,materials={[765]=45,[2447]=45,[3371]=45}},
        {first=55,last=65,polestar=true,spell=2331,crafts=10,materials={[785]=10,[2447]=10,[3371]=10}},
        {first=65,last=90,polestar=true,spell=2334,crafts=28,materials={[2447]=28,[2449]=56,[3371]=28}},
        {first=90,last=120,polestar=true,spell=3171,crafts=30,materials={[785]=30,[2450]=60,[3371]=30}},
        {first=120,last=130,polestar=true,spell=3173,crafts=10,materials={[785]=10,[3371]=10,[3820]=10}},
        {first=130,last=150,keep=true,polestar=true,spell=7837,crafts=20,materials={[3371]=20,[6359]=40}},
        {first=150,last=165,polestar=true,spell=7845,crafts=15,materials={[3356]=15,[3372]=15,[6371]=30}},
        {first=165,last=195,polestar=true,spell=3452,crafts=36,materials={[3356]=36,[3372]=36,[3820]=36}},
        {first=195,last=225,polestar=true,spell=7259,crafts=36,materials={[3357]=36,[3372]=36,[3820]=36}},
        {first=225,last=235,polestar=true,spell=7259,crafts=26,materials={[3357]=26,[3372]=26,[3820]=26}},
        {first=235,last=250,polestar=true,spell=11465,crafts=15,materials={[3358]=15,[8839]=15,[8925]=15}},
        {first=250,last=260,keep=true,polestar=true,spell=17551,crafts=47,materials={[3372]=47,[13422]=47}},
        {first=260,last=265,polestar=true,spell=11465,crafts=10,materials={[3358]=10,[8839]=10,[8925]=10}},
        {first=265,last=300,polestar=true,spell=17554,crafts=44,materials={[8838]=44,[8925]=44,[13423]=88}},
    },
    [164]={
        {first=1,last=25,polestar=true,spell=2660,crafts=30,materials={[2835]=30}},
        {first=25,last=75,polestar=true,spell=3320,crafts=84,materials={[2835]=168}},
        {first=75,last=84,keep=true,polestar=true,spell=3326,crafts=60,materials={[2836]=120}},
        {first=84,last=95,polestar=true,spell=2668,crafts=11,materials={[2841]=66}},
        {first=95,last=100,polestar=true,spell=2672,crafts=5,materials={[2841]=25,[3478]=10}},
        {first=100,last=115,keep=true,polestar=true,spell=3337,crafts=30,materials={[2838]=90}},
        {first=115,last=125,polestar=true,spell=2672,crafts=10,materials={[2841]=50,[3478]=20}},
        {first=125,last=140,polestar=true,spell=3333,crafts=15,materials={[2841]=120,[2842]=15,[3478]=30}},
        {first=140,last=175,polestar=true,spell=3501,crafts=40,materials={[2605]=40,[3575]=240}},
        {first=175,last=180,keep=true,polestar=true,spell=9920,crafts=8,materials={[7912]=32}},
        {first=180,last=185,polestar=true,spell=9918,crafts=28,materials={[7912]=28}},
        {first=185,last=195,polestar=true,spell=7223,crafts=15,materials={[3486]=30,[3859]=75}},
        {first=195,last=210,polestar=true,spell=9931,crafts=17,materials={[3860]=204}},
        {first=210,last=215,polestar=true,spell=9993,crafts=6,materials={[3860]=72,[3864]=12,[4234]=24,[7966]=6}},
        {first=215,last=225,polestar=true,spell=9961,crafts=10,materials={[3860]=100,[4338]=60}},
        {first=225,last=235,polestar=true,spell=16641,crafts=16,materials={[12365]=16}},
        {first=235,last=240,polestar=true,spell=9968,crafts=11,materials={[3860]=154,[4304]=44}},
        {first=240,last=245,polestar=true,spell=16647,crafts=5,materials={[7909]=5,[8170]=30,[12359]=110}},
        {first=245,last=270,polestar=true,spell=16649,crafts=27,materials={[7910]=27,[12359]=540}},
        {first=270,last=290,polestar=true,spell=16657,crafts=20,materials={[7909]=20,[7910]=20,[12359]=680}},
        {first=290,last=300,polestar=true,spell=16730,crafts=10,materials={[7910]=20,[12359]=440}},
    },
    [185]={
        {first=1,last=50,polestar=true,spell=7751,crafts=55,materials={[6291]=55}},
        {first=50,last=100,polestar=true,spell=7753,crafts=55,materials={[6289]=55}},
        {first=100,last=150,polestar=true,spell=7755,crafts=53,materials={[6308]=53}},
        {first=150,last=175,polestar=true,spell=6500,crafts=28,materials={[2692]=28,[5504]=28}},
        {first=175,last=225,polestar=true,spell=15855,crafts=55,materials={[2692]=55,[12184]=55}},
        {first=225,last=285,polestar=true,spell=18238,crafts=72,materials={[4603]=72}},
        {first=285,last=300,polestar=true,spell=18243,crafts=18,materials={[159]=18,[13759]=18}},
    },
    [333]={
        {first=1,last=2,polestar=true,spell=7421,crafts=1,materials={[6217]=1,[247786]=1}},
        {first=2,last=20,polestar=true,spell=7418,crafts=18,materials={[247786]=18}},
        {first=20,last=70,polestar=true,spell=7420,crafts=50,materials={[10940]=50}},
        {first=70,last=85,polestar=true,spell=7420,crafts=21,materials={[10940]=21}},
        {first=85,last=100,polestar=true,spell=7457,crafts=15,materials={[10940]=30}},
        {first=100,last=109,polestar=true,spell=7771,crafts=9,materials={[10940]=18}},
        {first=109,last=110,polestar=true,spell=7795,crafts=1,materials={[1210]=1,[6338]=1,[10938]=4,[10940]=3}},
        {first=110,last=130,polestar=true,spell=7771,crafts=29,materials={[10940]=58}},
        {first=130,last=150,polestar=true,spell=7863,crafts=20,materials={[10940]=80}},
        {first=150,last=151,polestar=true,spell=13628,crafts=1,materials={[5500]=1,[11082]=1,[11083]=1,[11128]=1}},
        {first=151,last=165,polestar=true,spell=25125,crafts=16,materials={[3372]=16,[11083]=16,[17034]=32}},
        {first=165,last=200,polestar=true,spell=13637,crafts=44,materials={[11083]=44}},
        {first=200,last=201,polestar=true,spell=13702,crafts=1,materials={[7971]=1,[11135]=1,[11137]=1,[11144]=1}},
        {first=201,last=220,polestar=true,spell=25126,crafts=25,materials={[3372]=25,[11137]=25,[17035]=50}},
        {first=220,last=225,polestar=true,spell=13746,crafts=5,materials={[11137]=5}},
        {first=225,last=250,polestar=true,spell=13815,crafts=34,materials={[11137]=34}},
        {first=250,last=270,polestar=true,spell=25127,crafts=26,materials={[8831]=26,[8925]=26,[11176]=26}},
        {first=270,last=275,polestar=true,spell=20017,crafts=5,materials={[11176]=30}},
        {first=275,last=295,polestar=true,spell=25128,crafts=26,materials={[4625]=52,[8925]=26,[16204]=78}},
        {first=295,last=299,polestar=true,spell=20017,crafts=8,materials={[11176]=48}},
        {first=299,last=300,polestar=true,spell=20051,crafts=1,materials={[13926]=1,[14343]=4,[14344]=2,[16203]=4,[16204]=10,[16206]=1}},
    },
    [202]={
        {first=1,last=35,keep=true,polestar=true,spell=3918,crafts=56,materials={[2835]=56}},
        {first=35,last=55,keep=true,polestar=true,spell=3922,crafts=28,materials={[2840]=28}},
        {first=55,last=56,polestar=true,spell=7430,crafts=1,materials={[2840]=6}},
        {first=56,last=75,polestar=true,spell=3923,crafts=28,materials={[2589]=28,[2840]=28,[4357]=56,[4359]=28}},
        {first=75,last=90,keep=true,polestar=true,spell=3929,crafts=51,materials={[2836]=51}},
        {first=90,last=100,polestar=true,spell=3931,crafts=17,materials={[2589]=17,[4364]=51}},
        {first=100,last=105,polestar=true,spell=3973,crafts=5,materials={[2842]=5}},
        {first=105,last=125,keep=true,polestar=true,spell=3938,crafts=25,materials={[2841]=50,[2880]=25}},
        {first=125,last=135,polestar=true,spell=3978,crafts=10,materials={[1206]=10,[4371]=10}},
        {task="prepare",first=135,last=135,spell=3945,crafts=40},
        {first=135,last=150,keep=true,polestar=true,spell=3942,crafts=15,materials={[2592]=15,[2841]=30}},
        {first=150,last=160,keep=true,polestar=true,spell=3953,crafts=15,materials={[2319]=15,[2592]=15,[2841]=30}},
        {first=160,last=175,polestar=true,spell=3955,crafts=15,materials={[2592]=30,[4375]=15,[4377]=30,[4382]=15}},
        {first=175,last=193,keep=true,polestar=true,spell=12585,crafts=61,materials={[7912]=122}},
        {first=193,last=194,polestar=true,spell=12590,crafts=1,materials={[3859]=4}},
        {first=194,last=195,polestar=true,spell=3962,crafts=3,materials={[3575]=3,[4306]=3,[4377]=3}},
        {first=195,last=200,polestar=true,spell=12589,crafts=6,materials={[3860]=18}},
        {first=200,last=215,keep=true,polestar=true,spell=12591,crafts=21,materials={[3860]=21,[4338]=21,[10505]=21}},
        {first=215,last=238,keep=true,polestar=true,spell=12599,crafts=40,materials={[3860]=120}},
        {first=238,last=250,polestar=true,spell=12619,crafts=20,materials={[10505]=40,[10560]=20,[10561]=40}},
        {first=250,last=260,polestar=true,spell=19788,crafts=44,materials={[12365]=88}},
        {first=260,last=286,polestar=true,spell=19791,crafts=28,materials={[12359]=84,[14047]=28}},
        {first=286,last=300,polestar=true,spell=19795,crafts=15,materials={[12359]=90}},
    },
    [129]={
        {first=1,last=40,polestar=true,spell=3275,crafts=50,materials={[2589]=50}},
        {first=40,last=75,polestar=true,spell=3276,crafts=47,materials={[2589]=94}},
        {first=75,last=80,polestar=true,spell=3276,crafts=13,materials={[2589]=26}},
        {first=80,last=115,polestar=true,spell=3277,crafts=52,materials={[2592]=52}},
        {first=115,last=150,polestar=true,spell=3278,crafts=51,materials={[2592]=102}},
        {first=150,last=180,polestar=true,spell=7928,crafts=44,materials={[4306]=44}},
        {first=180,last=210,polestar=true,spell=7929,crafts=44,materials={[4306]=88}},
        {first=210,last=225,polestar=true,spell=10840,crafts=19,materials={[4338]=19}},
        {first=225,last=240,polestar=true,spell=10840,crafts=26,materials={[4338]=26}},
        {first=240,last=260,polestar=true,spell=10841,crafts=30,materials={[4338]=60}},
        {first=260,last=290,polestar=true,spell=18629,crafts=47,materials={[14047]=47}},
        {first=290,last=300,polestar=true,spell=18630,crafts=12,materials={[14047]=24}},
    },
    [165]={
        {first=1,last=30,keep=true,polestar=true,spell=2881,crafts=35,materials={[2934]=105}},
        {first=30,last=40,keep=true,polestar=true,spell=3816,crafts=10,materials={[783]=10,[4289]=10}},
        {first=40,last=60,polestar=true,spell=3756,crafts=20,materials={[2318]=60,[2320]=40}},
        {first=60,last=70,polestar=true,spell=3756,crafts=10,materials={[2318]=30,[2320]=20}},
        {first=70,last=80,polestar=true,spell=3759,crafts=10,materials={[2318]=60,[2320]=20,[4231]=10}},
        {first=80,last=95,keep=true,polestar=true,spell=3817,crafts=20,materials={[4232]=20,[4289]=20}},
        {first=95,last=105,keep=true,polestar=true,spell=3763,crafts=22,materials={[2318]=132,[2320]=44}},
        {first=105,last=125,polestar=true,spell=3766,crafts=20,materials={[2321]=40,[4233]=20,[4246]=20,[4340]=20}},
        {first=125,last=130,keep=true,polestar=true,spell=20649,crafts=8,materials={[2319]=40}},
        {first=130,last=143,keep=true,polestar=true,spell=3818,crafts=25,materials={[4235]=25,[4289]=75}},
        {first=143,last=150,polestar=true,spell=3764,crafts=8,materials={[2319]=112,[2321]=32}},
        {first=150,last=165,polestar=true,spell=7151,crafts=15,materials={[2321]=30,[4234]=120,[4236]=15}},
        {first=165,last=175,polestar=true,spell=7156,crafts=10,materials={[4234]=40,[4236]=10,[4291]=10}},
        {first=175,last=185,polestar=true,spell=6661,crafts=10,materials={[2321]=20,[4234]=140,[7071]=10}},
        {first=185,last=205,polestar=true,spell=10507,crafts=22,materials={[4291]=44,[4304]=110}},
        {first=205,last=235,polestar=true,spell=10548,crafts=36,materials={[4291]=144,[4304]=504}},
        {first=235,last=265,polestar=true,spell=19049,crafts=36,materials={[2325]=36,[8170]=288,[14341]=36}},
        {first=265,last=300,polestar=true,spell=19082,crafts=49,materials={[8170]=686,[14047]=490,[14341]=49}},
    },
    [197]={
        {first=1,last=30,keep=true,polestar=true,spell=2963,crafts=30,materials={[2589]=60}},
        {first=30,last=55,polestar=true,spell=8776,crafts=28,materials={[2320]=28,[2996]=28}},
        {first=55,last=80,keep=true,polestar=true,spell=2964,crafts=37,materials={[2592]=111}},
        {first=80,last=95,polestar=true,spell=2402,crafts=22,materials={[2321]=22,[2997]=22}},
        {first=95,last=100,polestar=true,spell=3848,crafts=5,materials={[2321]=10,[2997]=15}},
        {first=100,last=120,keep=true,polestar=true,spell=3839,crafts=55,materials={[4306]=220}},
        {first=120,last=125,polestar=true,spell=8760,crafts=5,materials={[2321]=5,[4305]=10,[6260]=10}},
        {first=125,last=140,polestar=true,spell=3813,crafts=15,materials={[2321]=45,[4234]=30,[4305]=45}},
        {first=140,last=150,keep=true,polestar=true,spell=3865,crafts=23,materials={[4338]=115}},
        {task="prepare",first=150,last=150,spell=3839,crafts=80},
        {first=150,last=170,polestar=true,spell=8791,crafts=20,materials={[2321]=40,[2604]=40,[4305]=80}},
        {task="prepare",first=170,last=170,spell=3839,crafts=68},
        {first=170,last=185,polestar=true,spell=8799,crafts=17,materials={[2604]=34,[4291]=34,[4305]=68}},
        {task="prepare",first=185,last=185,spell=3865,crafts=21},
        {first=185,last=200,polestar=true,spell=12049,crafts=22,materials={[4291]=66,[4339]=44}},
        {task="prepare",first=200,last=200,spell=3865,crafts=15},
        {first=200,last=205,polestar=true,spell=12074,crafts=5,materials={[4339]=15,[8343]=10}},
        {first=205,last=215,keep=true,polestar=true,spell=18401,crafts=23,materials={[14047]=115}},
        {task="prepare",first=215,last=215,spell=3865,crafts=68},
        {first=215,last=225,polestar=true,spell=12079,crafts=17,materials={[2604]=34,[4339]=68,[8343]=34}},
        {task="prepare",first=225,last=225,spell=18401,crafts=49},
        {first=225,last=240,polestar=true,spell=18402,crafts=24,materials={[14048]=72,[14341]=24}},
        {task="prepare",first=240,last=240,spell=18401,crafts=44},
        {first=240,last=250,polestar=true,spell=18417,crafts=11,materials={[8170]=44,[14048]=44,[14341]=11}},
        {task="prepare",first=250,last=250,spell=18401,crafts=195},
        {first=250,last=280,polestar=true,spell=1257487,crafts=39,materials={[14048]=195,[14227]=39,[14341]=39}},
        {task="prepare",first=280,last=280,spell=18401,crafts=406},
        {first=280,last=300,teaching=14504,polestar=true,spell=18449,crafts=58,materials={[8170]=232,[14048]=406,[14227]=116,[14341]=58}},
    },
}
local index=data.reagentRecipeIndex
-- Informational uses only. Native confirmation and craft quantities stay separate.
index.guideSkills={}
index.catalogSkills={}
index.catalogBuild=71346
index.materialNames={
    [118]="Minor Healing Potion",
    [159]="Refreshing Spring Water",
    [723]="Goretusk Liver",
    [729]="Stringy Vulture Meat",
    [730]="Murloc Eye",
    [731]="Goretusk Snout",
    [765]="Silverleaf",
    [769]="Chunk of Boar Meat",
    [774]="Malachite",
    [783]="Light Hide",
    [785]="Mageroyal",
    [814]="Flask of Oil",
    [818]="Tigerseye",
    [929]="Healing Potion",
    [1015]="Lean Wolf Flank",
    [1080]="Tough Condor Meat",
    [1081]="Crisp Spider Meat",
    [1179]="Ice Cold Milk",
    [1205]="Melon Juice",
    [1206]="Moss Agate",
    [1210]="Shadowgem",
    [1251]="Linen Bandage",
    [1288]="Large Venom Sac",
    [1468]="Murloc Fin",
    [1475]="Small Venom Sac",
    [1529]="Jade",
    [1645]="Moonberry Juice",
    [1705]="Lesser Moonstone",
    [1708]="Sweet Nectar",
    [2251]="Gooey Spider Leg",
    [2289]="Scroll of Strength II",
    [2312]="Fine Leather Gloves",
    [2313]="Medium Armor Kit",
    [2318]="Light Leather",
    [2319]="Medium Leather",
    [2320]="Coarse Thread",
    [2321]="Fine Thread",
    [2324]="Bleach",
    [2325]="Black Dye",
    [2447]="Peacebloom",
    [2449]="Earthroot",
    [2450]="Briarthorn",
    [2452]="Swiftthistle",
    [2453]="Bruiseweed",
    [2454]="Elixir of Minor Strength",
    [2455]="Minor Mana Potion",
    [2457]="Elixir of Minor Agility",
    [2458]="Elixir of Minor Fortitude",
    [2459]="Swiftness Potion",
    [2589]="Linen Cloth",
    [2592]="Wool Cloth",
    [2594]="Flagon of Dwarven Honeymead",
    [2596]="Skin of Dwarven Stout",
    [2604]="Red Dye",
    [2605]="Green Dye",
    [2672]="Stringy Wolf Meat",
    [2673]="Coyote Meat",
    [2674]="Crawler Meat",
    [2675]="Crawler Claw",
    [2677]="Boar Ribs",
    [2678]="Mild Spices",
    [2686]="Thunder Ale",
    [2692]="Hot Spices",
    [2723]="Bottle of Dalaran Noir",
    [2770]="Copper Ore",
    [2771]="Tin Ore",
    [2772]="Iron Ore",
    [2775]="Silver Ore",
    [2776]="Gold Ore",
    [2835]="Rough Stone",
    [2836]="Coarse Stone",
    [2838]="Heavy Stone",
    [2840]="Copper Bar",
    [2841]="Bronze Bar",
    [2842]="Silver Bar",
    [2863]="Coarse Sharpening Stone",
    [2880]="Weak Flux",
    [2886]="Crag Boar Rib",
    [2894]="Rhapsody Malt",
    [2924]="Crocolisk Meat",
    [2934]="Ruined Leather Scraps",
    [2996]="Bolt of Linen Cloth",
    [2997]="Bolt of Woolen Cloth",
    [3013]="Scroll of Protection",
    [3030]="Razor Arrow",
    [3172]="Boar Intestines",
    [3173]="Bear Meat",
    [3174]="Spider Ichor",
    [3182]="Spider's Silk",
    [3355]="Wild Steelbloom",
    [3356]="Kingsblood",
    [3357]="Liferoot",
    [3358]="Khadgar's Whisker",
    [3369]="Grave Moss",
    [3371]="Empty Vial",
    [3372]="Leaded Vial",
    [3383]="Elixir of Wisdom",
    [3385]="Lesser Mana Potion",
    [3389]="Elixir of Lesser Defense",
    [3390]="Elixir of Lesser Agility",
    [3391]="Elixir of Ogre Strength",
    [3404]="Buzzard Wing",
    [3466]="Strong Flux",
    [3470]="Rough Grinding Stone",
    [3478]="Coarse Grinding Stone",
    [3486]="Heavy Grinding Stone",
    [3575]="Iron Bar",
    [3576]="Tin Bar",
    [3577]="Gold Bar",
    [3667]="Tender Crocolisk Meat",
    [3685]="Raptor Egg",
    [3712]="Turtle Meat",
    [3713]="Soothing Spices",
    [3730]="Big Bear Meat",
    [3731]="Lion Meat",
    [3818]="Fadeleaf",
    [3819]="Wintersbite",
    [3820]="Stranglekelp",
    [3821]="Goldthorn",
    [3823]="Lesser Invisibility Potion",
    [3824]="Shadow Oil",
    [3827]="Mana Potion",
    [3829]="Frost Oil",
    [3857]="Coal",
    [3858]="Mithril Ore",
    [3859]="Steel Bar",
    [3860]="Mithril Bar",
    [3864]="Citrine",
    [4096]="Coarse Gorilla Hair",
    [4231]="Cured Light Hide",
    [4232]="Medium Hide",
    [4233]="Cured Medium Hide",
    [4234]="Heavy Leather",
    [4235]="Heavy Hide",
    [4236]="Cured Heavy Hide",
    [4243]="Fine Leather Tunic",
    [4246]="Fine Leather Belt",
    [4255]="Green Leather Armor",
    [4265]="Heavy Armor Kit",
    [4289]="Salt",
    [4291]="Silken Thread",
    [4304]="Thick Leather",
    [4305]="Bolt of Silk Cloth",
    [4306]="Silk Cloth",
    [4337]="Thick Spider's Silk",
    [4338]="Mageweave Cloth",
    [4339]="Bolt of Mageweave",
    [4340]="Gray Dye",
    [4341]="Yellow Dye",
    [4342]="Purple Dye",
    [4357]="Rough Blasting Powder",
    [4359]="Handful of Copper Bolts",
    [4360]="Rough Copper Bomb",
    [4361]="Copper Tube",
    [4363]="Copper Modulator",
    [4364]="Coarse Blasting Powder",
    [4368]="Flying Tiger Goggles",
    [4371]="Bronze Tube",
    [4375]="Whirring Bronze Gizmo",
    [4377]="Heavy Blasting Powder",
    [4380]="Big Bronze Bomb",
    [4382]="Bronze Framework",
    [4385]="Green Tinted Goggles",
    [4387]="Iron Strut",
    [4389]="Gyrochronatom",
    [4394]="Big Iron Bomb",
    [4397]="Gnomish Cloaking Device",
    [4399]="Wooden Stock",
    [4400]="Heavy Stock",
    [4402]="Small Flame Sac",
    [4404]="Silver Contact",
    [4405]="Crude Scope",
    [4407]="Accurate Scope",
    [4461]="Raptor Hide",
    [4470]="Simple Wood",
    [4536]="Shiny Red Apple",
    [4589]="Long Elegant Feather",
    [4603]="Raw Spotted Yellowtail",
    [4605]="Red-speckled Mushroom",
    [4611]="Blue Pearl",
    [4625]="Firebloom",
    [4655]="Giant Clam Meat",
    [5051]="Dig Rat",
    [5082]="Thin Kodo Leather",
    [5116]="Long Tail Feather",
    [5373]="Lucky Charm",
    [5465]="Small Spider Leg",
    [5466]="Scorpid Stinger",
    [5467]="Kodo Meat",
    [5468]="Soft Frenzy Flesh",
    [5469]="Strider Meat",
    [5470]="Thunder Lizard Tail",
    [5471]="Stag Meat",
    [5498]="Small Lustrous Pearl",
    [5500]="Iridescent Pearl",
    [5503]="Clam Meat",
    [5504]="Tangy Clam Meat",
    [5507]="Ornate Spyglass",
    [5633]="Great Rage Potion",
    [5635]="Sharp Claw",
    [5637]="Large Fang",
    [5784]="Slimy Murloc Scale",
    [5785]="Thick Murloc Scale",
    [5966]="Guardian Gloves",
    [6037]="Truesilver Bar",
    [6048]="Shadow Protection Potion",
    [6217]="Copper Rod",
    [6260]="Blue Dye",
    [6261]="Orange Dye",
    [6289]="Raw Longjaw Mud Snapper",
    [6291]="Raw Brilliant Smallfish",
    [6303]="Raw Slitherskin Mackerel",
    [6308]="Raw Bristle Whisker Catfish",
    [6317]="Raw Loch Frenzy",
    [6338]="Silver Rod",
    [6358]="Oily Blackmouth",
    [6359]="Firefin Snapper",
    [6361]="Raw Rainbow Fin Albacore",
    [6362]="Raw Rockscale Cod",
    [6370]="Blackmouth Oil",
    [6371]="Fire Oil",
    [6452]="Anti-Venom",
    [6453]="Strong Anti-Venom",
    [6470]="Deviate Scale",
    [6471]="Perfect Deviate Scale",
    [6522]="Deviate Fish",
    [6530]="Nightcrawlers",
    [6662]="Elixir of Giant Growth",
    [6889]="Small Egg",
    [7067]="Elemental Earth",
    [7068]="Elemental Fire",
    [7069]="Elemental Air",
    [7070]="Elemental Water",
    [7071]="Iron Buckle",
    [7072]="Naga Scale",
    [7075]="Core of Earth",
    [7076]="Essence of Earth",
    [7077]="Heart of Fire",
    [7078]="Essence of Fire",
    [7079]="Globe of Water",
    [7080]="Essence of Water",
    [7081]="Breath of Wind",
    [7082]="Essence of Air",
    [7191]="Fused Wiring",
    [7286]="Black Whelp Scale",
    [7287]="Red Whelp Scale",
    [7387]="Dusky Belt",
    [7392]="Green Whelp Scale",
    [7428]="Shadowcat Hide",
    [7909]="Aquamarine",
    [7910]="Star Ruby",
    [7911]="Truesilver Ore",
    [7912]="Solid Stone",
    [7966]="Solid Grinding Stone",
    [7971]="Black Pearl",
    [7972]="Ichor of Undeath",
    [7974]="Zesty Clam Meat",
    [8146]="Wicked Claw",
    [8150]="Deeprock Salt",
    [8151]="Flask of Mojo",
    [8152]="Flask of Big Mojo",
    [8153]="Wildvine",
    [8154]="Scorpid Scale",
    [8165]="Worn Dragonscale",
    [8167]="Turtle Scale",
    [8168]="Jet Black Feather",
    [8169]="Thick Hide",
    [8170]="Rugged Leather",
    [8171]="Rugged Hide",
    [8172]="Cured Thick Hide",
    [8173]="Thick Armor Kit",
    [8343]="Heavy Silken Thread",
    [8365]="Raw Mithril Head Trout",
    [8368]="Thick Wolfhide",
    [8544]="Mageweave Bandage",
    [8766]="Morning Glory Dew",
    [8831]="Purple Lotus",
    [8836]="Arthas' Tears",
    [8838]="Sungrass",
    [8839]="Blindweed",
    [8845]="Ghost Mushroom",
    [8846]="Gromsblood",
    [8925]="Crystal Vial",
    [8949]="Elixir of Agility",
    [8951]="Elixir of Defense",
    [8959]="Raw Spinefin Halibut",
    [9060]="Inlaid Mithril Cylinder",
    [9061]="Goblin Rocket Fuel",
    [9206]="Elixir of Greater Strength",
    [9210]="Ghost Dye",
    [9224]="Potion of Demon Slaying",
    [9260]="Volatile Rum",
    [9262]="Black Vitriol",
    [10026]="Black Mageweave Boots",
    [10284]="Simple Flour",
    [10285]="Shadow Silk",
    [10286]="Heart of the Wild",
    [10290]="Pink Dye",
    [10308]="Scroll of Intellect IV",
    [10500]="Fire Goggles",
    [10502]="Spellpower Goggles Xtreme",
    [10505]="Solid Blasting Powder",
    [10507]="Solid Dynamite",
    [10518]="Parachute Cloak",
    [10543]="Goblin Construction Helmet",
    [10546]="Deadly Scope",
    [10558]="Gold Power Core",
    [10559]="Mithril Tube",
    [10560]="Unstable Trigger",
    [10561]="Mithril Casing",
    [10576]="Mithril Mechanical Dragonling",
    [10577]="Goblin Mortar",
    [10586]="The Big One",
    [10592]="Catseye Draught",
    [10620]="Thorium Ore",
    [10647]="Engineer's Ink",
    [10648]="Blank Parchment",
    [10938]="Lesser Magic Essence",
    [10939]="Greater Magic Essence",
    [10940]="Strange Dust",
    [10978]="Small Glimmering Shard",
    [10998]="Lesser Astral Essence",
    [11040]="Morrowgrain",
    [11082]="Greater Astral Essence",
    [11083]="Soul Dust",
    [11084]="Large Glimmering Shard",
    [11128]="Golden Rod",
    [11134]="Lesser Mystic Essence",
    [11135]="Greater Mystic Essence",
    [11137]="Vision Dust",
    [11138]="Small Glowing Shard",
    [11139]="Large Glowing Shard",
    [11144]="Truesilver Rod",
    [11174]="Lesser Nether Essence",
    [11175]="Greater Nether Essence",
    [11176]="Dream Dust",
    [11177]="Small Radiant Shard",
    [11178]="Large Radiant Shard",
    [11184]="Blue Power Crystal",
    [11185]="Green Power Crystal",
    [11186]="Red Power Crystal",
    [11188]="Yellow Power Crystal",
    [11291]="Star Wood",
    [11370]="Dark Iron Ore",
    [11371]="Dark Iron Bar",
    [11382]="Blood of the Mountain",
    [11754]="Black Diamond",
    [12037]="Mystery Meat",
    [12184]="Raptor Flesh",
    [12202]="Tiger Meat",
    [12203]="Red Wolf Meat",
    [12204]="Heavy Kodo Meat",
    [12205]="White Spider Meat",
    [12206]="Tender Crab Meat",
    [12207]="Giant Egg",
    [12208]="Tender Wolf Meat",
    [12223]="Meaty Bat Wing",
    [12359]="Thorium Bar",
    [12360]="Arcanite Bar",
    [12361]="Blue Sapphire",
    [12363]="Arcane Crystal",
    [12364]="Huge Emerald",
    [12365]="Dense Stone",
    [12607]="Brilliant Chromatic Scale",
    [12644]="Dense Grinding Stone",
    [12655]="Enchanted Thorium Bar",
    [12662]="Demonic Rune",
    [12735]="Frayed Abomination Stitching",
    [12753]="Skin of Shadow",
    [12799]="Large Opal",
    [12800]="Azerothian Diamond",
    [12803]="Living Essence",
    [12804]="Powerful Mojo",
    [12808]="Essence of Undeath",
    [12809]="Guardian Stone",
    [12810]="Enchanted Leather",
    [12811]="Righteous Orb",
    [12938]="Blood of Heroes",
    [13180]="Stratholme Holy Water",
    [13422]="Stonescale Eel",
    [13423]="Stonescale Oil",
    [13444]="Major Mana Potion",
    [13458]="Greater Nature Protection Potion",
    [13463]="Dreamfoil",
    [13464]="Golden Sansam",
    [13465]="Mountain Silversage",
    [13466]="Plaguebloom",
    [13467]="Icecap",
    [13468]="Black Lotus",
    [13510]="Flask of the Titans",
    [13511]="Flask of Distilled Wisdom",
    [13512]="Flask of Supreme Power",
    [13754]="Raw Glossy Mightfish",
    [13755]="Raw Winter Squid",
    [13756]="Raw Summer Bass",
    [13758]="Raw Redgill",
    [13759]="Raw Nightfin Snapper",
    [13760]="Raw Sunscale Salmon",
    [13888]="Darkclaw Lobster",
    [13889]="Raw Whitescale Salmon",
    [13890]="Raw Plated Armorfish",
    [13893]="Large Raw Mightfish",
    [13926]="Golden Pearl",
    [14044]="Cindercloth Cloak",
    [14047]="Runecloth",
    [14048]="Bolt of Runecloth",
    [14227]="Ironweb Spider Silk",
    [14256]="Felcloth",
    [14341]="Rune Thread",
    [14342]="Mooncloth",
    [14343]="Small Brilliant Shard",
    [14344]="Large Brilliant Shard",
    [14530]="Heavy Runecloth Bandage",
    [15407]="Cured Rugged Hide",
    [15408]="Heavy Scorpid Scale",
    [15409]="Refined Deeprock Salt",
    [15410]="Scale of Onyxia",
    [15412]="Green Dragonscale",
    [15414]="Red Dragonscale",
    [15415]="Blue Dragonscale",
    [15416]="Black Dragonscale",
    [15417]="Devilsaur Leather",
    [15419]="Warbear Leather",
    [15420]="Ironfeather",
    [15422]="Frostsaber Leather",
    [15423]="Chimera Leather",
    [15564]="Rugged Armor Kit",
    [15992]="Dense Blasting Powder",
    [15994]="Thorium Widget",
    [16000]="Thorium Tube",
    [16005]="Dark Iron Bomb",
    [16006]="Delicate Arcanite Converter",
    [16202]="Lesser Eternal Essence",
    [16203]="Greater Eternal Essence",
    [16204]="Illusion Dust",
    [16206]="Arcanite Rod",
    [16583]="Demonic Figurine",
    [17010]="Fiery Core",
    [17011]="Lava Core",
    [17012]="Core Leather",
    [17034]="Maple Seed",
    [17035]="Stranglethorn Seed",
    [17056]="Light Feather",
    [17194]="Holiday Spices",
    [17196]="Holiday Spirits",
    [17202]="Snowball",
    [17203]="Sulfuron Ingot",
    [18240]="Ogre Tannin",
    [18255]="Runn Tum Tuber",
    [18256]="Imbued Vial",
    [18512]="Larval Acid",
    [18562]="Elementium Ore",
    [18567]="Elemental Flux",
    [18631]="Truesilver Transformer",
    [18984]="Dimensional Ripper - Everlook",
    [18986]="Ultrasafe Transporter: Gadgetzan",
    [19441]="Huge Venom Sac",
    [19726]="Bloodvine",
    [19767]="Primal Bat Leather",
    [19768]="Primal Tiger Leather",
    [19774]="Souldarite",
    [19943]="Massive Mojo",
    [20381]="Dreamscale",
    [20424]="Sandworm Meat",
    [20498]="Silithid Chitin",
    [20500]="Light Silithid Carapace",
    [20501]="Heavy Silithid Carapace",
    [20520]="Dark Rune",
    [20725]="Nexus Crystal",
    [21024]="Chimaerok Tenderloin",
    [21071]="Raw Sagefish",
    [21153]="Raw Greater Sagefish",
    [22202]="Small Obsidian Shard",
    [22203]="Large Obsidian Shard",
    [22682]="Frozen Rune",
    [213370]="Irradiated Leather Scraps",
    [213373]="Reflective Scrapmetal",
    [213378]="Unstable Microfilament",
    [213381]="Pile of Tarnished Gears",
    [215430]="Gnomeregan Fallout",
    [227813]="Drinkable Stratholme Holy Water",
    [238737]="Tinkerbox",
    [239016]="Holy Salts",
    [239017]="Exquisite Spices",
    [247786]="Mote of Magic",
    [248815]="Heavy Thorium Ore",
    [248819]="Fel Crystal",
    [248820]="Torbernite",
    [248821]="Demonsage",
    [248822]="Death Lotus",
    [248823]="Marefoil",
    [248824]="Fel Hide",
    [248825]="Fel Leather",
    [249274]="Stranglevine",
    [249391]="Pyrite",
    [249399]="Frilled Lichen",
    [249409]="Cerulean Dye",
    [249410]="Sulfuric Acid",
    [249424]="Rosecap",
    [249425]="Bauxite",
    [249426]="Pitchblende",
    [249427]="Pristine Leather",
    [249428]="Pristine Hide",
    [249429]="Pristine Scale",
    [249430]="Magenta Dye",
    [249431]="Viridian Dye",
    [249432]="Sandpaper",
    [249726]="Azerothium Bar",
    [249796]="Hyjal Berries",
    [251290]="Legionite Bar",
    [251291]="Heavy Thorium Bar",
    [251524]="Whimsyfin",
    [252948]="Cleansed Felbloom",
    [255007]="Golem Isospring",
    [255645]="Swollen Venom Sac",
    [260784]="SAF-T Tabs",
    [260794]="EZ-Thro Wrap",
    [260796]="No Slip SAF-T Padding",
    [260799]="SAF-T Bell",
    [260801]="EZ-Thro Fireproof Fuse",
    [260804]="SAF-T Casing",
    [260808]="EZ-Thro Tru-Trigger",
    [260813]="SAF-T Tube",
    [260815]="EZ-Thro Shell",
    [260823]="Dimensional Transporter - Mt. Hyjal",
    [266138]="Peculiar Fungus",
    [266139]="Incendius' Fury",
    [266140]="Scholomance Ritual Candle",
    [266141]="Radiant Power Crystal",
    [266142]="Smoldering Hide of the Beast",
    [266143]="Hexxed Cloth",
    [272941]="Thick Logs",
    [273125]="Lich's Index Finger",
    [273127]="Golem Heart",
    [273128]="Maker's Spark",
    [273129]="Essence of Anarchy",
    [273130]="Undeath Engine",
    [273131]="Bottled Screams",
    [273295]="Seasonal Fish Steaks",
    [274030]="Malleable Essence of Nature",
}
local function register(source,spell,skill,name,...)
    local skills=source==true and index.guideSkills or index.catalogSkills
    skills[spell]=skill
    index.names[spell]=name
    local profession=index.skills[skill].profession
    for _,item in ipairs({...}) do
        local row=index.references[item] or {}
        index.references[item]=row
        row[profession]=row[profession] or {}
        row[profession][spell]=source
    end
end
local function guide(...) register(true,...) end
local function catalog(...) register("Catalog",...) end
guide(2331,171,"Minor Mana Potion",785,2447,3371)
guide(2334,171,"Elixir of Minor Fortitude",2447,2449,3371)
guide(2402,197,"Woolen Cape",2321,2997)
guide(2657,186,"Smelt Copper",2770)
guide(2659,186,"Smelt Bronze",2840,3576)
guide(2660,164,"Rough Sharpening Stone",2835)
guide(2668,164,"Rough Bronze Leggings",2841)
guide(2672,164,"Patterned Bronze Bracers",2841,3478)
guide(2881,165,"Light Leather",2934)
guide(2963,197,"Bolt of Linen Cloth",2589)
guide(2964,197,"Bolt of Woolen Cloth",2592)
guide(3171,171,"Elixir of Wisdom",785,2450,3371)
guide(3173,171,"Lesser Mana Potion",785,3371,3820)
guide(3275,129,"Linen Bandage",2589)
guide(3276,129,"Heavy Linen Bandage",2589)
guide(3277,129,"Wool Bandage",2592)
guide(3278,129,"Heavy Wool Bandage",2592)
guide(3304,186,"Smelt Tin",2771)
guide(3307,186,"Smelt Iron",2772)
guide(3320,164,"Rough Grinding Stone",2835)
guide(3326,164,"Coarse Grinding Stone",2836)
guide(3333,164,"Silvered Bronze Gauntlets",2841,2842,3478)
guide(3337,164,"Heavy Grinding Stone",2838)
guide(3452,171,"Mana Potion",3356,3372,3820)
guide(3496,164,"Moonsteel Broadsword",1705,3466,3486,3859,4234)
guide(3498,164,"Massive Iron Axe",3466,3486,3575,3577,4234)
guide(3501,164,"Green Iron Bracers",2605,3575)
guide(3569,186,"Smelt Steel",3575,3857)
guide(3756,165,"Embossed Leather Gloves",2318,2320)
guide(3759,165,"Embossed Leather Pants",2318,2320,4231)
guide(3763,165,"Fine Leather Belt",2318,2320)
guide(3764,165,"Hillman's Leather Gloves",2319,2321)
guide(3766,165,"Dark Leather Belt",2321,4233,4246,4340)
guide(3813,197,"Small Silk Pack",2321,4234,4305)
guide(3816,165,"Cured Light Hide",783,4289)
guide(3817,165,"Cured Medium Hide",4232,4289)
guide(3818,165,"Cured Heavy Hide",4235,4289)
guide(3839,197,"Bolt of Silk Cloth",4306)
guide(3848,197,"Double-stitched Woolen Shoulders",2321,2997)
guide(3865,197,"Bolt of Mageweave",4338)
guide(3918,202,"Rough Blasting Powder",2835)
guide(3922,202,"Handful of Copper Bolts",2840)
guide(3923,202,"Rough Copper Bomb",2589,2840,4357,4359)
guide(3929,202,"Coarse Blasting Powder",2836)
guide(3931,202,"Coarse Dynamite",2589,4364)
guide(3938,202,"Bronze Tube",2841,2880)
guide(3942,202,"Whirring Bronze Gizmo",2592,2841)
guide(3945,202,"Heavy Blasting Powder",2838)
guide(3953,202,"Bronze Framework",2319,2592,2841)
guide(3955,202,"Explosive Sheep",2592,4375,4377,4382)
guide(3958,202,"Iron Strut",3575)
guide(3961,202,"Gyrochronatom",3575,10558)
guide(3962,202,"Iron Grenade",3575,4306,4377)
guide(3965,202,"Advanced Target Dummy",4234,4382,4387,4389)
guide(3967,202,"Big Iron Bomb",3575,4377,4404)
guide(3973,202,"Silver Contact",2842)
guide(3978,202,"Standard Scope",1206,4371)
guide(3979,202,"Accurate Scope",1529,3864,4371)
guide(6500,185,"Goblin Deviled Clams",2692,5504)
guide(6661,165,"Barbaric Harness",2321,4234,7071)
guide(7151,165,"Barbaric Shoulders",2321,4234,4236)
guide(7156,165,"Guardian Gloves",4234,4236,4291)
guide(7183,171,"Elixir of Minor Defense",765,2447,3371)
guide(7223,164,"Golden Scale Bracers",3486,3859)
guide(7259,171,"Nature Protection Potion",3357,3372,3820)
guide(7418,333,"Enchant Bracer - Inferior Stamina",247786)
guide(7420,333,"Enchant Chest - Inferior Stamina",10940)
guide(7421,333,"Runed Copper Rod",6217,247786)
guide(7430,202,"Arclight Spanner",2840)
guide(7457,333,"Enchant Bracer - Minor Stamina",10940)
guide(7751,185,"Brilliant Smallfish",6291)
guide(7752,185,"Slitherskin Mackerel",6303)
guide(7753,185,"Longjaw Mud Snapper",6289)
guide(7755,185,"Bristle Whisker Catfish",6308)
guide(7771,333,"Enchant Cloak - Minor Protection",10940)
guide(7795,333,"Runed Silver Rod",1210,6338,10938,10940)
guide(7837,171,"Fire Oil",3371,6359)
guide(7845,171,"Elixir of Fire Power",3356,3372,6371)
guide(7863,333,"Enchant Boots - Minor Stamina",10940)
guide(7928,129,"Silk Bandage",4306)
guide(7929,129,"Heavy Silk Bandage",4306)
guide(8760,197,"Azure Silk Hood",2321,4305,6260)
guide(8776,197,"Linen Belt",2320,2996)
guide(8791,197,"Crimson Silk Vest",2321,2604,4305)
guide(8799,197,"Crimson Silk Pantaloons",2604,4291,4305)
guide(9916,164,"Steel Breastplate",3486,3859)
guide(9918,164,"Solid Sharpening Stone",7912)
guide(9920,164,"Solid Grinding Stone",7912)
guide(9931,164,"Mithril Plate Pants",3860)
guide(9935,164,"Steel Plate Helm",3859,7966)
guide(9945,164,"Ornate Mithril Pants",3860,6037,7909,7966)
guide(9950,164,"Ornate Mithril Gloves",3860,4338,6037,7966)
guide(9952,164,"Ornate Mithril Shoulders",3860,4304,6037)
guide(9959,164,"Heavy Mithril Breastplate",3860)
guide(9961,164,"Mithril Coif",3860,4338)
guide(9964,164,"Mithril Spurs",3860,7966)
guide(9968,164,"Heavy Mithril Boots",3860,4304)
guide(9972,164,"Ornate Mithril Breastplate",3860,6037,7077,7966)
guide(9979,164,"Ornate Mithril Boots",3860,4304,6037,7909,7966)
guide(9980,164,"Ornate Mithril Helm",3860,6037,7966,7971)
guide(9993,164,"Heavy Mithril Axe",3860,3864,4234,7966)
guide(10001,164,"Big Black Mace",1210,3860,4304,7966,7971)
guide(10097,186,"Smelt Mithril",3858)
guide(10482,165,"Cured Thick Hide",8150,8169)
guide(10487,165,"Thick Armor Kit",4291,4304)
guide(10499,165,"Nightscape Tunic",4291,4304)
guide(10507,165,"Nightscape Headband",4291,4304)
guide(10509,165,"Turtle Scale Gloves",4304,8167,8343)
guide(10511,165,"Turtle Scale Breastplate",4304,8167,8343)
guide(10518,165,"Turtle Scale Bracers",4304,8167,8343)
guide(10525,165,"Tough Scorpid Breastplate",4291,4304,8154)
guide(10542,165,"Tough Scorpid Gloves",4291,4304,8154)
guide(10544,165,"Wild Leather Vest",4304,8153,8172)
guide(10546,165,"Wild Leather Helmet",4304,8153,8172)
guide(10548,165,"Nightscape Pants",4291,4304)
guide(10552,165,"Turtle Scale Helm",4304,8167,8343)
guide(10558,165,"Nightscape Boots",4304,8343)
guide(10840,129,"Mageweave Bandage",4338)
guide(10841,129,"Heavy Mageweave Bandage",4338)
guide(11465,171,"Elixir of Greater Intellect",3358,8839,8925)
guide(12049,197,"Black Mageweave Leggings",4291,4339)
guide(12074,197,"Black Mageweave Shoulders",4339,8343)
guide(12079,197,"Red Mageweave Bag",2604,4339,8343)
guide(12584,202,"Gold Power Core",3577)
guide(12585,202,"Solid Blasting Powder",7912)
guide(12586,202,"Solid Dynamite",4306,10505)
guide(12589,202,"Mithril Tube",3860)
guide(12590,202,"Gyromatic Micro-Adjustor",3859)
guide(12591,202,"Unstable Trigger",3860,4338,10505)
guide(12599,202,"Mithril Casing",3860)
guide(12619,202,"Hi-Explosive Bomb",10505,10560,10561)
guide(13628,333,"Runed Golden Rod",5500,11082,11083,11128)
guide(13637,333,"Enchant Boots - Lesser Agility",11083)
guide(13702,333,"Runed Truesilver Rod",7971,11135,11137,11144)
guide(13746,333,"Enchant Cloak - Greater Defense",11137)
guide(13815,333,"Enchant Gloves - Agility",11137)
guide(15855,185,"Roast Raptor",2692,12184)
guide(16153,186,"Smelt Thorium",10620)
guide(16641,164,"Dense Sharpening Stone",12365)
guide(16647,164,"Imperial Plate Belt",7909,8170,12359)
guide(16649,164,"Imperial Plate Bracers",7910,12359)
guide(16656,164,"Radiant Boots",7077,12359)
guide(16657,164,"Imperial Plate Boots",7909,7910,12359)
guide(16662,164,"Thorium Leggings",11186,12359)
guide(16725,164,"Radiant Leggings",7077,12359)
guide(16730,164,"Imperial Plate Leggings",7910,12359)
guide(17551,171,"Stonescale Oil",3372,13422)
guide(17554,171,"Elixir of Greater Defense",8838,8925,13423)
guide(18238,185,"Spotted Yellowtail",4603)
guide(18241,185,"Filet of Redgill",13758)
guide(18243,185,"Nightfin Soup",159,13759)
guide(18401,197,"Bolt of Runecloth",14047)
guide(18402,197,"Runecloth Belt",14048,14341)
guide(18417,197,"Runecloth Gloves",8170,14048,14341)
guide(18449,197,"Runecloth Shoulders",8170,14048,14227,14341)
guide(18450,197,"Wizardweave Turban",7910,11176,14048,14341)
guide(18629,129,"Runecloth Bandage",14047)
guide(18630,129,"Heavy Runecloth Bandage",14047)
guide(19049,165,"Wicked Leather Gauntlets",2325,8170,14341)
guide(19082,165,"Runic Leather Headband",8170,14047,14341)
guide(19788,202,"Dense Blasting Powder",12365)
guide(19791,202,"Thorium Widget",12359,14047)
guide(19795,202,"Thorium Tube",12359)
guide(19800,202,"Thorium Shells",12359,15992)
guide(20017,333,"Enchant Shield - Greater Stamina",11176)
guide(20051,333,"Runed Arcanite Rod",13926,14343,14344,16203,16204,16206)
guide(20649,165,"Heavy Leather",2319)
guide(20916,185,"Mithril Headed Trout",8365)
guide(24801,185,"Smoked Desert Dumplings",3713,20424)
guide(25125,333,"Minor Mana Oil",3372,11083,17034)
guide(25126,333,"Lesser Wizard Oil",3372,11137,17035)
guide(25127,333,"Lesser Mana Oil",8831,8925,11176)
guide(25128,333,"Wizard Oil",4625,8925,16204)
guide(1229432,165,"Camp Tent",2318)
guide(1229504,197,"Faction Banner",2320,2996)
guide(1229517,393,"Camp Chair",2318,4470)
guide(1229705,182,"Incense Candle",765,2447)
guide(1229737,185,"Basic Campfire",4470)
guide(1229745,356,"Fish Bowl",3371,6291)
guide(1230117,129,"First Aid Kit",159,1251)
guide(1230161,186,"Lodestone",2835,2840)
guide(1230171,164,"Sharpening Wheel",2835,2840)
guide(1230564,171,"Mana Well",2447,3371)
guide(1230643,333,"Enchanted Lute",4470,10940)
guide(1230656,202,"Reagent Bot",4359,4361)
guide(1245250,171,"Elixir of Minor Force",765,3371)
guide(1257487,197,"Runecloth Cuffs",14048,14227,14341)
-- Earlier Forever catalog references. Never use these as learned spells or quantities.
catalog(2149,165,"Handstitched Leather Boots",2318,2320)
catalog(2152,165,"Light Armor Kit",2318)
catalog(2153,165,"Handstitched Leather Pants",2318,2320)
catalog(2158,165,"Fine Leather Boots",2318,2320)
catalog(2159,165,"Fine Leather Cloak",2318,2321)
catalog(2160,165,"Embossed Leather Vest",2318,2320)
catalog(2161,165,"Embossed Leather Boots",2318,2320)
catalog(2162,165,"Embossed Leather Cloak",2318,2320)
catalog(2163,165,"White Leather Jerkin",2318,2320,2324)
catalog(2164,165,"Fine Leather Gloves",2318,2320,4231)
catalog(2165,165,"Medium Armor Kit",2319,2320)
catalog(2166,165,"Toughened Leather Armor",2319,2321,4231)
catalog(2167,165,"Gray Leather Boots",2319,2321,4340)
catalog(2168,165,"Dark Leather Cloak",2319,2321,4340)
catalog(2169,165,"Dark Leather Tunic",2319,2321,4340)
catalog(2329,171,"Elixir of Minor Strength",765,2449,3371)
catalog(2332,171,"Minor Rejuvenation Potion",785,2447,3371)
catalog(2333,171,"Elixir of Lesser Agility",2452,3355,3372)
catalog(2335,171,"Swiftness Potion",2450,2452,3371)
catalog(2385,197,"Brown Linen Vest",2320,2996)
catalog(2386,197,"Linen Boots",2318,2320,2996)
catalog(2387,197,"Linen Cloak",2320,2996)
catalog(2389,197,"Red Linen Robe",2320,2604,2996)
catalog(2392,197,"Red Linen Shirt",2320,2604,2996)
catalog(2393,197,"White Linen Shirt",2320,2324,2996)
catalog(2394,197,"Blue Linen Shirt",2320,2996,6260)
catalog(2395,197,"Barbaric Linen Vest",2318,2321,2996)
catalog(2396,197,"Green Linen Shirt",2321,2605,2996)
catalog(2397,197,"Reinforced Linen Cape",2320,2996)
catalog(2399,197,"Green Woolen Vest",2321,2605,2997)
catalog(2401,197,"Woolen Boots",2318,2321,2997)
catalog(2403,197,"Gray Woolen Robe",2321,2997,4340)
catalog(2406,197,"Gray Woolen Shirt",2321,2997,4340)
catalog(2538,185,"Charred Wolf Meat",2672)
catalog(2539,185,"Spiced Wolf Meat",2672,2678)
catalog(2540,185,"Roasted Boar Meat",769)
catalog(2541,185,"Coyote Steak",2673)
catalog(2542,185,"Goretusk Liver Pie",723,2678)
catalog(2543,185,"Westfall Stew",729,730,731)
catalog(2544,185,"Crab Cake",2674,2678)
catalog(2545,185,"Cooked Crab Claw",2675,2678)
catalog(2546,185,"Dry Pork Ribs",2677,2678)
catalog(2547,185,"Redridge Goulash",1080,1081)
catalog(2548,185,"Succulent Pork Ribs",2677,2692)
catalog(2549,185,"Seasoned Wolf Kabob",1015,2678)
catalog(2658,186,"Smelt Silver",2775)
catalog(2661,164,"Copper Chain Belt",2840)
catalog(2662,164,"Copper Chain Pants",2840)
catalog(2663,164,"Copper Bracers",2840)
catalog(2664,164,"Runed Copper Bracers",2840,3470)
catalog(2665,164,"Coarse Sharpening Stone",2836)
catalog(2666,164,"Runed Copper Belt",2840)
catalog(2667,164,"Runed Copper Breastplate",1210,2840,3470)
catalog(2670,164,"Rough Bronze Cuirass",2841)
catalog(2673,164,"Silvered Bronze Breastplate",1705,2841,2842,3478)
catalog(2674,164,"Heavy Sharpening Stone",2838)
catalog(2675,164,"Shining Silver Breastplate",1206,1705,2841,2842,5500)
catalog(2737,164,"Copper Mace",2589,2840,2880)
catalog(2738,164,"Copper Axe",2589,2840,2880)
catalog(2739,164,"Copper Shortsword",2589,2840,2880)
catalog(2740,164,"Bronze Mace",2319,2841,2880)
catalog(2741,164,"Bronze Axe",2319,2841,2880)
catalog(2742,164,"Bronze Shortsword",2319,2841,2880)
catalog(2795,185,"Beer Basted Boar Ribs",2886,2894)
catalog(3115,164,"Rough Weightstone",2835)
catalog(3116,164,"Coarse Weightstone",2836)
catalog(3117,164,"Heavy Weightstone",2838)
catalog(3170,171,"Minor Troll's Blood Elixir",2447,2449,3371)
catalog(3172,171,"Minor Magic Resistance Potion",785,3355,3371)
catalog(3174,171,"Potion of Poison Cleansing",1288,2453,3372)
catalog(3175,171,"Limited Invulnerability Potion",8839,8845,8925)
catalog(3176,171,"Lesser Troll's Blood Elixir",2450,2453,3372)
catalog(3177,171,"Elixir of Lesser Defense",3355,3372,3820)
catalog(3188,171,"Elixir of Ogre Strength",2449,3356,3372)
catalog(3230,171,"Elixir of Minor Agility",765,2452,3371)
catalog(3292,164,"Heavy Copper Broadsword",818,2319,2840,2880)
catalog(3293,164,"Copper Battle Axe",774,2318,2840,2880,3470)
catalog(3294,164,"Thick War Axe",2318,2840,2842,2880,3470)
catalog(3295,164,"Deadly Bronze Poniard",1210,2319,2459,2841,3466,3478)
catalog(3296,164,"Heavy Bronze Mace",1206,1210,2319,2841,3466,3478)
catalog(3297,164,"Mighty Iron Hammer",1705,2319,3391,3466,3478,3575)
catalog(3308,186,"Smelt Gold",2776)
catalog(3319,164,"Copper Chain Boots",2840)
catalog(3321,164,"Copper Chain Vest",774,2840,3470)
catalog(3323,164,"Runed Copper Gauntlets",2840,3470)
catalog(3324,164,"Runed Copper Pants",2320,2840,3470)
catalog(3325,164,"Gemmed Copper Gauntlets",774,818,2840)
catalog(3328,164,"Rough Bronze Shoulders",1210,2841,3478)
catalog(3330,164,"Silvered Bronze Shoulders",2841,2842,3478)
catalog(3331,164,"Silvered Bronze Boots",2841,2842,3478)
catalog(3334,164,"Green Iron Boots",1705,2605,3478,3575)
catalog(3336,164,"Green Iron Gauntlets",2605,3478,3575,5498)
catalog(3370,185,"Crocolisk Steak",2678,2924)
catalog(3371,185,"Blood Sausage",3172,3173,3174)
catalog(3372,185,"Murloc Fin Soup",1468,2692)
catalog(3373,185,"Crocolisk Gumbo",2692,3667)
catalog(3376,185,"Curiously Tasty Omelet",2692,3685)
catalog(3377,185,"Gooey Spider Cake",2251,2692)
catalog(3397,185,"Big Bear Steak",2692,3730)
catalog(3398,185,"Hot Lion Chops",2692,3731)
catalog(3399,185,"Tasty Lion Steak",3713,3731)
catalog(3400,185,"Soothing Turtle Bisque",3712,3713)
catalog(3448,171,"Lesser Invisibility Potion",3355,3372,3818)
catalog(3449,171,"Shadow Oil",3369,3372,3818)
catalog(3450,171,"Elixir of Lesser Fortitude",3355,3372,3821)
catalog(3451,171,"Troll's Blood Elixir",2453,3357,3372)
catalog(3453,171,"Draught of Detect Lesser Invisibility",3358,3372,3818)
catalog(3454,171,"Frost Oil",3358,3372,3819)
catalog(3491,164,"Big Bronze Knife",818,2319,2841,2880,3470)
catalog(3492,164,"Hardened Iron Shortsword",1705,3466,3486,3575,4234)
catalog(3493,164,"Jade Serpentblade",1529,3466,3486,3575,4234)
catalog(3494,164,"Solid Iron Maul",2842,3466,3486,3575,4234)
catalog(3495,164,"Golden Iron Destroyer",1705,3466,3486,3575,3577,4234)
catalog(3497,164,"Frost Tiger Blade",1529,3466,3486,3829,3859,4234)
catalog(3500,164,"Shadow Crescent Axe",3466,3486,3824,3859,3864,4234)
catalog(3502,164,"Green Iron Helm",2605,3575,3864)
catalog(3503,164,"Golden Scale Coif",3486,3577,3859)
catalog(3504,164,"Green Iron Shoulders",2605,3486,3575)
catalog(3505,164,"Golden Scale Shoulders",3486,3577,3859)
catalog(3506,164,"Green Iron Leggings",2605,3486,3575)
catalog(3507,164,"Golden Scale Leggings",3486,3575,3577)
catalog(3508,164,"Green Iron Hauberk",1206,1529,3486,3575,4255)
catalog(3511,164,"Golden Scale Cuirass",1529,3486,3577,3859)
catalog(3513,164,"Polished Steel Boots",1705,3486,3859,3864)
catalog(3515,164,"Golden Scale Boots",3486,3577,3859,3864)
catalog(3753,165,"Handstitched Leather Belt",2318,2320)
catalog(3755,197,"Linen Bag",2320,2996)
catalog(3757,197,"Woolen Bag",2321,2997)
catalog(3758,197,"Green Woolen Bag",2321,2605,2997)
catalog(3760,165,"Hillman's Cloak",2321,4234)
catalog(3761,165,"Fine Leather Tunic",2318,2320,4231)
catalog(3762,165,"Hillman's Leather Vest",2320,4231,4243)
catalog(3765,165,"Dark Leather Gloves",2312,2321,4233,4340)
catalog(3767,165,"Hillman's Belt",2319,2321,3383)
catalog(3768,165,"Hillman's Shoulders",2319,2321,4233)
catalog(3769,165,"Dark Leather Shoulders",2319,2321,3390,4340)
catalog(3770,165,"Toughened Leather Gloves",2319,2321,3182,3389,4233)
catalog(3771,165,"Barbaric Gloves",2321,4234,5637)
catalog(3772,165,"Green Leather Armor",2321,2605,4234)
catalog(3773,165,"Guardian Armor",2321,3824,4234,4236)
catalog(3774,165,"Green Leather Belt",2321,2605,4234,4236,7071)
catalog(3775,165,"Guardian Belt",2321,4234,4236,7071)
catalog(3776,165,"Green Leather Bracers",2321,2605,4234,4236)
catalog(3777,165,"Guardian Leather Bracers",4234,4236,4291)
catalog(3778,165,"Gem-studded Leather Belt",1529,2321,3864,4236,5500)
catalog(3779,165,"Barbaric Belt",4096,4234,4236,4291,5633,7071)
catalog(3780,165,"Heavy Armor Kit",2321,4234)
catalog(3840,197,"Heavy Linen Gloves",2320,2996)
catalog(3841,197,"Green Linen Bracers",2320,2605,2996)
catalog(3842,197,"Handstitched Linen Britches",2321,2996)
catalog(3843,197,"Heavy Woolen Gloves",2321,2997)
catalog(3844,197,"Heavy Woolen Cloak",2321,2997,5498)
catalog(3845,197,"Soft-soled Linen Boots",2318,2321,2996)
catalog(3847,197,"Red Woolen Boots",2318,2321,2604,2997)
catalog(3849,197,"Reinforced Woolen Shoulders",2319,2321,2997)
catalog(3850,197,"Heavy Woolen Pants",2321,2997)
catalog(3851,197,"Phoenix Pants",2321,2997,5500)
catalog(3852,197,"Gloves of Meditation",2321,2997,3383)
catalog(3854,197,"Azure Silk Gloves",2321,4234,4305,6260)
catalog(3855,197,"Spidersilk Boots",2319,3182,4305,5500)
catalog(3856,197,"Spider Silk Slippers",2321,3182,4305)
catalog(3857,197,"Enchanter's Cowl",2321,4305,4337)
catalog(3858,197,"Shadow Hood",3824,4291,4305)
catalog(3859,197,"Azure Silk Vest",4305,6260)
catalog(3860,197,"Boots of the Enchanter",4291,4305,4337)
catalog(3861,197,"Long Silken Cloak",3827,4291,4305)
catalog(3862,197,"Icy Cloak",3829,4291,4337,4339)
catalog(3863,197,"Spider Belt",4305,4337,7071)
catalog(3864,197,"Star Belt",3864,4234,4291,4339,7071)
catalog(3866,197,"Stylish Red Shirt",2321,2604,2997)
catalog(3868,197,"Phoenix Gloves",2321,2324,2997,5500)
catalog(3869,197,"Bright Yellow Shirt",2321,4305,4341)
catalog(3870,197,"Dark Silk Shirt",2321,4305,4340)
catalog(3871,197,"Formal White Shirt",2321,2324,4305)
catalog(3872,197,"Rich Purple Silk Shirt",4291,4305,4342)
catalog(3873,197,"Black Swashbuckler's Shirt",2325,4291,4305)
catalog(3914,197,"Brown Linen Pants",2320,2996)
catalog(3915,197,"Brown Linen Shirt",2320,2996)
catalog(3919,202,"Rough Dynamite",2589,4357)
catalog(3920,202,"Crafted Light Shot",2840,4357)
catalog(3924,202,"Copper Tube",2840,2880)
catalog(3925,202,"Rough Boomstick",4359,4361,4399)
catalog(3926,202,"Copper Modulator",2589,2840,4359)
catalog(3928,202,"Mechanical Squirrel",774,2840,4359,4363)
catalog(3930,202,"Crafted Heavy Shot",2840,4364)
catalog(3932,202,"Target Dummy",2592,2841,4359,4363)
catalog(3933,202,"Small Seaforium Charge",159,2318,4363,4364)
catalog(3934,202,"Flying Tiger Goggles",818,2318)
catalog(3936,202,"Deadly Blunderbuss",2319,4359,4361,4399)
catalog(3937,202,"Large Copper Bomb",2840,4364,4404)
catalog(3939,202,"Lovingly Crafted Boomstick",1206,4359,4371,4400)
catalog(3940,202,"Shadow Goggles",1210,2319)
catalog(3941,202,"Small Bronze Bomb",2592,2841,4364,4404)
catalog(3944,202,"Flame Deflector",4375,4402)
catalog(3946,202,"Heavy Dynamite",2592,4377)
catalog(3947,202,"Crafted Solid Shot",2841,4377)
catalog(3949,202,"Silver-plated Shotgun",2842,4371,4375,4400)
catalog(3950,202,"Big Bronze Bomb",2841,4377,4404)
catalog(3952,202,"Minor Recombobulator",1206,2319,4371,4375)
catalog(3954,202,"Moonsight Rifle",1705,4371,4375,4400)
catalog(3956,202,"Green Tinted Goggles",1206,2319,4368)
catalog(3957,202,"Ice Deflector",3829,4375)
catalog(3959,202,"Discombobulator Ray",1529,4306,4371,4375)
catalog(3960,202,"Portable Bronze Mortar",2319,4371,4377,4387)
catalog(3963,202,"Compact Harvest Reaper Kit",4234,4382,4387,4389)
catalog(3966,202,"Craftsman's Monocle",3864,4234)
catalog(3968,202,"Goblin Land Mine",3575,4377,4389)
catalog(3969,202,"Mechanical Dragonling",3864,4382,4387,4389,7191)
catalog(3971,202,"Gnomish Cloaking Device",1529,1705,3864,4389,7191)
catalog(3972,202,"Large Seaforium Charge",159,4234,10505)
catalog(3977,202,"Crude Scope",774,4359,4361)
catalog(4094,185,"Barbecued Buzzard Wing",2692,3404)
catalog(4096,165,"Raptor Hide Harness",2321,4234,4461)
catalog(4097,165,"Raptor Hide Belt",2321,4234,4461)
catalog(4508,171,"Minor Discolored Healing Potion",730,2447,3371)
catalog(4942,171,"Lesser Stoneshield Potion",3372,3821,3858)
catalog(5244,165,"Kodo Hide Bag",2318,2320,5082)
catalog(6412,185,"Kaldorei Spider Kabob",5465)
catalog(6413,185,"Scorpid Surprise",5466)
catalog(6414,185,"Roasted Kodo Meat",2678,5467)
catalog(6415,185,"Fillet of Frenzy",2678,5468)
catalog(6416,185,"Strider Stew",4536,5469)
catalog(6417,185,"Dig Rat Stew",5051)
catalog(6418,185,"Crispy Lizard Tail",2692,5470)
catalog(6419,185,"Lean Venison",2678,5471)
catalog(6458,202,"Ornate Spyglass",1206,4363,4371,4375)
catalog(6499,185,"Boiled Clams",159,5503)
catalog(6501,185,"Clam Chowder",1179,2678,5503)
catalog(6517,164,"Pearl-handled Dagger",2841,3466,3478,5498)
catalog(6518,164,"Iridescent Hammer",2319,2841,3466,3478,5500)
catalog(6521,197,"Pearl-clasped Cloak",2321,2997,5498)
catalog(6617,171,"Rage Potion",2450,3371,5635)
catalog(6618,171,"Great Rage Potion",3356,3372,5637)
catalog(6624,171,"Free Action Potion",3372,3820,6370)
catalog(6686,197,"Red Linen Bag",2321,2604,2996)
catalog(6688,197,"Red Woolen Bag",2321,2604,2997)
catalog(6690,197,"Lesser Wizard's Robe",2321,3182,4305)
catalog(6692,197,"Robes of Arcana",2321,3182,4305)
catalog(6693,197,"Green Silk Pack",2321,2605,4234,4305)
catalog(6695,197,"Black Silk Pack",2321,2325,4305)
catalog(6702,165,"Murloc Scale Belt",2318,2321,5784)
catalog(6703,165,"Murloc Scale Breastplate",2318,2321,4231,5784)
catalog(6704,165,"Thick Murloc Armor",2321,4234,4236,5785)
catalog(6705,165,"Murloc Scale Bracers",4234,4236,4291,5785)
catalog(7126,165,"Handstitched Leather Vest",2318,2320)
catalog(7133,165,"Fine Leather Pants",2319,2321,2997)
catalog(7135,165,"Dark Leather Pants",2319,2321,4340)
catalog(7147,165,"Guardian Pants",2321,4234,4305)
catalog(7149,165,"Barbaric Leggings",1206,2321,4234)
catalog(7153,165,"Guardian Cloak",4234,4291,4305)
catalog(7179,171,"Draught of Water Breathing",3371,3820,6370)
catalog(7213,185,"Giant Clam Scorcho",2692,4655)
catalog(7221,164,"Iron Shield Spike",3478,3575)
catalog(7222,164,"Iron Counterweight",1705,3478,3575)
catalog(7224,164,"Steel Weapon Chain",3486,3859,4234)
catalog(7255,171,"Holy Protection Potion",2452,2453,3371)
catalog(7256,171,"Shadow Protection Potion",3356,3369,3372)
catalog(7257,171,"Fire Protection Potion",3372,4402,6371)
catalog(7258,171,"Frost Protection Potion",3372,3819,3821)
catalog(7408,164,"Heavy Copper Maul",2318,2840,2880)
catalog(7426,333,"Enchant Chest - Minor Absorption",10938)
catalog(7428,333,"Enchant Bracer - Minor Deflect",10938)
catalog(7443,333,"Enchant Chest - Minor Intellect",10938)
catalog(7454,333,"Enchant Cloak - Minor Resistance",10938,10940)
catalog(7623,197,"Brown Linen Robe",2320,2996)
catalog(7624,197,"White Linen Robe",2320,2324,2996)
catalog(7629,197,"Red Linen Vest",2320,2604,2996)
catalog(7630,197,"Blue Linen Vest",2320,2996,6260)
catalog(7633,197,"Blue Linen Robe",2320,2996,6260)
catalog(7639,197,"Blue Overalls",2321,2997,6260)
catalog(7643,197,"Greater Adept's Robe",2321,2604,2997)
catalog(7745,333,"Enchant 2H Weapon - Minor Impact",10940,10978)
catalog(7748,333,"Enchant Chest - Lesser Stamina",10938,10940)
catalog(7754,185,"Loch Frenzy Delight",2678,6317)
catalog(7766,333,"Enchant Bracer - Minor Spirit",10938)
catalog(7776,333,"Enchant Chest - Lesser Intellect",10938)
catalog(7779,333,"Enchant Bracer - Minor Agility",10938,10940)
catalog(7782,333,"Enchant Bracer - Minor Strength",10940)
catalog(7786,333,"Enchant Weapon - Minor Beastslayer",10939,10940)
catalog(7788,333,"Enchant Weapon - Minor Striking",10938,10940,10978)
catalog(7793,333,"Enchant 2H Weapon - Lesser Intellect",10938)
catalog(7817,164,"Rough Bronze Boots",2841,3470)
catalog(7818,164,"Silver Rod",2842,3470)
catalog(7827,185,"Rainbow Fin Albacore",6361)
catalog(7828,185,"Rockscale Cod",6362)
catalog(7836,171,"Blackmouth Oil",3371,6358)
catalog(7841,171,"Swim Speed Potion",2452,3371,6370)
catalog(7857,333,"Enchant Chest - Stamina",10940,10998)
catalog(7859,333,"Enchant Bracer - Lesser Spirit",10998)
catalog(7861,333,"Enchant Cloak - Lesser Fire Resistance",6371,10998)
catalog(7867,333,"Enchant Boots - Minor Agility",10940,10998)
catalog(7892,197,"Stylish Blue Shirt",2321,2997,4340,6260)
catalog(7893,197,"Stylish Green Shirt",2321,2605,2997,4340)
catalog(7934,129,"Anti-Venom",1475)
catalog(7935,129,"Strong Anti-Venom",1288)
catalog(7953,165,"Deviate Scale Cloak",2321,4231,6470)
catalog(7954,165,"Deviate Scale Gloves",2321,6470,6471)
catalog(7955,165,"Deviate Scale Belt",2321,6470,6471)
catalog(8238,185,"Savory Deviate Delight",2678,6522)
catalog(8240,171,"Elixir of Giant Growth",2449,3371,6522)
catalog(8243,202,"Flash Bomb",4306,4377,4611)
catalog(8322,165,"Moonglow Vest",2318,2320,4231,5498)
catalog(8334,202,"Practice Lock",2841,2880,4359)
catalog(8339,202,"EZ-Thro Dynamite",2589,4364,260794)
catalog(8367,164,"Ironforge Breastplate",818,2840,3470)
catalog(8465,197,"Simple Dress",2320,2324,2996,6260)
catalog(8467,197,"White Woolen Dress",2321,2324,2997)
catalog(8483,197,"White Swashbuckler's Shirt",2324,4291,4305)
catalog(8489,197,"Red Swashbuckler's Shirt",2604,4291,4305)
catalog(8604,185,"Herb Baked Egg",2678,6889)
catalog(8607,185,"Smoked Bear Meat",3173)
catalog(8758,197,"Azure Silk Pants",2321,4305,6260)
catalog(8762,197,"Silk Headband",2321,4305)
catalog(8764,197,"Earthen Vest",2321,4305,7067)
catalog(8766,197,"Azure Silk Belt",2321,4305,6260,7070,7071)
catalog(8768,164,"Iron Buckle",3575)
catalog(8770,197,"Robe of Power",4291,4339,7067,7068,7069,7070)
catalog(8772,197,"Crimson Silk Belt",2604,4291,4305,7071)
catalog(8774,197,"Green Silken Shoulders",4291,4305)
catalog(8780,197,"Hands of Darkness",2321,4234,4305,6048)
catalog(8782,197,"Truefaith Gloves",929,2321,4234,4305)
catalog(8784,197,"Green Silk Armor",2605,4291,4305)
catalog(8786,197,"Azure Silk Cloak",2321,4305,6260)
catalog(8789,197,"Crimson Silk Cloak",2604,4291,4305,6371)
catalog(8793,197,"Crimson Silk Shoulders",2604,4291,4305,6371)
catalog(8795,197,"Azure Shoulders",4291,4305,6260,7072)
catalog(8797,197,"Earthen Silk Belt",4234,4291,4305,7067,7071)
catalog(8802,197,"Crimson Silk Robe",2604,3827,4291,4305,7068)
catalog(8804,197,"Crimson Silk Gloves",2604,4291,4304,4305,6371,7068)
catalog(8880,164,"Copper Dagger",2318,2840,2880,3470)
catalog(8895,202,"Goblin Rocket Boots",4234,9061,10026,10559,10560)
catalog(9058,165,"Handstitched Leather Cloak",2318,2320)
catalog(9059,165,"Handstitched Leather Bracers",2318,2320)
catalog(9060,165,"Light Leather Quiver",2318,2320)
catalog(9062,165,"Small Leather Ammo Pouch",2318,2320)
catalog(9064,165,"Rugged Leather Pants",2318,2320)
catalog(9065,165,"Light Leather Bracers",2318,2320)
catalog(9068,165,"Light Leather Pants",2318,2321,4231)
catalog(9070,165,"Black Whelp Cloak",2319,2321,7286)
catalog(9072,165,"Red Whelp Gloves",2319,2321,7287)
catalog(9074,165,"Nimble Leather Gloves",2319,2321,2457)
catalog(9145,165,"Fletcher's Gloves",2319,2321,5116)
catalog(9146,165,"Herbalist's Gloves",2319,2321,3356)
catalog(9147,165,"Earthen Leather Shoulders",2319,2321,7067)
catalog(9148,165,"Pilferer's Gloves",2319,2321,5373)
catalog(9149,165,"Heavy Earthen Gloves",2319,2321,2997,7067)
catalog(9193,165,"Heavy Quiver",2321,4234)
catalog(9194,165,"Heavy Leather Ammo Pouch",2321,4234)
catalog(9195,165,"Dusky Leather Leggings",2321,2325,4234)
catalog(9196,165,"Dusky Leather Armor",2321,3824,4234)
catalog(9197,165,"Green Whelp Armor",2321,4234,7392)
catalog(9198,165,"Frost Leather Cloak",2321,4234,7067,7070)
catalog(9201,165,"Dusky Bracers",2325,4234,4291)
catalog(9202,165,"Green Whelp Bracers",4234,4291,7392)
catalog(9206,165,"Dusky Belt",2325,4234,4305,7071)
catalog(9207,165,"Dusky Boots",3824,4234,4291,7428)
catalog(9208,165,"Swift Boots",2459,4234,4291,4337)
catalog(9269,202,"Gnomish Universal Remote",774,814,818,2841,4375)
catalog(9271,202,"Aquadynamic Fish Attractor",2841,4364,6530)
catalog(9273,202,"Goblin Jumper Cables",814,1210,3575,4306,4375,7191)
catalog(9513,185,"Thistle Tea",159,2452)
catalog(9811,164,"Barbaric Iron Shoulders",1210,3486,3575,5635)
catalog(9813,164,"Barbaric Iron Breastplate",3486,3575)
catalog(9814,164,"Barbaric Iron Helm",3575,5635,5637)
catalog(9818,164,"Barbaric Iron Boots",818,3486,3575,5637)
catalog(9820,164,"Barbaric Iron Gloves",3486,3575,5637)
catalog(9921,164,"Solid Weightstone",7912)
catalog(9926,164,"Heavy Mithril Shoulder",3860,4234)
catalog(9928,164,"Heavy Mithril Gauntlet",3860,4338)
catalog(9933,164,"Heavy Mithril Pants",1705,3860)
catalog(9937,164,"Mithril Plate Bracers",3860,3864)
catalog(9939,164,"Mithril Shield Spike",3860,6037,7966)
catalog(9954,164,"Truesilver Gauntlets",3860,3864,5966,6037,7909,7966)
catalog(9957,164,"Orcish War Leggings",3860,7067)
catalog(9966,164,"Mithril Plate Shoulders",3860,3864,4304)
catalog(9970,164,"Heavy Mithril Helm",3860,7909)
catalog(9974,164,"Truesilver Breastplate",3860,6037,7910,7966,7971)
catalog(9983,164,"Copper Claymore",2318,2840,2880,3470)
catalog(9985,164,"Bronze Warhammer",2319,2841,3466)
catalog(9986,164,"Bronze Greatsword",2319,2841,3466)
catalog(9987,164,"Bronze Battle Axe",2319,2841,3466)
catalog(9995,164,"Blue Glittering Axe",3860,4304,7909,7966)
catalog(9997,164,"Wicked Mithril Blade",3860,4304,6037,7966)
catalog(10003,164,"The Shatterer",1529,3860,3864,4304,6037,7075,7966)
catalog(10005,164,"Dazzling Mithril Rapier",1206,1705,3860,4338,7909,7966)
catalog(10007,164,"Phantom Blade",3823,3860,4304,6037,7081,7909,7966)
catalog(10009,164,"Runed Mithril Hammer",3860,4304,7075,7966)
catalog(10011,164,"Blight",3860,4304,6037,7966,7972)
catalog(10013,164,"Ebon Shiv",3860,4304,6037,7910,7966)
catalog(10015,164,"Truesilver Champion",3860,4304,6037,7081,7910,7966)
catalog(10098,186,"Smelt Truesilver",7911)
catalog(10490,165,"Comfortable Leather Hat",4234,4236,4291)
catalog(10516,165,"Nightscape Shoulders",4291,4304,4338)
catalog(10520,165,"Big Voodoo Robe",4304,8151,8343)
catalog(10529,165,"Wild Leather Shoulders",4304,8153,8172)
catalog(10531,165,"Big Voodoo Mask",4304,8151,8343)
catalog(10533,165,"Tough Scorpid Bracers",4291,4304,8154)
catalog(10554,165,"Tough Scorpid Boots",4291,4304,8154)
catalog(10556,165,"Turtle Scale Leggings",4304,8167,8343)
catalog(10560,165,"Big Voodoo Pants",4304,8152,8343)
catalog(10562,165,"Big Voodoo Cloak",4304,8152,8343)
catalog(10564,165,"Tough Scorpid Shoulders",4304,8154,8343)
catalog(10566,165,"Wild Leather Boots",4304,8153,8172)
catalog(10568,165,"Tough Scorpid Leggings",4304,8154,8343)
catalog(10570,165,"Tough Scorpid Helm",4304,8154,8343)
catalog(10572,165,"Wild Leather Leggings",4304,8153,8172)
catalog(10574,165,"Wild Leather Cloak",4304,8153,8172)
catalog(10619,165,"Dragonscale Gauntlets",4304,8165,8172,8343)
catalog(10621,165,"Wolfshead Helm",4304,8146,8172,8343,8368)
catalog(10630,165,"Gauntlets of the Sea",4304,7075,7079,8172,8343)
catalog(10632,165,"Helm of Fire",4304,7075,7077,8172,8343)
catalog(10647,165,"Feathered Breastplate",4304,7971,8168,8172,8343)
catalog(10650,165,"Dragonscale Breastplate",4304,8165,8172,8343)
catalog(11447,171,"Draught of Water Walking",3357,3372,6370)
catalog(11448,171,"Greater Mana Potion",3358,3372,3821)
catalog(11449,171,"Elixir of Agility",3372,3820,3821)
catalog(11450,171,"Elixir of Defense",3355,3372,3821)
catalog(11451,171,"Oil of Immolation",3821,4625,8925)
catalog(11452,171,"Restorative Potion",3821,7067,8925)
catalog(11453,171,"Magic Resistance Potion",3358,8831,8925)
catalog(11454,164,"Inlaid Mithril Cylinder",3577,3860,6037)
catalog(11456,171,"Goblin Rocket Fuel",3372,4625,9260)
catalog(11458,171,"Wildvine Potion",8153,8831,8925)
catalog(11459,171,"Philosopher's Stone",3575,4625,8831,9262)
catalog(11460,171,"Draught of Detect Undead",8836,8925)
catalog(11461,171,"Arcane Elixir",3821,8839,8925)
catalog(11464,171,"Invisibility Potion",8838,8845,8925)
catalog(11466,171,"Gift of Arthas",8836,8839,8925)
catalog(11467,171,"Elixir of Greater Agility",3821,8838,8925)
catalog(11468,171,"Draught of Dream Vision",8831,8925)
catalog(11472,171,"Elixir of Greater Strength",8838,8846,8925)
catalog(11473,171,"Ghost Dye",4342,8845,8925)
catalog(11476,171,"Elixir of Shadow Power",8845,8925)
catalog(11477,171,"Potion of Demon Slaying",8845,8846,8925)
catalog(11478,171,"Draught of Detect Demon",8846,8925)
catalog(11479,171,"Transmute: Iron to Gold",3575)
catalog(11480,171,"Transmute: Mithril to Truesilver",3860)
catalog(11643,164,"Golden Scale Gauntlets",3486,3577,3859,3864)
catalog(12044,197,"Simple Linen Pants",2320,2996)
catalog(12045,197,"Simple Linen Boots",2318,2320,2996)
catalog(12046,197,"Simple Kilt",2321,2996)
catalog(12047,197,"Colorful Kilt",2321,2604,2997)
catalog(12048,197,"Black Mageweave Vest",4291,4339)
catalog(12050,197,"Black Mageweave Robe",4339,8343)
catalog(12052,197,"Shadoweave Pants",4339,8343,10285)
catalog(12053,197,"Black Mageweave Gloves",4339,8343)
catalog(12055,197,"Shadoweave Robe",4339,8343,10285)
catalog(12056,197,"Red Mageweave Vest",2604,4339,8343)
catalog(12059,197,"White Bandit Mask",2324,4339,8343)
catalog(12060,197,"Red Mageweave Pants",2604,4339,8343)
catalog(12061,197,"Orange Mageweave Shirt",4339,6261,8343)
catalog(12064,197,"Orange Martial Shirt",4339,6261,8343)
catalog(12065,197,"Mageweave Bag",4291,4339)
catalog(12066,197,"Red Mageweave Gloves",2604,4339,8343)
catalog(12067,197,"Dreamweave Gloves",4339,8153,8343,10286)
catalog(12069,197,"Cindercloth Robe",4339,7077,8343)
catalog(12070,197,"Dreamweave Vest",4339,8153,8343,10286)
catalog(12071,197,"Shadoweave Gloves",4339,8343,10285)
catalog(12072,197,"Black Mageweave Headband",4339,8343)
catalog(12073,197,"Black Mageweave Boots",4304,4339,8343)
catalog(12075,197,"Lavender Mageweave Shirt",4339,4342,8343)
catalog(12076,197,"Shadoweave Shoulders",4339,8343,10285)
catalog(12077,197,"Simple Black Dress",2324,2325,4339,8343)
catalog(12078,197,"Red Mageweave Shoulders",2604,4339,8343)
catalog(12080,197,"Pink Mageweave Shirt",4339,8343,10290)
catalog(12081,197,"Admiral's Hat",4339,4589,8343)
catalog(12082,197,"Shadoweave Boots",4304,4339,8343,10285)
catalog(12084,197,"Red Mageweave Headband",2604,4339,8343)
catalog(12085,197,"Tuxedo Shirt",4339,8343)
catalog(12086,197,"Shadoweave Mask",4339,8343,10285)
catalog(12088,197,"Cindercloth Boots",4304,4339,7077,8343)
catalog(12089,197,"Tuxedo Pants",4339,8343)
catalog(12091,197,"White Wedding Dress",2324,4339,8343)
catalog(12092,197,"Dreamweave Circlet",1529,4339,6037,8153,8343,10286)
catalog(12093,197,"Tuxedo Jacket",4339,8343)
catalog(12259,164,"Silvered Bronze Leggings",2841,2842,3478)
catalog(12260,164,"Rough Copper Vest",2840)
catalog(12587,202,"Bright-Eye Goggles",3864,4234)
catalog(12594,202,"Fire Goggles",3864,4234,4385,7068)
catalog(12595,202,"Mithril Blunderbuss",3860,4400,7068,10559,10560)
catalog(12596,202,"Hi-Impact Mithril Slugs",3860,10505)
catalog(12597,202,"Deadly Scope",4304,7909,10559)
catalog(12603,202,"Mithril Frag Bomb",10505,10560,10561)
catalog(12607,202,"Catseye Ultra Goggles",4304,7909,10592)
catalog(12609,171,"Catseye Draught",3372,3818,3821)
catalog(12614,202,"Mithril Heavy-bore Rifle",3860,3864,4400,10559,10560)
catalog(12615,202,"Spellpower Goggles Xtreme",4304,7910)
catalog(12616,202,"Parachute Cloak",4339,10285,10505,10560)
catalog(12617,202,"Deepdive Helmet",774,818,3860,6037,10561)
catalog(12618,202,"Rose Colored Goggles",4304,7910)
catalog(12620,202,"Sniper Scope",6037,7910,10559)
catalog(12621,202,"Mithril Gyro-Shot",3860,10505)
catalog(12622,202,"Green Lens",1529,4304,7909,8153,10286)
catalog(12624,202,"Mithril Mechanical Dragonling",3860,6037,7077,7910,9060,9061)
catalog(12715,202,"Goblin Rocket Fuel Recipe",10647,10648)
catalog(12716,202,"Goblin Mortar",3860,7068,10505,10558,10559)
catalog(12717,202,"Goblin Mining Helmet",3860,3864,7067)
catalog(12718,202,"Goblin Construction Helmet",3860,3864,7068)
catalog(12719,202,"Explosive Arrow",3030,3860,10505)
catalog(12720,202,"Goblin \"Boom\" Box",3860,10505,10558,10561)
catalog(12722,202,"Goblin Radio",3860,4389,10560,10561)
catalog(12754,202,"The Big One",9061,10507,10560,10561)
catalog(12755,202,"Goblin Bomb Dispenser",4407,6037,10505,10560,10561)
catalog(12758,202,"Goblin Rocket Helmet",3860,9061,10543,10560)
catalog(12759,202,"Gnomish Death Ray",7972,9060,10559,10560,12808)
catalog(12760,202,"Goblin Sapper Charge",4338,10505,10560)
catalog(12895,202,"Inlaid Mithril Cylinder Plans",10647,10648)
catalog(12897,202,"Gnomish Goggles",4234,8151,10500,10558,10559)
catalog(12899,202,"Gnomish Shrink Ray",1529,3860,8151,10559,10560)
catalog(12900,202,"Mobile Alarm",3860,10559,10560)
catalog(12902,202,"Gnomish Net-o-Matic Projector",3860,4337,10285,10505,10559)
catalog(12903,202,"Gnomish Harm Prevention Belt",3860,6037,7387,7909,10560)
catalog(12904,202,"Gnomish Ham Radio",3860,4389,10560,10561)
catalog(12905,202,"Gnomish Rocket Boots",4234,4389,10026,10505,10559)
catalog(12906,202,"Gnomish Battle Chicken",1529,3860,6037,9060,10558,10561)
catalog(12907,202,"Gnomish Mind Control Cap",3860,4338,6037,7910,10558)
catalog(12908,202,"Goblin Dragon Gun",3860,6037,9061,10559,10560)
catalog(13028,185,"Goldthorn Tea",159,3821)
catalog(13240,202,"The Mortar: Reloaded",3860,10505,10577)
catalog(13378,333,"Enchant Shield - Minor Stamina",10940,10998)
catalog(13380,333,"Enchant 2H Weapon - Lesser Spirit",10940,10998)
catalog(13419,333,"Enchant Cloak - Minor Agility",10998)
catalog(13421,333,"Enchant Cloak - Lesser Protection",10940,10978)
catalog(13464,333,"Enchant Shield - Lesser Protection",10940,10978)
catalog(13485,333,"Enchant Shield - Lesser Spirit",10940,10998)
catalog(13501,333,"Enchant Bracer - Lesser Stamina",11083)
catalog(13503,333,"Enchant Weapon - Lesser Striking",11083,11084)
catalog(13522,333,"Enchant Cloak - Lesser Shadow Resistance",6048,10998)
catalog(13529,333,"Enchant 2H Weapon - Lesser Impact",11083,11084)
catalog(13536,333,"Enchant Bracer - Lesser Strength",11083)
catalog(13538,333,"Enchant Chest - Lesser Absorption",10940,10998,11084)
catalog(13607,333,"Enchant Chest - Intellect",11082)
catalog(13612,333,"Enchant Gloves - Mining",2772,11083)
catalog(13617,333,"Enchant Gloves - Herbalism",3356,11083)
catalog(13620,333,"Enchant Gloves - Fishing",6370,11083)
catalog(13622,333,"Enchant Bracer - Lesser Intellect",11082)
catalog(13626,333,"Enchant Chest - Minor Stats",10998,11083,11084)
catalog(13631,333,"Enchant Shield - Lesser Stamina",11134)
catalog(13635,333,"Enchant Cloak - Defense",11083,11138)
catalog(13640,333,"Enchant Chest - Greater Stamina",11083)
catalog(13642,333,"Enchant Bracer - Spirit",11134)
catalog(13644,333,"Enchant Boots - Lesser Stamina",11083)
catalog(13646,333,"Enchant Bracer - Lesser Deflection",11083,11134)
catalog(13648,333,"Enchant Bracer - Stamina",11083)
catalog(13653,333,"Enchant Weapon - Lesser Beastslayer",5637,11138)
catalog(13655,333,"Enchant Weapon - Lesser Elemental Slayer",7067,11138)
catalog(13657,333,"Enchant Cloak - Fire Resistance",7068,11134)
catalog(13659,333,"Enchant Shield - Spirit",11134,11137)
catalog(13661,333,"Enchant Bracer - Strength",11137)
catalog(13663,333,"Enchant Chest - Greater Intellect",11134)
catalog(13687,333,"Enchant Boots - Lesser Spirit",11134)
catalog(13689,333,"Enchant Shield - Lesser Block",11135,11137,11139)
catalog(13693,333,"Enchant Weapon - Striking",11135,11139)
catalog(13695,333,"Enchant 2H Weapon - Impact",11137,11139)
catalog(13698,333,"Enchant Gloves - Skinning",7392,11137)
catalog(13700,333,"Enchant Chest - Lesser Stats",11135,11137,11139)
catalog(13794,333,"Enchant Cloak - Resistance",11174)
catalog(13817,333,"Enchant Shield - Stamina",11137)
catalog(13822,333,"Enchant Bracer - Intellect",11174)
catalog(13836,333,"Enchant Boots - Stamina",11137)
catalog(13841,333,"Enchant Gloves - Advanced Mining",6037,11137)
catalog(13846,333,"Enchant Bracer - Greater Spirit",11137,11174)
catalog(13858,333,"Enchant Chest - Superior Stamina",11137)
catalog(13868,333,"Enchant Gloves - Advanced Herbalism",8838,11137)
catalog(13882,333,"Enchant Cloak - Lesser Agility",11174)
catalog(13887,333,"Enchant Gloves - Strength",11137,11174)
catalog(13890,333,"Enchant Boots - Minor Speed",7909,11174,11177)
catalog(13898,333,"Enchant Weapon - Fiery Weapon",7078,11177)
catalog(13905,333,"Enchant Shield - Greater Spirit",11174,11176)
catalog(13915,333,"Enchant Weapon - Demonslaying",9224,11176,11177)
catalog(13917,333,"Enchant Chest - Superior Intellect",11175)
catalog(13931,333,"Enchant Bracer - Deflection",11174,11176)
catalog(13933,333,"Enchant Shield - Frost Resistance",3829,11178)
catalog(13935,333,"Enchant Boots - Agility",11175)
catalog(13937,333,"Enchant 2H Weapon - Greater Impact",11176,11178)
catalog(13939,333,"Enchant Bracer - Greater Strength",11174,11176)
catalog(13941,333,"Enchant Chest - Stats",11175,11176,11178)
catalog(13943,333,"Enchant Weapon - Greater Striking",11175,11178)
catalog(13945,333,"Enchant Bracer - Greater Stamina",11176)
catalog(13947,333,"Enchant Gloves - Riding Skill",11176,11178)
catalog(13948,333,"Enchant Gloves - Minor Haste",8153,11178)
catalog(14293,333,"Lesser Magic Wand",4470,10938)
catalog(14379,164,"Golden Rod",3478,3577)
catalog(14380,164,"Truesilver Rod",3486,6037)
catalog(14807,333,"Greater Magic Wand",4470,10938)
catalog(14809,333,"Lesser Mystic Wand",11134,11291)
catalog(14810,333,"Greater Mystic Wand",11134,11137,11291)
catalog(14891,186,"Smelt Dark Iron",11370)
catalog(14930,165,"Quickdraw Quiver",4291,4304,8172,8949)
catalog(14932,165,"Thick Leather Ammo Pouch",4291,4304,8172,8951)
catalog(15255,202,"Mechanical Repair Kit",3860,4338,10505)
catalog(15292,164,"Dark Iron Pulverizer",7077,11371)
catalog(15293,164,"Dark Iron Mail",7077,11371)
catalog(15294,164,"Dark Iron Sunderer",7077,11371)
catalog(15295,164,"Dark Iron Shoulders",7077,11371)
catalog(15296,164,"Dark Iron Plate",7077,11371)
catalog(15596,333,"Smoking Heart of the Mountain",7078,11382,14343)
catalog(15628,202,"Pet Bombling",3860,4394,7077,7191)
catalog(15633,202,"Lil' Smoky",3860,4389,6037,7075,7191)
catalog(15833,171,"Dreamless Sleep Potion",8831,8925)
catalog(15853,185,"Lean Wolf Steak",1015,2678)
catalog(15856,185,"Hot Wolf Ribs",2692,12203)
catalog(15861,185,"Jungle Stew",159,4536,12202)
catalog(15863,185,"Carrion Surprise",2692,12037)
catalog(15865,185,"Mystery Stew",2596,12037)
catalog(15906,185,"Dragonbreath Chili",2692,4402,12037)
catalog(15910,185,"Heavy Kodo Stew",159,3713,12204)
catalog(15915,185,"Spiced Chili Crab",2692,12206)
catalog(15933,185,"Monster Omelet",3713,12207)
catalog(15935,185,"Crispy Bat Wing",2678,12223)
catalog(15972,164,"Glinting Steel Dagger",1206,3466,3859,4234,7067)
catalog(15973,164,"Searing Golden Blade",3577,3859,4234,7068)
catalog(16639,164,"Dense Grinding Stone",12365)
catalog(16640,164,"Dense Weightstone",12365)
catalog(16642,164,"Thorium Armor",11188,12359,12361)
catalog(16643,164,"Thorium Belt",11186,12359)
catalog(16644,164,"Thorium Bracers",11184,12359)
catalog(16645,164,"Radiant Belt",7077,12359)
catalog(16646,164,"Imperial Plate Shoulders",3864,8170,12359)
catalog(16648,164,"Radiant Breastplate",7077,7910,12359)
catalog(16650,165,"Wildthorn Mail",8153,8170,12364,12803,12810,14341)
catalog(16651,164,"Thorium Shield Spike",7076,12359,12644)
catalog(16652,164,"Thorium Boots",8170,11185,12359)
catalog(16653,164,"Thorium Helm",7910,11188,12359)
catalog(16654,164,"Radiant Gloves",7077,12359)
catalog(16655,164,"Fiery Plate Gauntlets",7078,7910,12359,12655)
catalog(16658,164,"Imperial Plate Helm",7910,12359)
catalog(16659,164,"Radiant Circlet",7077,12359)
catalog(16661,165,"Storm Gauntlets",7080,8170,12361,12810,14341)
catalog(16663,164,"Imperial Plate Chest",7910,12359)
catalog(16664,164,"Runic Plate Shoulders",3577,12359,12360)
catalog(16665,164,"Runic Plate Boots",2842,12359,12360)
catalog(16667,164,"Demon Forged Breastplate",7910,12359,12361,12662)
catalog(16724,164,"Whitesoul Helm",3577,6037,12359,12655,12800)
catalog(16726,164,"Runic Plate Helm",6037,12359,12360,12364)
catalog(16728,165,"Helm of the Great Chief",8168,8170,12364,12799,12810,14341)
catalog(16729,164,"Lionheart Helm",8146,12359,12360,12361,12800)
catalog(16731,164,"Runic Breastplate",7910,12359,12360)
catalog(16732,164,"Runic Plate Leggings",7910,12359,12360)
catalog(16741,164,"Stronghold Gauntlets",7076,12360,12361,12655,12799)
catalog(16742,164,"Enchanted Thorium Helm",7076,12360,12655,12799,12800)
catalog(16744,164,"Enchanted Thorium Leggings",7080,12360,12361,12364,12655)
catalog(16745,164,"Enchanted Thorium Breastplate",7076,7080,12360,12364,12655,12800)
catalog(16746,165,"Invulnerable Mail",12364,12800,12810,14341,249427,249429)
catalog(16969,164,"Ornate Thorium Handaxe",8170,12359,12644,12799)
catalog(16970,164,"Dawn's Edge",7910,8170,12359,12361,12644,12655)
catalog(16971,164,"Huge Thorium Battleaxe",8170,12359,12644)
catalog(16973,164,"Enchanted Battlehammer",8170,12359,12364,12655,12804)
catalog(16978,164,"Blazing Rapier",7077,7078,12644,12655,12800)
catalog(16983,164,"Serenity",12360,12361,12364,12655,12799,12804)
catalog(16984,164,"Volcanic Hammer",7077,7910,8170,12359)
catalog(16985,164,"Corruption",8170,12359,12360,12361,12644,12662,12808)
catalog(16988,164,"Hammer of the Titans",7076,12359,12360,12809,12810)
catalog(16990,164,"Arcanite Champion",12360,12644,12799,12800,12810,12811)
catalog(16991,164,"Annihilator",12359,12360,12364,12644,12808,12810)
catalog(16992,164,"Frostguard",7080,12360,12361,12644,12800,12810)
catalog(16993,164,"Masterwork Stormhammer",7076,12364,12655,12799,12810)
catalog(16994,164,"Arcanite Reaper",12360,12644,12810)
catalog(16995,164,"Heartseeker",7910,12360,12644,12655,12799,12800,12810)
catalog(17180,333,"Enchanted Thorium",11176,12359)
catalog(17181,333,"Enchanted Leather",8170,16202)
catalog(17187,171,"Transmute: Arcanite",12359,12363)
catalog(17552,171,"Mighty Rage Potion",8846,8925)
catalog(17553,171,"Superior Mana Potion",8838,8839,8925)
catalog(17555,171,"Elixir of the Sages",8925,13463,13466)
catalog(17557,171,"Elixir of Brute Force",8846,8925,13466)
catalog(17559,171,"Transmute: Air to Fire",7082)
catalog(17560,171,"Transmute: Fire to Earth",7078)
catalog(17561,171,"Transmute: Earth to Water",7076)
catalog(17562,171,"Transmute: Water to Air",7080)
catalog(17563,171,"Transmute: Undeath to Water",12808)
catalog(17564,171,"Transmute: Water to Undeath",7080)
catalog(17565,171,"Transmute: Life to Earth",12803)
catalog(17566,171,"Transmute: Earth to Life",7076)
catalog(17570,171,"Greater Stoneshield Potion",8925,10620,13423)
catalog(17571,171,"Elixir of the Mongoose",8925,13465,13466)
catalog(17572,171,"Purification Potion",8925,13466,13467)
catalog(17573,171,"Greater Arcane Elixir",8925,13463,13465)
catalog(17574,171,"Greater Fire Protection Potion",7068,8925,13463)
catalog(17575,171,"Greater Frost Protection Potion",7070,8925,13463)
catalog(17576,171,"Greater Nature Protection Potion",7067,8925,13463)
catalog(17577,171,"Greater Arcane Protection Potion",8925,11176,13463)
catalog(17578,171,"Greater Shadow Protection Potion",3824,8925,13463)
catalog(17580,171,"Major Mana Potion",8925,13463,13467)
catalog(17632,171,"Alchemist's Stone",7076,7078,7080,7082,9262,12803,13468)
catalog(17634,171,"Flask of Petrification",8925,13423,13465,13468)
catalog(17635,171,"Flask of the Titans",8846,8925,13423,13468)
catalog(17636,171,"Flask of Distilled Wisdom",8925,13463,13467,13468)
catalog(17637,171,"Flask of Supreme Power",8925,13463,13465,13468)
catalog(17638,171,"Flask of Chromatic Resistance",8925,13465,13467,13468)
catalog(18239,185,"Cooked Glossy Mightfish",3713,13754)
catalog(18240,185,"Grilled Squid",3713,13755)
catalog(18242,185,"Hot Smoked Bass",2692,13756)
catalog(18244,185,"Poached Sunscale Salmon",13760)
catalog(18245,185,"Lobster Stew",159,13888)
catalog(18246,185,"Mightfish Steak",2692,3713,13893)
catalog(18247,185,"Baked Salmon",3713,13889)
catalog(18403,197,"Frostweave Tunic",7079,14048,14341)
catalog(18404,197,"Frostweave Robe",7079,14048,14341)
catalog(18405,197,"Runecloth Bag",8170,14048,14341)
catalog(18406,197,"Runecloth Robe",14048,14227,14341)
catalog(18407,197,"Runecloth Tunic",14048,14227,14341)
catalog(18408,197,"Cindercloth Vest",7077,14048,14341)
catalog(18409,197,"Runecloth Cloak",14048,14227,14341)
catalog(18410,197,"Ghostweave Belt",9210,14048,14227,14341)
catalog(18411,197,"Frostweave Gloves",7080,14048,14341)
catalog(18412,197,"Cindercloth Gloves",7077,14048,14341)
catalog(18413,197,"Ghostweave Gloves",9210,14048,14227,14341)
catalog(18414,197,"Brightcloth Robe",3577,14048,14341)
catalog(18415,197,"Brightcloth Gloves",3577,14048,14341)
catalog(18416,197,"Ghostweave Vest",9210,14048,14227,14341)
catalog(18418,197,"Cindercloth Cloak",7078,14048,14341)
catalog(18419,197,"Felcloth Pants",14048,14256,14341)
catalog(18420,197,"Brightcloth Cloak",3577,14048,14341)
catalog(18421,197,"Wizardweave Leggings",11176,14048,14341)
catalog(18422,197,"Cloak of Fire",7068,7077,7078,14048,14341)
catalog(18423,197,"Runecloth Boots",8170,14048,14227,14341)
catalog(18424,197,"Frostweave Pants",7080,14048,14341)
catalog(18434,197,"Cindercloth Pants",7078,14048,14341)
catalog(18436,197,"Robe of Winter Night",7080,12808,14048,14256,14341)
catalog(18437,197,"Felcloth Boots",8170,14048,14256,14341)
catalog(18438,197,"Runecloth Pants",14048,14227,14341)
catalog(18439,197,"Brightcloth Pants",3577,14048,14227,14341)
catalog(18440,197,"Mooncloth Leggings",14048,14341,14342)
catalog(18441,197,"Ghostweave Pants",9210,14048,14341)
catalog(18442,197,"Felcloth Hood",14048,14256,14341)
catalog(18444,197,"Runecloth Headband",14048,14227,14341)
catalog(18445,197,"Mooncloth Bag",14048,14341,14342,249409,249430,249431)
catalog(18446,197,"Wizardweave Robe",11176,14048,14341)
catalog(18447,197,"Mooncloth Vest",14048,14341,14342)
catalog(18448,197,"Mooncloth Shoulders",14048,14341,14342)
catalog(18451,197,"Felcloth Robe",12662,14048,14256,14341)
catalog(18452,197,"Mooncloth Circlet",12800,12810,14048,14341,14342)
catalog(18453,197,"Felcloth Shoulders",8170,12662,14048,14256,14341)
catalog(18454,197,"Gloves of Spell Mastery",9210,12364,12810,13926,14048,14341,14342,249431)
catalog(18455,197,"Bottomless Bag",14048,14341,14342,14344,249428,249429,249431)
catalog(18456,197,"Truefaith Vestments",9210,12811,13926,14048,14341,14342,249431)
catalog(18457,197,"Robe of the Archmage",7076,7078,7080,7082,14048,14341,249431)
catalog(18458,197,"Robe of the Void",7078,12662,12808,14048,14256,14341,249431)
catalog(18560,197,"Mooncloth",14256)
catalog(19047,165,"Cured Rugged Hide",8171,15409)
catalog(19048,165,"Heavy Scorpid Bracers",8170,14341,15408)
catalog(19050,165,"Green Dragonscale Breastplate",8170,14341,15412)
catalog(19051,165,"Heavy Scorpid Vest",8170,14341,15408)
catalog(19052,165,"Wicked Leather Bracers",2325,8170,14341)
catalog(19053,165,"Chimeric Gloves",8170,14341,15423)
catalog(19054,165,"Red Dragonscale Breastplate",8170,14341,15414)
catalog(19055,165,"Runic Leather Gauntlets",8170,14047,14341)
catalog(19058,165,"Rugged Armor Kit",8170)
catalog(19059,165,"Volcanic Leggings",7075,7078,8170,14341)
catalog(19060,165,"Green Dragonscale Leggings",8170,14341,15412)
catalog(19061,165,"Living Shoulders",8170,12803,14341)
catalog(19062,165,"Ironfeather Shoulders",1529,8170,14341,15420)
catalog(19063,165,"Chimeric Boots",8170,14341,15423)
catalog(19064,165,"Heavy Scorpid Gauntlets",8170,14341,15408)
catalog(19065,165,"Runic Leather Bracers",7971,8170,14047,14341)
catalog(19066,165,"Frostsaber Boots",8170,14341,15422)
catalog(19067,165,"Stormshroud Pants",7080,7082,8170,14341)
catalog(19068,165,"Warbear Harness",8170,14341,15419)
catalog(19070,165,"Heavy Scorpid Belt",8170,14341,15408)
catalog(19071,165,"Wicked Leather Headband",2325,8170,14341)
catalog(19072,165,"Runic Leather Belt",8170,14047,14341)
catalog(19073,165,"Chimeric Leggings",8170,14341,15423)
catalog(19074,165,"Frostsaber Leggings",8170,14341,15422)
catalog(19075,165,"Heavy Scorpid Leggings",8170,14341,15408)
catalog(19076,165,"Volcanic Breastplate",7076,7078,8170,14341)
catalog(19077,165,"Blue Dragonscale Breastplate",8170,14341,15407,15415)
catalog(19078,165,"Living Leggings",8170,12803,14341,15407)
catalog(19079,165,"Stormshroud Armor",7080,7082,8170,14341,15407)
catalog(19080,165,"Warbear Woolies",8170,14341,15419)
catalog(19081,165,"Chimeric Vest",8170,14341,15423)
catalog(19083,165,"Wicked Leather Pants",2325,8170,14341,15407)
catalog(19084,165,"Devilsaur Gauntlets",8170,14341,15417)
catalog(19085,165,"Black Dragonscale Breastplate",8170,14341,15407,15416)
catalog(19086,165,"Ironfeather Breastplate",1529,8170,14341,15407,15420)
catalog(19087,165,"Frostsaber Gloves",8170,14341,15422)
catalog(19088,165,"Heavy Scorpid Helm",8170,14341,15407,15408)
catalog(19089,165,"Blue Dragonscale Shoulders",8170,12810,14341,15407,15415)
catalog(19090,165,"Stormshroud Shoulders",7080,7082,8170,12810,14341)
catalog(19091,165,"Runic Leather Pants",8170,12810,14047,14341)
catalog(19092,165,"Wicked Leather Belt",2325,8170,14341)
catalog(19093,165,"Onyxia Scale Cloak",14044,14341,15410)
catalog(19094,165,"Black Dragonscale Shoulders",8170,12810,14341,15407,15416)
catalog(19095,165,"Living Breastplate",8170,12803,14341,14342,15407)
catalog(19097,165,"Devilsaur Leggings",8170,14341,15407,15417)
catalog(19098,165,"Wicked Leather Armor",2325,8170,14256,14341,15407)
catalog(19100,165,"Heavy Scorpid Shoulders",8170,14341,15407,15408)
catalog(19101,165,"Volcanic Shoulders",7076,7078,8170,14341)
catalog(19102,165,"Runic Leather Armor",8170,12810,14047,14341,15407)
catalog(19103,165,"Runic Leather Shoulders",8170,12810,14047,14341,15407)
catalog(19104,165,"Frostsaber Tunic",8170,14341,15407,15422)
catalog(19106,165,"Onyxia Scale Breastplate",8170,14341,15410,15416)
catalog(19107,165,"Black Dragonscale Leggings",8170,12810,14341,15407,15416)
catalog(19435,197,"Mooncloth Boots",7971,14048,14341,14342)
catalog(19567,202,"Salt Shaker",10558,10560,10561,12359)
catalog(19666,164,"Silver Skeleton Key",2842,3470)
catalog(19667,164,"Golden Skeleton Key",3486,3577)
catalog(19668,164,"Truesilver Skeleton Key",6037,7966)
catalog(19669,164,"Arcanite Skeleton Key",12360,12644)
catalog(19790,202,"Thorium Grenade",12359,14047,15992,15994)
catalog(19792,202,"Thorium Rifle",10546,10559,10561,12359,15994)
catalog(19793,202,"Lifelike Mechanical Toad",8170,10558,12803,15994)
catalog(19794,202,"Spellpower Goggles Xtreme Plus",7910,10502,12810,14047)
catalog(19796,202,"Dark Iron Rifle",8170,10546,11371,12361,12799,16000)
catalog(19799,202,"Dark Iron Bomb",11371,14047,15992,15994)
catalog(19814,202,"Masterwork Target Dummy",6037,8170,10561,14047,15994,16000)
catalog(19815,202,"Delicate Arcanite Converter",12360,14227)
catalog(19819,202,"Voice Amplification Modulator",10558,12799,15994,16006)
catalog(19825,202,"Master Engineer's Goggles",10500,12364,12810)
catalog(19830,202,"Arcanite Dragonling",10558,10576,12655,12810,15994,16006)
catalog(19831,202,"Arcane Bomb",12359,14047,16006)
catalog(19833,202,"Flawless Arcanite Rifle",7076,7078,12360,12800,12810,16000)
catalog(20008,333,"Enchant Bracer - Greater Intellect",16202)
catalog(20009,333,"Enchant Bracer - Superior Spirit",11176,16202)
catalog(20010,333,"Enchant Bracer - Superior Strength",16203,16204)
catalog(20011,333,"Enchant Bracer - Superior Stamina",16204)
catalog(20012,333,"Enchant Gloves - Greater Agility",16202,16204)
catalog(20013,333,"Enchant Gloves - Greater Strength",16203,16204)
catalog(20014,333,"Enchant Cloak - Greater Resistance",7075,7077,7079,7081,7972,16202)
catalog(20015,333,"Enchant Cloak - Superior Defense",16204)
catalog(20016,333,"Enchant Shield - Superior Spirit",16203,16204)
catalog(20020,333,"Enchant Boots - Greater Stamina",11176)
catalog(20023,333,"Enchant Boots - Greater Agility",16203)
catalog(20024,333,"Enchant Boots - Spirit",16202,16203)
catalog(20025,333,"Enchant Chest - Greater Stats",14344,16203,16204)
catalog(20026,333,"Enchant Chest - Major Stamina",14343,16204)
catalog(20028,333,"Enchant Chest - Major Intellect",14343,16203)
catalog(20029,333,"Enchant Weapon - Icy Chill",7080,7082,13467,14343)
catalog(20030,333,"Enchant 2H Weapon - Superior Impact",14344,16204)
catalog(20031,333,"Enchant Weapon - Superior Striking",14344,16203)
catalog(20032,333,"Enchant Weapon - Lifestealing",12803,12808,14344)
catalog(20033,333,"Enchant Weapon - Unholy Weapon",12808,14344)
catalog(20034,333,"Enchant Weapon - Crusader",12811,14344)
catalog(20035,333,"Enchant 2H Weapon - Major Spirit",14344,16203)
catalog(20036,333,"Enchant 2H Weapon - Major Intellect",14344,16203)
catalog(20201,164,"Arcanite Rod",12360,12644)
catalog(20626,185,"Undermine Clam Chowder",1179,2692,7974)
catalog(20648,165,"Medium Leather",2318)
catalog(20650,165,"Thick Leather",4234)
catalog(20848,197,"Flarecore Mantle",12810,14048,14341,17010,17011)
catalog(20849,197,"Flarecore Gloves",7078,12810,14048,14341,17010)
catalog(20853,165,"Corehound Boots",14341,17010,17011,17012)
catalog(20854,165,"Molten Helm",14341,17010,17011,17012)
catalog(20855,165,"Black Dragonscale Boots",12810,14341,15416,17010,17011)
catalog(20872,164,"Fiery Chain Girdle",11371,17010,17011)
catalog(20873,164,"Fiery Chain Shoulders",11371,17010,17011)
catalog(20874,164,"Dark Iron Bracers",11371,17010,17011)
catalog(20876,164,"Dark Iron Leggings",11371,17010,17011)
catalog(20890,164,"Dark Iron Reaver",11371,11382,12810,17010)
catalog(20897,164,"Dark Iron Destroyer",11371,11382,12810,17011)
catalog(21143,185,"Gingerbread Cookie",6889,17194)
catalog(21144,185,"Egg Nog",1179,6889,17194,17196)
catalog(21161,164,"Sulfuron Hammer",7078,11371,11382,12360,17010,17011,17203)
catalog(21175,185,"Spider Sausage",12205)
catalog(21913,164,"Edge of Winter",3829,3859,4234,7069,7070)
catalog(21923,171,"Elixir of Frost Power",3358,3372,3819)
catalog(21931,333,"Enchant Weapon - Winter's Might",3819,11135,11137,11139)
catalog(21940,202,"Snowmaster 9000",3829,3860,4389,17202)
catalog(21943,165,"Gloves of the Greatfather",4234,4291,7067)
catalog(21945,197,"Green Holiday Shirt",2605,4291,4305)
catalog(22331,165,"Rugged Leather",4304)
catalog(22430,171,"Refined Scale of Onyxia",15410)
catalog(22480,185,"Tender Wolf Steak",3713,12208)
catalog(22704,202,"Field Repair Bot 74A",7067,7068,7191,8170,12359)
catalog(22711,165,"Shadowskin Gloves",1210,4236,4304,7428,7971,8343)
catalog(22727,165,"Core Armor Kit",14341,17012)
catalog(22732,171,"Major Rejuvenation Potion",10286,13463,13464,18256)
catalog(22749,333,"Enchant Weapon - Spell Power",7078,7080,7082,13926,14344,16203)
catalog(22750,333,"Enchant Weapon - Healing Power",7080,12803,12811,14344,16203)
catalog(22757,164,"Elemental Sharpening Stone",7067,12365)
catalog(22759,197,"Flarecore Wraps",7078,12810,14341,14342,17010)
catalog(22761,185,"Runn Tum Tuber Surprise",3713,18255)
catalog(22793,202,"Biznicks 247x128 Accurascope",7076,11371,16000,16006,17011)
catalog(22795,202,"Core Marksman Rifle",12360,16000,16006,17010,17011)
catalog(22797,202,"Force Reactive Disk",7076,7082,12360,12803,16006)
catalog(22808,171,"Draught of Greater Water Breathing",7972,8831,8925)
catalog(22813,197,"Gordok Ogre Suit",8170,14048,14341,18240)
catalog(22815,165,"Gordok Ogre Suit",8170,14048,14341,18240)
catalog(22866,197,"Belt of the Archmage",7078,7080,9210,14048,14341,14342,14344,249431)
catalog(22867,197,"Felcloth Gloves",12662,12808,14048,14256,14341)
catalog(22868,197,"Inferno Gloves",7078,7910,14048,14341)
catalog(22869,197,"Mooncloth Gloves",13926,14048,14341,14342)
catalog(22870,197,"Cloak of Warding",12360,12809,14048,14341)
catalog(22902,197,"Mooncloth Robe",13926,14048,14341,14342)
catalog(22921,165,"Girdle of Insight",8170,12804,14341,15407)
catalog(22922,165,"Mongoose Boots",7082,8170,11754,14341,15407)
catalog(22923,165,"Swift Flight Bracers",8170,14341,15407,15420,18512)
catalog(22926,165,"Chromatic Cloak",8170,12607,14341,15407,15414,15416)
catalog(22927,165,"Hide of the Wild",7080,8170,12803,14341,15407,18512)
catalog(22928,165,"Shifting Cloak",7082,8170,12753,12809,14341,15407)
catalog(22967,186,"Smelt Elementium",12360,17010,18562,18567)
catalog(23066,202,"Red Firework",4234,4377)
catalog(23067,202,"Blue Firework",4234,4377)
catalog(23068,202,"Green Firework",4234,4377)
catalog(23069,202,"EZ-Thro Dynamite II",4306,10505,260801)
catalog(23070,202,"Dense Dynamite",14047,15992)
catalog(23071,202,"Truesilver Transformer",6037,7067,7069)
catalog(23077,202,"Gyrofreeze Ice Reflector",3829,7078,12361,13467,15994,18631)
catalog(23078,202,"Goblin Jumper Cables XL",7191,7910,14227,15994,18631)
catalog(23079,202,"Major Recombobulator",14047,16000,18631)
catalog(23080,202,"Powerful Seaforium Charge",159,8170,15992,15994)
catalog(23081,202,"Hyper-Radiant Flame Reflector",7080,7910,11371,12800,18631)
catalog(23082,202,"Ultra-Flash Shadow Reflector",11371,12799,12800,12803,12808,18631)
catalog(23096,202,"Alarm-O-Bot",7191,7910,8170,12359,15994)
catalog(23129,202,"World Enlarger",3864,10558,10560,10561,15994)
catalog(23190,165,"Heavy Leather Ball",2321,4234)
catalog(23399,165,"Barbaric Bracers",4234,4236,4461,5498,5637)
catalog(23486,202,"Dimensional Ripper - Everlook",3860,7077,7910,10586,18631)
catalog(23489,202,"Ultrasafe Transporter - Gadgetzan",3860,7075,7079,7909,9060,18631)
catalog(23507,202,"Snake Burst Firework",8150,14047,15992)
catalog(23628,165,"Heavy Timbermaw Belt",7076,8170,12803,14341)
catalog(23629,165,"Heavy Timbermaw Boots",7076,8170,12803,14341)
catalog(23632,164,"Girdle of the Dawn",6037,12359,12811)
catalog(23633,164,"Gloves of the Dawn",6037,12360,12811)
catalog(23636,164,"Dark Iron Helm",11371,17010,17011)
catalog(23637,164,"Dark Iron Gauntlets",11371,11382,17010,17011,17012)
catalog(23638,164,"Black Amnesty",11371,11382,12360,17010,17011)
catalog(23639,164,"Blackfury",11371,12360,17010,17011)
catalog(23650,164,"Ebon Hand",11371,12360,12800,17010,17011)
catalog(23652,164,"Blackguard",11371,12360,12809,17010,17011)
catalog(23653,164,"Nightfall",11371,12360,12364,17010,17011)
catalog(23662,197,"Wisdom of the Timbermaw",7076,12803,14048,14227)
catalog(23663,197,"Mantle of the Timbermaw",7076,12803,14227,14342)
catalog(23664,197,"Argent Boots",12809,12810,13926,14048,14227)
catalog(23665,197,"Argent Shoulders",12809,14227,14342)
catalog(23666,197,"Flarecore Robe",7078,14227,14342,17010,17011)
catalog(23667,197,"Flarecore Leggings",7078,14227,14342,17010,17011)
catalog(23703,165,"Might of the Timbermaw",8170,12803,12804,14341,15407)
catalog(23704,165,"Timbermaw Brawlers",12803,12804,12810,14227,15407)
catalog(23705,165,"Dawn Treaders",7080,8170,12809,14341,15407)
catalog(23706,165,"Golden Mantle of the Dawn",12803,12809,12810,14341,15407)
catalog(23707,165,"Lava Belt",14227,15407,17011)
catalog(23708,165,"Chromatic Gauntlets",12607,14227,15407,17010,17011,17012)
catalog(23709,165,"Corehound Belt",12810,14227,15407,17010,17012)
catalog(23710,165,"Molten Belt",7076,14227,15407,17010,17011)
catalog(23787,129,"Powerful Anti-Venom",19441)
catalog(23799,333,"Enchant Weapon - Strength",7076,14344,16203,16204)
catalog(23800,333,"Enchant Weapon - Agility",7082,14344,16203,16204)
catalog(23801,333,"Enchant Bracer - Mana Regeneration",7080,16203,16204)
catalog(23802,333,"Enchant Bracer - Healing Power",12803,14344,16203,16204)
catalog(23803,333,"Enchant Weapon - Mighty Spirit",14344,16203,16204)
catalog(23804,333,"Enchant Weapon - Mighty Intellect",14344,16203,16204)
catalog(24091,197,"Bloodvine Vest",12804,14048,14227,14342,19726)
catalog(24092,197,"Bloodvine Leggings",12804,14048,14227,14342,19726)
catalog(24093,197,"Bloodvine Boots",12810,14048,14227,14342,19726)
catalog(24121,165,"Primal Batskin Jerkin",12803,14341,15407,19767)
catalog(24122,165,"Primal Batskin Gloves",12803,14341,15407,19767)
catalog(24123,165,"Primal Batskin Bracers",12803,14341,15407,19767)
catalog(24124,165,"Blood Tiger Breastplate",14341,15407,19726,19768)
catalog(24125,165,"Blood Tiger Shoulders",14341,15407,19726,19768)
catalog(24136,164,"Bloodsoul Breastplate",7910,12359,19726,19774)
catalog(24137,164,"Bloodsoul Shoulders",7910,12359,19726,19774)
catalog(24138,164,"Bloodsoul Gauntlets",12359,12810,19726,19774)
catalog(24139,164,"Darksoul Breastplate",12359,12799,19774)
catalog(24140,164,"Darksoul Leggings",12359,12799,19774)
catalog(24141,164,"Darksoul Shoulders",12359,12799,19774)
catalog(24266,171,"Gurubashi Mojo Madness",12804,12938,13468,19943)
catalog(24356,202,"Bloodvine Goggles",12804,12810,16006,19726,19774)
catalog(24357,202,"Bloodvine Lens",12804,12810,16006,19726,19774)
catalog(24365,171,"Mageblood Elixir",8925,13463,13466)
catalog(24366,171,"Greater Dreamless Sleep Potion",8925,13463,13464)
catalog(24367,171,"Living Action Potion",8925,10286,13465,13467)
catalog(24368,171,"Major Troll's Blood Elixir",8846,8925,13466)
catalog(24399,164,"Dark Iron Boots",11371,17010,17011,17012)
catalog(24418,185,"Heavy Crocolisk Stew",3667,3713)
catalog(24654,165,"Blue Dragonscale Leggings",8170,14341,15407,15415)
catalog(24655,165,"Green Dragonscale Gauntlets",8170,14341,15407,15412)
catalog(24703,165,"Dreamscale Breastplate",12803,12810,14227,15407,20381)
catalog(24846,165,"Spitfire Bracers",7078,20498,20500)
catalog(24847,165,"Spitfire Gauntlets",7078,15407,20498,20500)
catalog(24848,165,"Spitfire Breastplate",7078,15407,20498,20500)
catalog(24849,165,"Sandstalker Bracers",18512,20498,20501)
catalog(24850,165,"Sandstalker Gauntlets",15407,18512,20498,20501)
catalog(24851,165,"Sandstalker Breastplate",15407,18512,20498,20501)
catalog(24901,197,"Runed Stygian Leggings",14048,14227,14256,20520)
catalog(24902,197,"Runed Stygian Belt",12810,14048,14227,14256,20520)
catalog(24903,197,"Runed Stygian Boots",12810,14048,14227,14256,20520)
catalog(24912,164,"Darkrune Gauntlets",6037,12359,12810,20520)
catalog(24913,164,"Darkrune Helm",6037,11754,12359,20520)
catalog(24914,164,"Darkrune Breastplate",6037,12359,20520)
catalog(24940,165,"Black Whelp Tunic",2319,2321,4231,7286)
catalog(25072,333,"Enchant Gloves - Threat",14344,18512,20725)
catalog(25073,333,"Enchant Gloves - Shadow Power",12808,14344,20725)
catalog(25074,333,"Enchant Gloves - Frost Power",7080,14344,20725)
catalog(25078,333,"Enchant Gloves - Fire Power",7078,14344,20725)
catalog(25079,333,"Enchant Gloves - Healing Power",12811,14344,20725)
catalog(25080,333,"Enchant Gloves - Superior Agility",7082,14344,20725)
catalog(25081,333,"Enchant Cloak - Greater Fire Resistance",7078,14344,20725)
catalog(25082,333,"Enchant Cloak - Greater Nature Resistance",12803,14344,20725)
catalog(25083,333,"Enchant Cloak - Stealth",13468,14344,20725)
catalog(25084,333,"Enchant Cloak - Subtlety",11754,14344,20725)
catalog(25086,333,"Enchant Cloak - Dodge",12809,14344,20725)
catalog(25124,333,"Minor Wizard Oil",3371,10940,17034)
catalog(25129,333,"Brilliant Wizard Oil",4625,14344,18256)
catalog(25130,333,"Brilliant Mana Oil",8831,14344,18256)
catalog(25146,171,"Transmute: Elemental Fire",7077)
catalog(25659,185,"Dirge's Kickin' Chimaerok Chops",2692,8150,9061,21024)
catalog(25704,185,"Smoked Sagefish",2678,21071)
catalog(25954,185,"Sagefish Delight",2692,21153)
catalog(26011,202,"Tranquil Mechanical Yeti",7079,10558,15407,15994,18631)
catalog(26085,197,"Soul Pouch",7972,8170,14048,14341)
catalog(26086,197,"Felcloth Bag",12810,14227,14256,20520)
catalog(26087,197,"Core Felcloth Bag",7078,14227,14256,17012,19726)
catalog(26277,171,"Elixir of Holy Power",4625,6371,8925)
catalog(26279,165,"Stormshroud Gloves",7080,7082,12810,14227,15407)
catalog(26403,197,"Festival Dress",2604,4625,14048,14341)
catalog(26407,197,"Festival Suit",2604,4625,14048,14341)
catalog(26416,202,"Small Blue Rocket",2319,4364)
catalog(26417,202,"Small Green Rocket",2319,4364)
catalog(26418,202,"Small Red Rocket",2319,4364)
catalog(26420,202,"Large Blue Rocket",4234,4377)
catalog(26421,202,"Large Green Rocket",4234,4377)
catalog(26422,202,"Large Red Rocket",4234,4377)
catalog(26423,202,"Blue Rocket Cluster",4304,10505)
catalog(26424,202,"Green Rocket Cluster",4304,10505)
catalog(26425,202,"Red Rocket Cluster",4304,10505)
catalog(26426,202,"Large Blue Rocket Cluster",8170,15992)
catalog(26427,202,"Large Green Rocket Cluster",8170,15992)
catalog(26428,202,"Large Red Rocket Cluster",8170,15992)
catalog(26442,202,"Firework Launcher",9060,9061,10560,10561)
catalog(26443,202,"Firework Cluster Launcher",9060,9061,10561,18631)
catalog(27585,164,"Heavy Obsidian Belt",7076,12655,22202)
catalog(27586,164,"Jagged Obsidian Shield",7076,12655,22202,22203)
catalog(27587,164,"Thick Obsidian Breastplate",7076,12364,12655,22202,22203)
catalog(27588,164,"Light Obsidian Belt",12810,22202)
catalog(27589,164,"Black Grasp of the Destroyer",12810,13512,22202,22203)
catalog(27590,164,"Obsidian Mail Tunic",12800,12809,12810,22202,22203)
catalog(27658,197,"Enchanted Mageweave Pouch",4339,8343,11137)
catalog(27659,197,"Enchanted Runecloth Bag",14048,14341,16203)
catalog(27660,197,"Big Bag of Enchantment",12810,14048,14227,14344)
catalog(27724,197,"Cenarion Herb Bag",8831,11040,14048,14341)
catalog(27725,197,"Satchel of Cenarius",13468,14048,14227,14342)
catalog(27829,164,"Titanic Leggings",7076,12360,12655,13510)
catalog(27830,164,"Persuader",11371,12360,12753,12808,15417,20520)
catalog(27832,164,"Sageblade",12360,12810,13512,20725)
catalog(27837,333,"Enchant 2H Weapon - Agility",7082,14344,16203,16204)
catalog(28205,197,"Glacial Gloves",7080,14048,14227,22682)
catalog(28207,197,"Glacial Vest",7080,14048,14227,22682)
catalog(28208,197,"Glacial Cloak",7080,14048,14227,22682)
catalog(28209,197,"Glacial Wrists",7080,14048,14227,22682)
catalog(28210,197,"Gaea's Embrace",12803,14227,14342,19726)
catalog(28219,165,"Polar Tunic",7080,12810,14227,15407,22682)
catalog(28220,165,"Polar Gloves",7080,12810,14227,15407,22682)
catalog(28221,165,"Polar Bracers",7080,12810,14227,15407,22682)
catalog(28222,165,"Icy Scale Breastplate",7080,14227,15407,15408,22682)
catalog(28223,165,"Icy Scale Gauntlets",7080,14227,15407,15408,22682)
catalog(28224,165,"Icy Scale Bracers",7080,14227,15407,15408,22682)
catalog(28242,164,"Icebane Breastplate",7080,12359,12360,22682)
catalog(28243,164,"Icebane Gauntlets",7080,12359,12360,22682)
catalog(28244,164,"Icebane Bracers",7080,12359,12360,22682)
catalog(28472,165,"Bramblewood Helm",12803,12810,15407,19726)
catalog(28473,165,"Bramblewood Boots",12803,12810,15407,18512)
catalog(28474,165,"Bramblewood Belt",12803,12810,15407)
catalog(28480,197,"Sylvan Vest",12803,14048,14227,19726)
catalog(28481,197,"Sylvan Crown",12803,14048,14227,14342)
catalog(28482,197,"Sylvan Shoulders",12803,14048,14227)
catalog(44950,197,"Green Winter Clothes",2605,2997,14048,14341)
catalog(44953,165,"Winter Boots",2840,2997,8170,14341)
catalog(44958,197,"Red Winter Clothes",2604,2997,14048,14341)
catalog(424641,202,"Shredder Autosalvage Unit",4234,4375,4382)
catalog(426607,171,"Elixir of Coalesced Regret",3369,3372,3820,11083)
catalog(428424,197,"Phoenix Bindings",814,2321,2997)
catalog(430397,164,"Blackfathom Sharpening Stone",2863,10938)
catalog(431362,202,"Soul Vessel",1210,9262,16583)
catalog(435481,333,"Enchant Weapon - Dismantle",5637,11174,11177)
catalog(435819,165,"Faintly Glowing Leather",8172,213370)
catalog(435827,197,"Hyperconductive Arcano-Filament",4339,8343,213378)
catalog(435841,197,"Invoker's Cord",1210,2321,4305,4340)
catalog(435848,197,"Invoker's Mantle",2321,4305,4340,6260)
catalog(435903,333,"Enchant Chest - Retricutioner",11176,11177)
catalog(435910,164,"Low-Background Truesilver Plates",6037,213373)
catalog(435956,202,"Polished Truesilver Gears",6037,213381)
catalog(435964,202,"High-Yield Radiation Bomb",3860,10505,215430)
catalog(435966,202,"Ez-Thro Radiation Bomb",3860,10505,215430)
catalog(439118,165,"Turtle Scale Gloves",4304,8167,8343)
catalog(439120,164,"Golden Scale Gauntlets",3486,3577,3859,3864)
catalog(439134,333,"Greater Mystic Wand",11135,11137,11291)
catalog(439156,333,"Sigil of Innovation",11137)
catalog(439960,171,"Lesser Arcane Elixir",3356,3821,8925)
catalog(448624,333,"Scroll of Spatial Mending",4470,10940)
catalog(461727,197,"Leather-Reinforced Runecloth Bag",8170,14048,14341,15407)
catalog(463866,333,"Sigil of Flowing Waters",16204)
catalog(463869,333,"Conductive Shield Coating",4625,8925,16204)
catalog(463871,333,"Enchant Shield - Law of Nature",7076,7078,7080,12811,14344,16203)
catalog(470349,129,"Dense Runecloth Bandage",14530)
catalog(470359,185,"Darkclaw Bisque",13888,227813)
catalog(470370,185,"Smoked Redgill",13758)
catalog(471400,333,"Magnificent Trollshine",8151,8152,14344,18256)
catalog(1213616,333,"Enchant Chest - Living Stats",13458,16203,16204,20725,234010,234011)
catalog(1213622,333,"Enchant Gloves - Holy Power",12735,13180,14344,20725)
catalog(1213626,333,"Enchant Gloves - Arcane Power",12753,14344,20725)
catalog(1217189,333,"Enchant Bracer - Spell Power",7078,7080,7082,14344,16203,16204)
catalog(1217203,333,"Enchant Bracer - Agility",7082,16203,16204,20725)
catalog(1219577,333,"Enchant Off-Hand - Superior Intellect",7082,16204,20725)
catalog(1219578,333,"Enchant Off-Hand - Excellent Spirit",7080,16204,20725)
catalog(1219579,333,"Enchant Off-Hand - Wisdom",7080,7082,14344,16204)
catalog(1219580,333,"Enchant 2H Weapon - Spellblasting",8831,12938,16204,20725)
catalog(1219581,333,"Enchant Shield - Excellent Stamina",7076,14344,16204)
catalog(1219587,333,"Enchant Cloak - Agility",7078,16203,16204)
catalog(1220623,333,"Enchant Shield - Critical Strike",12938,14344,16204)
catalog(1220624,333,"Enchant Bracer - Greater Spellpower",8831,12808,16203,16204)
catalog(1225758,185,"Prowler Steak",12202,239016)
catalog(1225759,185,"Filet o' Flank",12203,239016)
catalog(1225760,185,"Sunrise Omelette",12207,239016)
catalog(1225762,185,"Specklefin Feast",4603,6362,12184,239017)
catalog(1225763,185,"Grand Lobster Banquet",3404,3712,13888,239017)
catalog(1226210,202,"Tinker: Teleport",15994,16006,238737)
catalog(1226211,202,"Tinker: Nitro Boosts",16000,16006,238737)
catalog(1226212,202,"Tinker: Magnetic Displacement",4387,16006,238737)
catalog(1227723,197,"Crusader's Knapsack",2604,12811,14048,14227)
catalog(1227724,197,"Crimson Dawnwoven Bag",2604,12808,12811,12938,14048)
catalog(1228088,202,"Pop-Up Shrub",4382,10560,15994)
catalog(1231128,333,"Enchant Weapon - Grand Crusader",12811,12938,14344,20725)
catalog(1231139,333,"Enchant 2H Weapon - Grand Arcanist",12811,12938,14344,20725)
catalog(1231164,333,"Enchant Weapon - Grand Sorcerer",12811,12938,14344,20725)
catalog(1231583,171,"Major Discolored Healing Potion",730,8925,13466)
catalog(1232172,333,"Enchant 2H Weapon - Grand Inquisitor",12811,12938,14344,20725)
catalog(1244421,171,"Distilled Firewater",3372,3819,8846)
catalog(1244431,129,"Minor Healing Potion",2447,2678,3371)
catalog(1244432,129,"Lesser Healing Potion",2450,2678,3371)
catalog(1244433,129,"Healing Potion",2453,2692,3372)
catalog(1244434,129,"Greater Healing Potion",2692,3357,3372)
catalog(1244435,129,"Superior Healing Potion",3713,8838,8925)
catalog(1244436,129,"Major Healing Potion",3713,8925,13464)
catalog(1244645,171,"Lesser Discolored Healing Potion",730,2450,3371)
catalog(1244646,171,"Discolored Healing Potion",730,2453,3372)
catalog(1244647,171,"Greater Discolored Healing Potion",730,3356,3372)
catalog(1244648,171,"Superior Discolored Healing Potion",730,8838,8925)
catalog(1245246,171,"Minor Arcane Elixir",2447,3371)
catalog(1245287,164,"Copper Rod",2840)
catalog(1245320,333,"Dust to Motes",10940)
catalog(1245321,333,"Novice's Practice Wand",4470,247786)
catalog(1247741,185,"Spinefin Halibut",8959)
catalog(1248458,333,"Enchant Bracer - Minor Intellect",10938)
catalog(1248459,333,"Enchant Bracer - Minor Healing Power",10938)
catalog(1248460,333,"Enchant Bracer - Lesser Agility",11134)
catalog(1248461,333,"Twisted Nether Wand",11174,11176,11291)
catalog(1248497,333,"Enchant Bracer - Agility",11137)
catalog(1248498,333,"Enchant Bracer - Lesser Healing Power",11134)
catalog(1248500,333,"Enchant Bracer - Greater Agility",11174,11176)
catalog(1248505,333,"Lesser Eternal Wand",11176,11291,16202)
catalog(1248509,333,"Dreambough Wand",11137,11174,11291)
catalog(1248510,333,"Enchant 2H Weapon - Lesser Agility",11137,11139,11174)
catalog(1248511,333,"Enchant 2H Weapon - Lesser Strength",11137,11139,11174)
catalog(1248515,333,"Greater Eternal Wand",11291,16203,16204)
catalog(1248528,333,"Enchant Gloves - Advanced Skinning",11176,15407)
catalog(1248599,333,"Enchant Bracer - Superior Agility",14344,16203,16204)
catalog(1248607,333,"Enchant 2H Weapon - Mighty Spell Power",7076,12808,16203,20725,248819,248820)
catalog(1248636,333,"Enchant 2H Weapon - Mighty Healing Power",16203,20725,248819,248820,249274,249726)
catalog(1248640,333,"Enchant Gloves - Superior Strength",7076,16203,20725)
catalog(1248645,333,"Enchant Gloves - Natural Power",14344,20725,248822)
catalog(1248650,333,"Brilliant Wand",11291,14344,16203,16204)
catalog(1248661,333,"Enchant Bracer - Superior Intellect",16203)
catalog(1248665,333,"Enchant Bracer - Superior Deflection",14344)
catalog(1248668,333,"Enchant 2H Weapon - Strength",12363,14344,16203,16204)
catalog(1248703,333,"Glimmering Staff",10940,10978,11082,11084,11291,249391)
catalog(1248739,333,"Soulstaff",1210,10978,11082,11083,11084,11291)
catalog(1248745,333,"Orb of Mystic Insight",10940,10978,11082)
catalog(1248748,333,"Orb of Souls",10978,11082,11083)
catalog(1248752,333,"Mystic Mushroom",4605,10939,10940,10978)
catalog(1248754,333,"Tenets of the Silver Hand",3013,10939,10940,11084)
catalog(1248755,333,"Polished Driftwood Icon",4470,10939,10940,11084)
catalog(1248757,333,"Enchant Weapon - Insight",10940,11082,11084,249391,249399)
catalog(1248760,333,"Enchant Weapon - Recovery",2775,11082,11083,11084,249391)
catalog(1248805,333,"Enchant Weapon - Revelation",11082,11083,11084,249409,249410)
catalog(1248974,333,"Talons of Wrath",11175,11176,11178,11291,249409,249430)
catalog(1249006,333,"Libram of Invocation",2289,11175,11176,11178,249409,249430)
catalog(1249015,333,"Totem of Ancestral Protection",11175,11176,11178,11291,249410,249432)
catalog(1249019,333,"Enchant Necklace - Strength",11175,11176,11178,249410,249425)
catalog(1249057,333,"Enchant Necklace - Spell Power",11175,11176,11178,249409,249430)
catalog(1249058,333,"Enchant Necklace - Healing Power",11175,11176,11178,249391,249424)
catalog(1249059,333,"Enchant Necklace - Agility",11175,11176,11178,249410,249430)
catalog(1249060,333,"Enchant Necklace - Deflection",11175,11176,11178,249409,249430)
catalog(1249061,333,"Radiant Staff",11175,11176,11177,11178,11291,249409,249430)
catalog(1249064,333,"Dreamstaff",11175,11176,11177,11178,11291,249409,249430)
catalog(1249069,333,"Truesilver Conduit",11175,11176,11177,11178,11291,249409,249430)
catalog(1249070,333,"Twisting Essence Jar",6037,11135,11175,249409,249430)
catalog(1249071,333,"Enchant Chest - Absorption",11175,11176,11178)
catalog(1249107,333,"Frozen Heart of the Mountain",11382,12808,14343)
catalog(1249112,333,"Molten Heart of the Mountain",7076,11382,14343)
catalog(1249114,333,"Dormant Heart of the Mountain",7080,11382,14343)
catalog(1249128,333,"Idol of the Dream",11291,14344,16203,16204,249409,249430,249431)
catalog(1249152,333,"Libram of Holy Alacrity",10308,14344,16203,16204,249409,249430,249431)
catalog(1249154,333,"Totem of Thunder",11291,14344,16203,16204,249409,249430,249431)
catalog(1249630,171,"Cerulean Dye",3371,249399)
catalog(1249631,171,"Magenta Dye",3372,249424)
catalog(1249632,171,"Viridian Dye",8925,249274)
catalog(1249633,171,"Sulfuric Acid",3371,249391)
catalog(1249634,202,"Sandpaper",2996,249425)
catalog(1249637,186,"Smelt Azerothium",3857,249426)
catalog(1249957,185,"Peace Tea",159,2447)
catalog(1249958,185,"Royal Tea",785,1179)
catalog(1249959,185,"Root Tea",1205,3357)
catalog(1249960,185,"Triage Tea",1708,3818)
catalog(1249961,185,"Sunny Tea",1645,8838)
catalog(1249962,185,"Sage's Tea",8766,13465)
catalog(1249963,185,"Venomous Smoothie",159,1475,2678)
catalog(1249964,185,"Slimy Smoothie",1179,2678,3174)
catalog(1249965,185,"Mrrggl Smrrthle",1205,1468,2692)
catalog(1249966,185,"Calcified Smoothie",1708,2692,5637)
catalog(1249967,185,"Spicy Smoothie",1645,3713,4402)
catalog(1249968,185,"Wicked Smoothie",3713,8146,8766)
catalog(1250142,185,"Savory Stag Sliders",2692,5471)
catalog(1250143,185,"Soaring Pamplona",3404,3713)
catalog(1250144,185,"Bat Hachee",3713,12223)
catalog(1250145,185,"Savory Turtle Stew",3712,3713)
catalog(1250146,185,"Flank au Poivre",3713,12203)
catalog(1250147,185,"Bear Bruscitti",3713,3730)
catalog(1250148,185,"Steaming Stag Steak",3713,5471)
catalog(1250149,185,"Swiftstrike Steak",3713,12202)
catalog(1250150,185,"Raging Raptor Ribs",2692,12184)
catalog(1250151,185,"Bear Brisket",2692,3730)
catalog(1250152,185,"Prehistoric Pulled Raptor",3713,12184)
catalog(1250153,185,"Raptor Rouladen",2692,12184)
catalog(1250154,185,"Twice-Spiced Raptor Slice",2678,12184)
catalog(1250155,185,"Giant Scrambled Eggs",2692,12207)
catalog(1250156,185,"Tasty Raptor Bites",2678,3685)
catalog(1250157,185,"Breakfast Omelette",2678,6889)
catalog(1250158,185,"Clam Linguine",3713,7974)
catalog(1250776,171,"Potion of Predatory Senses",3372,3818,3821)
catalog(1250777,171,"Elixir of Cunning",8846,8925,13463)
catalog(1250778,171,"Elixir of the Phalanx",8838,8925,13464)
catalog(1250779,171,"Minor Cleric's Elixir",785,2453,3371)
catalog(1250780,171,"Lesser Cleric's Elixir",3356,3357,3372)
catalog(1250781,171,"Cleric's Elixir",3372,3819,4625)
catalog(1250782,171,"Greater Cleric's Elixir",8831,8836,8925)
catalog(1250783,171,"Elixir of Fortitude",3372,3821)
catalog(1250784,171,"Elixir of Greater Fortitude",8838,8925)
catalog(1250785,171,"Elixir of Wicked Regeneration",8925,13463,13464)
catalog(1250786,171,"Elixir of the Owl",8925,13463,13465)
catalog(1250787,171,"Elixir of Sages",8925,13463,13464)
catalog(1250788,171,"Minor Mageblood Elixir",785,3371)
catalog(1250789,171,"Lesser Mageblood Elixir",3356,3371)
catalog(1250790,171,"Greater Mageblood Elixir",8836,8839,8925)
catalog(1250791,171,"Lesser Arcane Elixir",3356,3372)
catalog(1250792,171,"Elixir of Nature Power",8838,8925,13464)
catalog(1250793,171,"Elixir of Minor Spirit",2447,2449,3371)
catalog(1250794,171,"Elixir of Lesser Spirit",785,3355,3371)
catalog(1250795,171,"Elixir of Spirit",3356,3358,3372)
catalog(1250796,171,"Elixir of Greater Spirit",8831,8836,8925)
catalog(1250797,171,"Elixir of the Whale",8846,8925,13463)
catalog(1250798,171,"Elixir of Strength",3355,3372,3821)
catalog(1250799,171,"Elixir of Ferocity",8845,8846,8925)
catalog(1250800,171,"Elixir of the Grizzly",8839,8846,8925)
catalog(1250801,171,"Elixir of Lesser Intellect",3356,3372)
catalog(1250802,171,"Elixir of Intellect",3358,3372)
catalog(1251729,171,"Minor Spellblasting Potion",765,2447,3371)
catalog(1251730,171,"Lesser Spellblasting Potion",765,785,3371)
catalog(1251731,171,"Spellblasting Potion",3355,3369,3371)
catalog(1251732,171,"Greater Spellblasting Potion",3356,3372,3818)
catalog(1251733,171,"Superior Spellblasting Potion",3358,3372,3819)
catalog(1251734,171,"Major Spellblasting Potion",8925,13463,13465)
catalog(1251735,171,"Minor Frenzy Potion",765,2449,3371)
catalog(1251736,171,"Lesser Frenzy Potion",2449,2450,3371)
catalog(1251737,171,"Frenzy Potion",2450,3372,3818)
catalog(1251738,171,"Greater Frenzy Potion",3372,3818,4625)
catalog(1251739,171,"Superior Frenzy Potion",4625,8839,8925)
catalog(1251740,171,"Major Frenzy Potion",8839,8925,13466)
catalog(1251741,171,"Minor Mender's Potion",785,2453,3371)
catalog(1251742,171,"Lesser Mender's Potion",3356,3357,3372)
catalog(1251743,171,"Mender's Potion",3372,3819,4625)
catalog(1251744,171,"Greater Mender's Potion",8831,8836,8925)
catalog(1251745,171,"Superior Mender's Potion",8836,8838,8925)
catalog(1251747,171,"Major Mender's Potion",8838,8925,13463)
catalog(1251748,171,"Potion of Venomous Blood",8846,8925,13466)
catalog(1251749,171,"Caustic Smog Potion",3369,8845,8925)
catalog(1251751,171,"Dragonfire Potion",4625,8925,13465)
catalog(1251752,171,"Potion of Elemental Purging",3819,4625,8925)
catalog(1251753,171,"Potion of Beast Slaying",8846,13466,18256)
catalog(1252229,164,"Gemmed Copper Boots",774,818,2318,2840)
catalog(1252230,164,"Strange Copper Boots",2318,2840,10940)
catalog(1252231,164,"Glowing Copper Boots",2318,2840,10938)
catalog(1252232,164,"Sterling Silver Boots",2319,2840,2842,3478)
catalog(1252233,164,"Sterling Silver Leggings",2840,2842,3478)
catalog(1252234,164,"Sterling Silver Gauntlet",2840,2842,3478)
catalog(1252235,164,"Sterling Silver Shoulders",2840,2842,3478)
catalog(1252236,164,"Sterling Silver Breastplate",2840,2842,3478)
catalog(1252237,164,"Veteran's Chain Shirt",2841,3470,5498)
catalog(1252238,164,"Guard's Chain Shirt",1210,2841,3470)
catalog(1252239,164,"Protector's Chain Shirt",818,2841,3470)
catalog(1252240,164,"Acolyte's Chain Shirt",2841,3470,10940)
catalog(1252241,164,"Crusader's Chain Shirt",2841,3470,10938)
catalog(1252242,164,"Veteran's Chain Leggings",2841,3478,5498)
catalog(1252243,164,"Guard's Chain Leggings",1210,2841,3478)
catalog(1252244,164,"Protector's Chain Leggings",818,2841,3478)
catalog(1252245,164,"Acolyte's Chain Leggings",2841,3478,10940)
catalog(1252246,164,"Crusader's Chain Leggings",2841,3478,10938)
catalog(1252247,164,"Veteran's Chain Helm",2841,3478,5498)
catalog(1252248,164,"Guard's Chain Helm",1210,2841,3478)
catalog(1252249,164,"Protector's Chain Helm",818,2841,3478)
catalog(1252250,164,"Acolyte's Chain Helm",2841,3478,10940)
catalog(1252251,164,"Crusader's Chain Helm",2841,3478,10938)
catalog(1252252,164,"Veteran's Boots",2841,3478,5498,249427)
catalog(1252253,164,"Guard's Boots",1210,2841,3478,249427)
catalog(1252254,164,"Protector's Boots",818,2841,3478,249427)
catalog(1252255,164,"Acolyte's Boots",2841,3478,10940,249427)
catalog(1252256,164,"Crusader's Boots",2841,3478,10938,249427)
catalog(1252257,164,"Veteran's Gloves",2841,3470,5498,249410)
catalog(1252258,164,"Guard's Gloves",1210,2841,3470,249410)
catalog(1252259,164,"Protector's Gloves",818,2841,3470,249410)
catalog(1252260,164,"Acolyte's Gloves",2841,3470,10940,249410)
catalog(1252261,164,"Crusader's Gloves",2841,3470,10938,249410)
catalog(1252262,164,"Veteran's Chain Belt",2840,3470,5498,249427)
catalog(1252263,164,"Guard's Chain Belt",1210,2840,3470,249427)
catalog(1252264,164,"Protector's Chain Belt",818,2840,3470,249427)
catalog(1252265,164,"Acolyte's Chain Belt",2840,3470,10940,249427)
catalog(1252266,164,"Crusader's Chain Belt",2840,3470,10938,249427)
catalog(1252267,164,"Veteran's Silvered Chain Shirt",2841,2842,3478,5498,249427)
catalog(1252268,164,"Guard's Silvered Chain Shirt",1210,2841,2842,3478,249427)
catalog(1252269,164,"Protector's Silvered Chain Shirt",818,2841,2842,3478,249427)
catalog(1252270,164,"Acolyte's Silvered Chain Shirt",2841,2842,3478,10940,249427)
catalog(1252271,164,"Crusader's Silvered Chain Shirt",2841,2842,3478,10938,249427)
catalog(1252272,164,"Veteran's Silvered Chain Leggings",2841,2842,3478,5498,249427)
catalog(1252273,164,"Guard's Silvered Chain Leggings",1210,2841,2842,3478,249427)
catalog(1252274,164,"Protector's Silvered Chain Leggings",818,2841,2842,3478,249427)
catalog(1252275,164,"Acolyte's Silvered Chain Leggings",2841,2842,3478,10940,249427)
catalog(1252276,164,"Crusader's Silvered Chain Leggings",2841,2842,3478,10938,249427)
catalog(1252277,164,"Veteran's Silvered Chain Helm",2841,2842,3478,5498,249427)
catalog(1252278,164,"Guard's Silvered Chain Helm",1210,2841,2842,3478,249427)
catalog(1252279,164,"Protector's Silvered Chain Helm",818,2841,2842,3478,249427)
catalog(1252280,164,"Acolyte's Silvered Chain Helm",2841,2842,3478,10940,249427)
catalog(1252281,164,"Crusader's Silvered Chain Helm",2841,2842,3478,10938,249427)
catalog(1252282,164,"Hard Gold Cuirass",3486,3577,3859)
catalog(1252283,164,"Hard Gold Boots",3486,3577,3859,4234)
catalog(1252284,164,"Hard Gold Bracers",3486,3577,3859)
catalog(1252285,164,"Hard Gold Leggings",3486,3577,3859)
catalog(1252286,164,"Hard Gold Coif",3486,3577,3859)
catalog(1252287,164,"Hard Gold Gauntlet",3486,3577,3859)
catalog(1252288,164,"Hard Gold Pauldrons",3486,3577,3859)
catalog(1252289,164,"Shining Mithril Breastplate",3486,3860,6037,7971)
catalog(1252290,164,"Shining Mithril Pauldrons",3486,3860,4304,6037)
catalog(1252291,164,"Shining Mithril Boots",3486,3860,4304,6037)
catalog(1252292,164,"Shining Mithril Helm",3486,3860,6037,7075)
catalog(1252293,164,"Shining Mithril Pants",3486,3860,6037,7075)
catalog(1252294,164,"Shining Mithril Gauntlet",3486,3860,6037,7909)
catalog(1252295,164,"Officer's Boots",1529,3486,3859)
catalog(1252296,164,"Sentinel's Boots",3486,3859,8831)
catalog(1252297,164,"Warder's Boots",3486,3859,7971)
catalog(1252298,164,"Prefect's Boots",3486,3859,13926)
catalog(1252299,164,"Justicar's Boots",3486,3859,7079)
catalog(1252300,164,"Officer's Gloves",1529,7966,12359)
catalog(1252301,164,"Sentinel's Gloves",7966,8831,12359)
catalog(1252302,164,"Warder's Gloves",7966,7971,12359)
catalog(1252303,164,"Prefect's Gloves",7966,12359,13926)
catalog(1252304,164,"Justicar's Gloves",7079,7966,12359)
catalog(1252305,164,"Officer's Belt",1529,3486,3575)
catalog(1252306,164,"Sentinel's Belt",3486,3575,8831)
catalog(1252307,164,"Warder's Belt",3486,3575,7971)
catalog(1252308,164,"Prefect's Belt",3486,3575,13926)
catalog(1252309,164,"Justicar's Belt",3486,3575,7079)
catalog(1252310,164,"Officer's Sabatons",1529,7966,12359,249410,249427,249432)
catalog(1252311,164,"Sentinel's Sabatons",7966,8831,12359,249410,249427,249432)
catalog(1252312,164,"Warder's Sabatons",7966,7971,12359,249410,249427,249432)
catalog(1252313,164,"Prefect's Sabatons",7966,12359,13926,249410,249427,249432)
catalog(1252314,164,"Justicar's Sabatons",7079,7966,12359,249410,249427,249432)
catalog(1252315,164,"Officer's Gauntlet",1529,3486,3859,249410,249432)
catalog(1252316,164,"Sentinel's Gauntlet",3486,3859,8831,249410,249432)
catalog(1252317,164,"Warder's Gauntlet",3486,3859,7971,249410,249432)
catalog(1252318,164,"Prefect's Gauntlet",3486,3859,13926,249410,249432)
catalog(1252319,164,"Justicar's Gauntlet",3486,3859,7079,249410,249432)
catalog(1252320,164,"Officer's Waistguard",1529,7966,12359,249410,249432)
catalog(1252321,164,"Sentinel's Waistguard",7966,8831,12359,249410,249432)
catalog(1252322,164,"Warder's Waistguard",7966,7971,12359,249410,249432)
catalog(1252323,164,"Prefect's Waistguard",7966,12359,13926,249410,249432)
catalog(1252324,164,"Justicar's Waistguard",7079,7966,12359,249410,249432)
catalog(1252325,164,"Officer's Pauldrons",1529,3860,7966,11139,249410,249432)
catalog(1252326,164,"Sentinel's Pauldrons",3860,7966,8831,11139,249410,249432)
catalog(1252327,164,"Warder's Pauldrons",3860,7966,7971,11139,249410,249432)
catalog(1252328,164,"Prefect's Pauldrons",3860,7966,11139,13926,249410,249432)
catalog(1252329,164,"Justicar's Pauldrons",3860,7079,7966,11139,249410,249432)
catalog(1252330,164,"Officer's Wristguards",1529,7966,11139,12359,249410,249432)
catalog(1252331,164,"Sentinel's Wristguards",7966,8831,11139,12359,249410,249432)
catalog(1252332,164,"Warder's Wristguards",7966,7971,11139,12359,249410,249432)
catalog(1252333,164,"Prefect's Wristguards",7966,11139,12359,13926,249410,249432)
catalog(1252334,164,"Justicar's Wristguards",7079,7966,11139,12359,249410,249432)
catalog(1252335,164,"Blessed Plate Pauldrons",8170,12359,12361)
catalog(1252336,164,"Blessed Plate Boots",8170,12359,12361)
catalog(1252337,164,"Blessed Plate Gauntlet",12359,12361)
catalog(1252338,164,"Imperial Plate Gauntlets",7910,12359)
catalog(1252339,164,"Blessed Plate Bracers",12359,12361)
catalog(1252340,164,"Blessed Plate Leggings",12359,12361)
catalog(1252341,164,"Blessed Plate Belt",7071,8170,12359,12361)
catalog(1252342,164,"Blessed Plate Helm",12359,12361)
catalog(1252343,164,"Blessed Plate Chest",12359,12361)
catalog(1252344,164,"Enriched Thorium Breastplate",7078,7082,249726,251290,251291)
catalog(1252345,164,"Enriched Thorium Leggings",7082,249726,251290,251291)
catalog(1252346,164,"Enriched Thorium Helm",7078,249726,251290,251291)
catalog(1252347,164,"Champion's Legplates",7082,13512,251290,251291)
catalog(1252348,164,"Stalwart Helm",7910,7971,12359,12800,251290)
catalog(1252349,164,"Martyr's Legplates",7078,13511,251290,251291)
catalog(1252350,164,"Breastplate of Salvation",12359,12361,12662,12800,251290)
catalog(1252351,164,"Brass Knuckles",1210,2319,2841,2880,3470)
catalog(1252352,164,"Bronze Dory",2319,2841,2880)
catalog(1252353,164,"Iron Fists",2842,3466,3486,3575,4234)
catalog(1252354,164,"Steel Spear",3466,3486,3859,4234,7069)
catalog(1252355,164,"Iron Morningstar",3466,3486,3575,3864,4234)
catalog(1252356,164,"Mithril Shortsword",1705,3466,3486,3860,4234)
catalog(1252357,164,"Mithril Warhammer",3860,3864,4234,7966)
catalog(1252358,164,"Mithril Claws",1529,3860,4234,7966)
catalog(1252359,164,"Mithril Claymore",3577,3860,4234,7966)
catalog(1252360,164,"Mithril Stiletto",1210,3577,3860,7966)
catalog(1252361,164,"Charged Mithril Battleaxe",3860,4234,7082,7966)
catalog(1252362,164,"Thorium Greatmace",7076,12359,12644,249726,251291)
catalog(1252363,164,"Thorium Cestus",7082,12359,12644,249726,251291)
catalog(1252364,164,"Thorium Poleaxe",8170,12359,12803,249726,251291)
catalog(1252365,164,"Bold Dirk",7082,8170,12359,249726)
catalog(1252366,164,"Stormcarver",12644,249726,251290)
catalog(1252367,164,"Bagh Nakh",7910,12361,249726,251290,251291)
catalog(1252368,164,"Legionite Glaive",248820,248822,249726,251290,251291)
catalog(1252566,185,"Savory Whimsyfin Delight",2678,251524)
catalog(1254965,165,"Forceful Rugged Armor Kit",9206,11176,15564,248824,249429)
catalog(1254966,165,"Mystic Rugged Armor Kit",11176,13444,15564,248824,249429)
catalog(1254967,165,"Pristine Scorpid Leggings",8170,12810,14341,15407,15408,248825,249429)
catalog(1254968,165,"Black Dragonscale Helm",8170,12810,14341,15407,15416,248825,249429)
catalog(1254969,165,"Blue Dragonscale Helm",8170,12810,14341,15407,15415,248825,249429)
catalog(1254970,165,"Red Dragonscale Leggings",8170,12810,14341,15407,15414,248825,249429)
catalog(1254971,165,"Charged Scorpid Boots",7069,8170,14341,15408)
catalog(1254972,165,"Supple Scorpid Sabatons",8170,14341,15408)
catalog(1254973,165,"Charged Scorpid Leggings",7069,8170,14341,15408)
catalog(1254974,165,"Supple Scorpid Vest",8170,14341,15408)
catalog(1254975,165,"Charged Scorpid Vest",7069,8170,14341,15408)
catalog(1254976,165,"Supple Scorpid Helm",8170,14341,15408)
catalog(1254977,165,"Charged Scorpid Gauntlets",7069,8170,14341,15408)
catalog(1254978,165,"Supple Scorpid Belt",8170,14341,15408)
catalog(1254979,165,"Heavy Scorpid Boots",8170,14341,15408)
catalog(1254980,165,"Charged Scorpid Bracers",7069,8170,14341,15408)
catalog(1254981,165,"Supple Scorpid Shoulders",8170,14341,15408)
catalog(1254982,165,"Mender's Mail Belt",5500,8170,8172,8343,249427,249428)
catalog(1254983,165,"Skirmisher's Mail Belt",3864,8170,8172,8343,249427,249428)
catalog(1254984,165,"Skycaller's Mail Belt",7070,8170,8172,8343,249427,249428)
catalog(1254985,165,"Stalker's Mail Belt",7069,8170,8172,8343,249427,249428)
catalog(1254986,165,"Mender's Mail Gauntlets",4304,5500,8172)
catalog(1254987,165,"Skirmisher's Mail Gauntlets",3864,4304,8172)
catalog(1254988,165,"Skycaller's Mail Gauntlets",4304,7070,8172)
catalog(1254989,165,"Stalker's Mail Gauntlets",4304,7069,8172)
catalog(1254990,165,"Charged Scorpid Shoulders",7069,8170,14341,15408)
catalog(1254991,165,"Supple Scorpid Bracers",8170,14341,15408)
catalog(1254992,165,"Charged Scorpid Helm",7069,8170,14341,15408)
catalog(1254993,165,"Supple Scorpid Leggings",8170,14341,15408)
catalog(1254994,165,"Mender's Mail Sabatons",4304,5500,8172,8343,249427,249428)
catalog(1254995,165,"Skirmisher's Mail Sabatons",3864,4304,8172,8343,249427,249428)
catalog(1254996,165,"Skycaller's Mail Sabatons",4304,7070,8172,8343,249427,249428)
catalog(1254997,165,"Stalker's Mail Sabatons",4304,7069,8172,8343,249427,249428)
catalog(1254998,165,"Charged Scorpid Belt",8170,14341,15408)
catalog(1254999,165,"Supple Scorpid Boots",8170,14341,15408)
catalog(1255000,165,"Mender's Mail Bracers",4236,4304,5500,8343,249427,249428)
catalog(1255001,165,"Skirmisher's Mail Bracers",3864,4236,4304,8343,249427,249428)
catalog(1255002,165,"Skycaller's Mail Bracers",4236,4304,7070,8343,249427,249428)
catalog(1255003,165,"Stalker's Mail Bracers",4236,4304,7069,8343,249427,249428)
catalog(1255004,165,"Mender's Mail Shoulders",4236,4291,4304,5500,249427,249428)
catalog(1255005,165,"Skirmisher's Mail Shoulders",3864,4236,4291,4304,249427,249428)
catalog(1255006,165,"Skycaller's Mail Shoulders",4236,4291,4304,7070,249427,249428)
catalog(1255007,165,"Stalker's Mail Shoulders",4236,4291,4304,7069,249427,249428)
catalog(1255008,165,"Mender's Mail Boots",4233,4234,5500)
catalog(1255009,165,"Skirmisher's Mail Boots",3864,4233,4234)
catalog(1255010,165,"Skycaller's Mail Boots",4233,4234,7070)
catalog(1255011,165,"Stalker's Mail Boots",4233,4234,7069)
catalog(1255012,165,"Ironfeather Leggings",1529,8170,14341,15407,15420,248825,249429)
catalog(1255013,165,"Warbear Helm",8170,14341,15407,15419,248825,249429)
catalog(1255014,165,"Timbermaw Tunic",12803,12804,12810,14341,15407,248825,249429)
catalog(1255015,165,"Dawn Armor",7080,12809,12810,14341,15407,248825,249429)
catalog(1255016,165,"Living Crown",7080,8170,12803,14341,15407,248825,249429)
catalog(1255017,165,"Blue Suede Hat",6260,8170,14341)
catalog(1255018,165,"Tooled Leather Pants",6261,8170,14341,15407)
catalog(1255019,165,"Blue Suede Bracers",6260,8170,14341)
catalog(1255020,165,"Tooled Leather Epaulets",6261,8170,14341,15407)
catalog(1255021,165,"Blue Suede Belt",6260,8170,14341)
catalog(1255022,165,"Tooled Leather Bracers",6261,8170,14341)
catalog(1255023,165,"Wicked Leather Shoulders",2325,8170,14341,15407)
catalog(1255024,165,"Blue Suede Armor",6260,8170,14341,15407,15415)
catalog(1255025,165,"Tooled Leather Crown",6261,8170,14341)
catalog(1255026,165,"Blue Suede Shoulders",6260,8170,14341)
catalog(1255027,165,"Tooled Leather Gauntlets",6261,8170,14341)
catalog(1255028,165,"Wicked Leather Boots",2325,8170,14341)
catalog(1255029,165,"Blue Suede Pants",6260,8170,14341,15407)
catalog(1255030,165,"Tooled Leather Armor",6261,8170,13423,14341,15407)
catalog(1255031,165,"Mender's Leather Waistguard",5500,8170,8172,8343,249427,249428)
catalog(1255032,165,"Skycaller's Leather Waistguard",7070,8170,8172,8343,249427,249428)
catalog(1255033,165,"Warden's Leather Waistguard",7067,8170,8172,8343,249427,249428)
catalog(1255034,165,"Skulker's Leather Waistguard",3182,8170,8172,8343,249427,249428)
catalog(1255035,165,"Prowler's Leather Waistguard",1529,8170,8172,8343,249427,249428)
catalog(1255036,165,"Mender's Leather Gauntlets",4304,5500,8172)
catalog(1255037,165,"Skycaller's Leather Gauntlets",4304,7070,8172)
catalog(1255038,165,"Warden's Leather Gauntlets",4304,7067,8172)
catalog(1255039,165,"Skulker's Leather Gauntlets",3182,4304,8172)
catalog(1255040,165,"Prowler's Leather Gauntlets",1529,4304,8172)
catalog(1255041,165,"Blue Suede Gloves",6260,8170,14341)
catalog(1255042,165,"Tooled Leather Boots",6261,8170,14341)
catalog(1255043,165,"Mender's Leather Boots",4304,5500,8172,8343,249427,249428)
catalog(1255044,165,"Skycaller's Leather Boots",4304,7070,8172,8343,249427,249428)
catalog(1255045,165,"Warden's Leather Boots",4304,7067,8172,8343,249427,249428)
catalog(1255046,165,"Skulker's Leather Boots",3182,4304,8172,8343,249427,249428)
catalog(1255047,165,"Prowler's Leather Boots",1529,4304,8172,8343,249427,249428)
catalog(1255048,165,"Blue Suede Shoes",6260,8170,14341)
catalog(1255049,165,"Tooled Leather Belt",6261,8170,14341)
catalog(1255050,165,"Mender's Leather Bracers",4236,4304,5500,8343,249427,249428)
catalog(1255051,165,"Skycaller's Leather Bracers",4236,4304,7070,8343,249427,249428)
catalog(1255052,165,"Warden's Leather Bracers",4236,4304,7067,8343,249427,249428)
catalog(1255053,165,"Skulker's Leather Bracers",3182,4236,4304,8343,249427,249428)
catalog(1255054,165,"Prowler's Leather Bracers",1529,4236,4304,8343,249427,249428)
catalog(1255055,165,"Mender's Leather Shoulders",4236,4291,4304,5500,249427,249428)
catalog(1255056,165,"Skycaller's Leather Shoulders",4236,4291,4304,7070,249427,249428)
catalog(1255057,165,"Warden's Leather Shoulders",4236,4291,4304,7067,249427,249428)
catalog(1255058,165,"Skulker's Leather Shoulders",3182,4236,4291,4304,249427,249428)
catalog(1255059,165,"Prowler's Leather Shoulders",1529,4236,4291,4304,249427,249428)
catalog(1255060,165,"Mender's Leather Shoes",4233,4234,5500)
catalog(1255061,165,"Skycaller's Leather Shoes",4233,4234,7070)
catalog(1255062,165,"Warden's Leather Shoes",4233,4234,7067)
catalog(1255063,165,"Skulker's Leather Shoes",3182,4233,4234)
catalog(1255064,165,"Prowler's Leather Shoes",1529,4233,4234)
catalog(1255065,165,"Mender's Leather Gloves",4234,4236,4291,5500,249427,249428)
catalog(1255066,165,"Skycaller's Leather Gloves",4234,4236,4291,7070,249427,249428)
catalog(1255067,165,"Skirmisher's Leather Gloves",3864,4234,4236,4291,249427,249428)
catalog(1255068,165,"Warden's Leather Gloves",4234,4236,4291,7067,249427,249428)
catalog(1255069,165,"Stalker's Leather Gloves",4234,4236,4291,7069,249427,249428)
catalog(1255070,165,"Skulker's Leather Gloves",3182,4234,4236,4291,249427,249428)
catalog(1255071,165,"Prowler's Leather Gloves",1529,4234,4236,4291,249427,249428)
catalog(1255073,165,"Forceful Thick Armor Kit",3391,8173,11137)
catalog(1255074,165,"Mystic Thick Armor Kit",3827,8173,11137)
catalog(1255075,165,"Mender's Leather Belt",4233,4234,5500)
catalog(1255076,165,"Skycaller's Leather Belt",4233,4234,7070)
catalog(1255077,165,"Skirmisher's Leather Belt",3864,4233,4234)
catalog(1255078,165,"Warden's Leather Belt",4233,4234,7067)
catalog(1255079,165,"Stalker's Leather Belt",4233,4234,7069)
catalog(1255080,165,"Skulker's Leather Belt",3182,4233,4234)
catalog(1255081,165,"Prowler's Leather Belt",1529,4233,4234)
catalog(1255082,165,"Wisdom's Leather Leggings",2319,2321,4233,5498,249427)
catalog(1255083,165,"Stormrider's Leather Kilt",2319,2321,4233,249409,249427)
catalog(1255084,165,"Totemic Leather Leggings",2319,2321,4233,249410,249427)
catalog(1255085,165,"Defender's Leather Kilt",2319,2321,2458,4233,249427)
catalog(1255086,165,"Trapper's Leather Legguards",2319,2321,4233,6470,249427)
catalog(1255087,165,"Brawler's Leather Legguards",1210,2319,2321,4233,249427)
catalog(1255088,165,"Wisdom's Leather Helm",2319,4233,5498)
catalog(1255089,165,"Stormrider's Leather Helm",2319,4233,249409)
catalog(1255090,165,"Totemic Leather Helm",2319,4233,249410)
catalog(1255091,165,"Defender's Leather Helm",2319,2458,4233)
catalog(1255092,165,"Trapper's Leather Helm",2319,4233,6470)
catalog(1255093,165,"Brawler's Leather Helm",1210,2319,4233)
catalog(1255095,165,"Forceful Heavy Armor Kit",4265,6662,11083)
catalog(1255096,165,"Mystic Heavy Armor Kit",3385,4265,11083)
catalog(1255097,165,"Wisdom's Leather Tunic",2319,2321,4233,5498,249427)
catalog(1255098,165,"Stormrider's Leather Tunic",2319,2321,4233,249409,249427)
catalog(1255099,165,"Totemic Leather Tunic",2319,2321,4233,249410,249427)
catalog(1255100,165,"Defender's Leather Tunic",2319,2321,2458,4233,249427)
catalog(1255101,165,"Trapper's Leather Tunic",2319,2321,4233,6470,249427)
catalog(1255102,165,"Brawler's Leather Tunic",1210,2319,2321,4233,249427)
catalog(1255103,165,"Hillman's Leather Boots",2319,2321,4233)
catalog(1255104,165,"Wisdom's Leather Hood",2319,2321,4233,5498,249427)
catalog(1255105,165,"Stormrider's Leather Hood",2319,2321,4233,249409,249427)
catalog(1255106,165,"Totemic Leather Hood",2319,2321,4233,249410,249427)
catalog(1255107,165,"Defender's Leather Hood",2319,2321,2458,4233,249427)
catalog(1255108,165,"Trapper's Leather Hood",2319,2321,4233,6470,249427)
catalog(1255109,165,"Brawler's Leather Hood",1210,2319,2321,4233,249427)
catalog(1255110,165,"Wisdom's Leather Pants",2319,4231,5498)
catalog(1255111,165,"Stormrider's Leather Pants",2319,4231,249409)
catalog(1255112,165,"Totemic Leather Pants",2319,4231,249410)
catalog(1255113,165,"Defender's Leather Pants",2319,2458,4231)
catalog(1255114,165,"Trapper's Leather Pants",2319,4231,6470)
catalog(1255115,165,"Brawler's Leather Pants",1210,2319,4231)
catalog(1255116,165,"Wisdom's Leather Boots",2318,2321,4231,5498,249427)
catalog(1255117,165,"Stormrider's Leather Boots",2318,2321,4231,249409,249427)
catalog(1255118,165,"Totemic Leather Boots",2318,2321,4231,249410,249427)
catalog(1255119,165,"Defender's Leather Boots",2318,2321,2458,4231,249427)
catalog(1255120,165,"Trapper's Leather Boots",2318,2321,4231,6470,249427)
catalog(1255121,165,"Brawler's Leather Boots",1210,2318,2321,4231,249427)
catalog(1255123,165,"Forceful Medium Armor Kit",2313,2454,10940)
catalog(1255124,165,"Mystic Medium Armor Kit",2313,2455,10940)
catalog(1255125,165,"Wisdom's Leather Gloves",2318,2321,4231,5498,249427)
catalog(1255126,165,"Stormrider's Leather Gloves",2318,2321,4231,249409,249427)
catalog(1255127,165,"Totemic Leather Gloves",2318,2321,4231,249410,249427)
catalog(1255128,165,"Defender's Leather Gloves",2318,2321,2458,4231,249427)
catalog(1255129,165,"Trapper's Leather Gloves",2318,2321,4231,6470,249427)
catalog(1255130,165,"Brawler's Leather Gloves",1210,2318,2321,4231,249427)
catalog(1255131,165,"Wisdom's Leather Armor",2318,4231,5498)
catalog(1255132,165,"Stormrider's Leather Armor",2318,4231,249409)
catalog(1255133,165,"Totemic Leather Armor",2318,4231,249410)
catalog(1255134,165,"Defender's Leather Armor",2318,2458,4231)
catalog(1255135,165,"Trapper's Leather Armor",2318,4231,6470)
catalog(1255136,165,"Brawler's Leather Armor",1210,2318,4231)
catalog(1255137,165,"Wisdom's Leather Belt",2318,2320,4231,5498,249427)
catalog(1255138,165,"Stormrider's Leather Belt",2318,2320,4231,249409,249427)
catalog(1255139,165,"Totemic Leather Belt",2318,2320,4231,249410,249427)
catalog(1255140,165,"Defender's Leather Belt",2318,2320,2458,4231,249427)
catalog(1255141,165,"Trapper's Leather Belt",2318,2320,4231,6470,249427)
catalog(1255142,165,"Brawler's Leather Belt",1210,2318,2320,4231,249427)
catalog(1255143,165,"Moonglow Boots",2318,4231,5498)
catalog(1255144,165,"Murloc Scale Shoes",2318,4231,5784)
catalog(1255145,165,"Dark Leather Boots",2318,4231,4340)
catalog(1255146,165,"Black Whelp Slippers",2318,4231,7286)
catalog(1257013,197,"Linen Reagent Bag",2320,2996)
catalog(1257017,197,"Woolen Reagent Bag",2321,2997,249409)
catalog(1257368,197,"Novice Arcanist's Sash",2321,2455,2996)
catalog(1257369,197,"Novice Ardent's Sash",118,2321,2996)
catalog(1257370,197,"Pristine Boots",2321,2997,249409,249427)
catalog(1257371,197,"Silky Boots",2321,2997,3182,249409)
catalog(1257372,197,"Flame Boots",2321,2997,6371,249409)
catalog(1257373,197,"Shadow Boots",1210,2321,2997,249409)
catalog(1257374,197,"Pearly Boots",2321,2997,5498,249409)
catalog(1257375,197,"Shining Boots",2321,2997,249391,249409)
catalog(1257376,197,"Filigreed Pristine Gown",2321,2997,249409,249427)
catalog(1257377,197,"Filigreed Silky Gown",2321,2997,3182,249409)
catalog(1257378,197,"Filigreed Flame Gown",2321,2997,6371,249409)
catalog(1257379,197,"Filigreed Shadow Gown",1210,2321,2997,249409)
catalog(1257380,197,"Filigreed Pearly Gown",2321,2997,5498,249409)
catalog(1257381,197,"Filigreed Shining Gown",2321,2997,249391,249409)
catalog(1257382,197,"Pristine Gloves",2321,2997,249409,249427)
catalog(1257383,197,"Silky Gloves",2321,2997,3182,249409)
catalog(1257384,197,"Flame Gloves",2321,2997,6371,249409)
catalog(1257385,197,"Shadow Gloves",1210,2321,2997,249409)
catalog(1257386,197,"Pearly Gloves",2321,2997,5498,249409)
catalog(1257387,197,"Shining Gloves",2321,2997,249391,249409)
catalog(1257388,197,"Pristine Sash",2321,4305,249409,249427)
catalog(1257389,197,"Silky Sash",2321,3182,4305,249409)
catalog(1257390,197,"Flame Sash",2321,4305,6371,249409)
catalog(1257391,197,"Shadow Sash",1210,2321,4305,249409)
catalog(1257392,197,"Pearly Sash",2321,4305,5498,249409)
catalog(1257393,197,"Shining Sash",2321,4305,249391,249409)
catalog(1257394,197,"Filigreed Pristine Leggings",2321,4305,249409,249427)
catalog(1257395,197,"Filigreed Silky Leggings",2321,3182,4305,249409)
catalog(1257396,197,"Filigreed Flame Leggings",2321,4305,6371,249409)
catalog(1257397,197,"Filigreed Shadow Leggings",1210,2321,4305,249409)
catalog(1257398,197,"Filigreed Pearly Leggings",2321,4305,5498,249409)
catalog(1257399,197,"Filigreed Shining Leggings",2321,4305,249391,249409)
catalog(1257400,197,"Pristine Circlet",2842,4291,4305,249409,249427)
catalog(1257401,197,"Silky Circlet",2842,3182,4291,4305,249409)
catalog(1257402,197,"Flame Circlet",2842,4291,4305,6371,249409)
catalog(1257403,197,"Shadow Circlet",1210,2842,4291,4305,249409)
catalog(1257404,197,"Pearly Circlet",2842,4291,4305,5498,249409)
catalog(1257405,197,"Shining Circlet",2842,4291,4305,249391,249409)
catalog(1257406,197,"Pristine Gown",2842,4291,4305,249409,249427)
catalog(1257407,197,"Silky Gown",2842,3182,4291,4305,249409)
catalog(1257408,197,"Flame Gown",2842,4291,4305,6371,249409)
catalog(1257409,197,"Shadow Gown",1210,2842,4291,4305,249409)
catalog(1257410,197,"Pearly Gown",2842,4291,4305,5498,249409)
catalog(1257411,197,"Shining Gown",2842,4291,4305,249391,249409)
catalog(1257412,197,"Silk Reagent Bag",2321,4234,4305,249409)
catalog(1257413,197,"Filigreed Pristine Circlet",2321,4305,249409,249427)
catalog(1257414,197,"Filigreed Silky Circlet",2321,3182,4305,249409)
catalog(1257415,197,"Filigreed Flame Circlet",2321,4305,6371,249409)
catalog(1257416,197,"Filigreed Shadow Circlet",1210,2321,4305,249409)
catalog(1257417,197,"Filigreed Pearly Circlet",2321,4305,5498,249409)
catalog(1257418,197,"Filigreed Shining Circlet",2321,4305,249391,249409)
catalog(1257419,197,"Pristine Leggings",2321,2842,4305,249409,249427)
catalog(1257420,197,"Silky Leggings",2321,2842,3182,4305,249409)
catalog(1257421,197,"Flame Leggings",2321,2842,4305,6371,249409)
catalog(1257422,197,"Shadow Leggings",1210,2321,2842,4305,249409)
catalog(1257423,197,"Pearly Leggings",2321,2842,4305,5498,249409)
catalog(1257424,197,"Shining Leggings",2321,2842,4305,249391,249409)
catalog(1257425,197,"Earthen Leggings",2321,4305,7067)
catalog(1257426,197,"Gilded Slippers",3577,4339,8343,249409,249430)
catalog(1257427,197,"Frothing Slippers",4339,7079,8343,249409,249430)
catalog(1257428,197,"Fiery Slippers",4339,7077,8343,249409,249430)
catalog(1257429,197,"Black Slippers",4339,7971,8343,249409,249430)
catalog(1257430,197,"Golden Slippers",4339,8343,13926,249409,249430)
catalog(1257431,197,"Radiant Slippers",4339,8343,11178,249409,249430)
catalog(1257432,197,"Earthen Silk Slippers",2321,4234,4305,7067)
catalog(1257433,197,"Earthen Silk Hood",2321,4305,7067)
catalog(1257434,197,"Earthen Silk Gloves",4291,4305,7067)
catalog(1257435,197,"Earthen Silk Cuffs",4291,4305,7067)
catalog(1257436,197,"Gilded Handwraps",3577,4339,8343,249409,249430)
catalog(1257437,197,"Frothing Handwraps",4339,7079,8343,249409,249430)
catalog(1257438,197,"Fiery Handwraps",4339,7077,8343,249409,249430)
catalog(1257439,197,"Black Handwraps",4339,7971,8343,249409,249430)
catalog(1257440,197,"Golden Handwraps",4339,8343,13926,249409,249430)
catalog(1257441,197,"Radiant Handwraps",4339,8343,11178,249409,249430)
catalog(1257442,197,"Earthen Silk Shoulders",4291,4305,7067)
catalog(1257443,197,"Mageweave Reagent Bag",4339,8343,249409,249430)
catalog(1257444,197,"Gilded Cord",3577,4339,8343,249409,249430)
catalog(1257445,197,"Frothing Cord",4339,7079,8343,249409,249430)
catalog(1257446,197,"Fiery Cord",4339,7077,8343,249409,249430)
catalog(1257447,197,"Black Cord",4339,7971,8343,249409,249430)
catalog(1257448,197,"Golden Cord",4339,8343,13926,249409,249430)
catalog(1257449,197,"Radiant Cord",4339,8343,11178,249409,249430)
catalog(1257450,197,"Nethergeld Shoulders",3577,4339,8343,249409,249430)
catalog(1257451,197,"Netherfroth Shoulders",4339,7079,8343,249409,249430)
catalog(1257452,197,"Netherflame Shoulders",4339,7077,8343,249409,249430)
catalog(1257453,197,"Netherpearl Shoulders",4339,7971,8343,249409,249430)
catalog(1257454,197,"Nethershine Shoulders",4339,8343,13926,249409,249430)
catalog(1257455,197,"Netherlight Shoulders",4339,8343,11178,249409,249430)
catalog(1257456,197,"Nethergeld Cuffs",3577,4339,8343,249409,249430)
catalog(1257457,197,"Netherfroth Cuffs",4339,7079,8343,249409,249430)
catalog(1257458,197,"Netherflame Cuffs",4339,7077,8343,249409,249430)
catalog(1257459,197,"Netherpearl Cuffs",4339,7971,8343,249409,249430)
catalog(1257460,197,"Nethershine Cuffs",4339,8343,13926,249409,249430)
catalog(1257461,197,"Netherlight Cuffs",4339,8343,11178,249409,249430)
catalog(1257462,197,"Ghostweave Cord",9210,14048,14227,14341)
catalog(1257463,197,"Earthenweave Gloves",7076,14048,14341)
catalog(1257464,197,"Earthenweave Cord",7076,14048,14341)
catalog(1257465,197,"Runecloth Reagent Bag",8170,14048,14341,249431)
catalog(1257466,197,"Gilded Waistcord",3577,8343,14048,249409,249430)
catalog(1257467,197,"Frothing Waistcord",7079,8343,14048,249409,249430)
catalog(1257468,197,"Fiery Waistcord",7077,8343,14048,249409,249430)
catalog(1257469,197,"Black Waistcord",7971,8343,14048,249409,249430)
catalog(1257470,197,"Golden Waistcord",8343,13926,14048,249409,249430)
catalog(1257471,197,"Radiant Waistcord",8343,11178,14048,249409,249430)
catalog(1257472,197,"Earthenweave Boots",7076,8170,14048,14341)
catalog(1257473,197,"Gilded Gloves",3577,8343,14048,249409,249430)
catalog(1257474,197,"Frothing Gloves",7079,8343,14048,249409,249430)
catalog(1257475,197,"Fiery Gloves",7077,8343,14048,249409,249430)
catalog(1257476,197,"Black Gloves",7971,8343,14048,249409,249430)
catalog(1257477,197,"Golden Gloves",8343,13926,14048,249409,249430)
catalog(1257478,197,"Radiant Gloves",8343,11178,14048,249409,249430)
catalog(1257479,197,"Gilded Sandals",3577,8343,14048,249409,249427,249430)
catalog(1257480,197,"Frothing Sandals",7079,8343,14048,249409,249427,249430)
catalog(1257481,197,"Fiery Sandals",7077,8343,14048,249409,249427,249430)
catalog(1257482,197,"Black Sandals",7971,8343,14048,249409,249427,249430)
catalog(1257483,197,"Golden Sandals",8343,13926,14048,249409,249427,249430)
catalog(1257484,197,"Radiant Sandals",8343,11178,14048,249409,249427,249430)
catalog(1257485,197,"Earthenweave Mantle",7076,14048,14341)
catalog(1257486,197,"Earthenweave Vest",7076,14048,14341)
catalog(1257488,197,"Earthenweave Leggings",7076,14048,14341)
catalog(1257489,197,"Ghostweave Mantle",9210,14048,14227,14341)
catalog(1257490,197,"Ghostweave Boots",8170,9210,14048,14227,14341)
catalog(1257491,197,"Earthenweave Cuffs",7076,14048,14341)
catalog(1257492,197,"Mooncloth Reagent Bag",14048,14341,14342,249409,249430,249431)
catalog(1257493,197,"Ghostweave Hood",9210,14048,14227,14341)
catalog(1257494,197,"Earthenweave Crown",7076,14048,14341)
catalog(1257495,197,"Bottomless Reagent Bag",14048,14341,14342,14344,249427,249428,249429)
catalog(1259341,129,"Potent Anti-Venom",255645)
catalog(1259342,129,"Simple Poultice",2678,2723,3174)
catalog(1259343,129,"Clever Poultice",1468,2686,3713)
catalog(1259344,129,"Superior Poultice",2596,2692,7070)
catalog(1259345,129,"Powerful Poultice",2594,2692,7080)
catalog(1259347,129,"Woolen Tourniquet",2321,2592)
catalog(1259348,129,"Leather Tourniquet",4291,4304)
catalog(1259349,129,"Surgical Tourniquet",8170,8343,14047)
catalog(1262975,186,"Rock Garden",2772,2838,2842)
catalog(1262978,185,"Cookie's Feast",3713,12037,12204)
catalog(1262980,182,"Greenhouse",4470,8831,8836)
catalog(1262982,393,"Trapper's Workbench",3575,4234,4470)
catalog(1262985,393,"Field Guide",2319,2321,5784)
catalog(1262990,356,"Fishing Rack",4470,8365,8925)
catalog(1262996,129,"Toxin Study",4470,6452,8544)
catalog(1262998,356,"Fishing Hut",4470,14048,273295)
catalog(1263001,129,"Plague Doctor's Laboratory",4470,6453,14530)
catalog(1263005,171,"Fermenter",2452,3356,3372)
catalog(1263031,165,"Tanning Rack",2319,2321,4470)
catalog(1263032,197,"Spinning Wheel",2321,4305,4470)
catalog(1263034,202,"Repair Bot",4234,4371,4375)
catalog(1263041,164,"Anvil",2319,2841,3478)
catalog(1263056,333,"Arcane Salvager",11137,11174)
catalog(1263067,185,"Iron Oven",159,3713,10284)
catalog(1263070,182,"Seed Hybridizer",8925,13465,14047)
catalog(1263071,186,"Molten Foundry",6037,12359,12365)
catalog(1263073,164,"Master Forge",8170,12359,273127)
catalog(1263078,171,"Alchemy Laboratory",8925,13463,273125)
catalog(1263079,165,"Sewing Machine",8170,14341,273130)
catalog(1263080,197,"Loom",4470,14048,273131)
catalog(1263082,333,"Arcane Forge",14344,16203,273128)
catalog(1263083,202,"Anarchist's Workbench",15994,273129)
catalog(1263425,197,"Faction Banner",2320,2996)
catalog(1266893,202,"SAF-T Tabs",2589,249409)
catalog(1266905,202,"SAF-T Dynamite",2589,4357)
catalog(1266906,202,"SAF-T Copper Bomb",2589,2840,4357,4359,260784)
catalog(1266907,202,"EZ-Thro Wrap",2592,249410)
catalog(1266908,202,"EZ-Thro Copper Bomb XL",2840,4364,4404,260794)
catalog(1266909,202,"No Slip SAF-T Padding",4234,249430)
catalog(1266910,202,"SAF-T Bronze Bomb",2592,2841,4364,4404,260796)
catalog(1266911,202,"SAF-T Jumbo Dynamite",2592,4377,260796)
catalog(1266912,202,"SAF-T Bell",2841,249432)
catalog(1266913,202,"Shafety Sheep",2592,4375,4377,4382,260799)
catalog(1266914,202,"EZ-Thro Fireproof Fuse",4404,249428)
catalog(1266915,202,"EZ-Thro Bronze Mortar",2319,4371,4377,4387,260801)
catalog(1266916,202,"EZ-Thro Grenade",3575,4306,4377,260801)
catalog(1266917,202,"SAF-T Casing",4234,10561)
catalog(1266918,202,"SAF-T Bomb",3575,4377,4404,260804)
catalog(1266919,202,"Emergency Field Cloak",4397,260804)
catalog(1266920,202,"Compact Critter Carrier",4234,10558,10559,11175)
catalog(1266921,202,"EZ-Thro Tru-Trigger",6037,249431)
catalog(1266922,202,"Tru-Trigger Frag Bomb",10505,10560,10561,260808)
catalog(1266923,202,"SAF-T Disposable Parachute",10518,260804)
catalog(1266924,202,"Gnomish Army Knife",10558,10561,15994)
catalog(1266925,202,"Loot-A-Rang",12359,16203)
catalog(1266926,202,"SAF-T Tube",12359,249726)
catalog(1266927,202,"SAF-T Clever Dynamite",14047,15992,260813)
catalog(1266928,202,"EZ-Thro Shell",12359,249429)
catalog(1266929,202,"EZ-Thro Thorium Grenade",12359,14047,15992,15994,260815)
catalog(1266930,202,"EZ-Thro Dark Bomb",11371,14047,15992,15994,260815)
catalog(1266931,202,"EZ-Thro Mana Bomb",12359,14047,16006,260815)
catalog(1266932,202,"EZ-Thro Field Transporter: Gadgetzan",18986,260815)
catalog(1266933,202,"SAF-T Emergency Ripper: Everlook",18984,260813)
catalog(1266934,202,"EZ and SAF Field Transporter: Mt. Hyjal",260813,260815,260823)
catalog(1266935,202,"Ultrasafe Rechargeable Battery",3860,12359,248822,249410,249426,249431)
catalog(1266936,202,"Dimensional Transporter - Mt. Hyjal",3860,7075,7082,18631,251290)
catalog(1266937,202,"Gnomish Poultryizer",14344,16204,249726,251290)
catalog(1266938,202,"Ultralight Goblin Glider",12359,249429,249431,249726)
catalog(1266939,202,"Gnomish Weather Machine",7076,7078,7080,7082,248822)
catalog(1266940,202,"Stealthman 52",15992,15994,16204)
catalog(1266941,202,"SAF-T Nitro Boosts",238787,260813)
catalog(1266942,202,"EZ-Thro Magnetic Displacer",238788,260815)
catalog(1266943,202,"SAF-T Teleport",238786,260813)
catalog(1270633,185,"Skywall Souffle",2678,6889)
catalog(1270635,185,"Pincer Bites",2675,2678)
catalog(1283400,185,"Journeyman Campfire",11291)
catalog(1286792,202,"Centaur Banner Deployment Device",4234,4387,4389,10558)
catalog(1286796,202,"Hoof-Shaped Foot Pedal",4234,4382,4387,4389,10558)
catalog(1291341,185,"Expert Campfire",272941)
catalog(1292920,165,"Grovekeeper Trousers",14341,15407,248825,274030)
catalog(1292921,165,"Grovekeeper Grips",14341,15407,248825,274030)
catalog(1292923,165,"Grovekeeper Shoulderpads",14341,15407,248825,274030)
catalog(1292924,165,"Grovekeeper Stompers",14341,15407,248825,274030)
catalog(1292925,165,"Grovekeeper Kilt",14341,15407,248825,274030)
catalog(1292926,165,"Grovekeeper Mitts",14341,15407,248825,274030)
catalog(1292927,165,"Grovekeeper Mantle",14341,15407,248825,274030)
catalog(1292928,165,"Grovekeeper Sandals",14341,15407,248825,274030)
catalog(1292929,165,"Grovekeeper Legguards",14341,15407,248825,274030)
catalog(1292930,165,"Grovekeeper Handguards",14341,15407,248825,274030)
catalog(1292931,165,"Grovekeeper Pauldrons",14341,15407,248825,274030)
catalog(1292932,165,"Grovekeeper Boots",14341,15407,248825,274030)
catalog(1292933,165,"Grovekeeper Leggings",14341,15407,248825,274030)
catalog(1292934,165,"Grovekeeper Gauntlets",14341,15407,248825,274030)
catalog(1292935,165,"Grovekeeper Spaulders",14341,15407,248825,274030)
catalog(1292936,165,"Grovekeeper Treads",14341,15407,248825,274030)
catalog(1292937,165,"Wildstalker's Legguards",14341,15407,248825,274030)
catalog(1292938,165,"Wildstalker's Gauntlets",14341,15407,248825,274030)
catalog(1292939,165,"Wildstalker's Spaulders",14341,15407,248825,274030)
catalog(1292940,165,"Wildstalker's Greaves",14341,15407,248825,274030)
catalog(1292941,197,"Manaflare Pants",14048,14341,14342,274030)
catalog(1292942,197,"Manaflare Gloves",14048,14341,14342,274030)
catalog(1292943,197,"Manaflare Mantle",14048,14341,14342,274030)
catalog(1292944,197,"Manaflare Boots",14048,14341,14342,274030)
catalog(1292945,164,"Justice Leggings",12360,18567,251291,274030)
catalog(1292946,164,"Justice Gauntlets",12360,18567,251291,274030)
catalog(1292947,164,"Justice Spaulders",12360,18567,251291,274030)
catalog(1292948,164,"Justice Greaves",12360,18567,251291,274030)
catalog(1292949,164,"Justice Legplates",12360,18567,251291,274030)
catalog(1292950,164,"Justice Gloves",12360,18567,251291,274030)
catalog(1292951,164,"Justice Epaulets",12360,18567,251291,274030)
catalog(1292952,164,"Justice Treads",12360,18567,251291,274030)
catalog(1292953,164,"Justice Legguards",12360,18567,251291,274030)
catalog(1292954,164,"Justice Handguards",12360,18567,251291,274030)
catalog(1292955,164,"Justice Pauldrons",12360,18567,251291,274030)
catalog(1292956,164,"Justice Sabatons",12360,18567,251291,274030)
catalog(1292957,197,"Pants of Conviction",14048,14341,14342,274030)
catalog(1292958,197,"Gloves of Conviction",14048,14341,14342,274030)
catalog(1292959,197,"Mantle of Conviction",14048,14341,14342,274030)
catalog(1292960,197,"Treads of Conviction",14048,14341,14342,274030)
catalog(1292961,197,"Leggings of Conviction",14048,14341,14342,274030)
catalog(1292962,197,"Handguards of Conviction",14048,14341,14342,274030)
catalog(1292963,197,"Pauldrons of Conviction",14048,14341,14342,274030)
catalog(1292964,197,"Boots of Conviction",14048,14341,14342,274030)
catalog(1292965,165,"Grimstitch Pants",14341,15407,248825,274030)
catalog(1292966,165,"Grimstitch Gloves",14341,15407,248825,274030)
catalog(1292967,165,"Grimstitch Spaulders",14341,15407,248825,274030)
catalog(1292968,165,"Grimstitch Boots",14341,15407,248825,274030)
catalog(1292969,165,"Spiritcaller Leggings",14341,15407,248825,274030)
catalog(1292970,165,"Spiritcaller Grips",14341,15407,248825,274030)
catalog(1292971,165,"Spiritcaller Spaulders",14341,15407,248825,274030)
catalog(1292972,165,"Spiritcaller Treads",14341,15407,248825,274030)
catalog(1292973,165,"Spiritcaller Pants",14341,15407,248825,274030)
catalog(1292974,165,"Spiritcaller Gauntlets",14341,15407,248825,274030)
catalog(1292975,165,"Spiritcaller Epaulets",14341,15407,248825,274030)
catalog(1292976,165,"Spiritcaller Greaves",14341,15407,248825,274030)
catalog(1292977,197,"Demonheart Leggings",14048,14341,14342,274030)
catalog(1292978,197,"Demonheart Gloves",14048,14341,14342,274030)
catalog(1292979,197,"Demonheart Spaulders",14048,14341,14342,274030)
catalog(1292980,197,"Demonheart Boots",14048,14341,14342,274030)
catalog(1292981,164,"Legplates of Glory",12360,18567,251291,274030)
catalog(1292982,164,"Gauntlets of Glory",12360,18567,251291,274030)
catalog(1292983,164,"Shoulders of Glory",12360,18567,251291,274030)
catalog(1292984,164,"Greaves of Glory",12360,18567,251291,274030)
catalog(1292985,164,"Legguards of Glory",12360,18567,251291,274030)
catalog(1292986,164,"Handguards of Glory",12360,18567,251291,274030)
catalog(1292987,164,"Pauldrons of Glory",12360,18567,251291,274030)
catalog(1292988,164,"Sabatons of Glory",12360,18567,251291,274030)
catalog(1293088,202,"9-60 Battery Pack",3575,249391,249409)
catalog(1293559,171,"Flask of Natural Accuracy",13464,18256,248821,248822)
catalog(1293560,171,"Flask of Natural Aggression",13465,18256,248821,248822)
catalog(1293561,171,"Flask of Natural Precision",13463,18256,248822,248823)
catalog(1293562,171,"Flask of Natural Swiftness",13467,18256,248822,248823)
catalog(1293849,202,"Swiftfeather Arrow",7069,17056,251291)
catalog(1293850,202,"Swiftstrike Shot",7067,12365,251291)
catalog(1294014,185,"Sweetpaw Jam",3713,249796)
catalog(1294054,333,"Enchant Gloves - Lotus Claw",14343,16202,16204,248822)
catalog(1294289,165,"Centaur Hoofwarmers",4304,8343)
catalog(1295805,185,"Briny Seafood Stew",730,2692,12206)
catalog(1295834,185,"Plain Ol' Paletusk",769,2678)
catalog(1297120,197,"Venomspew Gloves",7082,14048,14341,14343)
catalog(1297121,197,"Venomspew Cord",7082,14048,14341,14343)
catalog(1297122,197,"Venomspew Footpads",7082,14048,14341,14343)
catalog(1297123,197,"Swarmtender's Gloves",7080,14048,14341,14343)
catalog(1297124,197,"Swarmtender's Cord",7080,14048,14341,14343)
catalog(1297125,197,"Swarmtender's Footpads",7080,14048,14341,14343)
catalog(1297126,165,"Bileblister Claws",7082,8170,12810,14341)
catalog(1297127,165,"Bileblister Girdle",7082,8170,12810,14341)
catalog(1297128,165,"Bileblister Boots",7082,8170,12810,14341)
catalog(1297129,165,"Hivethrasher's Claws",7076,8170,12810,14341)
catalog(1297130,165,"Hivethrasher's Girdle",7076,8170,12810,14341)
catalog(1297131,165,"Hivethrasher's Boots",7076,8170,12810,14341)
catalog(1297132,165,"Scalegut Clenchers",7078,12810,14341,15408)
catalog(1297133,165,"Scalegut Belt",7078,12810,14341,15408)
catalog(1297134,165,"Scalegut Treaders",7078,12810,14341,15408)
catalog(1297135,165,"Broodwatcher's Clenchers",7080,12810,14341,15408)
catalog(1297136,165,"Broodwatcher's Belt",7080,12810,14341,15408)
catalog(1297137,165,"Broodwatcher's Treaders",7080,12810,14341,15408)
catalog(1297138,164,"Goregasher Grips",7078,12359,12655,18567)
catalog(1297139,164,"Goregasher Support",7078,12359,12655,18567)
catalog(1297140,164,"Goregasher Stompers",7078,12359,12655,18567)
catalog(1297141,164,"Clutchlord's Grips",7076,12359,12655,18567)
catalog(1297142,164,"Clutchlord's Support",7076,12359,12655,18567)
catalog(1297143,164,"Clutchlord's Stompers",7076,12359,12655,18567)
catalog(1299914,165,"Spiritcaller Kilt",14341,15407,248825,274030)
catalog(1299915,165,"Spiritcaller Gloves",14341,15407,248825,274030)
catalog(1299916,165,"Spiritcaller Mantle",14341,15407,248825,274030)
catalog(1299917,165,"Spiritcaller Boots",14341,15407,248825,274030)
catalog(1301421,164,"Cloudy Skyforged Chainmail",2840,2880)
catalog(1301422,164,"Cloudy Skyforged Wristguards",2840)
catalog(1301423,164,"Cloudy Skyforged Gauntlets",2840)
catalog(1301424,164,"Cloudy Skyforged Chain",2840)
catalog(1301425,164,"Cloudy Skyforged Legguards",2840,2880)
catalog(1301426,164,"Cloudy Skyforged Greaves",2840)
catalog(1301427,165,"Cloudy Gustwoven Harness",2318,2320,4231)
catalog(1301428,165,"Cloudy Gustwoven Bracers",2318,2320)
catalog(1301429,165,"Cloudy Gustwoven Gloves",2318,2320)
catalog(1301430,165,"Cloudy Gustwoven Belt",2318,2320)
catalog(1301431,165,"Cloudy Gustwoven Trousers",2318,2320)
catalog(1301432,165,"Cloudy Gustwoven Boots",2318,2320)
catalog(1301433,165,"Cloudy Windraveled Jerkin",2318,2320,4231)
catalog(1301434,165,"Cloudy Windraveled Armguards",2318,2320)
catalog(1301435,165,"Cloudy Windraveled Mitts",2318,2320)
catalog(1301436,165,"Cloudy Windraveled Strap",2318,2320)
catalog(1301437,165,"Cloudy Windraveled Pants",2318,2320)
catalog(1301438,165,"Cloudy Windraveled Footwraps",2318,2320)
catalog(1301439,197,"Cloudy Stormsewn Vest",2320,2996)
catalog(1301440,197,"Cloudy Stormsewn Cuffs",2320,2996)
catalog(1301441,197,"Cloudy Stormsewn Handwraps",2320,2996)
catalog(1301442,197,"Cloudy Stormsewn Cord",2320,2996)
catalog(1301443,197,"Cloudy Stormsewn Leggings",2320,2996)
catalog(1301444,197,"Cloudy Stormsewn Shoes",2320,2996)
catalog(1301445,164,"Azure Skyforged Chainmail",2840,2880)
catalog(1301446,164,"Azure Skyforged Wristguards",2840)
catalog(1301447,164,"Azure Skyforged Gauntlets",2840)
catalog(1301448,164,"Azure Skyforged Chain",2840)
catalog(1301449,164,"Azure Skyforged Legguards",2840,2880)
catalog(1301450,164,"Azure Skyforged Greaves",2840)
catalog(1301451,165,"Azure Gustwoven Harness",2318,2320,4231)
catalog(1301452,165,"Azure Gustwoven Bracers",2318,2320)
catalog(1301453,165,"Azure Gustwoven Gloves",2318,2320)
catalog(1301454,165,"Azure Gustwoven Belt",2318,2320)
catalog(1301455,165,"Azure Gustwoven Trousers",2318,2320)
catalog(1301456,165,"Azure Gustwoven Boots",2318,2320)
catalog(1301457,165,"Azure Windraveled Jerkin",2318,2320,4231)
catalog(1301458,165,"Azure Windraveled Armguards",2318,2320)
catalog(1301459,165,"Azure Windraveled Mitts",2318,2320)
catalog(1301460,165,"Azure Windraveled Strap",2318,2320)
catalog(1301461,165,"Azure Windraveled Pants",2318,2320)
catalog(1301462,165,"Azure Windraveled Footwraps",2318,2320)
catalog(1301463,197,"Azure Stormsewn Vest",2320,2996)
catalog(1301464,197,"Azure Stormsewn Cuffs",2320,2996)
catalog(1301465,197,"Azure Stormsewn Handwraps",2320,2996)
catalog(1301466,197,"Azure Stormsewn Cord",2320,2996)
catalog(1301468,197,"Azure Stormsewn Leggings",2320,2996)
catalog(1301469,197,"Azure Stormsewn Shoes",2320,2996)
catalog(1301526,164,"Cloudy Skyforged Helm",3486,3575,5498)
catalog(1301527,164,"Cloudy Skyforged Pauldrons",3486,3575,5498)
catalog(1301528,165,"Cloudy Gustwoven Hood",2324,4234,4236,8343)
catalog(1301529,165,"Cloudy Gustwoven Spaulders",2324,4234,4236,8343)
catalog(1301530,165,"Cloudy Windraveled Cover",2324,4234,4236,8343)
catalog(1301531,165,"Cloudy Windraveled Drapes",2324,4234,4236,8343)
catalog(1301532,197,"Cloudy Stormsewn Cowl",2324,4305,8343,11134)
catalog(1301533,197,"Cloudy Stormsewn Epaulets",2324,4305,8343,11134)
catalog(1301534,164,"Azure Skyforged Helm",3486,3575,7909)
catalog(1301535,164,"Azure Skyforged Pauldrons",3486,3575,7909)
catalog(1301536,165,"Azure Gustwoven Hood",4234,4236,6260,8343)
catalog(1301537,165,"Azure Gustwoven Spaulders",4234,4236,6260,8343)
catalog(1301538,165,"Azure Windraveled Cover",4234,4236,6260,8343)
catalog(1301539,165,"Azure Windraveled Drapes",4234,4236,6260,8343)
catalog(1301540,197,"Azure Stormsewn Cowl",4305,6260,8343,11134)
catalog(1301541,197,"Azure Stormsewn Epaulets",4305,6260,8343,11134)
catalog(1302161,202,"Harvester Override Signalcaster",4363,4405,255007)
catalog(1302598,164,"Rough Copper Chain Boots",2840)
catalog(1302604,165,"Light Leather Reagent Bag",2318,2320,4231)
catalog(1306126,186,"Smelt Heavy Thorium",248815)
catalog(1306520,333,"Torch of Light",14344,16202,20725,274030)
catalog(1306521,333,"Steadfast Libram",16203,16204,20725,274030)
catalog(1306522,333,"Libram of Infusion",16203,16204,20725,274030)
catalog(1306523,333,"Totem of Urgency",16203,16204,20725,274030)
catalog(1306524,333,"Idol of Swiftness",16203,16204,20725,274030)
catalog(1306525,333,"Idol of the Ursine Twins",16203,16204,20725,274030)
catalog(1306526,165,"Elderwild Waistcord",248824,248825,274030)
catalog(1306527,165,"Outlaw's Collar",248824,248825,274030)
catalog(1306528,165,"Elderwild Pants",248824,248825,274030)
catalog(1306529,165,"Eternity Pauldrons",248824,248825,274030)
catalog(1306530,165,"Tranquil Wristguards",248824,248825,274030)
catalog(1306531,165,"Mourning Handguards",248824,248825,274030)
catalog(1306532,165,"Wild Leather Armor Kit",14341,248825)
catalog(1306533,164,"Ironwood Blade",251290,251291,274030)
catalog(1306534,164,"Forest Defender's Axe",251290,251291,274030)
catalog(1306535,164,"Greenhammer",251290,251291,274030)
catalog(1306536,164,"Evergreen Shield",251290,251291,274030)
catalog(1306537,164,"Depleted Thorium Sabatons",251290,251291,274030)
catalog(1306538,164,"Heavy Thorium Gauntlets",251290,251291,274030)
catalog(1306539,164,"Azerothium Legplates",251290,251291,274030)
catalog(1306540,197,"Robes of Fiery Devastation",14048,14342,274030)
catalog(1306541,197,"Mana-infused Cord",14048,14342,274030)
catalog(1306542,197,"Rime-encrusted Boots",14048,14342,274030)
catalog(1306543,197,"Fel Cape",14048,14342,274030)
catalog(1306544,197,"Cloak of Earth and Sky",14048,14342,274030)
catalog(1306545,197,"Felblood Soul Bag",14048,14256)
catalog(1306546,202,"SAF-T Ultra Precision Scope",251290,251291)
catalog(1306547,202,"Hyper Deluxe Sniper Rifle Mk XVII",12800,251290,251291,274030)
catalog(1308178,202,"Whimsical Waistwrap",4305,4375,4382)
catalog(1308179,202,"Gizmo Girdle",2319,4375,4382)
catalog(1308180,202,"Clanking Cord",2319,4363,4371)
catalog(1308183,202,"Floppy Goggles",4339,4389,5507)
catalog(1308184,202,"Bent Goggles",4234,4389,5507)
catalog(1308185,202,"Stuckbutton Goggles",4234,4389,5507)
catalog(1308186,202,"Dented Goggles",3860,4389,5507)
catalog(1317270,202,"Unsanctified Grenade",12359,14047,15992,18631)
catalog(1317279,171,"Transmute: Legionite",248819,251291)
catalog(1317958,202,"Satchel of Copper Bombs",2318,4359,4360)
catalog(1317959,202,"Satchel of Bronze Bombs",2319,4375,4380)
catalog(1317960,202,"Satchel of Iron Bombs",4304,4389,4394)
catalog(1317961,202,"Satchel of Dark Iron Bombs",8170,10560,16005)
catalog(1317962,164,"Cracked Blacksmith Hammer",818,2841,2842)
catalog(1317963,164,"Mithril Blacksmith Hammer",3577,3860,7910)
catalog(1317964,164,"Arcanite Blacksmith Hammer",11371,12360,12361)
catalog(1319154,202,"Small Purple Rocket",2319,4364)
catalog(1319155,202,"Small White Rocket",2319,4364)
catalog(1319156,202,"Small Yellow Rocket",2319,4364)
catalog(1319157,202,"Large Purple Rocket",4234,4377)
catalog(1319158,202,"Large White Rocket",4234,4377)
catalog(1319159,202,"Large Yellow Rocket",4234,4377)
catalog(1319160,202,"Purple Rocket Cluster",4304,10505)
catalog(1319161,202,"White Rocket Cluster",4304,10505)
catalog(1319162,202,"Yellow Rocket Cluster",4304,10505)
catalog(1319163,202,"Large Purple Rocket Cluster",8170,15992)
catalog(1319164,202,"Large White Rocket Cluster",8170,15992)
catalog(1319165,202,"Large Yellow Rocket Cluster",8170,15992)
catalog(1319313,185,"Plated Armorfish",3713,13890)
catalog(1328948,333,"Enchant Boots - Speed",11175,11176,11178,12361)
-- ToonKit field notes. Quest crafts and uncertain learning sources are references only.
register("Quest craft",1277779,171,"Blessed Moonwell Water",13463,13468,266138)
register("Quest craft",1277780,164,"Dark Iron Brazier",11371,12360,266139)
register("Quest craft",1277781,333,"Wisplight Lantern",16203,20725,266140)
register("Quest craft",1277782,202,"Moongazer's Lens",7191,16000,16006,266141)
register("Quest craft",1277783,165,"Drums of Glory",8170,15407,266142)
register("Quest craft",1277784,197,"Shroud of Stars",14048,14342,266143)
register("Unconfirmed",1255241,185,"Cleansing Stew",5471,12207,252948)
-- Read-only earlier build references. Never feed live shopping.
index.craftNotes={
    [2149]={product=2302,skill=1,yellow=40,green=55,gray=70,ingredients={[2318]=2,[2320]=1}},
    [2152]={product=2304,skill=1,yellow=30,green=45,gray=60,ingredients={[2318]=1}},
    [2153]={product=2303,yellow=45,green=60,gray=75,trainer=true,ingredients={[2318]=4,[2320]=1}},
    [2158]={product=2307,skill=65,yellow=95,green=110,gray=125,teaching=2406,ingredients={[2318]=7,[2320]=2}},
    [2159]={product=2308,yellow=70,green=85,gray=100,trainer=true,ingredients={[2318]=10,[2321]=2}},
    [2160]={product=2300,yellow=65,green=80,gray=95,trainer=true,ingredients={[2318]=8,[2320]=4}},
    [2161]={product=2309,yellow=80,green=95,gray=110,trainer=true,ingredients={[2318]=8,[2320]=5}},
    [2162]={product=2310,yellow=70,green=85,gray=100,trainer=true,ingredients={[2318]=5,[2320]=2}},
    [2163]={product=2311,skill=40,yellow=70,green=85,gray=100,teaching=2407,ingredients={[2318]=8,[2320]=2,[2324]=1}},
    [2164]={product=2312,skill=50,yellow=80,green=95,gray=110,teaching=2408,ingredients={[4231]=1,[2318]=4,[2320]=2}},
    [2165]={product=2313,yellow=90,green=97,gray=105,trainer=true,ingredients={[2319]=4,[2320]=1}},
    [2166]={product=2314,yellow=120,green=132,gray=145,trainer=true,ingredients={[2319]=10,[4231]=2,[2321]=2}},
    [2167]={product=2315,yellow=100,green=112,gray=125,trainer=true,ingredients={[2319]=4,[2321]=2,[4340]=1}},
    [2168]={product=2316,yellow=110,green=122,gray=135,trainer=true,ingredients={[2319]=8,[2321]=1,[4340]=1}},
    [2169]={product=2317,skill=75,yellow=100,green=112,gray=125,teaching=2409,ingredients={[2319]=6,[2321]=1,[4340]=1}},
    [2329]={product=2454,yellow=55,green=75,gray=95,trainer=true,ingredients={[2449]=1,[765]=1,[3371]=1}},
    [2331]={product=2455,yellow=65,green=85,gray=105,trainer=true,ingredients={[785]=1,[2447]=1,[3371]=1}},
    [2332]={product=2456,yellow=70,green=90,gray=110,trainer=true,ingredients={[785]=2,[2447]=1,[3371]=1}},
    [2333]={product=3390,skill=140,yellow=165,green=185,gray=205,teaching=3396,ingredients={[3355]=1,[2452]=1,[3372]=1}},
    [2334]={product=2458,yellow=80,green=100,gray=120,trainer=true,ingredients={[2449]=2,[2447]=1,[3371]=1}},
    [2335]={product=2459,skill=60,yellow=90,green=110,gray=130,teaching=2555,ingredients={[2452]=1,[2450]=1,[3371]=1}},
    [2385]={product=2568,yellow=45,green=57,gray=70,trainer=true,ingredients={[2996]=1,[2320]=1}},
    [2386]={product=2569,yellow=65,green=82,gray=100,trainer=true,ingredients={[2996]=3,[2320]=1,[2318]=1}},
    [2387]={product=2570,skill=1,yellow=35,green=47,gray=60,ingredients={[2996]=1,[2320]=1}},
    [2389]={product=2572,skill=25,yellow=50,green=67,gray=85,teaching=2598,ingredients={[2996]=3,[2320]=2,[2604]=2}},
    [2392]={product=2575,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2320]=1,[2604]=1}},
    [2393]={product=2576,yellow=35,green=47,gray=60,trainer=true,ingredients={[2996]=1,[2320]=1,[2324]=1}},
    [2394]={product=2577,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2320]=1,[6260]=1}},
    [2395]={product=2578,yellow=65,green=82,gray=100,trainer=true,ingredients={[2996]=4,[2318]=1,[2321]=1}},
    [2396]={product=2579,yellow=65,green=82,gray=100,trainer=true,ingredients={[2996]=3,[2321]=1,[2605]=1}},
    [2397]={product=2580,yellow=60,green=77,gray=95,trainer=true,ingredients={[2996]=2,[2320]=3}},
    [2399]={product=2582,yellow=85,green=102,gray=120,trainer=true,ingredients={[2997]=2,[2321]=2,[2605]=1}},
    [2401]={product=2583,yellow=95,green=112,gray=130,trainer=true,ingredients={[2997]=4,[2321]=2,[2318]=2}},
    [2402]={product=2584,yellow=80,green=97,gray=115,trainer=true,ingredients={[2997]=1,[2321]=1}},
    [2403]={product=2585,skill=80,yellow=105,green=122,gray=140,teaching=2601,ingredients={[2997]=4,[2321]=3,[4340]=1}},
    [2406]={product=2587,yellow=90,green=100,gray=110,trainer=true,ingredients={[2997]=2,[2321]=1,[4340]=1}},
    [2538]={product=2679,skill=1,yellow=45,green=65,gray=85,ingredients={[2672]=1}},
    [2539]={product=2680,yellow=50,green=70,gray=90,trainer=true,ingredients={[2672]=1,[2678]=1}},
    [2540]={product=2681,skill=1,yellow=45,green=65,gray=85,ingredients={[769]=1}},
    [2541]={product=2684,yellow=90,green=110,gray=130,trainer=true,ingredients={[2673]=1}},
    [2542]={product=724,skill=50,yellow=90,green=110,gray=130,teaching=2697,ingredients={[723]=1,[2678]=1}},
    [2543]={product=733,skill=75,yellow=115,green=135,gray=155,teaching=728,ingredients={[729]=1,[730]=1,[731]=1}},
    [2544]={product=2683,yellow=115,green=135,gray=155,trainer=true,ingredients={[2674]=1,[2678]=1}},
    [2545]={product=2682,skill=85,yellow=125,green=145,gray=165,teaching=2698,ingredients={[2675]=1,[2678]=1}},
    [2546]={product=2687,yellow=120,green=140,gray=160,trainer=true,ingredients={[2677]=1,[2678]=1}},
    [2547]={product=1082,skill=100,yellow=135,green=155,gray=175,teaching=2699,ingredients={[1081]=1,[1080]=1}},
    [2548]={product=2685,skill=110,yellow=130,green=150,gray=170,teaching=2700,ingredients={[2677]=2,[2692]=1}},
    [2549]={product=1017,skill=100,yellow=140,green=160,gray=180,teaching=2701,ingredients={[1015]=2,[2678]=1}},
    [2657]={product=2840,skill=1,yellow=25,green=47,gray=70,ingredients={[2770]=1}},
    [2658]={product=2842,yellow=100,green=112,gray=125,trainer=true,ingredients={[2775]=1}},
    [2659]={product=2841,yellow=65,green=90,gray=115,trainer=true,ingredients={[2840]=1,[3576]=1}},
    [2660]={product=2862,skill=1,yellow=15,green=35,gray=55,ingredients={[2835]=1}},
    [2661]={product=2851,yellow=70,green=90,gray=110,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6}},
    [2662]={product=2852,yellow=50,green=70,gray=90,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=4}},
    [2663]={product=2853,skill=1,yellow=20,green=40,gray=60,tools="Blacksmith Hammer",ingredients={[2840]=2}},
    [2664]={product=2854,yellow=90,green=102,gray=115,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=10,[3470]=3}},
    [2665]={product=2863,yellow=40,green=47,gray=55,trainer=true,ingredients={[2836]=1}},
    [2666]={product=2857,yellow=85,green=105,gray=125,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=10}},
    [2667]={product=2864,skill=55,yellow=95,green=115,gray=135,teaching=2881,tools="Blacksmith Hammer",ingredients={[2840]=12,[1210]=1,[3470]=2}},
    [2668]={product=2865,yellow=120,green=135,gray=150,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6}},
    [2670]={product=2866,yellow=120,green=135,gray=150,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=7}},
    [2672]={product=2868,yellow=125,green=140,gray=155,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=5,[3478]=2}},
    [2673]={product=2869,skill=105,yellow=135,green=150,gray=165,teaching=5578,tools="Blacksmith Hammer",ingredients={[2841]=10,[2842]=2,[3478]=2,[1705]=1}},
    [2674]={product=2871,yellow=100,green=107,gray=115,trainer=true,ingredients={[2838]=1}},
    [2675]={product=2870,yellow=150,green=165,gray=180,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=20,[1206]=2,[1705]=2,[5500]=2,[2842]=4}},
    [2737]={product=2844,yellow=55,green=75,gray=95,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6,[2880]=1,[2589]=2}},
    [2738]={product=2845,yellow=60,green=80,gray=100,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6,[2880]=1,[2589]=2}},
    [2739]={product=2847,yellow=65,green=85,gray=105,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6,[2880]=1,[2589]=2}},
    [2740]={product=2848,yellow=115,green=130,gray=145,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6,[2880]=4,[2319]=1}},
    [2741]={product=2849,yellow=120,green=135,gray=150,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=7,[2880]=4,[2319]=1}},
    [2742]={product=2850,yellow=125,green=140,gray=155,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=5,[2880]=4,[2319]=2}},
    [2795]={product=2888,skill=25,yellow=60,green=80,gray=100,teaching=2889,ingredients={[2886]=1,[2894]=1}},
    [2881]={product=2318,skill=1,yellow=20,green=30,gray=40,ingredients={[2934]=3}},
    [2963]={product=2996,skill=1,yellow=25,green=37,gray=50,ingredients={[2589]=2}},
    [2964]={product=2997,yellow=70,green=77,gray=85,trainer=true,ingredients={[2592]=3}},
    [3115]={product=3239,skill=1,yellow=15,green=35,gray=55,ingredients={[2835]=1}},
    [3116]={product=3240,yellow=40,green=47,gray=55,trainer=true,ingredients={[2836]=1}},
    [3117]={product=3241,yellow=100,green=107,gray=115,trainer=true,ingredients={[2838]=1}},
    [3170]={product=3382,yellow=60,green=80,gray=100,trainer=true,ingredients={[2447]=1,[2449]=2,[3371]=1}},
    [3171]={product=3383,yellow=120,green=140,gray=160,trainer=true,ingredients={[785]=1,[2450]=2,[3371]=1}},
    [3172]={product=3384,skill=110,yellow=135,green=155,gray=175,teaching=3393,ingredients={[785]=3,[3355]=1,[3371]=1}},
    [3173]={product=3385,yellow=145,green=165,gray=185,trainer=true,ingredients={[785]=1,[3820]=1,[3371]=1}},
    [3174]={product=3386,skill=120,yellow=145,green=165,gray=185,teaching=3394,ingredients={[1288]=1,[2453]=1,[3372]=1}},
    [3175]={product=3387,skill=250,teaching=3395,ingredients={[8839]=2,[8845]=1,[8925]=1}},
    [3176]={product=3388,yellow=150,green=170,gray=190,trainer=true,ingredients={[2453]=2,[2450]=2,[3372]=1}},
    [3177]={product=3389,yellow=155,green=175,gray=195,trainer=true,ingredients={[3355]=1,[3820]=1,[3372]=1}},
    [3188]={product=3391,skill=150,yellow=175,green=195,gray=215,teaching=6211,ingredients={[2449]=1,[3356]=1,[3372]=1}},
    [3230]={product=2457,skill=50,yellow=80,green=100,gray=120,teaching=2553,ingredients={[2452]=1,[765]=1,[3371]=1}},
    [3275]={product=1251,skill=1,yellow=30,green=45,gray=60,ingredients={[2589]=1}},
    [3276]={product=2581,yellow=50,green=75,gray=100,trainer=true,ingredients={[2589]=2}},
    [3277]={product=3530,yellow=80,green=115,gray=150,trainer=true,ingredients={[2592]=1}},
    [3278]={product=3531,yellow=115,green=150,gray=185,trainer=true,ingredients={[2592]=2}},
    [3292]={product=3487,yellow=110,green=130,gray=150,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=14,[2880]=2,[818]=2,[2319]=2}},
    [3293]={product=3488,yellow=70,green=90,gray=110,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=12,[2880]=2,[774]=2,[3470]=2,[2318]=2}},
    [3294]={product=3489,yellow=85,green=105,gray=125,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=10,[2880]=2,[2842]=2,[3470]=2,[2318]=2}},
    [3295]={product=3490,skill=100,yellow=130,green=145,gray=160,teaching=2883,tools="Blacksmith Hammer",ingredients={[2841]=4,[3466]=1,[2459]=1,[1210]=2,[3478]=2,[2319]=2}},
    [3296]={product=3491,yellow=135,green=150,gray=165,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=8,[3466]=1,[1206]=1,[1210]=1,[3478]=2,[2319]=2}},
    [3297]={product=3492,skill=120,yellow=150,green=165,gray=180,teaching=3608,tools="Blacksmith Hammer",ingredients={[3575]=6,[3466]=2,[3391]=1,[1705]=2,[3478]=2,[2319]=2}},
    [3304]={product=3576,yellow=50,green=62,gray=75,trainer=true,ingredients={[2771]=1}},
    [3307]={product=3575,yellow=130,green=135,gray=140,trainer=true,ingredients={[2772]=1}},
    [3308]={product=3577,yellow=170,green=177,gray=185,trainer=true,ingredients={[2776]=1}},
    [3319]={product=3469,yellow=60,green=80,gray=100,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=8}},
    [3320]={product=3470,yellow=45,green=65,gray=85,trainer=true,ingredients={[2835]=2}},
    [3321]={product=3471,skill=30,yellow=70,green=90,gray=110,teaching=3609,tools="Blacksmith Hammer",ingredients={[2840]=8,[774]=1,[3470]=2}},
    [3323]={product=3472,yellow=75,green=95,gray=115,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=8,[3470]=2}},
    [3324]={product=3473,yellow=75,green=95,gray=115,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=8,[2320]=3,[3470]=3}},
    [3325]={product=3474,skill=35,yellow=75,green=95,gray=115,teaching=3610,tools="Blacksmith Hammer",ingredients={[2840]=8,[818]=1,[774]=1}},
    [3326]={product=3478,yellow=50,green=70,gray=90,trainer=true,ingredients={[2836]=2}},
    [3328]={product=3480,yellow=115,green=130,gray=145,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=5,[1210]=1,[3478]=1}},
    [3330]={product=3481,skill=100,yellow=130,green=145,gray=160,teaching=2882,tools="Blacksmith Hammer",ingredients={[2841]=8,[2842]=2,[3478]=2}},
    [3331]={product=3482,yellow=135,green=150,gray=165,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6,[2842]=1,[3478]=2}},
    [3333]={product=3483,yellow=140,green=155,gray=170,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=8,[2842]=1,[3478]=2}},
    [3334]={product=3484,skill=120,yellow=150,green=165,gray=180,teaching=3611,tools="Blacksmith Hammer",ingredients={[3575]=4,[1705]=2,[3478]=2,[2605]=1}},
    [3336]={product=3485,skill=125,yellow=155,green=170,gray=185,teaching=3612,tools="Blacksmith Hammer",ingredients={[3575]=4,[5498]=2,[3478]=2,[2605]=1}},
    [3337]={product=3486,yellow=100,green=112,gray=125,trainer=true,ingredients={[2838]=3}},
    [3370]={product=3662,skill=80,yellow=120,green=140,gray=160,teaching=3678,ingredients={[2924]=1,[2678]=1}},
    [3371]={product=3220,skill=60,yellow=100,green=120,gray=140,teaching=3679,ingredients={[3173]=1,[3172]=1,[3174]=1}},
    [3372]={product=3663,skill=90,yellow=130,green=150,gray=170,teaching=3680,ingredients={[1468]=2,[2692]=1}},
    [3373]={product=3664,skill=120,yellow=160,green=180,gray=200,teaching=3681,ingredients={[3667]=1,[2692]=1}},
    [3376]={product=3665,skill=130,yellow=170,green=190,gray=210,teaching=3682,ingredients={[3685]=1,[2692]=1}},
    [3377]={product=3666,skill=110,yellow=150,green=170,gray=190,teaching=3683,ingredients={[2251]=2,[2692]=1}},
    [3397]={product=3726,skill=110,yellow=150,green=170,gray=190,teaching=3734,ingredients={[3730]=1,[2692]=1}},
    [3398]={product=3727,skill=125,yellow=175,green=195,gray=215,teaching=3735,ingredients={[3731]=1,[2692]=1}},
    [3399]={product=3728,skill=150,yellow=190,green=210,gray=230,teaching=3736,ingredients={[3731]=2,[3713]=1}},
    [3400]={product=3729,skill=175,yellow=215,green=235,gray=255,teaching=3737,ingredients={[3712]=1,[3713]=1}},
    [3448]={product=3823,yellow=185,green=205,gray=225,trainer=true,ingredients={[3818]=1,[3355]=1,[3372]=1}},
    [3449]={product=3824,skill=165,yellow=190,green=210,gray=230,teaching=6068,ingredients={[3818]=4,[3369]=4,[3372]=1}},
    [3450]={product=3825,skill=175,yellow=195,green=215,gray=235,teaching=3830,trainer=true,ingredients={[3355]=1,[3821]=1,[3372]=1}},
    [3451]={product=3826,skill=180,yellow=200,green=220,gray=240,teaching=3831,ingredients={[3357]=1,[2453]=1,[3372]=1}},
    [3452]={product=3827,yellow=180,green=200,gray=220,trainer=true,ingredients={[3820]=1,[3356]=1,[3372]=1}},
    [3453]={product=3828,skill=195,yellow=215,green=235,gray=255,teaching=3832,ingredients={[3358]=1,[3818]=1,[3372]=1}},
    [3454]={product=3829,skill=200,yellow=220,green=240,gray=260,teaching=14634,ingredients={[3358]=4,[3819]=2,[3372]=1}},
    [3491]={product=3848,yellow=110,green=125,gray=140,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6,[2880]=4,[3470]=2,[818]=1,[2319]=1}},
    [3492]={product=3849,skill=135,yellow=160,green=172,gray=185,teaching=12162,tools="Blacksmith Hammer",ingredients={[3575]=6,[3466]=2,[3486]=1,[1705]=2,[4234]=3}},
    [3493]={product=3850,skill=150,yellow=175,green=187,gray=200,teaching=3866,tools="Blacksmith Hammer",ingredients={[3575]=8,[3466]=2,[3486]=2,[1529]=2,[4234]=3}},
    [3494]={product=3851,skill=130,yellow=155,green=167,gray=180,teaching=10858,tools="Blacksmith Hammer",ingredients={[3575]=8,[3466]=2,[3486]=1,[2842]=4,[4234]=2}},
    [3495]={product=3852,skill=145,yellow=170,green=182,gray=195,teaching=3867,tools="Blacksmith Hammer",ingredients={[3575]=10,[3577]=4,[1705]=2,[3466]=2,[4234]=2,[3486]=2}},
    [3496]={product=3853,skill=155,yellow=180,green=192,gray=205,teaching=12163,tools="Blacksmith Hammer",ingredients={[3859]=8,[3466]=2,[3486]=2,[1705]=3,[4234]=3}},
    [3497]={product=3854,skill=175,yellow=200,green=212,gray=225,teaching=3868,tools="Blacksmith Hammer",ingredients={[3859]=8,[3466]=2,[3486]=2,[1529]=2,[3829]=1,[4234]=4}},
    [3498]={product=3855,skill=160,yellow=185,green=197,gray=210,teaching=12164,tools="Blacksmith Hammer",ingredients={[3575]=14,[3466]=2,[3486]=2,[3577]=4,[4234]=2}},
    [3500]={product=3856,skill=175,yellow=200,green=212,gray=225,teaching=3869,tools="Blacksmith Hammer",ingredients={[3859]=10,[3466]=2,[3486]=3,[3864]=2,[3824]=1,[4234]=3}},
    [3501]={product=3835,yellow=165,green=177,gray=190,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[2605]=1}},
    [3502]={product=3836,yellow=170,green=182,gray=195,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=12,[3864]=1,[2605]=1}},
    [3503]={product=3837,skill=165,yellow=190,green=202,gray=215,teaching=6047,tools="Blacksmith Hammer",ingredients={[3859]=8,[3577]=2,[3486]=2}},
    [3504]={product=3840,skill=135,yellow=160,green=172,gray=185,teaching=3870,tools="Blacksmith Hammer",ingredients={[3575]=7,[3486]=1,[2605]=1}},
    [3505]={product=3841,skill=150,yellow=175,green=187,gray=200,teaching=3871,tools="Blacksmith Hammer",ingredients={[3859]=6,[3577]=2,[3486]=1}},
    [3506]={product=3842,yellow=155,green=167,gray=180,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=8,[3486]=1,[2605]=1}},
    [3507]={product=3843,skill=145,yellow=170,green=182,gray=195,teaching=3872,tools="Blacksmith Hammer",ingredients={[3575]=10,[3577]=2,[3486]=1}},
    [3508]={product=3844,yellow=180,green=192,gray=205,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=20,[3486]=4,[1529]=2,[1206]=2,[4255]=1}},
    [3511]={product=3845,skill=170,yellow=195,green=207,gray=220,teaching=3873,tools="Blacksmith Hammer",ingredients={[3859]=12,[3577]=2,[3486]=4,[1529]=2}},
    [3513]={product=3846,skill=160,yellow=185,green=197,gray=210,teaching=3874,tools="Blacksmith Hammer",ingredients={[3859]=8,[3864]=1,[1705]=1,[3486]=2}},
    [3515]={product=3847,skill=175,yellow=200,green=212,gray=225,teaching=3875,tools="Blacksmith Hammer",ingredients={[3859]=10,[3577]=4,[3486]=4,[3864]=1}},
    [3569]={product=3859,yellow=165,green=165,gray=165,trainer=true,ingredients={[3575]=1,[3857]=1}},
    [3753]={product=4237,yellow=55,green=70,gray=85,trainer=true,ingredients={[2318]=6,[2320]=1}},
    [3755]={product=4238,skill=1,yellow=30,green=47,gray=65,trainer=true,ingredients={[2996]=3,[2320]=3}},
    [3756]={product=4239,yellow=70,green=85,gray=100,trainer=true,ingredients={[2318]=3,[2320]=2}},
    [3757]={product=4240,yellow=75,green=92,gray=110,trainer=true,ingredients={[2997]=3,[2321]=1}},
    [3758]={product=4241,skill=75,yellow=100,green=117,gray=135,teaching=4292,ingredients={[2997]=5,[2605]=1,[2321]=1}},
    [3759]={product=4242,yellow=80,green=95,gray=110,trainer=true,ingredients={[4231]=1,[2318]=6,[2320]=2}},
    [3760]={product=3719,yellow=145,green=155,gray=165,trainer=true,ingredients={[4234]=5,[2321]=2}},
    [3761]={product=4243,yellow=90,green=105,gray=120,trainer=true,ingredients={[4231]=3,[2318]=6,[2320]=4}},
    [3762]={product=4244,skill=75,yellow=100,green=112,gray=125,teaching=4293,ingredients={[4243]=1,[4231]=2,[2320]=2}},
    [3763]={product=4246,yellow=85,green=100,gray=115,trainer=true,ingredients={[2318]=6,[2320]=2}},
    [3764]={product=4247,yellow=145,green=157,gray=170,trainer=true,ingredients={[2319]=14,[2321]=4}},
    [3765]={product=4248,skill=95,yellow=140,green=152,gray=165,teaching=7360,ingredients={[2312]=1,[4233]=1,[2321]=1,[4340]=1}},
    [3766]={product=4249,yellow=125,green=137,gray=150,trainer=true,ingredients={[4246]=1,[4233]=1,[2321]=2,[4340]=1}},
    [3767]={product=4250,skill=95,yellow=125,green=137,gray=150,teaching=4294,ingredients={[2319]=8,[3383]=1,[2321]=2}},
    [3768]={product=4251,yellow=130,green=142,gray=155,trainer=true,ingredients={[4233]=1,[2319]=4,[2321]=1}},
    [3769]={product=4252,skill=115,yellow=140,green=152,gray=165,teaching=4296,ingredients={[2319]=12,[3390]=1,[4340]=1,[2321]=2}},
    [3770]={product=4253,yellow=135,green=147,gray=160,trainer=true,ingredients={[2319]=4,[4233]=2,[3389]=2,[3182]=2,[2321]=2}},
    [3771]={product=4254,skill=125,yellow=150,green=160,gray=170,teaching=4297,ingredients={[4234]=6,[5637]=2,[2321]=1}},
    [3772]={product=4255,skill=130,yellow=150,green=160,gray=170,teaching=7613,ingredients={[4234]=9,[2605]=2,[2321]=4}},
    [3773]={product=4256,skill=150,yellow=170,green=180,gray=190,teaching=4299,ingredients={[4236]=2,[4234]=12,[3824]=1,[2321]=2}},
    [3774]={product=4257,yellow=155,green=165,gray=175,trainer=true,ingredients={[4236]=1,[4234]=5,[2321]=1,[2605]=1,[7071]=1}},
    [3775]={product=4258,skill=145,yellow=165,green=175,gray=185,teaching=4298,ingredients={[4236]=2,[4234]=4,[2321]=1,[7071]=1}},
    [3776]={product=4259,yellow=175,green=185,gray=195,trainer=true,ingredients={[4236]=2,[4234]=6,[2605]=1,[2321]=1}},
    [3777]={product=4260,skill=170,yellow=190,green=200,gray=210,teaching=4300,ingredients={[4234]=6,[4236]=2,[4291]=1}},
    [3778]={product=4262,skill=160,yellow=180,green=190,gray=200,teaching=14635,ingredients={[4236]=4,[5500]=2,[1529]=2,[3864]=1,[2321]=1}},
    [3779]={product=4264,skill=175,yellow=195,green=205,gray=215,teaching=4301,ingredients={[4234]=6,[4236]=2,[4096]=2,[5633]=1,[4291]=1,[7071]=1}},
    [3780]={product=4265,yellow=145,green=155,gray=165,trainer=true,ingredients={[4234]=5,[2321]=1}},
    [3813]={product=4245,yellow=145,green=160,gray=175,trainer=true,ingredients={[4305]=3,[4234]=2,[2321]=3}},
    [3816]={product=4231,yellow=50,green=60,gray=70,trainer=true,ingredients={[783]=1,[4289]=1}},
    [3817]={product=4233,yellow=90,green=97,gray=105,trainer=true,ingredients={[4232]=1,[4289]=1}},
    [3818]={product=4236,yellow=135,green=140,gray=145,trainer=true,ingredients={[4235]=1,[4289]=3}},
    [3839]={product=4305,yellow=110,green=115,gray=120,trainer=true,ingredients={[4306]=4}},
    [3840]={product=4307,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2320]=1}},
    [3841]={product=4308,yellow=60,green=77,gray=95,trainer=true,ingredients={[2996]=3,[2320]=2,[2605]=1}},
    [3842]={product=4309,yellow=70,green=87,gray=105,trainer=true,ingredients={[2996]=4,[2321]=2}},
    [3843]={product=4310,yellow=85,green=102,gray=120,trainer=true,ingredients={[2997]=3,[2321]=1}},
    [3844]={product=4311,skill=80,yellow=105,green=122,gray=140,teaching=4346,ingredients={[2997]=3,[2321]=2,[5498]=2}},
    [3845]={product=4312,yellow=80,green=97,gray=115,trainer=true,ingredients={[2996]=5,[2318]=2,[2321]=1}},
    [3847]={product=4313,skill=75,yellow=80,green=97,gray=115,teaching=4345,ingredients={[2997]=4,[2318]=2,[2321]=1,[2604]=2}},
    [3848]={product=4314,yellow=110,green=127,gray=145,trainer=true,ingredients={[2997]=3,[2321]=2}},
    [3849]={product=4315,skill=95,yellow=120,green=137,gray=155,teaching=4347,ingredients={[2997]=6,[2319]=2,[2321]=2}},
    [3850]={product=4316,yellow=110,green=127,gray=145,trainer=true,ingredients={[2997]=5,[2321]=4}},
    [3851]={product=4317,skill=100,yellow=125,green=142,gray=160,teaching=4349,ingredients={[2997]=6,[5500]=1,[2321]=3}},
    [3852]={product=4318,yellow=125,green=140,gray=155,trainer=true,ingredients={[2997]=4,[2321]=3,[3383]=1}},
    [3854]={product=4319,skill=120,yellow=140,green=155,gray=170,teaching=7114,ingredients={[4305]=3,[4234]=2,[6260]=2,[2321]=2}},
    [3855]={product=4320,yellow=125,green=142,gray=160,trainer=true,ingredients={[4305]=2,[2319]=4,[3182]=4,[5500]=1}},
    [3856]={product=4321,skill=115,yellow=135,green=147,gray=160,teaching=4350,ingredients={[4305]=3,[3182]=1,[2321]=2}},
    [3857]={product=4322,skill=130,yellow=150,green=165,gray=180,teaching=14630,ingredients={[4305]=3,[2321]=2,[4337]=2}},
    [3858]={product=4323,skill=135,yellow=155,green=170,gray=185,teaching=4351,ingredients={[4305]=4,[4291]=1,[3824]=1}},
    [3859]={product=4324,yellow=145,green=160,gray=175,trainer=true,ingredients={[4305]=5,[6260]=4}},
    [3860]={product=4325,skill=140,yellow=160,green=175,gray=190,teaching=4352,ingredients={[4305]=4,[4291]=1,[4337]=2}},
    [3861]={product=4326,yellow=170,green=185,gray=200,trainer=true,ingredients={[4305]=4,[3827]=1,[4291]=1}},
    [3862]={product=4327,skill=165,yellow=185,green=200,gray=215,teaching=4355,ingredients={[4339]=3,[4291]=2,[3829]=1,[4337]=2}},
    [3863]={product=4328,skill=145,yellow=165,green=180,gray=195,teaching=4353,ingredients={[4305]=4,[4337]=2,[7071]=1}},
    [3864]={product=4329,skill=165,yellow=185,green=200,gray=215,teaching=4356,ingredients={[4339]=4,[4234]=4,[3864]=1,[7071]=1,[4291]=1}},
    [3865]={product=4339,yellow=145,green=147,gray=150,trainer=true,ingredients={[4338]=5}},
    [3866]={product=4330,yellow=110,green=127,gray=145,trainer=true,ingredients={[2997]=3,[2604]=2,[2321]=1}},
    [3868]={product=4331,skill=100,yellow=125,green=142,gray=160,teaching=4348,ingredients={[2997]=4,[5500]=1,[2321]=4,[2324]=2}},
    [3869]={product=4332,skill=110,yellow=120,green=125,gray=130,teaching=14627,ingredients={[4305]=1,[4341]=1,[2321]=1}},
    [3870]={product=4333,skill=120,yellow=130,green=135,gray=140,teaching=6401,ingredients={[4305]=2,[4340]=2,[2321]=1}},
    [3871]={product=4334,yellow=145,green=150,gray=155,trainer=true,ingredients={[4305]=3,[2324]=2,[2321]=1}},
    [3872]={product=4335,skill=150,yellow=160,green=165,gray=170,teaching=4354,ingredients={[4305]=4,[4342]=1,[4291]=1}},
    [3873]={product=4336,skill=165,yellow=175,green=180,gray=185,teaching=10728,ingredients={[4305]=5,[2325]=1,[4291]=1}},
    [3914]={product=4343,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2320]=1}},
    [3915]={product=4344,skill=1,yellow=35,green=47,gray=60,ingredients={[2996]=1,[2320]=1}},
    [3918]={product=4357,skill=1,yellow=20,green=30,gray=40,ingredients={[2835]=1}},
    [3919]={product=4358,skill=1,yellow=30,green=45,gray=60,ingredients={[4357]=1,[2589]=1}},
    [3920]={product=8067,skill=1,yellow=30,green=45,gray=60,ingredients={[4357]=1,[2840]=1}},
    [3922]={product=4359,yellow=45,green=52,gray=60,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=1}},
    [3923]={product=4360,yellow=60,green=75,gray=90,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=1,[4359]=1,[4357]=2,[2589]=1}},
    [3924]={product=4361,yellow=80,green=95,gray=110,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=2,[2880]=1}},
    [3925]={product=4362,yellow=80,green=95,gray=110,tools="Blacksmith Hammer",trainer=true,ingredients={[4361]=1,[4359]=1,[4399]=1}},
    [3926]={product=4363,yellow=95,green=110,gray=125,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4359]=2,[2840]=1,[2589]=2}},
    [3928]={product=4401,skill=75,yellow=105,green=120,gray=135,teaching=4408,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4363]=1,[4359]=1,[2840]=1,[774]=2}},
    [3929]={product=4364,yellow=85,green=90,gray=95,trainer=true,ingredients={[2836]=1}},
    [3930]={product=8068,yellow=85,green=90,gray=95,trainer=true,ingredients={[4364]=1,[2840]=1}},
    [3931]={product=4365,yellow=90,green=97,gray=105,trainer=true,ingredients={[4364]=3,[2589]=1}},
    [3932]={product=4366,yellow=115,green=130,gray=145,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4363]=1,[4359]=2,[2841]=1,[2592]=1}},
    [3933]={product=4367,skill=100,yellow=130,green=145,gray=160,teaching=4409,ingredients={[4364]=2,[4363]=1,[2318]=1,[159]=1}},
    [3934]={product=4368,yellow=130,green=145,gray=160,tools="Arclight Spanner",trainer=true,ingredients={[2318]=6,[818]=2}},
    [3936]={product=4369,yellow=130,green=142,gray=155,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4361]=2,[4359]=4,[4399]=1,[2319]=2}},
    [3937]={product=4370,yellow=105,green=130,gray=155,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=3,[4364]=4,[4404]=1}},
    [3938]={product=4371,yellow=105,green=130,gray=155,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=2,[2880]=1}},
    [3939]={product=4372,skill=120,yellow=145,green=157,gray=170,teaching=13309,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4371]=2,[4359]=2,[4400]=1,[1206]=3}},
    [3940]={product=4373,skill=120,yellow=145,green=157,gray=170,teaching=4410,ingredients={[2319]=4,[1210]=2}},
    [3941]={product=4374,yellow=120,green=145,gray=170,tools="Blacksmith Hammer",trainer=true,ingredients={[4364]=4,[2841]=2,[4404]=1,[2592]=1}},
    [3942]={product=4375,yellow=125,green=150,gray=175,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[2841]=2,[2592]=1}},
    [3944]={product=4376,skill=125,yellow=125,green=150,gray=175,teaching=4411,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4375]=1,[4402]=1}},
    [3945]={product=4377,yellow=125,green=135,gray=145,trainer=true,ingredients={[2838]=1}},
    [3946]={product=4378,yellow=125,green=135,gray=145,trainer=true,ingredients={[4377]=2,[2592]=1}},
    [3947]={product=8069,yellow=125,green=135,gray=145,trainer=true,ingredients={[4377]=1,[2841]=1}},
    [3949]={product=4379,yellow=155,green=167,gray=180,trainer=true,ingredients={[4371]=2,[4375]=2,[4400]=1,[2842]=3}},
    [3950]={product=4380,yellow=140,green=165,gray=190,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4377]=2,[2841]=3,[4404]=1}},
    [3952]={product=4381,skill=140,yellow=165,green=177,gray=190,teaching=14639,ingredients={[4371]=1,[4375]=2,[2319]=2,[1206]=1}},
    [3953]={product=4382,yellow=145,green=170,gray=195,trainer=true,ingredients={[2841]=2,[2319]=1,[2592]=1}},
    [3954]={product=4383,skill=145,yellow=170,green=182,gray=195,teaching=4412,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4371]=3,[4375]=3,[4400]=1,[1705]=2}},
    [3955]={product=4384,yellow=175,green=187,gray=200,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4382]=1,[4375]=1,[4377]=2,[2592]=2}},
    [3956]={product=4385,yellow=175,green=187,gray=200,tools="Arclight Spanner",trainer=true,ingredients={[2319]=4,[1206]=2,[4368]=1}},
    [3957]={product=4386,skill=155,yellow=175,green=185,gray=195,teaching=13308,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4375]=1,[3829]=1}},
    [3958]={product=4387,yellow=160,green=170,gray=180,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=2}},
    [3959]={product=4388,skill=160,yellow=180,green=190,gray=200,teaching=4413,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4375]=3,[4306]=2,[1529]=1,[4371]=1}},
    [3960]={product=4403,skill=165,yellow=185,green=195,gray=205,teaching=4414,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4371]=4,[4387]=1,[4377]=4,[2319]=4}},
    [3961]={product=4389,yellow=170,green=190,gray=210,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3575]=1,[10558]=1}},
    [3962]={product=4390,yellow=175,green=195,gray=215,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=1,[4377]=1,[4306]=1}},
    [3963]={product=4391,yellow=175,green=195,gray=215,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4387]=2,[4382]=1,[4389]=2,[4234]=4}},
    [3965]={product=4392,yellow=185,green=205,gray=225,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[4387]=1,[4382]=1,[4389]=1,[4234]=4}},
    [3966]={product=4393,skill=185,yellow=205,green=215,gray=225,teaching=4415,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4234]=6,[3864]=2}},
    [3967]={product=4394,yellow=190,green=210,gray=230,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3575]=3,[4377]=3,[4404]=1}},
    [3968]={product=4395,skill=195,yellow=215,green=225,gray=235,teaching=4416,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4377]=3,[3575]=2,[4389]=1}},
    [3969]={product=4396,skill=200,yellow=220,green=230,gray=240,teaching=13311,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4382]=1,[4387]=4,[4389]=4,[3864]=2,[7191]=1}},
    [3971]={product=4397,skill=200,yellow=220,green=230,gray=240,teaching=7742,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4389]=4,[1529]=2,[1705]=2,[3864]=2,[7191]=1}},
    [3972]={product=4398,skill=200,yellow=200,green=220,gray=240,teaching=4417,ingredients={[10505]=2,[4234]=2,[159]=1}},
    [3973]={product=4404,yellow=110,green=125,gray=140,trainer=true,ingredients={[2842]=1}},
    [3977]={product=4405,yellow=90,green=105,gray=120,tools="Arclight Spanner",trainer=true,ingredients={[4361]=1,[774]=1,[4359]=1}},
    [3978]={product=4406,yellow=135,green=147,gray=160,tools="Arclight Spanner",trainer=true,ingredients={[4371]=1,[1206]=1}},
    [3979]={product=4407,skill=180,yellow=200,green=210,gray=220,teaching=13310,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4371]=1,[1529]=1,[3864]=1}},
    [4094]={product=4457,skill=175,yellow=215,green=235,gray=255,teaching=4609,ingredients={[3404]=1,[2692]=1}},
    [4096]={product=4455,skill=140,yellow=160,green=170,gray=180,teaching=13287,ingredients={[4461]=6,[4234]=4,[2321]=2}},
    [4097]={product=4456,skill=140,yellow=160,green=170,gray=180,teaching=13288,ingredients={[4461]=4,[4234]=4,[2321]=2}},
    [4508]={product=4596,skill=50,yellow=55,green=75,gray=95,teaching=4597,trainer=true,ingredients={[3371]=1,[2447]=1,[730]=1}},
    [4942]={product=4623,skill=215,yellow=230,green=250,gray=270,teaching=4624,ingredients={[3858]=1,[3821]=1,[3372]=1}},
    [5244]={product=5081,skill=35,yellow=65,green=80,gray=95,teaching=5083,ingredients={[5082]=3,[2318]=4,[2320]=1}},
    [6412]={product=5472,skill=10,yellow=50,green=70,gray=90,teaching=5482,ingredients={[5465]=1}},
    [6413]={product=5473,skill=20,yellow=60,green=80,gray=100,teaching=5483,ingredients={[5466]=1}},
    [6414]={product=5474,skill=35,yellow=75,green=95,gray=115,teaching=5484,ingredients={[5467]=1,[2678]=1}},
    [6415]={product=5476,skill=50,yellow=90,green=110,gray=130,teaching=5485,ingredients={[5468]=1,[2678]=1}},
    [6416]={product=5477,skill=50,yellow=90,green=110,gray=130,teaching=5486,ingredients={[5469]=1,[4536]=1}},
    [6417]={product=5478,skill=90,yellow=130,green=150,gray=170,teaching=5487,ingredients={[5051]=1}},
    [6418]={product=5479,skill=100,yellow=140,green=160,gray=180,teaching=5488,ingredients={[5470]=1,[2692]=1}},
    [6419]={product=5480,skill=110,yellow=150,green=170,gray=190,teaching=5489,ingredients={[5471]=1,[2678]=4}},
    [6458]={product=5507,yellow=160,green=172,gray=185,trainer=true,ingredients={[4371]=2,[4375]=2,[4363]=1,[1206]=1}},
    [6499]={product=5525,yellow=90,green=110,gray=130,trainer=true,ingredients={[5503]=1,[159]=1}},
    [6500]={product=5527,yellow=165,green=185,gray=205,trainer=true,ingredients={[5504]=1,[2692]=1}},
    [6501]={product=5526,skill=90,yellow=130,green=150,gray=170,teaching=5528,ingredients={[5503]=1,[1179]=1,[2678]=1}},
    [6517]={product=5540,yellow=115,green=130,gray=145,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6,[3466]=1,[5498]=2,[3478]=2}},
    [6518]={product=5541,skill=115,yellow=145,green=160,gray=175,teaching=5543,tools="Blacksmith Hammer",ingredients={[2841]=10,[3466]=1,[5500]=1,[3478]=2,[2319]=2}},
    [6521]={product=5542,yellow=95,green=112,gray=130,trainer=true,ingredients={[2997]=3,[2321]=2,[5498]=1}},
    [6617]={product=5631,skill=60,yellow=90,green=110,gray=130,teaching=5640,ingredients={[5635]=1,[2450]=1,[3371]=1}},
    [6618]={product=5633,skill=175,yellow=195,green=215,gray=235,teaching=5643,ingredients={[5637]=1,[3356]=1,[3372]=1}},
    [6624]={product=5634,skill=150,yellow=175,green=195,gray=215,teaching=5642,ingredients={[6370]=2,[3820]=1,[3372]=1}},
    [6661]={product=5739,yellow=185,green=195,gray=205,trainer=true,ingredients={[4234]=14,[2321]=2,[7071]=1}},
    [6686]={product=5762,skill=50,yellow=75,green=92,gray=110,teaching=5771,ingredients={[2996]=4,[2321]=1,[2604]=1}},
    [6688]={product=5763,skill=90,yellow=115,green=132,gray=150,teaching=5772,ingredients={[2997]=5,[2604]=1,[2321]=1}},
    [6690]={product=5766,yellow=130,green=145,gray=160,trainer=true,ingredients={[4305]=2,[2321]=2,[3182]=2}},
    [6692]={product=5770,skill=125,yellow=145,green=160,gray=175,teaching=5773,ingredients={[4305]=4,[2321]=2,[3182]=2}},
    [6693]={product=5764,skill=140,yellow=160,green=175,gray=190,teaching=5774,ingredients={[4305]=5,[4234]=3,[2321]=3,[2605]=1}},
    [6695]={product=5765,skill=150,yellow=170,green=185,gray=200,teaching=5775,ingredients={[4305]=6,[2325]=1,[2321]=4}},
    [6702]={product=5780,skill=65,yellow=95,green=110,gray=125,teaching=5786,ingredients={[5784]=8,[2318]=6,[2321]=1}},
    [6703]={product=5781,skill=70,yellow=100,green=115,gray=130,teaching=5787,ingredients={[5784]=12,[4231]=1,[2318]=8,[2321]=1}},
    [6704]={product=5782,skill=145,yellow=165,green=175,gray=185,teaching=5788,ingredients={[5785]=12,[4236]=1,[4234]=10,[2321]=3}},
    [6705]={product=5783,skill=165,yellow=185,green=195,gray=205,teaching=5789,ingredients={[5785]=16,[4236]=1,[4234]=14,[4291]=1}},
    [7126]={product=5957,skill=1,yellow=40,green=55,gray=70,ingredients={[2318]=3,[2320]=1}},
    [7133]={product=5958,skill=80,yellow=105,green=117,gray=130,teaching=5972,ingredients={[2319]=8,[2997]=1,[2321]=1}},
    [7135]={product=5961,yellow=115,green=127,gray=140,trainer=true,ingredients={[2319]=12,[4340]=1,[2321]=1}},
    [7147]={product=5962,yellow=155,green=165,gray=175,trainer=true,ingredients={[4234]=12,[4305]=2,[2321]=2}},
    [7149]={product=5963,skill=145,yellow=165,green=175,gray=185,teaching=5973,ingredients={[4234]=10,[2321]=2,[1206]=1}},
    [7151]={product=5964,yellow=170,green=180,gray=190,trainer=true,ingredients={[4234]=8,[4236]=1,[2321]=2}},
    [7153]={product=5965,skill=160,yellow=180,green=190,gray=200,teaching=5974,ingredients={[4234]=14,[4305]=2,[4291]=2}},
    [7156]={product=5966,yellow=185,green=195,gray=205,trainer=true,ingredients={[4234]=4,[4236]=1,[4291]=1}},
    [7179]={product=5996,yellow=120,green=140,gray=160,trainer=true,ingredients={[3820]=1,[6370]=2,[3371]=1}},
    [7183]={product=5997,skill=1,yellow=55,green=75,gray=95,ingredients={[765]=1,[2447]=1,[3371]=1}},
    [7213]={product=6038,skill=175,yellow=215,green=235,gray=255,teaching=6039,ingredients={[4655]=1,[2692]=1}},
    [7221]={product=6042,skill=125,yellow=155,green=170,gray=185,teaching=6044,tools="Blacksmith Hammer",ingredients={[3575]=6,[3478]=4}},
    [7222]={product=6043,skill=140,yellow=165,green=177,gray=190,teaching=6045,tools="Blacksmith Hammer",ingredients={[3575]=4,[3478]=2,[1705]=1}},
    [7223]={product=6040,yellow=185,green=197,gray=210,tools="Blacksmith Hammer",trainer=true,ingredients={[3859]=5,[3486]=2}},
    [7224]={product=6041,skill=165,yellow=190,green=202,gray=215,teaching=6046,tools="Blacksmith Hammer",ingredients={[3859]=8,[3486]=2,[4234]=4}},
    [7255]={product=6051,skill=100,yellow=130,green=150,gray=170,teaching=6053,ingredients={[2453]=1,[2452]=1,[3371]=1}},
    [7256]={product=6048,skill=135,yellow=160,green=180,gray=200,teaching=6054,ingredients={[3369]=1,[3356]=1,[3372]=1}},
    [7257]={product=6049,skill=165,yellow=210,green=230,gray=250,teaching=6055,ingredients={[4402]=1,[6371]=1,[3372]=1}},
    [7258]={product=6050,skill=190,yellow=205,green=225,gray=245,teaching=6056,ingredients={[3819]=1,[3821]=1,[3372]=1}},
    [7259]={product=6052,skill=190,yellow=210,green=230,gray=250,teaching=6057,ingredients={[3357]=1,[3820]=1,[3372]=1}},
    [7408]={product=6214,yellow=80,green=100,gray=120,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=12,[2880]=2,[2318]=2}},
    [7418]={skill=1,yellow=20,green=22,gray=25,tools="Runed Copper Rod",ingredients={[247786]=1}},
    [7420]={yellow=70,green=90,gray=110,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1}},
    [7421]={product=6218,skill=1,yellow=5,green=7,gray=10,ingredients={[6217]=1,[247786]=1}},
    [7426]={yellow=90,green=110,gray=130,tools="Runed Copper Rod",trainer=true,ingredients={[10938]=1}},
    [7428]={skill=1,yellow=80,green=100,gray=120,tools="Runed Copper Rod",ingredients={[10938]=1}},
    [7430]={product=6219,yellow=70,green=80,gray=90,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6}},
    [7443]={skill=20,yellow=80,green=100,gray=120,teaching=6342,tools="Runed Copper Rod",ingredients={[10938]=1}},
    [7454]={yellow=95,green=115,gray=135,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1,[10938]=1}},
    [7457]={yellow=100,green=120,gray=140,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=2}},
    [7623]={product=6238,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=3,[2320]=1}},
    [7624]={product=6241,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=3,[2320]=1,[2324]=1}},
    [7629]={product=6239,skill=35,yellow=60,green=77,gray=95,teaching=6271,ingredients={[2996]=3,[2320]=1,[2604]=1}},
    [7630]={product=6240,skill=35,yellow=60,green=77,gray=95,teaching=6270,ingredients={[2996]=3,[2320]=1,[6260]=1}},
    [7633]={product=6242,skill=45,yellow=70,green=87,gray=105,teaching=6272,ingredients={[2996]=4,[2320]=2,[6260]=2}},
    [7639]={product=6263,skill=75,yellow=100,green=117,gray=135,teaching=6274,ingredients={[2997]=4,[2321]=2,[6260]=2}},
    [7643]={product=6264,skill=90,yellow=115,green=132,gray=150,teaching=6275,ingredients={[2997]=5,[2321]=3,[2604]=3}},
    [7745]={yellow=130,green=150,gray=170,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1,[10978]=1}},
    [7748]={yellow=105,green=125,gray=145,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1,[10938]=1}},
    [7751]={product=6290,skill=1,yellow=45,green=65,gray=85,teaching=6325,ingredients={[6291]=1}},
    [7752]={product=787,skill=1,yellow=45,green=65,gray=85,teaching=6326,ingredients={[6303]=1}},
    [7753]={product=4592,skill=50,yellow=90,green=110,gray=130,teaching=6328,ingredients={[6289]=1}},
    [7754]={product=6316,skill=50,yellow=90,green=110,gray=130,teaching=6329,ingredients={[6317]=1,[2678]=1}},
    [7755]={product=4593,skill=100,yellow=140,green=160,gray=180,teaching=6330,ingredients={[6308]=1}},
    [7766]={skill=60,yellow=105,green=125,gray=145,teaching=6344,tools="Runed Copper Rod",ingredients={[10938]=1}},
    [7771]={skill=90,yellow=110,green=130,gray=150,teaching=6345,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=2}},
    [7776]={skill=80,yellow=115,green=135,gray=155,teaching=6346,tools="Runed Copper Rod",ingredients={[10938]=2}},
    [7779]={yellow=115,green=135,gray=155,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1,[10938]=2}},
    [7782]={skill=80,yellow=115,green=135,gray=155,teaching=6347,tools="Runed Copper Rod",ingredients={[10940]=3}},
    [7786]={skill=90,yellow=120,green=140,gray=160,teaching=6348,tools="Runed Copper Rod",ingredients={[10940]=2,[10939]=1}},
    [7788]={yellow=120,green=140,gray=160,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=1,[10938]=1,[10978]=1}},
    [7793]={skill=100,yellow=130,green=150,gray=170,teaching=6349,tools="Runed Copper Rod",ingredients={[10938]=4}},
    [7795]={product=6339,yellow=130,green=150,gray=170,trainer=true,ingredients={[6338]=1,[10940]=3,[10938]=4,[1210]=1}},
    [7817]={product=6350,yellow=100,green=115,gray=130,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=6,[3470]=6}},
    [7818]={product=6338,yellow=80,green=82,gray=85,tools="Blacksmith Hammer",trainer=true,ingredients={[2842]=1,[3470]=2}},
    [7827]={product=5095,skill=50,yellow=90,green=110,gray=130,teaching=6368,ingredients={[6361]=1}},
    [7828]={product=4594,skill=175,yellow=190,green=210,gray=230,teaching=6369,ingredients={[6362]=1}},
    [7836]={product=6370,yellow=80,green=90,gray=100,trainer=true,ingredients={[6358]=2,[3371]=1}},
    [7837]={product=6371,yellow=150,green=160,gray=170,trainer=true,ingredients={[6359]=2,[3371]=1}},
    [7841]={product=6372,yellow=130,green=150,gray=170,trainer=true,ingredients={[2452]=1,[6370]=1,[3371]=1}},
    [7845]={product=6373,yellow=165,green=185,gray=205,trainer=true,ingredients={[6371]=2,[3356]=1,[3372]=1}},
    [7857]={yellow=145,green=165,gray=185,tools="Runed Silver Rod",trainer=true,ingredients={[10940]=2,[10998]=1}},
    [7859]={skill=120,yellow=145,green=165,gray=185,teaching=6375,tools="Runed Silver Rod",ingredients={[10998]=1}},
    [7861]={yellow=150,green=170,gray=190,tools="Runed Silver Rod",trainer=true,ingredients={[6371]=1,[10998]=1}},
    [7863]={skill=125,yellow=150,green=170,gray=190,teaching=6376,tools="Runed Silver Rod",trainer=true,ingredients={[10940]=4}},
    [7867]={skill=125,yellow=150,green=170,gray=190,teaching=6377,tools="Runed Silver Rod",ingredients={[10940]=3,[10998]=1}},
    [7892]={product=6384,skill=95,yellow=120,green=137,gray=155,teaching=6390,ingredients={[2997]=4,[6260]=2,[4340]=1,[2321]=1}},
    [7893]={product=6385,skill=95,yellow=120,green=137,gray=155,teaching=6391,ingredients={[2997]=4,[2605]=2,[4340]=1,[2321]=1}},
    [7928]={product=6450,yellow=150,green=180,gray=210,trainer=true,ingredients={[4306]=1}},
    [7929]={product=6451,skill=180,yellow=180,green=210,gray=240,teaching=16112,ingredients={[4306]=2}},
    [7934]={product=6452,yellow=80,green=115,gray=150,trainer=true,ingredients={[1475]=1}},
    [7935]={product=6453,skill=130,yellow=130,green=165,gray=200,teaching=6454,ingredients={[1288]=1}},
    [7953]={product=6466,skill=65,yellow=95,green=110,gray=125,teaching=6474,ingredients={[6470]=8,[4231]=1,[2321]=1}},
    [7954]={product=6467,skill=80,yellow=105,green=117,gray=130,teaching=6475,ingredients={[6471]=2,[6470]=6,[2321]=2}},
    [7955]={product=6468,skill=90,yellow=115,green=127,gray=140,teaching=6476,ingredients={[6471]=10,[6470]=10,[2321]=2}},
    [8238]={product=6657,skill=85,yellow=125,green=145,gray=165,teaching=6661,ingredients={[6522]=1,[2678]=1}},
    [8240]={product=6662,skill=90,yellow=120,green=140,gray=160,teaching=6663,ingredients={[6522]=1,[2449]=1,[3371]=1}},
    [8243]={product=4852,skill=185,yellow=185,green=205,gray=225,teaching=6672,ingredients={[4611]=1,[4377]=1,[4306]=1}},
    [8322]={product=6709,skill=65,yellow=90,green=105,gray=120,teaching=6710,ingredients={[2318]=6,[4231]=1,[2320]=4,[5498]=1}},
    [8334]={product=6712,yellow=115,green=122,gray=130,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=1,[4359]=2,[2880]=1}},
    [8339]={product=6714,skill=100,yellow=115,green=122,gray=130,teaching=6716,ingredients={[4364]=3,[2589]=1,[260794]=1}},
    [8367]={product=6731,skill=100,yellow=115,green=135,gray=155,teaching=6735,tools="Blacksmith Hammer",ingredients={[2840]=16,[818]=2,[3470]=3}},
    [8465]={product=6786,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2320]=1,[6260]=1,[2324]=1}},
    [8467]={product=6787,yellow=110,green=127,gray=145,trainer=true,ingredients={[2997]=3,[2324]=4,[2321]=1}},
    [8483]={product=6795,yellow=135,green=140,gray=145,trainer=true,ingredients={[4305]=3,[2324]=2,[4291]=1}},
    [8489]={product=6796,yellow=150,green=155,gray=160,trainer=true,ingredients={[4305]=3,[2604]=2,[4291]=1}},
    [8604]={product=6888,skill=1,yellow=45,green=65,gray=85,ingredients={[6889]=1,[2678]=1}},
    [8607]={product=6890,skill=40,yellow=80,green=100,gray=120,teaching=6892,ingredients={[3173]=1}},
    [8758]={product=7046,yellow=135,green=150,gray=165,trainer=true,ingredients={[4305]=4,[6260]=2,[2321]=3}},
    [8760]={product=7048,yellow=130,green=135,gray=140,trainer=true,ingredients={[4305]=2,[6260]=2,[2321]=1}},
    [8762]={product=7050,yellow=135,green=140,gray=145,trainer=true,ingredients={[4305]=3,[2321]=2}},
    [8764]={product=7051,yellow=155,green=170,gray=185,trainer=true,ingredients={[4305]=3,[7067]=1,[2321]=2}},
    [8766]={product=7052,yellow=160,green=175,gray=190,trainer=true,ingredients={[4305]=4,[7070]=1,[6260]=2,[2321]=2,[7071]=1}},
    [8768]={product=7071,yellow=125,green=127,gray=130,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=1}},
    [8770]={product=7054,yellow=175,green=190,gray=205,trainer=true,ingredients={[4339]=2,[7067]=2,[7070]=2,[7068]=2,[7069]=2,[4291]=2}},
    [8772]={product=7055,yellow=160,green=175,gray=190,trainer=true,ingredients={[4305]=4,[7071]=1,[2604]=2,[4291]=1}},
    [8774]={product=7057,yellow=165,green=180,gray=195,trainer=true,ingredients={[4305]=5,[4291]=2}},
    [8776]={product=7026,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=1,[2320]=1}},
    [8780]={product=7047,skill=120,yellow=140,green=155,gray=170,teaching=7092,ingredients={[4305]=3,[4234]=2,[6048]=2,[2321]=2}},
    [8782]={product=7049,skill=125,yellow=145,green=160,gray=175,teaching=7091,ingredients={[4305]=3,[4234]=2,[929]=4,[2321]=1}},
    [8784]={product=7065,skill=130,yellow=150,green=165,gray=180,teaching=7090,ingredients={[4305]=5,[2605]=2,[4291]=1}},
    [8786]={product=7053,skill=140,yellow=160,green=175,gray=190,teaching=7089,ingredients={[4305]=3,[6260]=2,[2321]=2}},
    [8789]={product=7056,skill=145,yellow=165,green=180,gray=195,teaching=7087,ingredients={[4305]=5,[2604]=2,[6371]=2,[4291]=1}},
    [8791]={product=7058,yellow=170,green=180,gray=190,trainer=true,ingredients={[4305]=4,[2604]=2,[2321]=2}},
    [8793]={product=7059,skill=155,yellow=175,green=190,gray=205,teaching=7084,ingredients={[4305]=5,[6371]=2,[2604]=2,[4291]=2}},
    [8795]={product=7060,skill=155,yellow=175,green=190,gray=205,teaching=7085,ingredients={[4305]=6,[7072]=2,[6260]=2,[4291]=2}},
    [8797]={product=7061,skill=160,yellow=180,green=195,gray=210,teaching=7086,ingredients={[4305]=5,[7067]=4,[4234]=4,[7071]=1,[4291]=2}},
    [8799]={product=7062,yellow=180,green=190,gray=200,trainer=true,ingredients={[4305]=4,[2604]=2,[4291]=2}},
    [8802]={product=7063,skill=170,yellow=185,green=200,gray=215,teaching=7088,ingredients={[4305]=8,[7068]=4,[3827]=2,[2604]=4,[4291]=1}},
    [8804]={product=7064,yellow=190,green=205,gray=220,trainer=true,ingredients={[4305]=6,[7068]=2,[6371]=2,[4304]=2,[2604]=4,[4291]=2}},
    [8880]={product=7166,yellow=65,green=85,gray=105,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=6,[2880]=1,[3470]=1,[2318]=1}},
    [8895]={product=7189,skill=130,yellow=245,green=255,gray=265,teaching=7192,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10026]=1,[10559]=2,[4234]=4,[9061]=2,[10560]=1}},
    [9058]={product=7276,skill=1,yellow=40,green=55,gray=70,ingredients={[2318]=2,[2320]=1}},
    [9059]={product=7277,skill=1,yellow=40,green=55,gray=70,ingredients={[2318]=2,[2320]=3}},
    [9060]={product=7278,yellow=55,green=70,gray=85,trainer=true,ingredients={[2318]=4,[2320]=2}},
    [9062]={product=7279,yellow=55,green=70,gray=85,trainer=true,ingredients={[2318]=3,[2320]=4}},
    [9064]={product=7280,skill=30,yellow=60,green=75,gray=90,teaching=7288,ingredients={[2318]=5,[2320]=5}},
    [9065]={product=7281,yellow=75,green=90,gray=105,trainer=true,ingredients={[2318]=6,[2320]=4}},
    [9068]={product=7282,yellow=100,green=115,gray=130,trainer=true,ingredients={[2318]=10,[4231]=1,[2321]=1}},
    [9070]={product=7283,skill=75,yellow=100,green=112,gray=125,teaching=7289,ingredients={[7286]=12,[2319]=4,[2321]=1}},
    [9072]={product=7284,skill=95,yellow=120,green=132,gray=145,teaching=7290,ingredients={[7287]=6,[2319]=4,[2321]=1}},
    [9074]={product=7285,yellow=120,green=132,gray=145,trainer=true,ingredients={[2457]=1,[2319]=6,[2321]=1}},
    [9145]={product=7348,yellow=125,green=137,gray=150,trainer=true,ingredients={[2319]=8,[5116]=4,[2321]=2}},
    [9146]={product=7349,skill=110,yellow=135,green=147,gray=160,teaching=7361,ingredients={[2319]=8,[3356]=4,[2321]=2}},
    [9147]={product=7352,skill=110,yellow=135,green=147,gray=160,teaching=7362,ingredients={[2319]=6,[7067]=1,[2321]=2}},
    [9148]={product=7358,skill=115,yellow=140,green=152,gray=165,teaching=7363,ingredients={[2319]=10,[5373]=2,[2321]=2}},
    [9149]={product=7359,skill=120,yellow=145,green=157,gray=170,teaching=7364,ingredients={[2319]=12,[7067]=2,[2997]=2,[2321]=2}},
    [9193]={product=7371,yellow=145,green=155,gray=165,trainer=true,ingredients={[4234]=8,[2321]=2}},
    [9194]={product=7372,yellow=145,green=155,gray=165,trainer=true,ingredients={[4234]=8,[2321]=2}},
    [9195]={product=7373,skill=140,yellow=160,green=170,gray=180,teaching=7449,ingredients={[4234]=10,[2325]=1,[2321]=2}},
    [9196]={product=7374,yellow=170,green=180,gray=190,trainer=true,ingredients={[4234]=10,[3824]=1,[2321]=2}},
    [9197]={product=7375,skill=150,yellow=170,green=180,gray=190,teaching=7450,ingredients={[7392]=4,[4234]=10,[2321]=2}},
    [9198]={product=7377,yellow=175,green=185,gray=195,trainer=true,ingredients={[4234]=6,[7067]=2,[7070]=2,[2321]=2}},
    [9201]={product=7378,yellow=180,green=190,gray=200,trainer=true,ingredients={[4234]=16,[2325]=1,[4291]=2}},
    [9202]={product=7386,skill=165,yellow=185,green=195,gray=205,teaching=7451,ingredients={[7392]=6,[4234]=8,[4291]=2}},
    [9206]={product=7387,yellow=190,green=200,gray=210,trainer=true,ingredients={[4234]=10,[4305]=2,[2325]=2,[7071]=1}},
    [9207]={product=7390,skill=175,yellow=195,green=205,gray=215,teaching=7452,ingredients={[4234]=8,[7428]=2,[3824]=1,[4291]=2}},
    [9208]={product=7391,skill=175,yellow=195,green=205,gray=215,teaching=7453,ingredients={[4234]=10,[2459]=2,[4337]=2,[4291]=1}},
    [9269]={product=7506,skill=125,yellow=150,green=162,gray=175,teaching=7560,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[2841]=6,[4375]=1,[814]=2,[818]=1,[774]=1}},
    [9271]={product=6533,yellow=150,green=160,gray=170,trainer=true,ingredients={[2841]=2,[6530]=1,[4364]=1}},
    [9273]={product=7148,skill=165,teaching=7561,ingredients={[3575]=6,[4375]=2,[814]=2,[4306]=2,[1210]=2,[7191]=1}},
    [9513]={product=7676,skill=60,yellow=100,green=120,gray=140,teaching=7678,ingredients={[2452]=1,[159]=1}},
    [9811]={product=7913,skill=135,yellow=160,green=172,gray=185,teaching=7978,tools="Blacksmith Hammer",ingredients={[3575]=8,[5635]=4,[1210]=2,[3486]=2}},
    [9813]={product=7914,skill=135,yellow=160,green=172,gray=185,teaching=7979,tools="Blacksmith Hammer",ingredients={[3575]=20,[3486]=4}},
    [9814]={product=7915,skill=150,yellow=175,green=187,gray=200,teaching=7980,tools="Blacksmith Hammer",ingredients={[3575]=10,[5637]=2,[5635]=2}},
    [9818]={product=7916,skill=155,yellow=180,green=192,gray=205,teaching=7981,tools="Blacksmith Hammer",ingredients={[3575]=12,[5637]=4,[818]=4,[3486]=2}},
    [9820]={product=7917,skill=160,yellow=185,green=197,gray=210,teaching=7982,tools="Blacksmith Hammer",ingredients={[3575]=14,[3486]=3,[5637]=2}},
    [9916]={product=7963,yellow=200,green=212,gray=225,tools="Blacksmith Hammer",trainer=true,ingredients={[3859]=16,[3486]=3}},
    [9918]={product=7964,yellow=175,green=180,gray=185,trainer=true,ingredients={[7912]=1}},
    [9920]={product=7966,yellow=175,green=180,gray=185,trainer=true,ingredients={[7912]=4}},
    [9921]={product=7965,yellow=175,green=180,gray=185,trainer=true,ingredients={[7912]=1}},
    [9926]={product=7918,yellow=200,green=210,gray=220,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=8,[4234]=6}},
    [9928]={product=7919,yellow=200,green=210,gray=220,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=6,[4338]=4}},
    [9931]={product=7920,yellow=205,green=215,gray=225,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=12}},
    [9933]={product=7921,skill=185,yellow=205,green=215,gray=225,teaching=7975,tools="Blacksmith Hammer",ingredients={[3860]=10,[1705]=2}},
    [9935]={product=7922,yellow=210,green=220,gray=230,tools="Blacksmith Hammer",trainer=true,ingredients={[3859]=14,[7966]=1}},
    [9937]={product=7924,skill=190,yellow=210,green=220,gray=230,teaching=7995,tools="Blacksmith Hammer",ingredients={[3860]=8,[3864]=2}},
    [9939]={product=7967,skill=190,yellow=210,green=220,gray=230,teaching=7976,tools="Blacksmith Hammer",ingredients={[3860]=4,[6037]=2,[7966]=4}},
    [9945]={product=7926,skill=195,yellow=215,green=225,gray=235,teaching=7983,tools="Blacksmith Hammer",ingredients={[3860]=12,[6037]=1,[7966]=1,[7909]=1}},
    [9950]={product=7927,skill=195,yellow=215,green=225,gray=235,teaching=7984,tools="Blacksmith Hammer",ingredients={[3860]=10,[4338]=6,[6037]=1,[7966]=1}},
    [9952]={product=7928,skill=200,yellow=220,green=230,gray=240,teaching=7985,tools="Blacksmith Hammer",ingredients={[3860]=12,[6037]=1,[4304]=6}},
    [9954]={product=7938,yellow=220,green=230,gray=240,tools="Blacksmith Hammer",ingredients={[3860]=10,[6037]=8,[7909]=3,[3864]=3,[5966]=1,[7966]=2}},
    [9957]={product=7929,skill=205,yellow=225,green=235,gray=245,teaching=7994,tools="Blacksmith Hammer",ingredients={[3860]=12,[7067]=1}},
    [9959]={product=7930,yellow=225,green=235,gray=245,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=16}},
    [9961]={product=7931,yellow=225,green=235,gray=245,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=10,[4338]=6}},
    [9964]={product=7969,skill=210,yellow=230,green=240,gray=250,teaching=7989,tools="Blacksmith Hammer",ingredients={[3860]=4,[7966]=3}},
    [9966]={product=7932,skill=210,yellow=230,green=240,gray=250,teaching=7991,tools="Blacksmith Hammer",ingredients={[3860]=14,[4304]=4,[3864]=4}},
    [9968]={product=7933,yellow=230,green=240,gray=250,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=14,[4304]=4}},
    [9970]={product=7934,skill=220,yellow=230,green=240,gray=250,teaching=7990,tools="Blacksmith Hammer",ingredients={[3860]=14,[7909]=1}},
    [9972]={product=7935,yellow=235,green=245,gray=255,tools="Blacksmith Hammer",ingredients={[3860]=16,[6037]=6,[7077]=1,[7966]=1}},
    [9974]={product=7939,yellow=240,green=250,gray=260,tools="Blacksmith Hammer",ingredients={[3860]=12,[6037]=24,[7910]=4,[7971]=4,[7966]=2}},
    [9979]={product=7936,yellow=240,green=250,gray=260,tools="Blacksmith Hammer",ingredients={[3860]=14,[6037]=2,[4304]=4,[7966]=1,[7909]=1}},
    [9980]={product=7937,yellow=240,green=250,gray=260,tools="Blacksmith Hammer",ingredients={[3860]=16,[6037]=2,[7971]=1,[7966]=1}},
    [9983]={product=7955,yellow=65,green=85,gray=105,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=10,[2880]=2,[3470]=1,[2318]=1}},
    [9985]={product=7956,yellow=155,green=170,gray=185,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=8,[3466]=1,[2319]=1}},
    [9986]={product=7957,yellow=135,green=150,gray=165,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=12,[3466]=2,[2319]=2}},
    [9987]={product=7958,yellow=140,green=155,gray=170,tools="Blacksmith Hammer",trainer=true,ingredients={[2841]=14,[3466]=1,[2319]=2}},
    [9993]={product=7941,yellow=210,green=222,gray=235,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=12,[3864]=2,[7966]=1,[4234]=4}},
    [9995]={product=7942,skill=195,yellow=220,green=232,gray=245,teaching=7992,tools="Blacksmith Hammer",ingredients={[3860]=16,[7909]=2,[7966]=1,[4304]=4}},
    [9997]={product=7943,skill=200,yellow=225,green=237,gray=250,teaching=8029,tools="Blacksmith Hammer",ingredients={[3860]=14,[6037]=4,[7966]=1,[4304]=2}},
    [10001]={product=7945,yellow=230,green=242,gray=255,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=16,[7971]=1,[1210]=4,[7966]=1,[4304]=2}},
    [10003]={product=7954,yellow=235,green=247,gray=260,tools="Blacksmith Hammer",ingredients={[3860]=24,[7075]=4,[6037]=6,[3864]=5,[1529]=5,[7966]=4,[4304]=4}},
    [10005]={product=7944,skill=215,yellow=240,green=252,gray=265,teaching=7993,tools="Blacksmith Hammer",ingredients={[3860]=14,[7909]=1,[1705]=2,[1206]=2,[7966]=1,[4338]=2}},
    [10007]={product=7961,yellow=245,green=257,gray=270,tools="Blacksmith Hammer",ingredients={[3860]=28,[7081]=6,[6037]=8,[3823]=2,[7909]=6,[7966]=4,[4304]=2}},
    [10009]={product=7946,skill=220,yellow=245,green=257,gray=270,teaching=8028,tools="Blacksmith Hammer",ingredients={[3860]=18,[7075]=2,[7966]=1,[4304]=4}},
    [10011]={product=7959,yellow=250,green=262,gray=275,tools="Blacksmith Hammer",ingredients={[3860]=28,[7972]=10,[6037]=10,[7966]=6,[4304]=6}},
    [10013]={product=7947,skill=230,yellow=255,green=267,gray=280,teaching=8030,tools="Blacksmith Hammer",ingredients={[3860]=12,[6037]=6,[7910]=2,[7966]=1,[4304]=2}},
    [10015]={product=7960,yellow=260,green=272,gray=285,tools="Blacksmith Hammer",ingredients={[3860]=30,[6037]=16,[7910]=6,[7081]=4,[7966]=8,[4304]=6}},
    [10097]={product=3860,yellow=175,green=175,gray=175,trainer=true,ingredients={[3858]=1}},
    [10098]={product=6037,yellow=230,green=230,gray=230,trainer=true,ingredients={[7911]=1}},
    [10482]={product=8172,yellow=175,green=175,gray=175,trainer=true,ingredients={[8169]=1,[8150]=1}},
    [10487]={product=8173,yellow=195,green=205,gray=215,trainer=true,ingredients={[4304]=5,[4291]=1}},
    [10490]={product=8174,skill=175,yellow=195,green=205,gray=215,teaching=8384,ingredients={[4234]=12,[4236]=2,[4291]=2}},
    [10499]={product=8175,yellow=200,green=210,gray=220,trainer=true,ingredients={[4304]=7,[4291]=2}},
    [10507]={product=8176,yellow=200,green=210,gray=220,trainer=true,ingredients={[4304]=5,[4291]=2}},
    [10509]={product=8187,skill=180,yellow=200,green=210,gray=220,teaching=8385,ingredients={[4304]=6,[8167]=8,[8343]=1}},
    [10511]={product=8189,yellow=205,green=215,gray=225,trainer=true,ingredients={[4304]=6,[8167]=12,[8343]=1}},
    [10516]={product=8192,skill=185,yellow=205,green=215,gray=225,teaching=8409,ingredients={[4304]=8,[4338]=6,[4291]=3}},
    [10518]={product=8198,yellow=205,green=215,gray=225,trainer=true,ingredients={[4304]=8,[8167]=12,[8343]=1}},
    [10520]={product=8200,skill=190,yellow=210,green=220,gray=230,teaching=8386,ingredients={[4304]=10,[8151]=4,[8343]=1}},
    [10525]={product=8203,skill=195,yellow=215,green=225,gray=235,teaching=8395,ingredients={[4304]=12,[8154]=12,[4291]=4}},
    [10529]={product=8210,skill=195,yellow=215,green=225,gray=235,teaching=8403,ingredients={[4304]=10,[8153]=1,[8172]=1}},
    [10531]={product=8201,skill=195,yellow=215,green=225,gray=235,teaching=8387,ingredients={[4304]=8,[8151]=6,[8343]=1}},
    [10533]={product=8205,skill=195,yellow=215,green=225,gray=235,teaching=8397,ingredients={[4304]=10,[8154]=4,[4291]=2}},
    [10542]={product=8204,skill=200,yellow=220,green=230,gray=240,teaching=8398,ingredients={[4304]=6,[8154]=8,[4291]=2}},
    [10544]={product=8211,skill=200,yellow=220,green=230,gray=240,teaching=8404,ingredients={[4304]=12,[8153]=2,[8172]=1}},
    [10546]={product=8214,skill=200,yellow=220,green=230,gray=240,teaching=8405,ingredients={[4304]=10,[8153]=2,[8172]=1}},
    [10548]={product=8193,yellow=225,green=235,gray=245,trainer=true,ingredients={[4304]=14,[4291]=4}},
    [10552]={product=8191,yellow=225,green=235,gray=245,trainer=true,ingredients={[4304]=14,[8167]=24,[8343]=1}},
    [10554]={product=8209,skill=210,yellow=230,green=240,gray=250,teaching=8399,ingredients={[4304]=12,[8154]=12,[4291]=6}},
    [10556]={product=8185,yellow=230,green=240,gray=250,trainer=true,ingredients={[4304]=14,[8167]=28,[8343]=1}},
    [10558]={product=8197,yellow=230,green=240,gray=250,trainer=true,ingredients={[4304]=16,[8343]=2}},
    [10560]={product=8202,skill=215,yellow=230,green=240,gray=250,teaching=8389,ingredients={[4304]=10,[8152]=6,[8343]=2}},
    [10562]={product=8216,skill=215,yellow=235,green=245,gray=255,teaching=8390,ingredients={[4304]=14,[8152]=4,[8343]=2}},
    [10564]={product=8207,skill=215,yellow=235,green=245,gray=255,teaching=8400,ingredients={[4304]=12,[8154]=16,[8343]=2}},
    [10566]={product=8213,skill=220,yellow=240,green=250,gray=260,teaching=8406,ingredients={[4304]=14,[8153]=4,[8172]=2}},
    [10568]={product=8206,skill=220,yellow=240,green=250,gray=260,teaching=8401,ingredients={[4304]=14,[8154]=8,[8343]=2}},
    [10570]={product=8208,skill=225,yellow=245,green=255,gray=265,teaching=8402,ingredients={[4304]=10,[8154]=20,[8343]=2}},
    [10572]={product=8212,skill=225,yellow=245,green=255,gray=265,teaching=8407,ingredients={[4304]=16,[8153]=2,[8172]=2}},
    [10574]={product=8215,skill=225,yellow=245,green=255,gray=265,teaching=8408,ingredients={[4304]=16,[8153]=2,[8172]=2}},
    [10619]={product=8347,yellow=220,green=230,gray=240,ingredients={[4304]=24,[8165]=12,[8343]=4,[8172]=2}},
    [10621]={product=8345,yellow=220,green=230,gray=240,ingredients={[4304]=18,[8368]=2,[8146]=8,[8343]=4,[8172]=2}},
    [10630]={product=8346,yellow=225,green=235,gray=245,ingredients={[4304]=20,[7079]=8,[7075]=2,[8172]=1,[8343]=4}},
    [10632]={product=8348,yellow=245,green=255,gray=265,ingredients={[4304]=40,[7077]=8,[7075]=4,[8172]=2,[8343]=4}},
    [10647]={product=8349,yellow=245,green=255,gray=265,ingredients={[4304]=40,[8168]=40,[7971]=2,[8172]=4,[8343]=4}},
    [10650]={product=8367,yellow=250,green=260,gray=270,ingredients={[4304]=40,[8165]=30,[8343]=4,[8172]=4}},
    [10840]={product=8544,skill=210,yellow=210,green=240,gray=270,teaching=16113,ingredients={[4338]=1}},
    [10841]={product=8545,yellow=240,green=270,gray=300,ingredients={[4338]=2}},
    [11447]={product=8827,skill=180,yellow=190,green=210,gray=230,teaching=288206,ingredients={[6370]=1,[3357]=1,[3372]=1}},
    [11448]={product=6149,yellow=220,green=240,gray=260,trainer=true,ingredients={[3358]=1,[3821]=1,[3372]=1}},
    [11449]={product=8949,yellow=205,green=225,gray=245,trainer=true,ingredients={[3820]=1,[3821]=1,[3372]=1}},
    [11450]={product=8951,yellow=215,green=235,gray=255,trainer=true,ingredients={[3355]=1,[3821]=1,[3372]=1}},
    [11451]={product=8956,yellow=220,green=240,gray=260,trainer=true,ingredients={[4625]=1,[3821]=1,[8925]=1}},
    [11452]={product=9030,yellow=225,green=245,gray=265,ingredients={[7067]=1,[3821]=1,[8925]=1}},
    [11453]={product=9036,skill=210,yellow=225,green=245,gray=265,teaching=9293,ingredients={[3358]=1,[8831]=1,[8925]=1}},
    [11454]={product=9060,skill=200,yellow=200,green=212,gray=225,teaching=10713,tools="Blacksmith Hammer",ingredients={[3860]=5,[3577]=1,[6037]=1}},
    [11456]={product=9061,skill=210,yellow=225,green=245,gray=265,teaching=10644,ingredients={[4625]=1,[9260]=1,[3372]=1}},
    [11458]={product=9144,skill=225,yellow=225,green=237,gray=250,teaching=9294,ingredients={[8153]=1,[8831]=1,[8925]=1}},
    [11459]={product=9149,skill=225,yellow=240,green=260,gray=280,teaching=9303,ingredients={[3575]=4,[9262]=1,[8831]=4,[4625]=4}},
    [11460]={product=9154,yellow=245,green=265,gray=285,trainer=true,ingredients={[8836]=1,[8925]=1}},
    [11461]={product=9155,yellow=250,green=270,gray=290,trainer=true,ingredients={[8839]=1,[3821]=1,[8925]=1}},
    [11464]={product=9172,skill=235,yellow=250,green=270,gray=290,teaching=9295,ingredients={[8845]=1,[8838]=1,[8925]=1}},
    [11465]={product=9179,yellow=250,green=270,gray=290,trainer=true,ingredients={[8839]=1,[3358]=1,[8925]=1}},
    [11466]={product=9088,skill=240,yellow=255,green=275,gray=295,teaching=9296,ingredients={[8836]=1,[8839]=1,[8925]=1}},
    [11467]={product=9187,yellow=255,green=275,gray=295,trainer=true,ingredients={[8838]=1,[3821]=1,[8925]=1}},
    [11468]={product=9197,skill=240,yellow=255,green=275,gray=295,teaching=9297,ingredients={[8831]=3,[8925]=1}},
    [11472]={product=9206,skill=245,yellow=260,green=280,gray=300,teaching=9298,ingredients={[8838]=1,[8846]=1,[8925]=1}},
    [11473]={product=9210,skill=245,yellow=260,green=280,gray=300,teaching=9302,ingredients={[8845]=2,[4342]=1,[8925]=1}},
    [11476]={product=9264,skill=250,teaching=9301,ingredients={[8845]=2,[8925]=1}},
    [11477]={product=9224,skill=250,teaching=9300,ingredients={[8846]=1,[8845]=1,[8925]=1}},
    [11478]={product=9233,trainer=true,ingredients={[8846]=2,[8925]=1}},
    [11479]={product=3577,skill=225,yellow=240,green=260,gray=280,teaching=9304,tools="Philosopher's Stone",ingredients={[3575]=1}},
    [11480]={product=6037,skill=225,yellow=240,green=260,gray=280,teaching=9305,tools="Philosopher's Stone",ingredients={[3860]=1}},
    [11643]={product=9366,skill=180,yellow=200,green=210,gray=220,teaching=9367,tools="Blacksmith Hammer",ingredients={[3859]=10,[3577]=4,[3486]=4,[3864]=1}},
    [12044]={product=10045,skill=1,yellow=40,green=50,gray=60,ingredients={[2996]=1,[2320]=1}},
    [12045]={product=10046,yellow=50,green=67,gray=85,trainer=true,ingredients={[2996]=2,[2318]=1,[2320]=1}},
    [12046]={product=10047,yellow=75,green=92,gray=110,trainer=true,ingredients={[2996]=4,[2321]=1}},
    [12047]={product=10048,skill=70,yellow=95,green=112,gray=130,teaching=10316,ingredients={[2997]=5,[2604]=3,[2321]=1}},
    [12048]={product=9998,yellow=185,green=200,gray=215,trainer=true,ingredients={[4339]=2,[4291]=3}},
    [12049]={product=9999,yellow=185,green=200,gray=215,trainer=true,ingredients={[4339]=2,[4291]=3}},
    [12050]={product=10001,yellow=190,green=205,gray=220,trainer=true,ingredients={[4339]=3,[8343]=1}},
    [12052]={product=10002,yellow=190,green=205,gray=220,ingredients={[4339]=3,[10285]=2,[8343]=1}},
    [12053]={product=10003,yellow=195,green=210,gray=225,trainer=true,ingredients={[4339]=2,[8343]=2}},
    [12055]={product=10004,yellow=195,green=210,gray=225,ingredients={[4339]=3,[10285]=2,[8343]=1}},
    [12056]={product=10007,skill=180,yellow=195,green=210,gray=225,teaching=10300,ingredients={[4339]=3,[2604]=2,[8343]=1}},
    [12059]={product=10008,skill=180,yellow=185,green=190,gray=195,teaching=10301,ingredients={[4339]=1,[2324]=1,[8343]=1}},
    [12060]={product=10009,skill=180,yellow=195,green=210,gray=225,teaching=10302,ingredients={[4339]=3,[2604]=2,[8343]=1}},
    [12061]={product=10056,yellow=185,green=190,gray=195,trainer=true,ingredients={[4339]=1,[6261]=1,[8343]=1}},
    [12064]={product=10052,skill=185,yellow=190,green=195,gray=200,teaching=10311,ingredients={[4339]=2,[6261]=2,[8343]=1}},
    [12065]={product=10050,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=4,[4291]=2}},
    [12066]={product=10018,skill=190,yellow=205,green=220,gray=235,teaching=10312,ingredients={[4339]=3,[2604]=2,[8343]=2}},
    [12067]={product=10019,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=4,[8153]=4,[10286]=2,[8343]=2}},
    [12069]={product=10042,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=5,[7077]=2,[8343]=2}},
    [12070]={product=10021,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=6,[8153]=6,[10286]=2,[8343]=2}},
    [12071]={product=10023,yellow=205,green=220,gray=235,ingredients={[4339]=5,[10285]=5,[8343]=2}},
    [12072]={product=10024,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=3,[8343]=2}},
    [12073]={product=10026,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=3,[8343]=2,[4304]=2}},
    [12074]={product=10027,yellow=205,green=220,gray=235,trainer=true,ingredients={[4339]=3,[8343]=2}},
    [12075]={product=10054,skill=190,yellow=195,green=200,gray=205,teaching=10314,ingredients={[4339]=2,[4342]=2,[8343]=2}},
    [12076]={product=10028,yellow=210,green=225,gray=240,ingredients={[4339]=5,[10285]=4,[8343]=2}},
    [12077]={product=10053,yellow=200,green=205,gray=210,trainer=true,ingredients={[4339]=3,[2325]=1,[8343]=1,[2324]=1}},
    [12078]={product=10029,skill=195,yellow=210,green=225,gray=240,teaching=10315,ingredients={[4339]=4,[2604]=2,[8343]=3}},
    [12079]={product=10051,yellow=210,green=225,gray=240,trainer=true,ingredients={[4339]=5,[2604]=2,[8343]=2}},
    [12080]={product=10055,skill=195,yellow=200,green=205,gray=210,teaching=10317,ingredients={[4339]=3,[10290]=1,[8343]=1}},
    [12081]={product=10030,skill=200,yellow=215,green=230,gray=245,teaching=10318,ingredients={[4339]=3,[4589]=6,[8343]=2}},
    [12082]={product=10031,yellow=215,green=230,gray=245,ingredients={[4339]=6,[10285]=6,[8343]=3,[4304]=2}},
    [12084]={product=10033,skill=200,yellow=215,green=230,gray=245,teaching=10320,ingredients={[4339]=4,[2604]=2,[8343]=2}},
    [12085]={product=10034,skill=200,yellow=205,green=210,gray=215,teaching=10321,ingredients={[4339]=4,[8343]=2}},
    [12086]={product=10025,skill=200,yellow=215,green=230,gray=245,teaching=10463,ingredients={[4339]=2,[10285]=8,[8343]=2}},
    [12088]={product=10044,yellow=215,green=230,gray=245,trainer=true,ingredients={[4339]=5,[7077]=1,[8343]=3,[4304]=2}},
    [12089]={product=10035,skill=140,yellow=205,green=210,gray=215,teaching=10323,ingredients={[4339]=4,[8343]=3}},
    [12091]={product=10040,skill=140,yellow=145,green=150,gray=155,teaching=10325,ingredients={[4339]=5,[8343]=3,[2324]=1}},
    [12092]={product=10041,yellow=220,green=235,gray=250,trainer=true,ingredients={[4339]=8,[8153]=4,[10286]=2,[8343]=3,[6037]=1,[1529]=1}},
    [12093]={product=10036,skill=140,yellow=155,green=170,gray=185,teaching=10326,ingredients={[4339]=5,[8343]=3}},
    [12259]={product=10423,skill=130,yellow=155,green=167,gray=180,teaching=10424,tools="Blacksmith Hammer",ingredients={[2841]=12,[2842]=4,[3478]=2}},
    [12260]={product=10421,skill=1,yellow=15,green=35,gray=55,tools="Blacksmith Hammer",ingredients={[2840]=4}},
    [12584]={product=10558,yellow=150,green=170,gray=190,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3577]=1}},
    [12585]={product=10505,yellow=175,green=185,gray=195,trainer=true,ingredients={[7912]=2}},
    [12586]={product=10507,yellow=175,green=185,gray=195,trainer=true,ingredients={[10505]=1,[4306]=1}},
    [12587]={product=10499,skill=175,yellow=195,green=205,gray=215,teaching=10601,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4234]=6,[3864]=2}},
    [12589]={product=10559,yellow=195,green=215,gray=235,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=3}},
    [12590]={product=10498,yellow=175,green=195,gray=215,tools="Blacksmith Hammer",trainer=true,ingredients={[3859]=4}},
    [12591]={product=10560,yellow=200,green=220,gray=240,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=1,[4338]=1,[10505]=1}},
    [12594]={product=10500,yellow=225,green=235,gray=245,tools="Arclight Spanner, Gyromatic Micro-Adjustor",trainer=true,ingredients={[4385]=1,[3864]=2,[7068]=2,[4234]=4}},
    [12595]={product=10508,yellow=225,green=235,gray=245,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=1,[10560]=1,[4400]=1,[3860]=4,[7068]=2}},
    [12596]={product=10512,yellow=210,green=230,gray=250,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=1,[10505]=1}},
    [12597]={product=10546,skill=210,yellow=230,green=240,gray=250,teaching=10602,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10559]=1,[7909]=2,[4304]=2}},
    [12599]={product=10561,yellow=215,green=235,gray=255,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=3}},
    [12603]={product=10514,yellow=215,green=235,gray=255,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10561]=1,[10560]=1,[10505]=1}},
    [12607]={product=10501,skill=220,yellow=240,green=250,gray=260,teaching=10603,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4304]=4,[7909]=2,[10592]=1}},
    [12609]={product=10592,yellow=220,green=240,gray=260,trainer=true,ingredients={[3821]=1,[3818]=1,[3372]=1}},
    [12614]={product=10510,skill=220,yellow=240,green=250,gray=260,teaching=10604,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10559]=2,[10560]=1,[4400]=1,[3860]=6,[3864]=2}},
    [12615]={product=10502,skill=225,yellow=245,green=255,gray=265,teaching=10605,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4304]=4,[7910]=2}},
    [12616]={product=10518,skill=225,yellow=245,green=255,gray=265,teaching=10606,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4339]=4,[10285]=2,[10560]=1,[10505]=4}},
    [12617]={product=10506,skill=230,yellow=250,green=260,gray=270,teaching=10607,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=8,[10561]=1,[6037]=1,[818]=4,[774]=4}},
    [12618]={product=10503,yellow=250,green=260,gray=270,tools="Arclight Spanner, Gyromatic Micro-Adjustor",trainer=true,ingredients={[4304]=6,[7910]=2}},
    [12619]={product=10562,yellow=235,green=255,gray=275,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10561]=2,[10560]=1,[10505]=2}},
    [12620]={product=10548,skill=240,yellow=260,green=270,gray=280,teaching=10608,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10559]=1,[7910]=1,[6037]=2}},
    [12621]={product=10513,yellow=245,green=265,gray=285,tools="Blacksmith Hammer",trainer=true,ingredients={[3860]=2,[10505]=2}},
    [12622]={product=10504,yellow=265,green=275,gray=285,tools="Arclight Spanner, Gyromatic Micro-Adjustor",trainer=true,ingredients={[4304]=8,[1529]=3,[7909]=3,[10286]=2,[8153]=2}},
    [12624]={product=10576,skill=250,yellow=270,green=280,gray=290,teaching=10609,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=14,[7077]=4,[6037]=4,[9060]=2,[9061]=2,[7910]=2}},
    [12715]={product=10644,yellow=205,green=205,gray=205,trainer=true,ingredients={[10648]=1,[10647]=1}},
    [12716]={product=10577,yellow=225,green=235,gray=245,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=2,[3860]=4,[10505]=5,[10558]=1,[7068]=1}},
    [12717]={product=10542,skill=205,yellow=225,green=235,gray=245,teaching=221336,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=8,[3864]=1,[7067]=4}},
    [12718]={product=10543,yellow=225,green=235,gray=245,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=8,[3864]=1,[7068]=4}},
    [12719]={product=10579,yellow=210,green=230,gray=250,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[3030]=100,[10505]=2,[3860]=2}},
    [12720]={product=10580,yellow=235,green=245,gray=255,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10561]=1,[10505]=2,[10558]=1,[3860]=2}},
    [12722]={product=10585,yellow=240,green=250,gray=260,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10561]=1,[3860]=2,[4389]=1,[10560]=1}},
    [12754]={product=10586,yellow=235,green=255,gray=275,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10561]=1,[9061]=1,[10507]=6,[10560]=1}},
    [12755]={product=10587,yellow=230,green=250,gray=270,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10561]=2,[10505]=4,[6037]=6,[10560]=1,[4407]=2}},
    [12758]={product=10588,yellow=265,green=275,gray=285,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10543]=1,[9061]=4,[3860]=4,[10560]=1}},
    [12759]={product=10645,yellow=260,green=270,gray=280,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=2,[10560]=1,[12808]=1,[7972]=4,[9060]=1}},
    [12760]={product=10646,yellow=205,green=225,gray=245,trainer=true,ingredients={[4338]=1,[10505]=3,[10560]=1}},
    [12895]={product=10713,yellow=205,green=205,gray=205,trainer=true,ingredients={[10648]=1,[10647]=1}},
    [12897]={product=10545,yellow=230,green=240,gray=250,tools="Arclight Spanner, Gyromatic Micro-Adjustor",trainer=true,ingredients={[10500]=1,[10559]=1,[10558]=2,[8151]=2,[4234]=2}},
    [12899]={product=10716,yellow=225,green=235,gray=245,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=1,[10560]=1,[3860]=4,[8151]=4,[1529]=2}},
    [12900]={product=10719,yellow=205,green=225,gray=245,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10559]=1,[10560]=1,[3860]=4}},
    [12902]={product=10720,yellow=230,green=240,gray=250,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=1,[10285]=2,[4337]=4,[10505]=2,[3860]=4}},
    [12903]={product=10721,yellow=235,green=245,gray=255,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[7387]=1,[3860]=4,[6037]=2,[10560]=1,[7909]=2}},
    [12904]={product=10723,yellow=240,green=250,gray=260,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10561]=1,[3860]=2,[4389]=1,[10560]=1}},
    [12905]={product=10724,yellow=245,green=255,gray=265,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10026]=1,[10559]=2,[4234]=4,[10505]=8,[4389]=4}},
    [12906]={product=10725,yellow=250,green=260,gray=270,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10561]=1,[6037]=6,[3860]=6,[9060]=2,[10558]=1,[1529]=2}},
    [12907]={product=10726,yellow=255,green=265,gray=275,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=10,[6037]=4,[10558]=1,[7910]=2,[4338]=4}},
    [12908]={product=10727,yellow=260,green=270,gray=280,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[10559]=2,[9061]=4,[3860]=6,[6037]=6,[10560]=1}},
    [13028]={product=10841,yellow=215,green=235,gray=255,ingredients={[3821]=1,[159]=1}},
    [13240]={product=10577,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10577]=1,[3860]=1,[10505]=3}},
    [13378]={yellow=130,green=150,gray=170,tools="Runed Copper Rod",trainer=true,ingredients={[10998]=1,[10940]=1}},
    [13380]={skill=110,yellow=135,green=155,gray=175,teaching=11038,tools="Runed Copper Rod",ingredients={[10998]=1,[10940]=3}},
    [13419]={skill=110,yellow=135,green=155,gray=175,teaching=11039,tools="Runed Silver Rod",ingredients={[10998]=1}},
    [13421]={yellow=140,green=160,gray=180,tools="Runed Copper Rod",trainer=true,ingredients={[10940]=3,[10978]=1}},
    [13464]={skill=115,yellow=140,green=160,gray=180,teaching=11081,tools="Runed Silver Rod",ingredients={[10940]=1,[10978]=1}},
    [13485]={yellow=155,green=175,gray=195,tools="Runed Silver Rod",trainer=true,ingredients={[10998]=1,[10940]=2}},
    [13501]={yellow=155,green=175,gray=195,tools="Runed Silver Rod",trainer=true,ingredients={[11083]=1}},
    [13503]={yellow=165,green=185,gray=205,tools="Runed Silver Rod",trainer=true,ingredients={[11083]=1,[11084]=1}},
    [13522]={skill=135,yellow=160,green=180,gray=200,teaching=11098,tools="Runed Silver Rod",ingredients={[10998]=1,[6048]=1}},
    [13529]={yellow=170,green=190,gray=210,tools="Runed Silver Rod",trainer=true,ingredients={[11083]=1,[11084]=1}},
    [13536]={skill=140,yellow=165,green=185,gray=205,teaching=11101,tools="Runed Silver Rod",ingredients={[11083]=1}},
    [13538]={yellow=165,green=185,gray=205,tools="Runed Silver Rod",trainer=true,ingredients={[10940]=1,[10998]=1,[11084]=1}},
    [13607]={yellow=170,green=190,gray=210,tools="Runed Silver Rod",trainer=true,ingredients={[11082]=1}},
    [13612]={skill=145,yellow=170,green=190,gray=210,teaching=11150,tools="Runed Silver Rod",ingredients={[11083]=1,[2772]=1}},
    [13617]={skill=145,yellow=170,green=190,gray=210,teaching=11151,tools="Runed Silver Rod",ingredients={[11083]=1,[3356]=1}},
    [13620]={skill=145,yellow=170,green=190,gray=210,teaching=11152,tools="Runed Silver Rod",ingredients={[11083]=1,[6370]=1}},
    [13622]={yellow=175,green=195,gray=215,tools="Runed Silver Rod",trainer=true,ingredients={[11082]=1}},
    [13626]={yellow=175,green=195,gray=215,tools="Runed Silver Rod",trainer=true,ingredients={[10998]=1,[11083]=1,[11084]=1}},
    [13628]={product=11130,yellow=175,green=195,gray=215,trainer=true,ingredients={[11128]=1,[5500]=1,[11082]=1,[11083]=1}},
    [13631]={yellow=175,green=195,gray=215,tools="Runed Golden Rod",trainer=true,ingredients={[11134]=1}},
    [13635]={yellow=175,green=195,gray=215,tools="Runed Golden Rod",trainer=true,ingredients={[11138]=1,[11083]=1}},
    [13637]={yellow=180,green=200,gray=220,tools="Runed Golden Rod",trainer=true,ingredients={[11083]=1}},
    [13640]={yellow=180,green=200,gray=220,tools="Runed Golden Rod",trainer=true,ingredients={[11083]=2}},
    [13642]={yellow=185,green=205,gray=225,tools="Runed Golden Rod",trainer=true,ingredients={[11134]=1}},
    [13644]={yellow=190,green=210,gray=230,tools="Runed Golden Rod",trainer=true,ingredients={[11083]=2}},
    [13646]={skill=170,yellow=190,green=210,gray=230,teaching=11163,tools="Runed Golden Rod",ingredients={[11134]=1,[11083]=1}},
    [13648]={yellow=190,green=210,gray=230,tools="Runed Golden Rod",trainer=true,ingredients={[11083]=3}},
    [13653]={skill=175,yellow=195,green=215,gray=235,teaching=11164,tools="Runed Golden Rod",ingredients={[5637]=1,[11138]=1}},
    [13655]={skill=175,yellow=195,green=215,gray=235,teaching=11165,tools="Runed Golden Rod",ingredients={[7067]=1,[11138]=1}},
    [13657]={yellow=195,green=215,gray=235,tools="Runed Golden Rod",trainer=true,ingredients={[11134]=1,[7068]=1}},
    [13659]={yellow=200,green=220,gray=240,tools="Runed Golden Rod",trainer=true,ingredients={[11134]=1,[11137]=1}},
    [13661]={yellow=200,green=220,gray=240,tools="Runed Golden Rod",trainer=true,ingredients={[11137]=1}},
    [13663]={yellow=205,green=225,gray=245,tools="Runed Golden Rod",trainer=true,ingredients={[11134]=1}},
    [13687]={skill=190,yellow=210,green=230,gray=250,teaching=11167,tools="Runed Golden Rod",ingredients={[11134]=2}},
    [13689]={skill=195,yellow=215,green=235,gray=255,teaching=11168,tools="Runed Golden Rod",ingredients={[11135]=1,[11137]=1,[11139]=1}},
    [13693]={yellow=215,green=235,gray=255,tools="Runed Golden Rod",trainer=true,ingredients={[11135]=1,[11139]=1}},
    [13695]={yellow=220,green=240,gray=260,tools="Runed Golden Rod",trainer=true,ingredients={[11137]=2,[11139]=1}},
    [13698]={skill=200,yellow=220,green=240,gray=260,teaching=11166,tools="Runed Golden Rod",ingredients={[11137]=1,[7392]=1}},
    [13700]={yellow=220,green=240,gray=260,tools="Runed Golden Rod",trainer=true,ingredients={[11135]=1,[11137]=1,[11139]=1}},
    [13702]={product=11145,yellow=220,green=240,gray=260,trainer=true,ingredients={[11144]=1,[7971]=1,[11135]=1,[11137]=1}},
    [13746]={yellow=225,green=245,gray=265,tools="Runed Truesilver Rod",trainer=true,ingredients={[11137]=1}},
    [13794]={yellow=225,green=245,gray=265,tools="Runed Truesilver Rod",trainer=true,ingredients={[11174]=1}},
    [13815]={yellow=230,green=250,gray=270,tools="Runed Truesilver Rod",trainer=true,ingredients={[11137]=1}},
    [13817]={skill=210,yellow=230,green=250,gray=270,teaching=11202,tools="Runed Truesilver Rod",ingredients={[11137]=2}},
    [13822]={yellow=230,green=250,gray=270,tools="Runed Truesilver Rod",trainer=true,ingredients={[11174]=1}},
    [13836]={yellow=235,green=255,gray=275,tools="Runed Truesilver Rod",trainer=true,ingredients={[11137]=2}},
    [13841]={skill=215,yellow=235,green=255,gray=275,teaching=11203,tools="Runed Truesilver Rod",ingredients={[11137]=2,[6037]=1}},
    [13846]={skill=220,yellow=240,green=260,gray=280,teaching=11204,tools="Runed Truesilver Rod",ingredients={[11174]=1,[11137]=1}},
    [13858]={yellow=240,green=260,gray=280,tools="Runed Truesilver Rod",trainer=true,ingredients={[11137]=3}},
    [13868]={skill=225,yellow=245,green=265,gray=285,teaching=11205,tools="Runed Truesilver Rod",ingredients={[11137]=2,[8838]=1}},
    [13882]={skill=225,yellow=245,green=265,gray=285,teaching=11206,tools="Runed Truesilver Rod",ingredients={[11174]=1}},
    [13887]={yellow=245,green=265,gray=285,tools="Runed Truesilver Rod",trainer=true,ingredients={[11174]=1,[11137]=2}},
    [13890]={yellow=245,green=265,gray=285,tools="Runed Truesilver Rod",trainer=true,ingredients={[11177]=1,[7909]=1,[11174]=1}},
    [13898]={skill=265,teaching=11207,tools="Runed Truesilver Rod",ingredients={[11177]=2,[7078]=1}},
    [13905]={yellow=250,green=270,gray=290,tools="Runed Truesilver Rod",ingredients={[11174]=2,[11176]=1}},
    [13915]={skill=230,yellow=250,green=270,gray=290,teaching=11208,tools="Runed Truesilver Rod",ingredients={[11177]=1,[11176]=1,[9224]=1}},
    [13917]={yellow=250,green=270,gray=290,tools="Runed Truesilver Rod",ingredients={[11175]=1}},
    [13931]={skill=235,yellow=255,green=275,gray=295,teaching=11223,tools="Runed Truesilver Rod",ingredients={[11174]=2,[11176]=1}},
    [13933]={skill=235,yellow=255,green=275,gray=295,teaching=11224,tools="Runed Truesilver Rod",ingredients={[11178]=1,[3829]=1}},
    [13935]={yellow=255,green=275,gray=295,tools="Runed Truesilver Rod",ingredients={[11175]=1}},
    [13937]={yellow=260,green=280,gray=300,tools="Runed Truesilver Rod",ingredients={[11178]=1,[11176]=1}},
    [13939]={yellow=260,green=280,gray=300,tools="Runed Truesilver Rod",ingredients={[11176]=1,[11174]=2}},
    [13941]={tools="Runed Truesilver Rod",ingredients={[11178]=1,[11176]=1,[11175]=1}},
    [13943]={tools="Runed Truesilver Rod",ingredients={[11178]=1,[11175]=1}},
    [13945]={skill=245,teaching=11225,tools="Runed Truesilver Rod",ingredients={[11176]=3}},
    [13947]={skill=250,teaching=11226,tools="Runed Truesilver Rod",ingredients={[11178]=1,[11176]=2}},
    [13948]={tools="Runed Truesilver Rod",ingredients={[11178]=1,[8153]=1}},
    [14293]={product=11287,yellow=75,green=95,gray=115,tools="Runed Copper Rod",trainer=true,ingredients={[4470]=1,[10938]=1}},
    [14379]={product=11128,yellow=130,green=132,gray=135,tools="Blacksmith Hammer",trainer=true,ingredients={[3577]=1,[3478]=2}},
    [14380]={product=11144,yellow=180,green=182,gray=185,tools="Blacksmith Hammer",trainer=true,ingredients={[6037]=1,[3486]=1}},
    [14807]={product=11288,yellow=110,green=130,gray=150,tools="Runed Copper Rod",trainer=true,ingredients={[4470]=1,[10938]=2}},
    [14809]={product=11289,yellow=175,green=195,gray=215,tools="Runed Golden Rod",trainer=true,ingredients={[11291]=1,[11134]=1}},
    [14810]={product=217287,yellow=195,green=215,gray=235,tools="Runed Golden Rod",trainer=true,ingredients={[11291]=1,[11134]=1,[11137]=1}},
    [14891]={product=11371,yellow=230,green=230,gray=230,ingredients={[11370]=8}},
    [14930]={product=8217,yellow=220,green=230,gray=240,trainer=true,ingredients={[4304]=12,[8172]=1,[8949]=1,[4291]=4}},
    [14932]={product=8218,yellow=220,green=230,gray=240,trainer=true,ingredients={[4304]=10,[8172]=1,[8951]=1,[4291]=6}},
    [15255]={product=11590,yellow=200,green=220,gray=240,tools="Blacksmith Hammer, Arclight Spanner",trainer=true,ingredients={[3860]=1,[4338]=1,[10505]=1}},
    [15292]={product=11608,skill=240,yellow=260,green=270,gray=280,teaching=11610,tools="Blacksmith Hammer",ingredients={[11371]=18,[7077]=4}},
    [15293]={product=11606,skill=245,yellow=265,green=275,gray=285,teaching=11614,tools="Blacksmith Hammer",ingredients={[11371]=10,[7077]=2}},
    [15294]={product=11607,skill=250,yellow=270,green=280,gray=290,teaching=11611,tools="Blacksmith Hammer",ingredients={[11371]=26,[7077]=4}},
    [15295]={product=11605,skill=255,yellow=275,green=285,gray=295,teaching=11615,tools="Blacksmith Hammer",ingredients={[11371]=6,[7077]=1}},
    [15296]={product=11604,skill=260,yellow=280,green=290,gray=300,teaching=11612,tools="Blacksmith Hammer",ingredients={[11371]=20,[7077]=8}},
    [15596]={product=11811,skill=265,teaching=11813,ingredients={[11382]=1,[7078]=1,[14343]=3}},
    [15628]={product=11825,skill=205,yellow=205,green=207,gray=210,teaching=11828,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4394]=1,[7077]=1,[7191]=1,[3860]=6}},
    [15633]={product=11826,skill=205,yellow=205,green=205,gray=205,teaching=11827,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[7075]=1,[4389]=2,[7191]=1,[3860]=2,[6037]=1}},
    [15833]={product=12190,yellow=245,green=265,gray=285,trainer=true,ingredients={[8831]=3,[8925]=1}},
    [15853]={product=12209,skill=125,yellow=165,green=185,gray=205,teaching=12227,ingredients={[1015]=1,[2678]=1}},
    [15855]={product=12210,skill=175,yellow=215,green=235,gray=255,teaching=12228,ingredients={[12184]=1,[2692]=1}},
    [15856]={product=13851,skill=175,yellow=215,green=235,gray=255,teaching=12229,ingredients={[12203]=1,[2692]=1}},
    [15861]={product=12212,skill=175,yellow=215,green=235,gray=255,teaching=12231,ingredients={[12202]=1,[159]=1,[4536]=2}},
    [15863]={product=12213,skill=175,yellow=215,green=235,gray=255,teaching=12232,ingredients={[12037]=1,[2692]=1}},
    [15865]={product=12214,skill=175,yellow=215,green=235,gray=255,teaching=12233,ingredients={[12037]=1,[2596]=1}},
    [15906]={product=12217,skill=200,yellow=240,green=260,gray=280,teaching=12239,ingredients={[12037]=1,[4402]=1,[2692]=1}},
    [15910]={product=12215,skill=200,yellow=240,green=260,gray=280,teaching=12240,ingredients={[12204]=2,[3713]=1,[159]=1}},
    [15915]={product=12216,skill=225,teaching=16111,ingredients={[12206]=1,[2692]=2}},
    [15933]={product=12218,skill=225,teaching=16110,ingredients={[12207]=1,[3713]=2}},
    [15935]={product=12224,skill=1,yellow=45,green=65,gray=85,teaching=12226,ingredients={[12223]=1,[2678]=1}},
    [15972]={product=12259,yellow=180,green=192,gray=205,tools="Blacksmith Hammer",trainer=true,ingredients={[3859]=10,[3466]=2,[1206]=1,[7067]=1,[4234]=1}},
    [15973]={product=12260,skill=165,yellow=190,green=202,gray=215,teaching=12261,tools="Blacksmith Hammer",ingredients={[3859]=10,[3577]=4,[7068]=2,[4234]=2}},
    [16153]={product=12359,yellow=250,green=250,gray=250,trainer=true,ingredients={[10620]=1}},
    [16639]={product=12644,yellow=230,green=232,gray=235,trainer=true,ingredients={[12365]=4}},
    [16640]={product=12643,yellow=230,green=232,gray=235,trainer=true,ingredients={[12365]=1}},
    [16641]={product=12404,yellow=230,green=232,gray=235,trainer=true,ingredients={[12365]=1}},
    [16642]={product=12405,skill=225,yellow=245,green=255,gray=265,teaching=12682,tools="Blacksmith Hammer",ingredients={[12359]=16,[12361]=1,[11188]=4}},
    [16643]={product=12406,skill=225,yellow=245,green=255,gray=265,teaching=12683,tools="Blacksmith Hammer",ingredients={[12359]=12,[11186]=4}},
    [16644]={product=12408,skill=230,yellow=250,green=260,gray=270,teaching=12684,tools="Blacksmith Hammer",ingredients={[12359]=12,[11184]=4}},
    [16645]={product=12416,skill=235,yellow=255,green=265,gray=275,teaching=12685,tools="Blacksmith Hammer",ingredients={[12359]=10,[7077]=2}},
    [16646]={product=12428,skill=240,yellow=260,green=270,gray=280,teaching=12687,tools="Blacksmith Hammer",ingredients={[12359]=24,[8170]=6,[3864]=2}},
    [16647]={product=12424,skill=240,yellow=260,green=270,gray=280,teaching=12688,tools="Blacksmith Hammer",ingredients={[12359]=22,[8170]=6,[7909]=1}},
    [16648]={product=12415,skill=245,yellow=265,green=275,gray=285,teaching=12689,tools="Blacksmith Hammer",ingredients={[12359]=18,[7077]=2,[7910]=1}},
    [16649]={product=12425,skill=245,yellow=265,green=275,gray=285,teaching=12690,tools="Blacksmith Hammer",ingredients={[12359]=20,[7910]=1}},
    [16650]={product=12624,skill=245,yellow=265,green=275,gray=285,teaching=12691,ingredients={[8170]=40,[12810]=2,[12803]=4,[8153]=4,[12364]=1,[14341]=1}},
    [16651]={product=12645,skill=250,yellow=270,green=280,gray=290,teaching=12692,tools="Blacksmith Hammer",ingredients={[12359]=4,[12644]=4,[7076]=2}},
    [16652]={product=12409,skill=255,yellow=275,green=285,gray=295,teaching=12693,tools="Blacksmith Hammer",ingredients={[12359]=20,[8170]=8,[11185]=4}},
    [16653]={product=12410,skill=255,yellow=275,green=285,gray=295,teaching=12694,tools="Blacksmith Hammer",ingredients={[12359]=24,[7910]=1,[11188]=4}},
    [16654]={product=12418,skill=260,yellow=280,green=290,gray=300,teaching=12695,tools="Blacksmith Hammer",ingredients={[12359]=18,[7077]=4}},
    [16655]={product=12631,skill=265,teaching=12699,tools="Blacksmith Hammer",ingredients={[12359]=20,[12655]=6,[7078]=2,[7910]=4}},
    [16656]={product=12419,skill=265,teaching=12697,tools="Blacksmith Hammer",ingredients={[12359]=14,[7077]=4}},
    [16657]={product=12426,skill=270,teaching=12700,tools="Blacksmith Hammer",ingredients={[12359]=34,[7910]=1,[7909]=1}},
    [16658]={product=12427,skill=270,teaching=12701,tools="Blacksmith Hammer",ingredients={[12359]=34,[7910]=2}},
    [16659]={product=12417,skill=270,teaching=12702,tools="Blacksmith Hammer",ingredients={[12359]=18,[7077]=4}},
    [16661]={product=12632,skill=270,teaching=12703,ingredients={[8170]=20,[12810]=4,[7080]=4,[12361]=4,[14341]=1}},
    [16662]={product=12414,skill=275,teaching=12704,tools="Blacksmith Hammer",ingredients={[12359]=26,[11186]=4}},
    [16663]={product=12422,skill=275,teaching=12705,tools="Blacksmith Hammer",ingredients={[12359]=40,[7910]=2}},
    [16664]={product=12610,skill=275,teaching=12706,tools="Blacksmith Hammer",ingredients={[12359]=20,[12360]=2,[3577]=6}},
    [16665]={product=12611,skill=275,teaching=12707,tools="Blacksmith Hammer",ingredients={[12359]=20,[12360]=2,[2842]=10}},
    [16667]={product=12628,skill=260,yellow=280,green=290,gray=300,teaching=12696,tools="Blacksmith Hammer",ingredients={[12359]=40,[12662]=10,[12361]=4,[7910]=4}},
    [16724]={product=12633,skill=290,teaching=12711,tools="Blacksmith Hammer",ingredients={[12359]=20,[12655]=4,[6037]=6,[3577]=6,[12800]=2}},
    [16725]={product=12420,skill=280,teaching=12713,tools="Blacksmith Hammer",ingredients={[12359]=20,[7077]=4}},
    [16726]={product=12612,skill=280,teaching=12714,tools="Blacksmith Hammer",ingredients={[12359]=30,[12360]=2,[6037]=2,[12364]=1}},
    [16728]={product=12636,skill=290,teaching=12716,ingredients={[8170]=40,[12810]=4,[8168]=60,[12799]=6,[12364]=2,[14341]=1}},
    [16729]={product=12640,skill=300,teaching=12717,tools="Blacksmith Hammer",ingredients={[12359]=80,[12360]=12,[8146]=40,[12361]=10,[12800]=4}},
    [16730]={product=12429,skill=280,teaching=12715,tools="Blacksmith Hammer",ingredients={[12359]=44,[7910]=2}},
    [16731]={product=12613,skill=285,teaching=12718,tools="Blacksmith Hammer",ingredients={[12359]=40,[12360]=2,[7910]=1}},
    [16732]={product=12614,skill=285,teaching=12719,tools="Blacksmith Hammer",ingredients={[12359]=40,[12360]=2,[7910]=1}},
    [16741]={product=12639,skill=300,teaching=12720,tools="Blacksmith Hammer",ingredients={[12360]=15,[12655]=20,[7076]=10,[12361]=4,[12799]=4}},
    [16742]={product=12620,skill=300,teaching=12725,tools="Blacksmith Hammer",ingredients={[12360]=6,[12655]=16,[7076]=6,[12799]=2,[12800]=1}},
    [16744]={product=12619,skill=300,teaching=12726,tools="Blacksmith Hammer",ingredients={[12360]=10,[12655]=20,[7080]=6,[12361]=2,[12364]=1}},
    [16745]={product=12618,skill=300,teaching=12727,tools="Blacksmith Hammer",ingredients={[12360]=8,[12655]=24,[7076]=4,[7080]=4,[12364]=2,[12800]=2}},
    [16746]={product=12641,skill=295,teaching=12728,ingredients={[249427]=20,[12810]=30,[12364]=6,[12800]=6,[249429]=10,[14341]=2}},
    [16969]={product=12773,skill=250,yellow=275,green=287,gray=300,teaching=12819,tools="Blacksmith Hammer",ingredients={[12359]=20,[12799]=2,[12644]=2,[8170]=4}},
    [16970]={product=12774,skill=250,yellow=275,green=287,gray=300,teaching=12821,tools="Blacksmith Hammer",ingredients={[12359]=30,[12655]=4,[7910]=4,[12361]=4,[12644]=2,[8170]=4}},
    [16971]={product=12775,skill=255,teaching=12823,tools="Blacksmith Hammer",ingredients={[12359]=40,[12644]=6,[8170]=6}},
    [16973]={product=12776,skill=255,teaching=12824,tools="Blacksmith Hammer",ingredients={[12359]=20,[12655]=6,[12364]=2,[12804]=4,[8170]=4}},
    [16978]={product=12777,skill=255,teaching=12825,tools="Blacksmith Hammer",ingredients={[12655]=10,[7078]=4,[7077]=4,[12800]=2,[12644]=2}},
    [16983]={product=12781,skill=260,teaching=12827,tools="Blacksmith Hammer",ingredients={[12655]=6,[12360]=2,[12804]=4,[12799]=2,[12361]=2,[12364]=1}},
    [16984]={product=12792,skill=265,teaching=12828,tools="Blacksmith Hammer",ingredients={[12359]=30,[7077]=4,[7910]=4,[8170]=4}},
    [16985]={product=12782,skill=265,teaching=12830,tools="Blacksmith Hammer",ingredients={[12359]=40,[12360]=2,[12662]=16,[12808]=8,[12361]=2,[12644]=2,[8170]=4}},
    [16988]={product=12796,skill=300,teaching=12833,tools="Blacksmith Hammer",ingredients={[12359]=50,[12360]=15,[12809]=4,[12810]=6,[7076]=10}},
    [16990]={product=12790,skill=300,teaching=12834,tools="Blacksmith Hammer",ingredients={[12360]=15,[12800]=8,[12811]=1,[12799]=4,[12810]=8,[12644]=2}},
    [16991]={product=12798,skill=300,teaching=12835,tools="Blacksmith Hammer",ingredients={[12359]=40,[12360]=12,[12808]=10,[12364]=8,[12644]=2,[12810]=4}},
    [16992]={product=12797,skill=300,teaching=12836,tools="Blacksmith Hammer",ingredients={[12360]=18,[12361]=8,[12800]=8,[7080]=4,[12644]=2,[12810]=4}},
    [16993]={product=12794,skill=300,teaching=12837,tools="Blacksmith Hammer",ingredients={[12655]=20,[12364]=8,[12799]=8,[7076]=6,[12810]=4}},
    [16994]={product=12784,skill=300,teaching=12838,tools="Blacksmith Hammer",ingredients={[12360]=20,[12810]=6,[12644]=2}},
    [16995]={product=12783,skill=300,teaching=12839,tools="Blacksmith Hammer",ingredients={[12360]=10,[12655]=10,[12810]=2,[7910]=6,[12800]=6,[12799]=6,[12644]=4}},
    [17180]={product=12655,yellow=250,green=255,gray=260,tools="Runed Truesilver Rod",ingredients={[12359]=1,[11176]=3}},
    [17181]={product=12810,yellow=250,green=255,gray=260,tools="Runed Truesilver Rod",ingredients={[8170]=1,[16202]=1}},
    [17187]={product=12360,skill=275,yellow=275,green=282,gray=290,teaching=12958,tools="Philosopher's Stone",ingredients={[12359]=1,[12363]=1}},
    [17551]={product=13423,yellow=250,green=255,gray=260,trainer=true,ingredients={[13422]=1,[3372]=1}},
    [17552]={product=13442,skill=255,teaching=13476,ingredients={[8846]=2,[8925]=1}},
    [17553]={product=13443,skill=260,teaching=13477,ingredients={[8838]=1,[8839]=1,[8925]=1}},
    [17554]={product=13445,skill=265,teaching=13478,ingredients={[13423]=2,[8838]=1,[8925]=1}},
    [17555]={product=13447,skill=270,teaching=13479,ingredients={[13463]=1,[13466]=2,[8925]=1}},
    [17557]={product=13453,skill=275,teaching=13481,ingredients={[8846]=2,[13466]=2,[8925]=1}},
    [17559]={product=7078,skill=275,yellow=275,green=282,gray=290,teaching=13482,tools="Philosopher's Stone",ingredients={[7082]=1}},
    [17560]={product=7076,skill=275,yellow=275,green=282,gray=290,teaching=13483,tools="Philosopher's Stone",ingredients={[7078]=1}},
    [17561]={product=7080,skill=275,yellow=275,green=282,gray=290,teaching=13484,tools="Philosopher's Stone",ingredients={[7076]=1}},
    [17562]={product=7082,skill=275,yellow=275,green=282,gray=290,teaching=13485,tools="Philosopher's Stone",ingredients={[7080]=1}},
    [17563]={product=7080,skill=275,yellow=275,green=282,gray=290,teaching=13486,tools="Philosopher's Stone",ingredients={[12808]=1}},
    [17564]={product=12808,skill=275,yellow=275,green=282,gray=290,teaching=13487,tools="Philosopher's Stone",ingredients={[7080]=1}},
    [17565]={product=7076,skill=275,yellow=275,green=282,gray=290,teaching=13488,tools="Philosopher's Stone",ingredients={[12803]=1}},
    [17566]={product=12803,skill=275,yellow=275,green=282,gray=290,teaching=13489,tools="Philosopher's Stone",ingredients={[7076]=1}},
    [17570]={product=13455,skill=280,teaching=13490,ingredients={[13423]=3,[10620]=1,[8925]=1}},
    [17571]={product=13452,skill=280,teaching=13491,ingredients={[13465]=2,[13466]=2,[8925]=1}},
    [17572]={product=13462,skill=285,teaching=13492,ingredients={[13467]=2,[13466]=2,[8925]=1}},
    [17573]={product=13454,skill=285,teaching=13493,ingredients={[13463]=2,[13465]=1,[8925]=1}},
    [17574]={product=13457,skill=290,teaching=13494,ingredients={[7068]=1,[13463]=1,[8925]=1}},
    [17575]={product=13456,skill=290,teaching=13495,ingredients={[7070]=1,[13463]=1,[8925]=1}},
    [17576]={product=13458,skill=290,teaching=13496,ingredients={[7067]=1,[13463]=1,[8925]=1}},
    [17577]={product=13461,skill=290,teaching=13497,ingredients={[11176]=1,[13463]=1,[8925]=1}},
    [17578]={product=13459,skill=290,teaching=13499,ingredients={[3824]=1,[13463]=1,[8925]=1}},
    [17580]={product=13444,skill=295,teaching=13501,ingredients={[13463]=2,[13467]=1,[8925]=1}},
    [17632]={product=13503,skill=275,teaching=13517,ingredients={[7078]=8,[7076]=8,[7082]=8,[7080]=8,[12803]=8,[9262]=2,[13468]=4}},
    [17634]={product=13506,skill=300,teaching=13518,tools="Philosopher's Stone",ingredients={[13423]=30,[13465]=10,[13468]=1,[8925]=1}},
    [17635]={product=13510,skill=300,teaching=13519,ingredients={[8846]=20,[13423]=6,[13468]=1,[8925]=1}},
    [17636]={product=13511,skill=300,teaching=13520,ingredients={[13463]=20,[13467]=6,[13468]=1,[8925]=1}},
    [17637]={product=13512,skill=300,teaching=13521,ingredients={[13463]=20,[13465]=6,[13468]=1,[8925]=1}},
    [17638]={product=13513,skill=300,teaching=13522,ingredients={[13467]=20,[13465]=6,[13468]=1,[8925]=1}},
    [18238]={product=6887,skill=225,teaching=13939,ingredients={[4603]=1}},
    [18239]={product=13927,skill=225,teaching=13940,ingredients={[13754]=1,[3713]=1}},
    [18240]={product=13928,skill=240,teaching=13942,ingredients={[13755]=1,[3713]=1}},
    [18241]={product=13930,skill=225,teaching=13941,ingredients={[13758]=1}},
    [18242]={product=13929,skill=240,teaching=13943,ingredients={[13756]=1,[2692]=2}},
    [18243]={product=13931,skill=250,teaching=13945,ingredients={[13759]=1,[159]=1}},
    [18244]={product=13932,skill=250,teaching=13946,ingredients={[13760]=1}},
    [18245]={product=13933,skill=275,teaching=13947,ingredients={[13888]=1,[159]=1}},
    [18246]={product=13934,skill=275,teaching=13948,ingredients={[13893]=1,[2692]=1,[3713]=1}},
    [18247]={product=13935,skill=275,teaching=13949,ingredients={[13889]=1,[3713]=1}},
    [18401]={product=14048,yellow=210,green=212,gray=215,trainer=true,ingredients={[14047]=5}},
    [18402]={product=13856,yellow=225,green=240,gray=255,trainer=true,ingredients={[14048]=3,[14341]=1}},
    [18403]={product=13869,skill=210,yellow=225,green=240,gray=255,teaching=14466,ingredients={[14048]=5,[7079]=2,[14341]=1}},
    [18404]={product=13868,skill=210,yellow=225,green=240,gray=255,teaching=14467,ingredients={[14048]=5,[7079]=2,[14341]=1}},
    [18405]={product=14046,skill=215,yellow=230,green=245,gray=260,teaching=14468,ingredients={[14048]=5,[8170]=2,[14341]=1}},
    [18406]={product=13858,skill=215,yellow=230,green=245,gray=260,teaching=14469,ingredients={[14048]=5,[14227]=1,[14341]=1}},
    [18407]={product=13857,skill=215,yellow=230,green=245,gray=260,teaching=14470,ingredients={[14048]=5,[14227]=1,[14341]=1}},
    [18408]={product=14042,skill=215,yellow=230,green=245,gray=260,teaching=14471,ingredients={[14048]=5,[7077]=3,[14341]=1}},
    [18409]={product=13860,skill=220,yellow=240,green=255,gray=270,teaching=14472,ingredients={[14048]=4,[14227]=1,[14341]=1}},
    [18410]={product=14143,skill=220,yellow=235,green=250,gray=265,teaching=14473,ingredients={[14048]=3,[9210]=2,[14227]=1,[14341]=1}},
    [18411]={product=13870,skill=215,yellow=230,green=245,gray=260,teaching=14474,ingredients={[14048]=3,[7080]=1,[14341]=1}},
    [18412]={product=14043,skill=225,yellow=240,green=255,gray=270,teaching=14476,ingredients={[14048]=4,[7077]=3,[14341]=1}},
    [18413]={product=14142,skill=225,yellow=240,green=255,gray=270,teaching=14477,ingredients={[14048]=4,[9210]=2,[14227]=1,[14341]=1}},
    [18414]={product=14100,skill=225,yellow=240,green=255,gray=270,teaching=14478,ingredients={[14048]=5,[3577]=2,[14341]=1}},
    [18415]={product=14101,skill=225,yellow=240,green=255,gray=270,teaching=14479,ingredients={[14048]=4,[3577]=2,[14341]=1}},
    [18416]={product=14141,skill=225,yellow=240,green=255,gray=270,teaching=14480,ingredients={[14048]=6,[9210]=4,[14227]=1,[14341]=1}},
    [18417]={product=13863,skill=230,yellow=245,green=260,gray=275,teaching=14481,ingredients={[14048]=4,[8170]=4,[14341]=1}},
    [18418]={product=14044,skill=230,yellow=245,green=260,gray=275,teaching=14482,ingredients={[14048]=5,[7078]=1,[14341]=1}},
    [18419]={product=14107,skill=230,yellow=245,green=260,gray=275,teaching=14483,ingredients={[14048]=5,[14256]=4,[14341]=1}},
    [18420]={product=14103,skill=230,yellow=245,green=260,gray=275,teaching=14484,ingredients={[14048]=4,[3577]=2,[14341]=1}},
    [18421]={product=14132,skill=230,yellow=245,green=260,gray=275,teaching=14485,ingredients={[14048]=6,[11176]=1,[14341]=1}},
    [18422]={product=14134,skill=235,yellow=250,green=265,gray=280,teaching=14486,ingredients={[14048]=6,[7078]=4,[7077]=4,[7068]=4,[14341]=1}},
    [18423]={product=13864,skill=235,yellow=250,green=265,gray=280,teaching=14488,ingredients={[14048]=4,[14227]=2,[8170]=4,[14341]=1}},
    [18424]={product=13871,skill=235,yellow=250,green=265,gray=280,teaching=14489,ingredients={[14048]=6,[7080]=1,[14341]=1}},
    [18434]={product=14045,skill=235,yellow=250,green=265,gray=280,teaching=14490,ingredients={[14048]=6,[7078]=1,[14341]=1}},
    [18436]={product=14136,skill=245,yellow=260,green=275,gray=290,teaching=14493,ingredients={[14048]=10,[14256]=12,[12808]=4,[7080]=4,[14341]=1}},
    [18437]={product=14108,skill=240,yellow=255,green=270,gray=285,teaching=14492,ingredients={[14048]=6,[14256]=4,[8170]=4,[14341]=1}},
    [18438]={product=13865,skill=240,yellow=255,green=270,gray=285,teaching=14491,ingredients={[14048]=6,[14227]=2,[14341]=1}},
    [18439]={product=14104,skill=245,yellow=260,green=275,gray=290,teaching=14494,ingredients={[14048]=6,[3577]=4,[14227]=1,[14341]=1}},
    [18440]={product=14137,skill=245,yellow=270,green=285,gray=300,teaching=14497,ingredients={[14048]=6,[14342]=4,[14341]=1}},
    [18441]={product=14144,skill=245,yellow=260,green=275,gray=290,teaching=14495,ingredients={[14048]=6,[9210]=4,[14341]=1}},
    [18442]={product=14111,skill=245,yellow=260,green=275,gray=290,teaching=14496,ingredients={[14048]=5,[14256]=4,[14341]=1}},
    [18444]={product=13866,skill=250,yellow=265,green=280,gray=295,teaching=14498,ingredients={[14048]=4,[14227]=2,[14341]=1}},
    [18445]={product=14155,skill=255,yellow=270,green=285,gray=300,teaching=14499,ingredients={[14048]=4,[14342]=1,[14341]=1,[249431]=10,[249430]=2,[249409]=4}},
    [18446]={product=14128,skill=255,yellow=270,green=285,gray=300,teaching=14500,ingredients={[14048]=8,[11176]=2,[14341]=1}},
    [18447]={product=14138,skill=270,teaching=14501,ingredients={[14048]=6,[14342]=4,[14341]=1}},
    [18448]={product=14139,skill=275,teaching=14507,ingredients={[14048]=5,[14342]=5,[14341]=1}},
    [18449]={product=13867,skill=260,teaching=14504,ingredients={[14048]=7,[14227]=2,[8170]=4,[14341]=1}},
    [18450]={product=14130,skill=260,teaching=14505,ingredients={[14048]=6,[11176]=4,[7910]=1,[14341]=1}},
    [18451]={product=14106,skill=260,teaching=14506,ingredients={[14048]=8,[14256]=8,[12662]=4,[14341]=2}},
    [18452]={product=14140,skill=280,teaching=14509,ingredients={[14048]=4,[14342]=6,[12800]=1,[12810]=2,[14341]=2}},
    [18453]={product=14112,skill=265,teaching=14508,ingredients={[14048]=7,[14256]=6,[12662]=4,[8170]=4,[14341]=2}},
    [18454]={product=14146,skill=295,teaching=14511,ingredients={[14048]=10,[14342]=8,[9210]=8,[13926]=4,[12364]=4,[12810]=6,[14341]=2,[249431]=10}},
    [18455]={product=14156,skill=300,teaching=14510,ingredients={[14048]=8,[14342]=12,[14344]=2,[249429]=5,[249428]=5,[249431]=8,[14341]=2}},
    [18456]={product=14154,skill=295,teaching=14512,ingredients={[14048]=12,[14342]=8,[12811]=2,[13926]=2,[9210]=8,[14341]=2,[249431]=10}},
    [18457]={product=14152,skill=295,teaching=14513,ingredients={[14048]=12,[7078]=8,[7082]=8,[7076]=8,[7080]=8,[14341]=2,[249431]=10}},
    [18458]={product=14153,skill=295,teaching=14514,ingredients={[14048]=12,[12662]=20,[14256]=40,[7078]=8,[12808]=8,[14341]=2,[249431]=10}},
    [18560]={product=14342,skill=230,yellow=270,green=285,gray=300,teaching=14526,ingredients={[14256]=2}},
    [18629]={product=14529,ingredients={[14047]=1}},
    [18630]={product=14530,ingredients={[14047]=2}},
    [19047]={product=15407,yellow=225,green=230,gray=235,trainer=true,ingredients={[8171]=1,[15409]=1}},
    [19048]={product=15077,skill=255,teaching=15724,ingredients={[8170]=4,[15408]=4,[14341]=1}},
    [19049]={product=15083,skill=235,yellow=255,green=265,gray=275,teaching=15725,ingredients={[8170]=8,[2325]=1,[14341]=1}},
    [19050]={product=15045,skill=235,yellow=255,green=265,gray=275,teaching=15726,ingredients={[8170]=20,[15412]=25,[14341]=2}},
    [19051]={product=15076,skill=240,yellow=260,green=270,gray=280,teaching=15727,ingredients={[8170]=6,[15408]=6,[14341]=1}},
    [19052]={product=15084,skill=240,yellow=260,green=270,gray=280,teaching=15728,ingredients={[8170]=8,[2325]=1,[14341]=1}},
    [19053]={product=15074,skill=240,yellow=260,green=270,gray=280,teaching=15729,ingredients={[8170]=6,[15423]=6,[14341]=1}},
    [19054]={product=15047,skill=290,teaching=15730,ingredients={[8170]=40,[15414]=30,[14341]=1}},
    [19055]={product=15091,skill=245,yellow=265,green=275,gray=285,teaching=15731,ingredients={[8170]=10,[14047]=6,[14341]=1}},
    [19058]={product=15564,yellow=225,green=235,gray=245,trainer=true,ingredients={[8170]=5}},
    [19059]={product=15054,skill=245,yellow=265,green=275,gray=285,teaching=15732,ingredients={[8170]=6,[7078]=1,[7075]=1,[14341]=1}},
    [19060]={product=15046,skill=245,yellow=265,green=275,gray=285,teaching=15733,ingredients={[8170]=20,[15412]=25,[14341]=1}},
    [19061]={product=15061,skill=245,yellow=265,green=275,gray=285,teaching=15734,ingredients={[8170]=12,[12803]=4,[14341]=1}},
    [19062]={product=15067,skill=245,yellow=265,green=275,gray=285,teaching=15735,ingredients={[8170]=24,[15420]=80,[1529]=2,[14341]=1}},
    [19063]={product=15073,skill=250,yellow=270,green=280,gray=290,teaching=15737,ingredients={[8170]=4,[15423]=8,[14341]=1}},
    [19064]={product=15078,skill=250,yellow=270,green=280,gray=290,teaching=15738,ingredients={[8170]=6,[15408]=8,[14341]=1}},
    [19065]={product=15092,skill=250,yellow=270,green=280,gray=290,teaching=15739,ingredients={[8170]=6,[7971]=1,[14047]=6,[14341]=1}},
    [19066]={product=15071,skill=250,yellow=270,green=280,gray=290,teaching=15740,ingredients={[8170]=4,[15422]=6,[14341]=1}},
    [19067]={product=15057,skill=250,yellow=270,green=280,gray=290,teaching=15741,ingredients={[8170]=16,[7080]=2,[7082]=2,[14341]=1}},
    [19068]={product=15064,skill=250,yellow=270,green=280,gray=290,teaching=15742,ingredients={[8170]=28,[15419]=12,[14341]=1}},
    [19070]={product=15082,skill=255,yellow=275,green=285,gray=295,teaching=15743,ingredients={[8170]=6,[15408]=8,[14341]=1}},
    [19071]={product=15086,skill=255,yellow=275,green=285,gray=295,teaching=15744,ingredients={[8170]=12,[2325]=1,[14341]=1}},
    [19072]={product=15093,skill=255,yellow=275,green=285,gray=295,teaching=15745,ingredients={[8170]=12,[14047]=10,[14341]=1}},
    [19073]={product=15072,skill=255,yellow=275,green=285,gray=295,teaching=15746,ingredients={[8170]=8,[15423]=8,[14341]=1}},
    [19074]={product=15069,skill=260,yellow=280,green=290,gray=300,teaching=15747,ingredients={[8170]=6,[15422]=8,[14341]=1}},
    [19075]={product=15079,skill=260,yellow=280,green=290,gray=300,teaching=15748,ingredients={[8170]=8,[15408]=12,[14341]=1}},
    [19076]={product=15053,skill=260,yellow=280,green=290,gray=300,teaching=15749,ingredients={[8170]=8,[7078]=1,[7076]=1,[14341]=1}},
    [19077]={product=15048,skill=260,yellow=280,green=290,gray=300,teaching=15751,ingredients={[8170]=28,[15415]=30,[15407]=1,[14341]=1}},
    [19078]={product=15060,skill=260,yellow=280,green=290,gray=300,teaching=15752,ingredients={[8170]=16,[12803]=6,[15407]=1,[14341]=1}},
    [19079]={product=15056,skill=260,yellow=280,green=290,gray=300,teaching=15753,ingredients={[8170]=16,[7080]=3,[7082]=3,[15407]=1,[14341]=1}},
    [19080]={product=15065,skill=260,yellow=280,green=290,gray=300,teaching=20254,ingredients={[8170]=24,[15419]=14,[14341]=1}},
    [19081]={product=15075,skill=265,teaching=15755,ingredients={[8170]=10,[15423]=10,[14341]=1}},
    [19082]={product=15094,skill=265,teaching=15756,ingredients={[8170]=14,[14047]=10,[14341]=1}},
    [19083]={product=15087,skill=265,teaching=15757,ingredients={[8170]=16,[15407]=1,[2325]=3,[14341]=1}},
    [19084]={product=15063,skill=265,teaching=15758,ingredients={[8170]=30,[15417]=8,[14341]=1}},
    [19085]={product=15050,skill=265,teaching=15759,ingredients={[8170]=40,[15416]=60,[15407]=1,[14341]=2}},
    [19086]={product=15066,skill=265,teaching=15760,ingredients={[8170]=40,[15420]=120,[1529]=1,[15407]=1,[14341]=1}},
    [19087]={product=15070,skill=270,teaching=15761,ingredients={[8170]=6,[15422]=10,[14341]=1}},
    [19088]={product=15080,skill=270,teaching=15762,ingredients={[8170]=8,[15408]=12,[15407]=1,[14341]=1}},
    [19089]={product=15049,skill=270,teaching=15763,ingredients={[8170]=28,[15415]=30,[12810]=2,[15407]=1,[14341]=1}},
    [19090]={product=15058,skill=270,teaching=15764,ingredients={[8170]=12,[7080]=3,[7082]=3,[12810]=2,[14341]=1}},
    [19091]={product=15095,skill=275,teaching=15765,ingredients={[8170]=18,[14047]=12,[12810]=2,[14341]=1}},
    [19092]={product=15088,skill=275,teaching=15768,ingredients={[8170]=14,[2325]=2,[14341]=2}},
    [19093]={product=15138,ingredients={[15410]=1,[14044]=1,[14341]=1}},
    [19094]={product=15051,skill=270,teaching=15770,ingredients={[8170]=44,[15416]=45,[12810]=2,[15407]=1,[14341]=1}},
    [19095]={product=15059,skill=290,teaching=15771,ingredients={[8170]=16,[12803]=8,[14342]=2,[15407]=1,[14341]=2}},
    [19097]={product=15062,skill=290,teaching=15772,ingredients={[8170]=30,[15417]=14,[15407]=1,[14341]=1}},
    [19098]={product=15085,skill=280,teaching=15773,ingredients={[8170]=20,[15407]=2,[14256]=6,[2325]=4,[14341]=2}},
    [19100]={product=15081,skill=280,teaching=15774,ingredients={[8170]=14,[15408]=14,[15407]=1,[14341]=2}},
    [19101]={product=15055,skill=280,teaching=15775,ingredients={[8170]=10,[7078]=1,[7076]=1,[14341]=2}},
    [19102]={product=15090,skill=285,teaching=15776,ingredients={[8170]=22,[12810]=4,[14047]=16,[15407]=1,[14341]=2}},
    [19103]={product=15096,skill=285,teaching=15777,ingredients={[8170]=16,[12810]=4,[14047]=18,[15407]=1,[14341]=2}},
    [19104]={product=15068,skill=290,teaching=15779,ingredients={[8170]=12,[15422]=12,[15407]=1,[14341]=2}},
    [19106]={product=15141,ingredients={[8170]=40,[15410]=12,[15416]=60,[14341]=2}},
    [19107]={product=15052,skill=290,teaching=15781,ingredients={[8170]=40,[15416]=60,[12810]=4,[15407]=1,[14341]=2}},
    [19435]={product=15802,ingredients={[14048]=6,[14342]=4,[7971]=2,[14341]=1}},
    [19567]={product=15846,yellow=270,green=280,gray=290,tools="Blacksmith Hammer",trainer=true,ingredients={[10561]=1,[12359]=6,[10558]=1,[10560]=4}},
    [19666]={product=15869,yellow=75,green=85,gray=95,tools="Blacksmith Hammer",trainer=true,ingredients={[2842]=1,[3470]=1}},
    [19667]={product=15870,yellow=125,green=135,gray=145,tools="Blacksmith Hammer",trainer=true,ingredients={[3577]=1,[3486]=1}},
    [19668]={product=15871,yellow=175,green=185,gray=195,tools="Blacksmith Hammer",trainer=true,ingredients={[6037]=1,[7966]=1}},
    [19669]={product=15872,yellow=250,green=255,gray=260,tools="Blacksmith Hammer",trainer=true,ingredients={[12360]=1,[12644]=1}},
    [19788]={product=15992,yellow=250,green=255,gray=260,trainer=true,ingredients={[12365]=2}},
    [19790]={product=15993,skill=260,yellow=280,green=290,gray=300,teaching=16041,tools="Blacksmith Hammer",ingredients={[15994]=1,[12359]=3,[15992]=3,[14047]=3}},
    [19791]={product=15994,skill=260,yellow=280,green=290,gray=300,teaching=16042,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12359]=3,[14047]=1}},
    [19792]={product=15995,skill=260,yellow=280,green=290,gray=300,teaching=16043,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10559]=2,[10561]=2,[15994]=2,[12359]=4,[10546]=1}},
    [19793]={product=15996,skill=265,teaching=16044,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12803]=1,[15994]=4,[10558]=1,[8170]=1}},
    [19794]={product=15999,skill=270,teaching=16045,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[10502]=1,[7910]=4,[12810]=2,[14047]=8}},
    [19795]={product=16000,skill=275,teaching=16047,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12359]=6}},
    [19796]={product=16004,skill=275,teaching=16048,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[16000]=2,[11371]=6,[10546]=2,[12361]=2,[12799]=2,[8170]=4}},
    [19799]={product=16005,skill=285,teaching=16049,tools="Blacksmith Hammer",ingredients={[15994]=2,[11371]=1,[15992]=3,[14047]=3}},
    [19800]={product=15997,skill=285,teaching=16051,tools="Blacksmith Hammer",ingredients={[12359]=2,[15992]=1}},
    [19814]={product=16023,skill=275,teaching=16046,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10561]=1,[16000]=1,[15994]=2,[6037]=1,[8170]=2,[14047]=4}},
    [19815]={product=16006,skill=285,teaching=16050,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12360]=1,[14227]=1}},
    [19819]={product=16009,skill=290,teaching=16052,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[16006]=2,[10558]=1,[15994]=1,[12799]=1}},
    [19825]={product=16008,skill=290,teaching=16053,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[10500]=1,[12364]=2,[12810]=4}},
    [19830]={product=16022,skill=300,teaching=16054,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10576]=1,[16006]=8,[12655]=10,[15994]=6,[10558]=4,[12810]=6}},
    [19831]={product=16040,skill=300,teaching=16055,tools="Blacksmith Hammer",ingredients={[16006]=1,[12359]=3,[14047]=1}},
    [19833]={product=16007,skill=300,teaching=16056,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12360]=10,[16000]=2,[7078]=2,[7076]=2,[12800]=2,[12810]=2}},
    [20008]={skill=255,teaching=16214,tools="Runed Truesilver Rod",ingredients={[16202]=2}},
    [20009]={skill=270,teaching=16218,tools="Runed Truesilver Rod",ingredients={[16202]=2,[11176]=7}},
    [20010]={skill=295,teaching=16246,tools="Runed Truesilver Rod",ingredients={[16204]=6,[16203]=6}},
    [20011]={skill=300,teaching=16251,tools="Runed Truesilver Rod",ingredients={[16204]=15}},
    [20012]={skill=270,teaching=16219,tools="Runed Truesilver Rod",ingredients={[16202]=2,[16204]=2}},
    [20013]={skill=295,teaching=16244,tools="Runed Truesilver Rod",ingredients={[16203]=4,[16204]=4}},
    [20014]={skill=265,teaching=16216,tools="Runed Truesilver Rod",ingredients={[16202]=1,[7077]=1,[7075]=1,[7079]=1,[7081]=1,[7972]=1}},
    [20015]={skill=285,teaching=16224,tools="Runed Truesilver Rod",ingredients={[16204]=8}},
    [20016]={skill=280,teaching=16222,tools="Runed Truesilver Rod",ingredients={[16203]=2,[16204]=4}},
    [20017]={skill=265,teaching=16217,tools="Runed Truesilver Rod",ingredients={[11176]=6}},
    [20020]={skill=260,teaching=16215,tools="Runed Truesilver Rod",ingredients={[11176]=6}},
    [20023]={skill=295,teaching=16245,tools="Runed Truesilver Rod",ingredients={[16203]=8}},
    [20024]={skill=275,teaching=16220,tools="Runed Truesilver Rod",ingredients={[16203]=2,[16202]=1}},
    [20025]={skill=300,teaching=16253,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16204]=15,[16203]=10}},
    [20026]={skill=275,teaching=16221,tools="Runed Truesilver Rod",ingredients={[16204]=6,[14343]=1}},
    [20028]={skill=290,teaching=16242,tools="Runed Truesilver Rod",ingredients={[16203]=3,[14343]=1}},
    [20029]={skill=285,teaching=16223,tools="Runed Truesilver Rod",ingredients={[14343]=4,[7080]=1,[7082]=1,[13467]=1}},
    [20030]={skill=295,teaching=16247,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16204]=10}},
    [20031]={skill=300,teaching=16250,tools="Runed Arcanite Rod",ingredients={[14344]=2,[16203]=10}},
    [20032]={skill=300,teaching=16254,tools="Runed Arcanite Rod",ingredients={[14344]=6,[12808]=6,[12803]=6}},
    [20033]={skill=295,teaching=16248,tools="Runed Arcanite Rod",ingredients={[14344]=4,[12808]=4}},
    [20034]={skill=300,teaching=16252,tools="Runed Arcanite Rod",ingredients={[14344]=4,[12811]=2}},
    [20035]={skill=300,teaching=16255,tools="Runed Arcanite Rod",ingredients={[16203]=12,[14344]=2}},
    [20036]={skill=300,teaching=16249,tools="Runed Arcanite Rod",ingredients={[16203]=12,[14344]=2}},
    [20051]={product=16207,skill=290,teaching=16243,ingredients={[16206]=1,[13926]=1,[16204]=10,[16203]=4,[14343]=4,[14344]=2}},
    [20201]={product=16206,yellow=250,green=255,gray=260,tools="Blacksmith Hammer",trainer=true,ingredients={[12360]=3,[12644]=1}},
    [20626]={product=16766,skill=225,teaching=16767,ingredients={[7974]=2,[2692]=1,[1179]=1}},
    [20648]={product=2319,yellow=75,green=80,gray=85,trainer=true,ingredients={[2318]=4}},
    [20649]={product=4234,yellow=125,green=130,gray=135,trainer=true,ingredients={[2319]=5}},
    [20650]={product=4304,yellow=175,green=177,gray=180,trainer=true,ingredients={[4234]=6}},
    [20848]={product=16980,skill=300,teaching=17017,ingredients={[14048]=12,[17010]=4,[17011]=4,[12810]=6,[14341]=2}},
    [20849]={product=16979,skill=300,teaching=17018,ingredients={[14048]=8,[17010]=6,[7078]=4,[12810]=2,[14341]=2}},
    [20853]={product=16982,skill=295,teaching=17022,ingredients={[17012]=20,[17010]=6,[17011]=2,[14341]=2}},
    [20854]={product=16983,skill=300,teaching=17023,ingredients={[17012]=15,[17010]=3,[17011]=6,[14341]=2}},
    [20855]={product=16984,skill=300,teaching=17025,ingredients={[12810]=6,[15416]=30,[17010]=4,[17011]=3,[14341]=2}},
    [20872]={product=16989,skill=270,teaching=17049,tools="Blacksmith Hammer",ingredients={[11371]=6,[17010]=3,[17011]=3}},
    [20873]={product=16988,skill=300,teaching=17053,tools="Blacksmith Hammer",ingredients={[11371]=16,[17010]=4,[17011]=5}},
    [20874]={product=17014,skill=270,teaching=17051,tools="Blacksmith Hammer",ingredients={[11371]=4,[17010]=2,[17011]=2}},
    [20876]={product=17013,skill=300,teaching=17052,tools="Blacksmith Hammer",ingredients={[11371]=16,[17010]=4,[17011]=6}},
    [20890]={product=17015,skill=300,teaching=17059,tools="Blacksmith Hammer",ingredients={[11371]=16,[17010]=12,[11382]=2,[12810]=2}},
    [20897]={product=17016,skill=300,teaching=17060,tools="Blacksmith Hammer",ingredients={[11371]=18,[17011]=12,[11382]=2,[12810]=2}},
    [20916]={product=8364,skill=175,yellow=215,green=235,gray=255,teaching=17062,ingredients={[8365]=1}},
    [21143]={product=17197,skill=1,yellow=45,green=65,gray=85,teaching=17200,ingredients={[6889]=1,[17194]=1}},
    [21144]={product=17198,skill=35,yellow=75,green=95,gray=115,teaching=17201,ingredients={[6889]=1,[1179]=1,[17196]=1,[17194]=1}},
    [21161]={product=17193,skill=300,teaching=18592,tools="Blacksmith Hammer",ingredients={[17203]=8,[11371]=20,[12360]=50,[7078]=25,[11382]=10,[17011]=10,[17010]=10}},
    [21175]={product=17222,yellow=240,green=260,gray=280,trainer=true,ingredients={[12205]=2}},
    [21913]={product=17704,skill=165,yellow=190,green=202,gray=215,teaching=17706,tools="Blacksmith Hammer",ingredients={[3859]=10,[3829]=1,[7070]=2,[7069]=2,[4234]=2}},
    [21923]={product=17708,skill=190,yellow=210,green=230,gray=250,teaching=17709,ingredients={[3819]=2,[3358]=1,[3372]=1}},
    [21931]={skill=190,yellow=210,green=230,gray=250,teaching=17725,tools="Runed Golden Rod",ingredients={[11135]=1,[11137]=1,[11139]=1,[3819]=1}},
    [21940]={product=17716,skill=190,yellow=190,green=210,gray=230,teaching=17720,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=8,[4389]=4,[17202]=4,[3829]=1}},
    [21943]={product=17721,skill=165,yellow=185,green=195,gray=205,teaching=17722,ingredients={[4234]=8,[7067]=4,[4291]=1}},
    [21945]={product=17723,skill=155,yellow=165,green=170,gray=175,teaching=17724,ingredients={[4305]=5,[2605]=4,[4291]=1}},
    [22331]={product=8170,yellow=225,green=225,gray=225,trainer=true,ingredients={[4304]=6}},
    [22430]={product=17967,tools="Philosopher's Stone",ingredients={[15410]=1}},
    [22480]={product=18045,skill=225,teaching=18046,ingredients={[12208]=1,[3713]=1}},
    [22704]={product=18232,skill=300,teaching=18235,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12359]=12,[8170]=4,[7191]=1,[7067]=2,[7068]=1}},
    [22711]={product=18238,skill=175,yellow=185,green=195,gray=205,teaching=18239,ingredients={[4304]=6,[7428]=8,[7971]=2,[4236]=2,[1210]=4,[8343]=1}},
    [22727]={product=18251,skill=300,teaching=18252,ingredients={[17012]=3,[14341]=2}},
    [22732]={product=18253,skill=300,teaching=18257,ingredients={[10286]=1,[13464]=4,[13463]=4,[18256]=1}},
    [22749]={skill=300,teaching=18259,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16203]=12,[7078]=4,[7080]=4,[7082]=4,[13926]=2}},
    [22750]={skill=300,teaching=18260,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16203]=8,[12803]=6,[7080]=6,[12811]=1}},
    [22757]={product=18262,skill=300,teaching=18264,ingredients={[7067]=2,[12365]=3}},
    [22759]={product=18263,skill=300,teaching=18265,ingredients={[14342]=6,[17010]=8,[7078]=2,[12810]=6,[14341]=4}},
    [22761]={product=18254,skill=275,teaching=18267,ingredients={[18255]=1,[3713]=1}},
    [22793]={product=18283,skill=300,teaching=18290,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[17011]=2,[7076]=2,[16006]=4,[11371]=6,[16000]=1}},
    [22795]={product=18282,skill=300,teaching=18292,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[17010]=4,[17011]=2,[12360]=6,[16006]=2,[16000]=2}},
    [22797]={product=18168,skill=300,teaching=18291,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12360]=6,[16006]=2,[7082]=8,[12803]=12,[7076]=8}},
    [22808]={product=18294,yellow=230,green=250,gray=270,trainer=true,ingredients={[7972]=1,[8831]=2,[8925]=1}},
    [22813]={product=18258,yellow=285,green=290,gray=295,ingredients={[14048]=2,[8170]=4,[18240]=1,[14341]=1}},
    [22815]={product=18258,yellow=285,green=290,gray=295,ingredients={[8170]=4,[14048]=2,[18240]=1,[14341]=1}},
    [22866]={product=18405,skill=295,teaching=18414,ingredients={[14048]=16,[9210]=8,[14342]=8,[7080]=10,[7078]=10,[14344]=4,[14341]=6,[249431]=10}},
    [22867]={product=18407,skill=280,teaching=18415,ingredients={[14048]=12,[14256]=20,[12662]=6,[12808]=8,[14341]=2}},
    [22868]={product=18408,skill=280,teaching=18416,ingredients={[14048]=12,[7078]=10,[7910]=2,[14341]=2}},
    [22869]={product=18409,skill=280,teaching=18417,ingredients={[14048]=12,[14342]=6,[13926]=2,[14341]=2}},
    [22870]={product=18413,skill=280,teaching=18418,ingredients={[14048]=12,[12809]=4,[12360]=1,[14341]=2}},
    [22902]={product=18486,skill=275,teaching=18487,ingredients={[14048]=6,[14342]=4,[13926]=2,[14341]=2}},
    [22921]={product=18504,skill=290,teaching=18514,ingredients={[8170]=12,[12804]=12,[15407]=2,[14341]=4}},
    [22922]={product=18506,skill=290,teaching=18515,ingredients={[8170]=12,[7082]=6,[11754]=4,[15407]=2,[14341]=4}},
    [22923]={product=18508,skill=290,teaching=18516,ingredients={[8170]=12,[18512]=8,[15420]=60,[15407]=4,[14341]=4}},
    [22926]={product=18509,skill=300,teaching=18517,ingredients={[8170]=30,[12607]=12,[15416]=30,[15414]=30,[15407]=5,[14341]=8}},
    [22927]={product=18510,skill=300,teaching=18518,ingredients={[8170]=30,[12803]=12,[7080]=10,[18512]=8,[15407]=3,[14341]=8}},
    [22928]={product=18511,skill=300,teaching=18519,ingredients={[8170]=30,[7082]=12,[12753]=4,[12809]=8,[15407]=4,[14341]=8}},
    [22967]={product=17771,ingredients={[18562]=1,[12360]=10,[17010]=1,[18567]=3}},
    [23066]={product=9318,skill=150,yellow=150,green=162,gray=175,teaching=18647,ingredients={[4377]=1,[4234]=1}},
    [23067]={product=9312,skill=150,yellow=150,green=162,gray=175,teaching=18649,ingredients={[4377]=1,[4234]=1}},
    [23068]={product=9313,skill=150,yellow=150,green=162,gray=175,teaching=18648,ingredients={[4377]=1,[4234]=1}},
    [23069]={product=18588,skill=200,yellow=200,green=210,gray=220,teaching=18650,ingredients={[10505]=1,[4306]=1,[260801]=1}},
    [23070]={product=18641,yellow=250,green=260,gray=270,trainer=true,ingredients={[15992]=2,[14047]=3}},
    [23071]={product=18631,skill=260,yellow=270,green=275,gray=280,teaching=18651,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[6037]=2,[7067]=2,[7069]=1}},
    [23077]={product=18634,skill=260,yellow=280,green=290,gray=300,teaching=18652,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[15994]=6,[18631]=2,[12361]=2,[7078]=4,[3829]=2,[13467]=4}},
    [23078]={product=18587,skill=265,teaching=18653,ingredients={[15994]=2,[18631]=2,[7191]=2,[14227]=2,[7910]=2}},
    [23079]={product=18637,skill=275,yellow=285,green=290,gray=295,teaching=18655,ingredients={[16000]=2,[18631]=1,[14047]=2}},
    [23080]={product=18594,skill=275,yellow=275,green=285,gray=295,teaching=18656,ingredients={[15994]=2,[15992]=3,[8170]=2,[159]=1}},
    [23081]={product=18638,skill=290,teaching=18657,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[11371]=4,[18631]=3,[7080]=6,[7910]=4,[12800]=2}},
    [23082]={product=18639,skill=300,teaching=18658,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[11371]=8,[18631]=4,[12803]=6,[12808]=4,[12800]=2,[12799]=2}},
    [23096]={product=18645,skill=265,yellow=275,green=280,gray=285,teaching=18654,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12359]=4,[15994]=2,[8170]=4,[7910]=1,[7191]=1}},
    [23129]={product=18660,skill=260,yellow=260,green=265,gray=270,teaching=18661,tools="Blacksmith Hammer",ingredients={[10561]=1,[15994]=2,[10558]=1,[10560]=1,[3864]=1}},
    [23190]={product=18662,skill=125,yellow=125,green=130,gray=135,teaching=18731,ingredients={[4234]=2,[2321]=1}},
    [23399]={product=18948,skill=130,yellow=155,green=165,gray=175,teaching=18949,ingredients={[4234]=8,[4236]=2,[5498]=4,[4461]=1,[5637]=4}},
    [23486]={product=18984,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=10,[18631]=1,[7077]=4,[7910]=2,[10586]=1}},
    [23489]={product=18986,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=12,[18631]=2,[7075]=4,[7079]=2,[7909]=4,[9060]=1}},
    [23507]={product=19026,skill=250,yellow=250,green=260,gray=270,teaching=19027,ingredients={[15992]=2,[14047]=2,[8150]=1}},
    [23628]={product=19043,skill=265,teaching=19202,ingredients={[8170]=12,[7076]=3,[12803]=3,[14341]=1}},
    [23629]={product=19048,skill=295,teaching=19204,ingredients={[8170]=20,[7076]=6,[12803]=6,[14341]=1}},
    [23632]={product=19051,skill=265,teaching=19203,tools="Blacksmith Hammer",ingredients={[12359]=8,[6037]=6,[12811]=1}},
    [23633]={product=19057,skill=300,teaching=19205,tools="Blacksmith Hammer",ingredients={[12360]=2,[6037]=10,[12811]=1}},
    [23636]={product=19148,skill=300,teaching=19206,tools="Blacksmith Hammer",ingredients={[17011]=4,[17010]=2,[11371]=4}},
    [23637]={product=19164,skill=300,teaching=19207,tools="Blacksmith Hammer",ingredients={[17011]=3,[17010]=5,[17012]=4,[11371]=4,[11382]=2}},
    [23638]={product=19166,skill=300,teaching=19208,tools="Blacksmith Hammer",ingredients={[17011]=3,[17010]=6,[12360]=12,[11382]=1,[11371]=4}},
    [23639]={product=19167,skill=300,teaching=19209,tools="Blacksmith Hammer",ingredients={[17011]=5,[17010]=2,[12360]=16,[11371]=6}},
    [23650]={product=19170,skill=300,teaching=19210,tools="Blacksmith Hammer",ingredients={[17011]=4,[17010]=7,[12360]=12,[11371]=8,[12800]=4}},
    [23652]={product=19168,skill=300,teaching=19211,tools="Blacksmith Hammer",ingredients={[17011]=6,[17010]=6,[12360]=10,[11371]=6,[12809]=12}},
    [23653]={product=19169,skill=300,teaching=19212,tools="Blacksmith Hammer",ingredients={[17011]=8,[17010]=5,[12360]=10,[11371]=12,[12364]=4}},
    [23662]={product=19047,skill=255,yellow=270,green=285,gray=300,teaching=19215,ingredients={[14048]=8,[7076]=3,[12803]=3,[14227]=2}},
    [23663]={product=19050,skill=290,teaching=19218,ingredients={[14342]=5,[7076]=5,[12803]=5,[14227]=2}},
    [23664]={product=19056,skill=255,yellow=270,green=285,gray=300,teaching=19216,ingredients={[14048]=6,[12810]=4,[13926]=2,[12809]=2,[14227]=2}},
    [23665]={product=19059,skill=290,teaching=19217,ingredients={[14342]=5,[12809]=2,[14227]=2}},
    [23666]={product=19156,skill=300,teaching=19219,ingredients={[14342]=10,[17010]=2,[17011]=3,[7078]=6,[14227]=4}},
    [23667]={product=19165,skill=300,teaching=19220,ingredients={[14342]=8,[17010]=5,[17011]=3,[7078]=10,[14227]=4}},
    [23703]={product=19044,skill=265,teaching=19326,ingredients={[8170]=30,[12804]=2,[12803]=4,[15407]=2,[14341]=2}},
    [23704]={product=19049,skill=295,teaching=19327,ingredients={[12810]=8,[12804]=6,[12803]=6,[15407]=2,[14227]=2}},
    [23705]={product=19052,skill=265,teaching=19328,ingredients={[8170]=30,[12809]=2,[7080]=4,[15407]=2,[14341]=2}},
    [23706]={product=19058,skill=295,teaching=19329,ingredients={[12810]=8,[12803]=4,[12809]=4,[15407]=2,[14341]=2}},
    [23707]={product=19149,skill=300,teaching=19330,ingredients={[17011]=5,[15407]=4,[14227]=4}},
    [23708]={product=19157,skill=300,teaching=19331,ingredients={[17010]=5,[17011]=2,[17012]=4,[12607]=4,[15407]=4,[14227]=4}},
    [23709]={product=19162,skill=300,teaching=19332,ingredients={[17010]=8,[17012]=12,[12810]=10,[15407]=4,[14227]=4}},
    [23710]={product=19163,skill=300,teaching=19333,ingredients={[17010]=2,[17011]=7,[7076]=6,[15407]=4,[14227]=4}},
    [23787]={product=19440,skill=300,teaching=19442,ingredients={[19441]=1}},
    [23799]={skill=290,teaching=19444,tools="Runed Arcanite Rod",ingredients={[14344]=6,[16203]=6,[16204]=4,[7076]=2}},
    [23800]={skill=290,teaching=19445,tools="Runed Arcanite Rod",ingredients={[14344]=6,[16203]=6,[16204]=4,[7082]=2}},
    [23801]={skill=290,teaching=19446,tools="Runed Arcanite Rod",ingredients={[16204]=16,[16203]=4,[7080]=2}},
    [23802]={skill=300,teaching=19447,tools="Runed Arcanite Rod",ingredients={[14344]=2,[16204]=20,[16203]=4,[12803]=6}},
    [23803]={skill=300,teaching=19448,tools="Runed Arcanite Rod",ingredients={[14344]=10,[16203]=8,[16204]=15}},
    [23804]={skill=300,teaching=19449,tools="Runed Arcanite Rod",ingredients={[14344]=15,[16203]=12,[16204]=20}},
    [24091]={product=19682,skill=300,teaching=19764,ingredients={[14342]=3,[19726]=5,[12804]=4,[14048]=4,[14227]=2}},
    [24092]={product=19683,skill=300,teaching=19765,ingredients={[14342]=4,[19726]=4,[12804]=4,[14048]=4,[14227]=2}},
    [24093]={product=19684,skill=300,teaching=19766,ingredients={[14342]=3,[19726]=3,[12810]=4,[14048]=4,[14227]=4}},
    [24121]={product=19685,skill=300,teaching=19769,ingredients={[19767]=14,[15407]=5,[12803]=4,[14341]=4}},
    [24122]={product=19686,skill=300,teaching=19770,ingredients={[19767]=10,[15407]=4,[12803]=4,[14341]=3}},
    [24123]={product=19687,skill=300,teaching=19771,ingredients={[19767]=8,[15407]=3,[12803]=4,[14341]=3}},
    [24124]={product=19688,skill=300,teaching=19772,ingredients={[19768]=35,[19726]=2,[15407]=3,[14341]=3}},
    [24125]={product=19689,skill=300,teaching=19773,ingredients={[19768]=25,[19726]=2,[15407]=3,[14341]=3}},
    [24136]={product=19690,skill=300,teaching=19776,tools="Blacksmith Hammer",ingredients={[12359]=20,[19774]=10,[19726]=2,[7910]=2}},
    [24137]={product=19691,skill=300,teaching=19777,tools="Blacksmith Hammer",ingredients={[12359]=16,[19774]=8,[19726]=2,[7910]=1}},
    [24138]={product=19692,skill=300,teaching=19778,tools="Blacksmith Hammer",ingredients={[12359]=12,[19774]=6,[19726]=2,[12810]=4}},
    [24139]={product=19693,skill=300,teaching=19779,tools="Blacksmith Hammer",ingredients={[12359]=20,[19774]=14,[12799]=2}},
    [24140]={product=19694,skill=300,teaching=19780,tools="Blacksmith Hammer",ingredients={[12359]=18,[19774]=12,[12799]=2}},
    [24141]={product=19695,skill=300,teaching=19781,tools="Blacksmith Hammer",ingredients={[12359]=16,[19774]=10,[12799]=1}},
    [24266]={product=19931,ingredients={[12938]=1,[19943]=1,[12804]=6,[13468]=1}},
    [24356]={product=19999,skill=300,teaching=20000,tools="Gyromatic Micro-Adjustor, Arclight Spanner",ingredients={[19726]=4,[19774]=5,[16006]=2,[12804]=8,[12810]=4}},
    [24357]={product=19998,skill=300,teaching=20001,tools="Gyromatic Micro-Adjustor, Arclight Spanner",ingredients={[19726]=5,[19774]=5,[16006]=1,[12804]=8,[12810]=4}},
    [24365]={product=20007,skill=275,teaching=20011,ingredients={[13463]=1,[13466]=2,[8925]=1}},
    [24366]={product=20002,skill=275,teaching=20012,ingredients={[13463]=2,[13464]=1,[8925]=1}},
    [24367]={product=20008,skill=285,teaching=20013,ingredients={[13467]=2,[13465]=2,[10286]=2,[8925]=1}},
    [24368]={product=20004,skill=290,teaching=20014,ingredients={[8846]=1,[13466]=2,[8925]=1}},
    [24399]={product=20039,skill=300,teaching=20040,tools="Blacksmith Hammer",ingredients={[17011]=3,[17010]=3,[17012]=4,[11371]=6}},
    [24418]={product=20074,skill=150,yellow=160,green=180,gray=200,teaching=20075,ingredients={[3667]=2,[3713]=1}},
    [24654]={product=20295,ingredients={[8170]=28,[15415]=36,[15407]=2,[14341]=2}},
    [24655]={product=20296,yellow=275,green=285,gray=295,ingredients={[8170]=20,[15412]=30,[15407]=1,[14341]=2}},
    [24703]={product=20380,ingredients={[12810]=12,[20381]=6,[12803]=4,[15407]=4,[14227]=6}},
    [24801]={product=20452,ingredients={[20424]=1,[3713]=1}},
    [24846]={product=20481,ingredients={[20500]=1,[20498]=20,[7078]=2}},
    [24847]={product=20480,ingredients={[20500]=2,[20498]=30,[7078]=2,[15407]=1}},
    [24848]={product=20479,ingredients={[20500]=3,[20498]=40,[7078]=2,[15407]=2}},
    [24849]={product=20476,ingredients={[20501]=1,[20498]=20,[18512]=2}},
    [24850]={product=20477,ingredients={[20501]=2,[20498]=30,[18512]=2,[15407]=1}},
    [24851]={product=20478,ingredients={[20501]=3,[20498]=40,[18512]=2,[15407]=2}},
    [24901]={product=20538,skill=285,teaching=20546,ingredients={[14048]=6,[20520]=8,[14256]=6,[14227]=2}},
    [24902]={product=20539,skill=285,teaching=20548,ingredients={[14048]=2,[20520]=6,[14256]=2,[12810]=2,[14227]=2}},
    [24903]={product=20537,skill=285,teaching=20547,ingredients={[14048]=4,[20520]=6,[14256]=4,[12810]=2,[14227]=2}},
    [24912]={product=20549,skill=300,teaching=20553,tools="Blacksmith Hammer",ingredients={[12359]=12,[20520]=6,[6037]=6,[12810]=2}},
    [24913]={product=20551,skill=300,teaching=20555,tools="Blacksmith Hammer",ingredients={[12359]=16,[20520]=8,[6037]=8,[11754]=1}},
    [24914]={product=20550,skill=300,teaching=20554,tools="Blacksmith Hammer",ingredients={[12359]=20,[20520]=10,[6037]=10}},
    [24940]={product=20575,skill=75,yellow=100,green=112,gray=125,teaching=20576,ingredients={[2319]=8,[7286]=8,[4231]=1,[2321]=2}},
    [25072]={skill=300,teaching=20726,tools="Runed Arcanite Rod",ingredients={[20725]=4,[14344]=6,[18512]=8}},
    [25073]={skill=300,teaching=20727,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=10,[12808]=6}},
    [25074]={skill=300,teaching=20728,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=10,[7080]=4}},
    [25078]={skill=300,teaching=20729,tools="Runed Arcanite Rod",ingredients={[20725]=2,[14344]=10,[7078]=4}},
    [25079]={skill=300,teaching=20730,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=8,[12811]=1}},
    [25080]={skill=300,teaching=20731,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=8,[7082]=4}},
    [25081]={skill=300,teaching=20732,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=8,[7078]=4}},
    [25082]={skill=300,teaching=20733,tools="Runed Arcanite Rod",ingredients={[20725]=2,[14344]=8,[12803]=4}},
    [25083]={skill=300,teaching=20734,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=8,[13468]=2}},
    [25084]={skill=300,teaching=20735,tools="Runed Arcanite Rod",ingredients={[20725]=4,[14344]=6,[11754]=2}},
    [25086]={skill=300,teaching=20736,tools="Runed Arcanite Rod",ingredients={[20725]=3,[14344]=8,[12809]=8}},
    [25124]={product=20744,skill=5,yellow=30,green=47,gray=65,teaching=20758,tools="Runed Copper Rod",ingredients={[10940]=1,[17034]=1,[3371]=1}},
    [25125]={product=20745,skill=150,yellow=160,green=170,gray=180,teaching=20752,tools="Runed Silver Rod",ingredients={[11083]=1,[17034]=2,[3372]=1}},
    [25126]={product=20746,skill=200,yellow=210,green=220,gray=230,teaching=20753,tools="Runed Golden Rod",ingredients={[11137]=1,[17035]=2,[3372]=1}},
    [25127]={product=20747,skill=250,yellow=260,green=270,gray=280,teaching=20754,tools="Runed Truesilver Rod",ingredients={[11176]=1,[8831]=1,[8925]=1}},
    [25128]={product=20750,skill=275,teaching=20755,tools="Runed Truesilver Rod",ingredients={[16204]=3,[4625]=2,[8925]=1}},
    [25129]={product=20749,skill=300,teaching=20756,tools="Runed Arcanite Rod",ingredients={[14344]=2,[4625]=3,[18256]=1}},
    [25130]={product=20748,skill=300,teaching=20757,tools="Runed Arcanite Rod",ingredients={[14344]=2,[8831]=3,[18256]=1}},
    [25146]={product=7068,skill=300,teaching=20761,tools="Philosopher's Stone",ingredients={[7077]=1}},
    [25659]={product=21023,skill=300,teaching=21025,ingredients={[2692]=1,[9061]=1,[8150]=1,[21024]=1}},
    [25704]={product=21072,skill=80,yellow=120,green=140,gray=160,teaching=21099,ingredients={[21071]=1,[2678]=1}},
    [25954]={product=21217,skill=175,yellow=215,green=235,gray=255,teaching=21219,ingredients={[21153]=1,[2692]=1}},
    [26011]={product=21277,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[15407]=1,[15994]=4,[7079]=2,[18631]=2,[10558]=1}},
    [26085]={product=21340,skill=215,yellow=230,green=245,gray=260,teaching=21358,ingredients={[14048]=6,[8170]=4,[7972]=2,[14341]=1}},
    [26086]={product=21341,yellow=260,green=275,gray=290,ingredients={[14256]=12,[12810]=6,[20520]=2,[14227]=4}},
    [26087]={product=21342,skill=300,teaching=21371,ingredients={[14256]=20,[17012]=16,[19726]=8,[7078]=4,[14227]=4}},
    [26277]={product=21546,skill=250,teaching=21547,ingredients={[6371]=3,[4625]=3,[8925]=1}},
    [26279]={product=21278,skill=290,teaching=21548,ingredients={[12810]=6,[7080]=4,[7082]=4,[15407]=2,[14227]=2}},
    [26403]={product=21154,skill=205,yellow=220,green=235,gray=250,teaching=21722,ingredients={[14048]=4,[4625]=2,[2604]=2,[14341]=1}},
    [26407]={product=21542,skill=205,yellow=220,green=235,gray=250,teaching=21723,ingredients={[14048]=4,[4625]=2,[2604]=2,[14341]=1}},
    [26416]={product=21558,skill=125,yellow=125,green=137,gray=150,teaching=21724,ingredients={[4364]=1,[2319]=1}},
    [26417]={product=21559,skill=125,yellow=125,green=137,gray=150,teaching=21725,ingredients={[4364]=1,[2319]=1}},
    [26418]={product=21557,skill=125,yellow=125,green=137,gray=150,teaching=21726,ingredients={[4364]=1,[2319]=1}},
    [26420]={product=21589,skill=175,yellow=175,green=187,gray=200,teaching=21727,ingredients={[4377]=1,[4234]=1}},
    [26421]={product=21590,skill=175,yellow=175,green=187,gray=200,teaching=21728,ingredients={[4377]=1,[4234]=1}},
    [26422]={product=21592,skill=175,yellow=175,green=187,gray=200,teaching=21729,ingredients={[4377]=1,[4234]=1}},
    [26423]={product=21571,skill=225,yellow=225,green=237,gray=250,teaching=21730,ingredients={[10505]=1,[4304]=1}},
    [26424]={product=21574,skill=225,yellow=225,green=237,gray=250,teaching=21731,ingredients={[10505]=1,[4304]=1}},
    [26425]={product=21576,skill=225,yellow=225,green=237,gray=250,teaching=21732,ingredients={[10505]=1,[4304]=1}},
    [26426]={product=21714,skill=275,yellow=275,green=280,gray=285,teaching=21733,ingredients={[15992]=1,[8170]=1}},
    [26427]={product=21716,skill=275,yellow=275,green=280,gray=285,teaching=21734,ingredients={[15992]=1,[8170]=1}},
    [26428]={product=21718,skill=275,yellow=275,green=280,gray=285,teaching=21735,ingredients={[15992]=1,[8170]=1}},
    [26442]={product=21569,skill=225,yellow=245,green=255,gray=265,teaching=21738,ingredients={[9060]=2,[9061]=2,[10560]=2,[10561]=1}},
    [26443]={product=21570,skill=275,teaching=21737,ingredients={[9060]=3,[9061]=3,[18631]=1,[10561]=1}},
    [27585]={product=22197,tools="Blacksmith Hammer",ingredients={[22202]=14,[12655]=4,[7076]=2}},
    [27586]={product=22198,skill=300,teaching=22219,tools="Blacksmith Hammer",ingredients={[22203]=8,[22202]=24,[12655]=8,[7076]=4}},
    [27587]={product=22196,skill=300,teaching=22222,tools="Blacksmith Hammer",ingredients={[22203]=18,[22202]=40,[12655]=12,[7076]=10,[12364]=4}},
    [27588]={product=22195,tools="Blacksmith Hammer",ingredients={[22202]=14,[12810]=4}},
    [27589]={product=22194,skill=300,teaching=22220,tools="Blacksmith Hammer",ingredients={[22203]=8,[22202]=24,[12810]=8,[13512]=1}},
    [27590]={product=22191,skill=300,teaching=22221,tools="Blacksmith Hammer",ingredients={[22203]=15,[22202]=36,[12810]=12,[12809]=10,[12800]=4}},
    [27658]={product=22246,skill=190,yellow=205,green=220,gray=235,teaching=22307,ingredients={[4339]=4,[11137]=4,[8343]=2}},
    [27659]={product=22248,skill=230,yellow=245,green=260,gray=275,teaching=22308,ingredients={[14048]=5,[16203]=2,[14341]=2}},
    [27660]={product=22249,skill=255,yellow=270,green=285,gray=300,teaching=22309,ingredients={[14048]=6,[14344]=4,[12810]=4,[14227]=4}},
    [27724]={product=22251,skill=230,yellow=245,green=260,gray=275,teaching=22310,ingredients={[14048]=5,[8831]=10,[11040]=8,[14341]=2}},
    [27725]={product=22252,skill=255,yellow=270,green=285,gray=300,teaching=22312,ingredients={[14048]=6,[14342]=2,[13468]=1,[14227]=4}},
    [27829]={product=22385,skill=300,teaching=22388,tools="Blacksmith Hammer",ingredients={[12360]=12,[12655]=20,[7076]=10,[13510]=2}},
    [27830]={product=22384,skill=300,teaching=22390,tools="Blacksmith Hammer",ingredients={[12360]=15,[11371]=10,[12808]=20,[20520]=20,[15417]=10,[12753]=2}},
    [27832]={product=22383,skill=300,teaching=22389,tools="Blacksmith Hammer",ingredients={[12360]=12,[20725]=2,[13512]=2,[12810]=4}},
    [27837]={skill=290,teaching=22392,tools="Runed Arcanite Rod",ingredients={[14344]=10,[16203]=6,[16204]=14,[7082]=4}},
    [28205]={product=22654,ingredients={[22682]=5,[14048]=4,[7080]=4,[14227]=4}},
    [28207]={product=22652,ingredients={[22682]=7,[14048]=8,[7080]=6,[14227]=8}},
    [28208]={product=22658,ingredients={[22682]=5,[14048]=4,[7080]=2,[14227]=4}},
    [28209]={product=22655,ingredients={[22682]=4,[14048]=2,[7080]=2,[14227]=4}},
    [28210]={product=22660,skill=300,teaching=22683,ingredients={[19726]=1,[14342]=2,[12803]=4,[14227]=4}},
    [28219]={product=22661,ingredients={[22682]=7,[12810]=16,[7080]=2,[15407]=4,[14227]=4}},
    [28220]={product=22662,ingredients={[22682]=5,[12810]=12,[7080]=2,[15407]=3,[14227]=4}},
    [28221]={product=22663,ingredients={[22682]=4,[12810]=12,[7080]=2,[15407]=2,[14227]=4}},
    [28222]={product=22664,ingredients={[22682]=7,[15408]=24,[7080]=2,[15407]=4,[14227]=4}},
    [28223]={product=22666,ingredients={[22682]=5,[15408]=16,[7080]=2,[15407]=3,[14227]=4}},
    [28224]={product=22665,ingredients={[22682]=4,[15408]=16,[7080]=2,[15407]=2,[14227]=4}},
    [28242]={product=22669,skill=300,teaching=22703,tools="Blacksmith Hammer",ingredients={[22682]=7,[12359]=16,[12360]=2,[7080]=4}},
    [28243]={product=22670,skill=300,teaching=22704,tools="Blacksmith Hammer",ingredients={[22682]=5,[12359]=12,[12360]=2,[7080]=2}},
    [28244]={product=22671,skill=300,teaching=22705,tools="Blacksmith Hammer",ingredients={[22682]=4,[12359]=12,[12360]=2,[7080]=2}},
    [28472]={product=22759,ingredients={[12810]=12,[19726]=2,[12803]=2,[15407]=2}},
    [28473]={product=22760,ingredients={[12810]=6,[18512]=2,[12803]=2,[15407]=2}},
    [28474]={product=22761,ingredients={[12810]=4,[12803]=2,[15407]=1}},
    [28480]={product=22756,skill=300,teaching=22774,ingredients={[14048]=4,[19726]=2,[12803]=2,[14227]=2}},
    [28481]={product=22757,skill=300,teaching=22773,ingredients={[14048]=4,[14342]=2,[12803]=2,[14227]=2}},
    [28482]={product=22758,skill=300,teaching=22772,ingredients={[14048]=2,[12803]=4,[14227]=2}},
    [44950]={product=34087,skill=250,yellow=250,green=252,gray=255,teaching=34261,ingredients={[14048]=4,[2997]=1,[2605]=2,[14341]=1}},
    [44953]={product=34086,skill=285,teaching=34262,ingredients={[2840]=1,[2997]=1,[8170]=4,[14341]=1}},
    [44958]={product=34085,skill=250,yellow=250,green=252,gray=255,teaching=34319,ingredients={[14048]=4,[2997]=1,[2604]=2,[14341]=1}},
    [424641]={product=210147,skill=135,yellow=135,green=140,gray=145,teaching=210178,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4382]=1,[4375]=2,[4234]=1}},
    [426607]={product=210708,skill=90,yellow=90,green=100,gray=110,teaching=210709,ingredients={[3820]=5,[3372]=1,[3369]=5,[11083]=1}},
    [428424]={product=210781,skill=125,yellow=125,green=137,gray=150,teaching=211247,ingredients={[2997]=6,[814]=2,[2321]=2}},
    [430397]={product=211845,yellow=100,green=110,gray=120,ingredients={[2863]=1,[10938]=1}},
    [431362]={product=211427,skill=205,yellow=205,green=210,gray=215,teaching=212230,tools="Arclight Spanner",ingredients={[1210]=4,[9262]=1,[16583]=1}},
    [435481]={skill=225,teaching=215129,tools="Runed Golden Rod",ingredients={[11174]=4,[5637]=2,[11177]=2}},
    [435819]={product=213369,skill=200,yellow=200,green=210,gray=220,teaching=215367,ingredients={[8172]=1,[213370]=5}},
    [435827]={product=213379,skill=200,yellow=200,green=210,gray=220,teaching=215368,ingredients={[4339]=2,[213378]=5,[8343]=5}},
    [435841]={product=215366,skill=150,yellow=170,green=185,gray=200,teaching=215369,ingredients={[4305]=3,[1210]=1,[2321]=1,[4340]=1}},
    [435848]={product=215365,skill=150,yellow=170,green=185,gray=200,teaching=215370,ingredients={[4305]=4,[4340]=4,[2321]=1,[6260]=4}},
    [435903]={skill=225,teaching=215138,tools="Runed Golden Rod",ingredients={[11177]=1,[11176]=2}},
    [435910]={product=213376,skill=200,yellow=200,green=210,gray=220,teaching=215384,tools="Blacksmith Hammer",ingredients={[6037]=1,[213373]=5}},
    [435956]={product=213383,skill=200,yellow=200,green=210,gray=220,teaching=215429,tools="Blacksmith Hammer",ingredients={[6037]=1,[213381]=5}},
    [435964]={product=215127,skill=225,yellow=225,green=230,gray=235,teaching=215431,tools="Blacksmith Hammer",ingredients={[10505]=1,[215430]=1,[3860]=2}},
    [435966]={product=215168,skill=225,yellow=225,green=230,gray=235,teaching=215432,tools="Blacksmith Hammer",ingredients={[10505]=2,[215430]=1,[3860]=2}},
    [439118]={product=217270,skill=205,yellow=225,green=235,gray=245,teaching=217271,ingredients={[4304]=6,[8167]=8,[8343]=1}},
    [439120]={product=217273,skill=205,yellow=225,green=235,gray=245,teaching=217274,tools="Blacksmith Hammer",ingredients={[3859]=10,[3577]=4,[3486]=4,[3864]=1}},
    [439134]={product=217287,yellow=195,green=215,gray=235,tools="Runed Golden Rod",ingredients={[11291]=1,[11135]=1,[11137]=1}},
    [439156]={product=217308,skill=225,yellow=225,green=227,gray=230,teaching=215141,tools="Runed Golden Rod",ingredients={[11137]=5}},
    [439960]={product=217398,skill=190,yellow=210,green=212,gray=215,teaching=217399,ingredients={[3356]=1,[3821]=1,[8925]=1}},
    [448624]={product=220792,skill=120,yellow=120,green=140,gray=160,teaching=223163,tools="Runed Silver Rod",ingredients={[4470]=1,[10940]=4}},
    [461727]={product=227844,skill=300,teaching=228121,ingredients={[14048]=5,[8170]=2,[14341]=1,[15407]=1}},
    [463866]={product=228978,skill=290,teaching=228979,tools="Runed Truesilver Rod",ingredients={[16204]=1}},
    [463869]={product=228980,skill=275,teaching=228981,tools="Runed Truesilver Rod",ingredients={[16204]=2,[4625]=1,[8925]=1}},
    [463871]={skill=300,teaching=228982,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16203]=12,[7078]=4,[7080]=4,[7076]=1,[12811]=1}},
    [470349]={product=232433,skill=300,teaching=232434,ingredients={[14530]=2}},
    [470359]={product=232436,skill=300,teaching=232437,ingredients={[13888]=1,[227813]=1}},
    [470370]={product=232438,skill=300,teaching=232443,ingredients={[13758]=1}},
    [471400]={product=232611,skill=300,teaching=232610,tools="Runed Arcanite Rod",ingredients={[8151]=3,[8152]=3,[14344]=2,[18256]=1}},
    [1213616]={tools="Runed Arcanite Rod",ingredients={[20725]=2,[16204]=8,[16203]=5,[13458]=10,[234011]=2,[234010]=2}},
    [1213622]={skill=300,teaching=249536,tools="Runed Arcanite Rod",ingredients={[20725]=2,[14344]=5,[13180]=2,[12735]=1}},
    [1213626]={skill=300,teaching=249534,tools="Runed Arcanite Rod",ingredients={[20725]=2,[14344]=5,[12753]=1}},
    [1217189]={tools="Runed Arcanite Rod",ingredients={[14344]=2,[16204]=20,[16203]=4,[7080]=2,[7078]=2,[7082]=2}},
    [1217203]={tools="Runed Arcanite Rod",ingredients={[20725]=2,[16204]=10,[16203]=2,[7082]=2}},
    [1219577]={skill=300,teaching=274391,tools="Runed Arcanite Rod",ingredients={[20725]=2,[16204]=18,[7082]=2}},
    [1219578]={skill=300,teaching=274392,tools="Runed Arcanite Rod",ingredients={[20725]=2,[16204]=18,[7080]=2}},
    [1219579]={skill=300,teaching=274393,tools="Runed Arcanite Rod",ingredients={[14344]=6,[16204]=18,[7082]=1,[7080]=1}},
    [1219580]={skill=300,teaching=274394,tools="Runed Arcanite Rod",ingredients={[20725]=3,[16204]=24,[12938]=1,[8831]=6}},
    [1219581]={skill=300,teaching=274395,tools="Runed Arcanite Rod",ingredients={[14344]=6,[16204]=18,[7076]=2}},
    [1219587]={skill=300,teaching=274399,tools="Runed Arcanite Rod",ingredients={[16203]=3,[16204]=9,[7078]=1}},
    [1220623]={skill=300,teaching=274400,tools="Runed Arcanite Rod",ingredients={[14344]=5,[16204]=15,[12938]=1}},
    [1220624]={skill=300,teaching=274401,tools="Runed Arcanite Rod",ingredients={[16203]=3,[16204]=9,[12808]=12,[8831]=2}},
    [1225758]={product=238637,skill=250,yellow=260,green=270,gray=280,teaching=238645,ingredients={[12202]=2,[239016]=1}},
    [1225759]={product=238638,skill=250,yellow=260,green=270,gray=280,teaching=238646,ingredients={[12203]=2,[239016]=1}},
    [1225760]={product=238639,skill=250,yellow=260,green=270,gray=280,teaching=238647,ingredients={[12207]=2,[239016]=1}},
    [1225762]={product=238641,skill=280,teaching=238649,ingredients={[4603]=12,[12184]=4,[6362]=3,[239017]=1}},
    [1225763]={product=238642,skill=280,teaching=238650,ingredients={[13888]=12,[3712]=4,[3404]=3,[239017]=1}},
    [1226210]={yellow=280,green=282,gray=285,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238737]=1,[16006]=1,[15994]=1}},
    [1226211]={yellow=280,green=282,gray=285,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238737]=1,[16006]=1,[16000]=1}},
    [1226212]={yellow=280,green=282,gray=285,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238737]=1,[16006]=1,[4387]=2}},
    [1227723]={product=239147,skill=250,yellow=260,green=262,gray=265,teaching=239149,ingredients={[12811]=1,[14048]=14,[2604]=8,[14227]=3}},
    [1227724]={product=239148,skill=290,teaching=239150,ingredients={[12938]=1,[14048]=24,[2604]=4,[12808]=2,[12811]=2}},
    [1228088]={product=237023,skill=250,yellow=255,green=257,gray=260,teaching=239222,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[15994]=1,[10560]=1,[4382]=1}},
    [1229432]={product=279978,yellow=20,green=20,gray=20,trainer=true,ingredients={[2318]=5}},
    [1229504]={product=279972,yellow=20,green=20,gray=20,ingredients={[2996]=1,[2320]=1}},
    [1229517]={product=279979,yellow=20,green=20,gray=20,trainer=true,ingredients={[2318]=3,[4470]=2}},
    [1229705]={product=279962,yellow=20,green=20,gray=20,trainer=true,ingredients={[2447]=1,[765]=1}},
    [1229737]={product=279981,skill=1,yellow=1,green=3,gray=5,tools="Flint and Tinder",trainer=true,ingredients={[4470]=1}},
    [1229745]={product=279967,yellow=20,green=20,gray=20,trainer=true,ingredients={[6291]=1,[3371]=1}},
    [1230117]={product=279968,yellow=20,green=20,gray=20,trainer=true,ingredients={[1251]=3,[159]=1}},
    [1230161]={product=279960,yellow=20,green=20,gray=20,trainer=true,ingredients={[2835]=1,[2840]=1}},
    [1230171]={product=279944,yellow=20,green=20,gray=20,trainer=true,ingredients={[2835]=1,[2840]=1}},
    [1230564]={product=279956,yellow=20,green=20,gray=20,trainer=true,ingredients={[2447]=1,[3371]=1}},
    [1230643]={product=279976,yellow=20,green=20,gray=20,trainer=true,ingredients={[4470]=1,[10940]=1}},
    [1230656]={product=279950,yellow=20,green=20,gray=20,trainer=true,ingredients={[4359]=1,[4361]=1}},
    [1231128]={skill=280,teaching=241191,tools="Runed Arcanite Rod",ingredients={[14344]=5,[12811]=2,[20725]=2,[12938]=1}},
    [1231139]={skill=280,teaching=241195,tools="Runed Arcanite Rod",ingredients={[14344]=10,[12811]=4,[20725]=4,[12938]=1}},
    [1231164]={skill=280,teaching=241201,tools="Runed Arcanite Rod",ingredients={[14344]=6,[12811]=3,[20725]=2,[12938]=1}},
    [1231583]={product=241650,skill=250,teaching=241651,trainer=true,ingredients={[8925]=1,[13466]=1,[730]=1}},
    [1232172]={skill=280,teaching=242361,tools="Runed Arcanite Rod",ingredients={[14344]=10,[12811]=6,[20725]=4,[12938]=1}},
    [1244421]={product=246948,skill=250,yellow=260,green=265,gray=270,teaching=236754,ingredients={[3819]=4,[8846]=1,[3372]=1}},
    [1244431]={product=118,yellow=55,green=75,gray=95,trainer=true,ingredients={[3371]=1,[2678]=1,[2447]=1}},
    [1244432]={product=858,yellow=85,green=105,gray=125,trainer=true,ingredients={[3371]=1,[2678]=2,[2450]=1}},
    [1244433]={product=929,yellow=135,green=155,gray=175,trainer=true,ingredients={[3372]=1,[2692]=1,[2453]=1}},
    [1244434]={product=1710,skill=155,yellow=175,green=195,gray=215,teaching=255723,ingredients={[3372]=1,[2692]=3,[3357]=1}},
    [1244435]={product=3928,skill=215,yellow=230,green=250,gray=270,teaching=255725,ingredients={[8925]=1,[3713]=1,[8838]=1}},
    [1244436]={product=13446,skill=275,teaching=255729,ingredients={[8925]=1,[3713]=3,[13464]=1}},
    [1244645]={product=247239,yellow=85,green=105,gray=125,trainer=true,ingredients={[3371]=1,[2450]=1,[730]=1}},
    [1244646]={product=247240,yellow=135,green=155,gray=175,trainer=true,ingredients={[3372]=1,[2453]=1,[730]=1}},
    [1244647]={product=247241,yellow=175,green=195,gray=215,trainer=true,ingredients={[3372]=1,[3356]=1,[730]=1}},
    [1244648]={product=247242,yellow=230,green=250,gray=270,trainer=true,ingredients={[8925]=1,[8838]=1,[730]=1}},
    [1245246]={product=247754,skill=1,yellow=10,green=12,gray=15,ingredients={[2447]=1,[3371]=1}},
    [1245250]={product=247755,skill=1,yellow=10,green=12,gray=15,ingredients={[765]=1,[3371]=1}},
    [1245287]={product=6217,skill=1,yellow=10,green=12,gray=15,tools="Blacksmith Hammer",ingredients={[2840]=1}},
    [1245320]={product=247786,skill=1,yellow=10,green=12,gray=15,tools="Runed Copper Rod",ingredients={[10940]=1}},
    [1245321]={product=247789,skill=1,yellow=10,green=12,gray=15,tools="Runed Copper Rod",ingredients={[4470]=1,[247786]=1}},
    [1247741]={product=8957,yellow=210,green=215,gray=220,ingredients={[8959]=1}},
    [1248458]={skill=70,yellow=110,green=130,gray=150,teaching=249474,tools="Runed Copper Rod",ingredients={[10938]=1}},
    [1248459]={skill=90,yellow=120,green=140,gray=160,teaching=249475,tools="Runed Copper Rod",ingredients={[10938]=2}},
    [1248460]={skill=140,yellow=165,green=185,gray=205,teaching=249486,tools="Runed Silver Rod",ingredients={[11134]=1}},
    [1248461]={product=249144,skill=185,yellow=205,green=225,gray=245,teaching=249487,tools="Runed Golden Rod",ingredients={[11174]=1,[11176]=1,[11291]=1}},
    [1248497]={skill=190,yellow=225,green=245,gray=265,teaching=249488,tools="Runed Golden Rod",ingredients={[11137]=1}},
    [1248498]={skill=205,yellow=225,green=245,gray=265,teaching=249489,tools="Runed Truesilver Rod",ingredients={[11134]=2}},
    [1248500]={skill=240,yellow=260,green=280,gray=300,teaching=249514,tools="Runed Truesilver Rod",ingredients={[11176]=3,[11174]=1}},
    [1248505]={product=249232,skill=245,teaching=249515,tools="Runed Truesilver Rod",ingredients={[16202]=1,[11176]=1,[11291]=1}},
    [1248509]={product=249234,skill=215,yellow=235,green=255,gray=275,teaching=249512,tools="Runed Truesilver Rod",ingredients={[11174]=2,[11137]=1,[11291]=1}},
    [1248510]={skill=210,yellow=230,green=250,gray=270,teaching=249511,tools="Runed Truesilver Rod",ingredients={[11137]=2,[11139]=1,[11174]=1}},
    [1248511]={skill=220,yellow=240,green=260,gray=280,teaching=249513,tools="Runed Truesilver Rod",ingredients={[11137]=1,[11139]=1,[11174]=2}},
    [1248515]={product=249237,skill=275,teaching=249522,tools="Runed Truesilver Rod",ingredients={[16203]=2,[16204]=1,[11291]=1}},
    [1248528]={skill=250,teaching=249516,tools="Runed Truesilver Rod",ingredients={[11176]=2,[15407]=1}},
    [1248599]={skill=295,teaching=249524,tools="Runed Truesilver Rod",ingredients={[16204]=3,[16203]=3,[14344]=1}},
    [1248607]={skill=300,teaching=249525,tools="Runed Arcanite Rod",ingredients={[248819]=2,[16203]=6,[7076]=4,[12808]=4,[20725]=2,[248820]=2}},
    [1248636]={skill=300,teaching=249526,tools="Runed Arcanite Rod",ingredients={[248819]=4,[16203]=6,[249726]=4,[249274]=4,[20725]=4,[248820]=4}},
    [1248640]={skill=300,teaching=274398,tools="Runed Arcanite Rod",ingredients={[20725]=4,[16203]=8,[7076]=2}},
    [1248645]={skill=300,teaching=249535,tools="Runed Arcanite Rod",ingredients={[20725]=2,[14344]=5,[248822]=4}},
    [1248650]={product=249385,skill=275,teaching=249537,tools="Runed Arcanite Rod",ingredients={[16203]=1,[16204]=3,[14344]=2,[11291]=1}},
    [1248661]={skill=300,teaching=249538,tools="Runed Truesilver Rod",ingredients={[16203]=10}},
    [1248665]={skill=300,teaching=249539,tools="Runed Truesilver Rod",ingredients={[14344]=3}},
    [1248668]={skill=290,yellow=295,green=297,gray=300,teaching=249523,tools="Runed Arcanite Rod",ingredients={[14344]=8,[16203]=10,[16204]=8,[12363]=4}},
    [1248703]={product=249392,skill=140,yellow=140,green=160,gray=180,teaching=249482,tools="Runed Silver Rod",ingredients={[11084]=4,[10978]=2,[11291]=4,[11082]=1,[10940]=5,[249391]=3}},
    [1248739]={product=249393,skill=140,yellow=140,green=160,gray=180,teaching=249483,tools="Runed Silver Rod",ingredients={[11084]=2,[10978]=1,[11291]=4,[11082]=1,[11083]=6,[1210]=2}},
    [1248745]={product=249394,skill=140,yellow=140,green=160,gray=180,teaching=249484,tools="Runed Silver Rod",ingredients={[10978]=2,[11082]=2,[10940]=5}},
    [1248748]={product=249395,skill=140,yellow=140,green=160,gray=180,teaching=249485,tools="Runed Silver Rod",ingredients={[10978]=2,[11082]=2,[11083]=2}},
    [1248752]={product=249396,skill=130,yellow=140,green=160,gray=180,teaching=249476,tools="Runed Silver Rod",ingredients={[10978]=1,[10939]=2,[10940]=5,[4605]=1}},
    [1248754]={product=249397,skill=130,yellow=140,green=160,gray=180,teaching=249477,tools="Runed Silver Rod",ingredients={[11084]=1,[10939]=1,[10940]=2,[3013]=5}},
    [1248755]={product=249398,skill=130,yellow=140,green=160,gray=180,teaching=249478,tools="Runed Silver Rod",ingredients={[11084]=1,[10939]=2,[10940]=3,[4470]=1}},
    [1248757]={skill=140,yellow=140,green=160,gray=180,teaching=249479,tools="Runed Silver Rod",ingredients={[10940]=10,[11084]=4,[11082]=4,[249391]=4,[249399]=4}},
    [1248760]={skill=140,yellow=140,green=160,gray=180,teaching=249480,tools="Runed Silver Rod",ingredients={[11083]=6,[11084]=4,[11082]=6,[249391]=4,[2775]=4}},
    [1248805]={skill=140,yellow=140,green=160,gray=180,teaching=249481,tools="Runed Silver Rod",ingredients={[11083]=8,[11084]=6,[11082]=2,[249409]=2,[249410]=4}},
    [1248974]={product=249441,skill=210,yellow=225,green=245,gray=265,teaching=249493,tools="Runed Silver Rod",ingredients={[11178]=2,[11175]=4,[11176]=6,[249430]=2,[249409]=1,[11291]=1}},
    [1249006]={product=249442,skill=210,yellow=225,green=245,gray=265,teaching=249494,tools="Runed Silver Rod",ingredients={[11178]=2,[11175]=3,[11176]=4,[249430]=2,[249409]=1,[2289]=4}},
    [1249015]={product=249443,skill=210,yellow=225,green=245,gray=265,teaching=249495,tools="Runed Silver Rod",ingredients={[11178]=2,[11175]=2,[11176]=2,[249432]=4,[249410]=2,[11291]=2}},
    [1249019]={skill=210,yellow=225,green=245,gray=265,teaching=249496,tools="Runed Truesilver Rod",ingredients={[11175]=4,[11178]=2,[11176]=10,[249410]=4,[249425]=4}},
    [1249057]={skill=210,yellow=225,green=245,gray=265,teaching=249502,tools="Runed Truesilver Rod",ingredients={[11175]=5,[11178]=2,[11176]=8,[249409]=2,[249430]=2}},
    [1249058]={skill=210,yellow=225,green=245,gray=265,teaching=249503,tools="Runed Truesilver Rod",ingredients={[11175]=3,[11178]=2,[11176]=4,[249391]=4,[249424]=4}},
    [1249059]={skill=210,yellow=225,green=245,gray=265,teaching=249504,tools="Runed Truesilver Rod",ingredients={[11175]=2,[11178]=2,[11176]=6,[249410]=4,[249430]=2}},
    [1249060]={skill=210,yellow=225,green=245,gray=265,teaching=249505,tools="Runed Truesilver Rod",ingredients={[11175]=8,[11178]=2,[11176]=2,[249409]=2,[249430]=2}},
    [1249061]={product=249453,skill=220,yellow=225,green=245,gray=265,teaching=249506,tools="Runed Silver Rod",ingredients={[11178]=4,[11177]=2,[11291]=4,[11175]=4,[11176]=6,[249409]=2,[249430]=2}},
    [1249064]={product=249454,skill=220,yellow=225,green=245,gray=265,teaching=249507,tools="Runed Silver Rod",ingredients={[11178]=4,[11177]=2,[11291]=4,[11175]=6,[11176]=8,[249409]=2,[249430]=2}},
    [1249069]={product=249455,skill=220,yellow=225,green=245,gray=265,teaching=249508,tools="Runed Silver Rod",ingredients={[11178]=3,[11177]=2,[11291]=2,[11175]=2,[11176]=3,[249409]=1,[249430]=2}},
    [1249070]={product=249456,skill=220,yellow=225,green=245,gray=265,teaching=249509,tools="Runed Silver Rod",ingredients={[6037]=4,[11175]=12,[11135]=12,[249409]=1,[249430]=2}},
    [1249071]={skill=220,yellow=225,green=245,gray=265,teaching=249510,tools="Runed Silver Rod",ingredients={[11176]=10,[11175]=4,[11178]=2}},
    [1249107]={product=249469,skill=265,teaching=249519,ingredients={[11382]=1,[12808]=1,[14343]=3}},
    [1249112]={product=249470,skill=265,teaching=249520,ingredients={[11382]=1,[7076]=1,[14343]=3}},
    [1249114]={product=249473,skill=265,teaching=249521,ingredients={[11382]=1,[7080]=1,[14343]=3}},
    [1249128]={product=220606,skill=300,teaching=249529,tools="Runed Arcanite Rod",ingredients={[14344]=2,[16203]=4,[16204]=6,[249431]=4,[249430]=2,[249409]=2,[11291]=4}},
    [1249152]={product=228175,skill=300,teaching=249530,tools="Runed Arcanite Rod",ingredients={[14344]=4,[16203]=3,[16204]=4,[249431]=4,[249430]=2,[249409]=2,[10308]=4}},
    [1249154]={product=228176,skill=300,teaching=249532,tools="Runed Arcanite Rod",ingredients={[14344]=1,[16203]=8,[16204]=10,[249431]=4,[249430]=2,[249409]=2,[11291]=4}},
    [1249630]={product=249409,yellow=50,green=70,gray=90,trainer=true,ingredients={[249399]=2,[3371]=1}},
    [1249631]={product=249430,yellow=130,green=142,gray=155,trainer=true,ingredients={[249424]=2,[3372]=1}},
    [1249632]={product=249431,yellow=230,green=250,gray=270,trainer=true,ingredients={[249274]=2,[8925]=1}},
    [1249633]={product=249410,yellow=50,green=70,gray=90,trainer=true,ingredients={[249391]=2,[3371]=1}},
    [1249634]={product=249432,yellow=130,green=142,gray=155,trainer=true,ingredients={[249425]=2,[2996]=1}},
    [1249637]={product=249726,yellow=275,green=275,gray=275,trainer=true,ingredients={[249426]=2,[3857]=1}},
    [1249957]={product=249865,skill=25,yellow=30,green=37,gray=45,teaching=249879,ingredients={[159]=1,[2447]=2}},
    [1249958]={product=249866,skill=100,yellow=105,green=115,gray=125,teaching=249880,ingredients={[1179]=1,[785]=2}},
    [1249959]={product=249867,skill=125,yellow=155,green=170,gray=185,teaching=249881,ingredients={[1205]=1,[3357]=2}},
    [1249960]={product=249868,skill=180,yellow=195,green=215,gray=235,teaching=249882,ingredients={[1708]=1,[3818]=2}},
    [1249961]={product=249869,skill=200,yellow=220,green=235,gray=250,teaching=249883,ingredients={[1645]=1,[8838]=2}},
    [1249962]={product=249870,skill=250,yellow=260,green=275,gray=290,teaching=249884,ingredients={[8766]=1,[13465]=2}},
    [1249963]={product=249871,skill=25,yellow=30,green=37,gray=45,teaching=249885,ingredients={[159]=1,[2678]=1,[1475]=1}},
    [1249964]={product=249872,skill=100,yellow=105,green=112,gray=120,teaching=249886,ingredients={[1179]=1,[2678]=2,[3174]=1}},
    [1249965]={product=249873,skill=125,yellow=135,green=140,gray=145,teaching=249887,ingredients={[1205]=1,[2692]=2,[1468]=1}},
    [1249966]={product=249874,skill=180,yellow=185,green=190,gray=195,teaching=249888,ingredients={[1708]=1,[2692]=3,[5637]=1}},
    [1249967]={product=249875,skill=200,yellow=215,green=220,gray=225,teaching=249889,ingredients={[1645]=1,[3713]=3,[4402]=1}},
    [1249968]={product=249876,skill=250,yellow=255,green=262,gray=270,teaching=249890,ingredients={[8766]=1,[3713]=4,[8146]=1}},
    [1250142]={product=250065,skill=225,yellow=230,green=237,gray=245,teaching=250173,ingredients={[5471]=2,[2692]=3}},
    [1250143]={product=250066,skill=275,teaching=250174,ingredients={[3404]=3,[3713]=3}},
    [1250144]={product=250067,skill=275,teaching=250175,ingredients={[12223]=3,[3713]=2}},
    [1250145]={product=250068,skill=275,teaching=250176,ingredients={[3712]=3,[3713]=3}},
    [1250146]={product=250069,skill=275,teaching=250177,ingredients={[12203]=3,[3713]=3}},
    [1250147]={product=250070,skill=275,teaching=250178,ingredients={[3730]=3,[3713]=3}},
    [1250148]={product=250071,skill=275,teaching=250179,ingredients={[5471]=3,[3713]=4}},
    [1250149]={product=250072,skill=275,teaching=250180,ingredients={[12202]=3,[3713]=2}},
    [1250150]={product=250073,skill=180,teaching=250181,ingredients={[12184]=2,[2692]=3}},
    [1250151]={product=250074,skill=175,yellow=200,green=210,gray=220,teaching=250182,ingredients={[3730]=2,[2692]=3}},
    [1250152]={product=250075,skill=275,teaching=250183,ingredients={[12184]=3,[3713]=4}},
    [1250153]={product=250076,skill=225,yellow=230,green=237,gray=245,teaching=250184,ingredients={[12184]=2,[2692]=4}},
    [1250154]={product=250077,skill=75,yellow=115,green=132,gray=150,teaching=250185,ingredients={[12184]=1,[2678]=2}},
    [1250155]={product=250078,skill=175,yellow=195,green=207,gray=220,teaching=250186,ingredients={[12207]=2,[2692]=4}},
    [1250156]={product=250079,skill=25,yellow=35,green=55,gray=75,teaching=250187,ingredients={[3685]=1,[2678]=4}},
    [1250157]={product=250080,skill=75,yellow=80,green=87,gray=95,teaching=250188,ingredients={[6889]=1,[2678]=4}},
    [1250158]={product=250081,skill=275,teaching=250189,ingredients={[7974]=3,[3713]=4}},
    [1250776]={product=250327,skill=195,yellow=200,green=202,gray=205,teaching=250363,ingredients={[3818]=2,[3821]=2,[3372]=1}},
    [1250777]={product=250328,skill=275,yellow=280,green=282,gray=285,teaching=250364,ingredients={[13463]=3,[8846]=1,[8925]=1}},
    [1250778]={product=250329,skill=250,yellow=255,green=257,gray=260,teaching=250365,ingredients={[13464]=2,[8838]=2,[8925]=1}},
    [1250779]={product=250330,skill=45,yellow=50,green=52,gray=55,teaching=250366,ingredients={[785]=2,[2453]=1,[3371]=1}},
    [1250780]={product=250331,skill=95,yellow=100,green=102,gray=105,teaching=250367,ingredients={[3356]=2,[3357]=2,[3372]=1}},
    [1250781]={product=250332,skill=145,yellow=150,green=152,gray=155,teaching=250368,ingredients={[3819]=2,[4625]=2,[3372]=1}},
    [1250782]={product=250333,skill=195,yellow=200,green=202,gray=205,teaching=250369,ingredients={[8836]=2,[8831]=1,[8925]=1}},
    [1250783]={product=250334,skill=150,yellow=155,green=157,gray=160,teaching=250370,ingredients={[3821]=4,[3372]=1}},
    [1250784]={product=250335,skill=200,yellow=205,green=207,gray=210,teaching=250371,ingredients={[8838]=3,[8925]=1}},
    [1250785]={product=250336,skill=285,yellow=290,green=292,gray=295,teaching=250372,ingredients={[13464]=3,[13463]=1,[8925]=1}},
    [1250786]={product=250337,skill=280,yellow=285,green=287,gray=290,teaching=250373,ingredients={[13463]=3,[13465]=2,[8925]=1}},
    [1250787]={product=250338,skill=275,yellow=280,green=282,gray=285,teaching=250374,ingredients={[13463]=3,[13464]=2,[8925]=1}},
    [1250788]={product=250339,skill=25,yellow=30,green=32,gray=35,teaching=250375,ingredients={[785]=2,[3371]=1}},
    [1250789]={product=250340,skill=75,yellow=80,green=82,gray=85,teaching=250376,ingredients={[3356]=3,[3371]=1}},
    [1250790]={product=250341,skill=175,yellow=180,green=182,gray=185,teaching=250377,ingredients={[8839]=2,[8836]=1,[8925]=1}},
    [1250791]={product=250342,skill=120,yellow=125,green=127,gray=130,teaching=250378,ingredients={[3356]=4,[3372]=1}},
    [1250792]={product=250343,skill=285,yellow=290,green=292,gray=295,teaching=250379,ingredients={[13464]=3,[8838]=1,[8925]=1}},
    [1250793]={product=250344,skill=15,yellow=20,green=22,gray=25,teaching=250380,ingredients={[2449]=2,[2447]=1,[3371]=1}},
    [1250794]={product=250345,skill=65,yellow=70,green=72,gray=75,teaching=250381,ingredients={[3355]=2,[785]=1,[3371]=1}},
    [1250795]={product=250346,skill=115,yellow=120,green=122,gray=125,teaching=250382,ingredients={[3358]=3,[3356]=1,[3372]=1}},
    [1250796]={product=250347,skill=165,yellow=170,green=172,gray=175,teaching=250383,ingredients={[8836]=2,[8831]=2,[8925]=1}},
    [1250797]={product=250348,skill=275,yellow=280,green=282,gray=285,teaching=250384,ingredients={[13463]=2,[8846]=1,[8925]=1}},
    [1250798]={product=250349,skill=150,yellow=155,green=157,gray=160,teaching=250385,ingredients={[3355]=3,[3821]=1,[3372]=1}},
    [1250799]={product=250350,skill=275,yellow=280,green=282,gray=285,teaching=250386,ingredients={[8846]=2,[8845]=1,[8925]=1}},
    [1250800]={product=250351,skill=300,teaching=250387,ingredients={[8846]=2,[8839]=1,[8925]=1}},
    [1250801]={product=250353,skill=95,yellow=100,green=102,gray=105,teaching=250388,ingredients={[3356]=3,[3372]=1}},
    [1250802]={product=250354,skill=135,yellow=140,green=142,gray=145,teaching=250389,ingredients={[3358]=3,[3372]=1}},
    [1251729]={product=250932,skill=35,yellow=40,green=42,gray=45,teaching=250976,ingredients={[765]=1,[2447]=1,[3371]=1}},
    [1251730]={product=250933,skill=85,yellow=90,green=92,gray=95,teaching=250977,ingredients={[785]=1,[765]=2,[3371]=1}},
    [1251731]={product=250934,skill=135,yellow=140,green=142,gray=145,teaching=250978,ingredients={[3355]=1,[3369]=1,[3371]=1}},
    [1251732]={product=250935,skill=185,yellow=190,green=192,gray=195,teaching=250979,ingredients={[3356]=2,[3818]=1,[3372]=1}},
    [1251733]={product=250936,skill=235,yellow=240,green=242,gray=245,teaching=250980,ingredients={[3819]=2,[3358]=2,[3372]=1}},
    [1251734]={product=250937,skill=285,yellow=290,green=292,gray=295,teaching=250981,ingredients={[13463]=2,[13465]=1,[8925]=1}},
    [1251735]={product=250938,skill=40,yellow=45,green=47,gray=50,teaching=250982,ingredients={[2449]=1,[765]=1,[3371]=1}},
    [1251736]={product=250939,skill=90,yellow=95,green=97,gray=100,teaching=250983,ingredients={[2450]=1,[2449]=2,[3371]=1}},
    [1251737]={product=250940,skill=140,yellow=145,green=147,gray=150,teaching=250984,ingredients={[3818]=2,[2450]=2,[3372]=1}},
    [1251738]={product=250941,skill=190,yellow=195,green=197,gray=200,teaching=250985,ingredients={[4625]=3,[3818]=2,[3372]=1}},
    [1251739]={product=250942,skill=240,yellow=245,green=247,gray=250,teaching=250986,ingredients={[8839]=3,[4625]=2,[8925]=1}},
    [1251740]={product=250943,skill=290,yellow=295,green=297,gray=300,teaching=250987,ingredients={[13466]=2,[8839]=2,[8925]=1}},
    [1251741]={product=250944,skill=30,yellow=35,green=37,gray=40,teaching=250988,ingredients={[785]=2,[2453]=1,[3371]=1}},
    [1251742]={product=250945,skill=80,yellow=85,green=87,gray=90,teaching=250989,ingredients={[3356]=2,[3357]=2,[3372]=1}},
    [1251743]={product=250946,skill=130,yellow=135,green=137,gray=140,teaching=250990,ingredients={[3819]=2,[4625]=2,[3372]=1}},
    [1251744]={product=250947,skill=180,yellow=185,green=187,gray=190,teaching=250991,ingredients={[8836]=2,[8831]=1,[8925]=1}},
    [1251745]={product=250948,skill=230,yellow=235,green=237,gray=240,teaching=250992,ingredients={[8838]=2,[8836]=1,[8925]=1}},
    [1251747]={product=250949,skill=280,yellow=285,green=287,gray=290,teaching=250993,ingredients={[13463]=2,[8838]=1,[8925]=1}},
    [1251748]={product=250950,skill=275,yellow=280,green=282,gray=285,teaching=250994,ingredients={[8846]=3,[13466]=2,[8925]=1}},
    [1251749]={product=250951,skill=265,yellow=270,green=272,gray=275,teaching=250995,ingredients={[8845]=2,[3369]=2,[8925]=1}},
    [1251751]={product=250953,skill=245,yellow=250,green=252,gray=255,teaching=250997,ingredients={[13465]=2,[4625]=2,[8925]=1}},
    [1251752]={product=250954,skill=280,yellow=285,green=287,gray=290,teaching=250998,ingredients={[4625]=2,[3819]=2,[8925]=1}},
    [1251753]={product=250955,skill=280,yellow=285,green=287,gray=290,teaching=250999,ingredients={[8846]=2,[13466]=2,[18256]=1}},
    [1252229]={product=250620,skill=35,yellow=40,green=40,gray=40,teaching=251332,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=2,[818]=2,[774]=2,[2318]=4}},
    [1252230]={product=250621,skill=35,yellow=40,green=40,gray=40,teaching=251333,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=2,[10940]=4,[2318]=2}},
    [1252231]={product=250482,skill=35,yellow=40,green=40,gray=40,teaching=251334,tools="Blacksmith Hammer",trainer=true,ingredients={[2840]=2,[10938]=4,[2318]=2}},
    [1252232]={product=250483,skill=100,yellow=130,green=145,gray=160,teaching=251335,tools="Blacksmith Hammer",ingredients={[2842]=6,[2840]=2,[3478]=2,[2319]=2}},
    [1252233]={product=250484,skill=105,yellow=135,green=150,gray=165,teaching=251336,tools="Blacksmith Hammer",ingredients={[2842]=10,[2840]=3,[3478]=3}},
    [1252234]={product=250485,skill=105,yellow=135,green=150,gray=165,teaching=251337,tools="Blacksmith Hammer",ingredients={[2842]=6,[2840]=2,[3478]=2}},
    [1252235]={product=250486,skill=110,yellow=140,green=155,gray=170,teaching=251338,tools="Blacksmith Hammer",ingredients={[2842]=6,[2840]=2,[3478]=2}},
    [1252236]={product=250487,skill=125,yellow=155,green=170,gray=185,teaching=251339,tools="Blacksmith Hammer",ingredients={[2842]=12,[2840]=4,[3478]=3}},
    [1252237]={product=250488,skill=80,yellow=85,green=85,gray=85,teaching=251340,tools="Blacksmith Hammer",ingredients={[2841]=4,[3470]=2,[5498]=2}},
    [1252238]={product=250489,skill=80,yellow=85,green=85,gray=85,teaching=251341,tools="Blacksmith Hammer",ingredients={[2841]=4,[3470]=2,[1210]=2}},
    [1252239]={product=250490,skill=80,yellow=85,green=85,gray=85,teaching=251342,tools="Blacksmith Hammer",ingredients={[2841]=4,[3470]=2,[818]=2}},
    [1252240]={product=250491,skill=80,yellow=85,green=85,gray=85,teaching=251343,tools="Blacksmith Hammer",ingredients={[2841]=4,[3470]=2,[10940]=2}},
    [1252241]={product=250492,skill=80,yellow=85,green=85,gray=85,teaching=251344,tools="Blacksmith Hammer",ingredients={[2841]=4,[3470]=2,[10938]=2}},
    [1252242]={product=250493,skill=95,yellow=100,green=100,gray=100,teaching=251345,tools="Blacksmith Hammer",ingredients={[2841]=6,[3478]=2,[5498]=4}},
    [1252243]={product=250494,skill=95,yellow=100,green=100,gray=100,teaching=251346,tools="Blacksmith Hammer",ingredients={[2841]=6,[3478]=2,[1210]=4}},
    [1252244]={product=250495,skill=95,yellow=100,green=100,gray=100,teaching=251347,tools="Blacksmith Hammer",ingredients={[2841]=6,[3478]=2,[818]=4}},
    [1252245]={product=250496,skill=95,yellow=100,green=100,gray=100,teaching=251348,tools="Blacksmith Hammer",ingredients={[2841]=6,[3478]=2,[10940]=4}},
    [1252246]={product=250497,skill=95,yellow=100,green=100,gray=100,teaching=251349,tools="Blacksmith Hammer",ingredients={[2841]=6,[3478]=2,[10938]=4}},
    [1252247]={product=250498,skill=125,yellow=130,green=130,gray=130,teaching=251350,tools="Blacksmith Hammer",ingredients={[2841]=8,[3478]=2,[5498]=6}},
    [1252248]={product=250499,skill=125,yellow=130,green=130,gray=130,teaching=251351,tools="Blacksmith Hammer",ingredients={[2841]=8,[3478]=2,[1210]=6}},
    [1252249]={product=250500,skill=125,yellow=130,green=130,gray=130,teaching=251352,tools="Blacksmith Hammer",ingredients={[2841]=8,[3478]=2,[818]=6}},
    [1252250]={product=250501,skill=125,yellow=130,green=130,gray=130,teaching=251353,tools="Blacksmith Hammer",ingredients={[2841]=8,[3478]=2,[10940]=6}},
    [1252251]={product=250502,skill=125,yellow=130,green=130,gray=130,teaching=251354,tools="Blacksmith Hammer",ingredients={[2841]=8,[3478]=2,[10938]=6}},
    [1252252]={product=250503,skill=85,yellow=115,green=130,gray=145,teaching=251355,tools="Blacksmith Hammer",ingredients={[2841]=12,[3478]=2,[249427]=4,[5498]=5}},
    [1252253]={product=250504,skill=85,yellow=115,green=130,gray=145,teaching=251356,tools="Blacksmith Hammer",ingredients={[2841]=12,[3478]=2,[249427]=4,[1210]=5}},
    [1252254]={product=250505,skill=85,yellow=115,green=130,gray=145,teaching=251357,tools="Blacksmith Hammer",ingredients={[2841]=12,[3478]=2,[249427]=4,[818]=5}},
    [1252255]={product=250506,skill=85,yellow=115,green=130,gray=145,teaching=251358,tools="Blacksmith Hammer",ingredients={[2841]=12,[3478]=2,[249427]=4,[10940]=5}},
    [1252256]={product=250507,skill=85,yellow=115,green=130,gray=145,teaching=251359,tools="Blacksmith Hammer",ingredients={[2841]=12,[3478]=2,[249427]=4,[10938]=5}},
    [1252257]={product=250508,skill=80,yellow=110,green=125,gray=140,teaching=251360,tools="Blacksmith Hammer",ingredients={[2841]=10,[3470]=4,[249410]=2,[5498]=3}},
    [1252258]={product=250509,skill=80,yellow=110,green=125,gray=140,teaching=251361,tools="Blacksmith Hammer",ingredients={[2841]=10,[3470]=4,[249410]=2,[1210]=3}},
    [1252259]={product=250510,skill=80,yellow=110,green=125,gray=140,teaching=251362,tools="Blacksmith Hammer",ingredients={[2841]=10,[3470]=4,[249410]=2,[818]=3}},
    [1252260]={product=250511,skill=80,yellow=110,green=125,gray=140,teaching=251363,tools="Blacksmith Hammer",ingredients={[2841]=10,[3470]=4,[249410]=2,[10940]=3}},
    [1252261]={product=250512,skill=80,yellow=110,green=125,gray=140,teaching=251364,tools="Blacksmith Hammer",ingredients={[2841]=10,[3470]=4,[249410]=2,[10938]=3}},
    [1252262]={product=250513,skill=45,yellow=85,green=105,gray=125,teaching=251365,tools="Blacksmith Hammer",ingredients={[2840]=12,[3470]=4,[249427]=2,[5498]=2}},
    [1252263]={product=250514,skill=45,yellow=85,green=105,gray=125,teaching=251366,tools="Blacksmith Hammer",ingredients={[2840]=12,[3470]=4,[249427]=2,[1210]=2}},
    [1252264]={product=250515,skill=45,yellow=85,green=105,gray=125,teaching=251367,tools="Blacksmith Hammer",ingredients={[2840]=12,[3470]=4,[249427]=2,[818]=2}},
    [1252265]={product=250516,skill=45,yellow=85,green=105,gray=125,teaching=251368,tools="Blacksmith Hammer",ingredients={[2840]=12,[3470]=4,[249427]=2,[10940]=2}},
    [1252266]={product=250517,skill=45,yellow=85,green=105,gray=125,teaching=251369,tools="Blacksmith Hammer",ingredients={[2840]=12,[3470]=4,[249427]=2,[10938]=2}},
    [1252267]={product=250518,skill=110,yellow=140,green=155,gray=170,teaching=251370,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=6,[2842]=5,[249427]=6,[5498]=8}},
    [1252268]={product=250519,skill=110,yellow=140,green=155,gray=170,teaching=251371,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=6,[2842]=5,[249427]=6,[1210]=8}},
    [1252269]={product=250520,skill=110,yellow=140,green=155,gray=170,teaching=251372,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=6,[2842]=5,[249427]=6,[818]=8}},
    [1252270]={product=250521,skill=110,yellow=140,green=155,gray=170,teaching=251373,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=6,[2842]=5,[249427]=6,[10940]=8}},
    [1252271]={product=250522,skill=110,yellow=140,green=155,gray=170,teaching=251374,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=6,[2842]=5,[249427]=6,[10938]=8}},
    [1252272]={product=250523,skill=125,yellow=155,green=170,gray=185,teaching=251375,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=8,[2842]=6,[249427]=6,[5498]=8}},
    [1252273]={product=250524,skill=125,yellow=155,green=170,gray=185,teaching=251376,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=8,[2842]=6,[249427]=6,[1210]=8}},
    [1252274]={product=250525,skill=125,yellow=155,green=170,gray=185,teaching=251377,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=8,[2842]=6,[249427]=6,[818]=8}},
    [1252275]={product=250526,skill=125,yellow=155,green=170,gray=185,teaching=251378,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=8,[2842]=6,[249427]=6,[10940]=8}},
    [1252276]={product=250527,skill=125,yellow=155,green=170,gray=185,teaching=251379,tools="Blacksmith Hammer",ingredients={[2841]=20,[3478]=8,[2842]=6,[249427]=6,[10938]=8}},
    [1252277]={product=250528,skill=95,yellow=125,green=140,gray=155,teaching=251380,tools="Blacksmith Hammer",ingredients={[2841]=15,[3478]=6,[2842]=4,[249427]=4,[5498]=6}},
    [1252278]={product=250529,skill=95,yellow=125,green=140,gray=155,teaching=251381,tools="Blacksmith Hammer",ingredients={[2841]=15,[3478]=6,[2842]=4,[249427]=4,[1210]=6}},
    [1252279]={product=250530,skill=95,yellow=125,green=140,gray=155,teaching=251382,tools="Blacksmith Hammer",ingredients={[2841]=15,[3478]=6,[2842]=4,[249427]=4,[818]=6}},
    [1252280]={product=250531,skill=95,yellow=125,green=140,gray=155,teaching=251383,tools="Blacksmith Hammer",ingredients={[2841]=15,[3478]=6,[2842]=4,[249427]=4,[10940]=6}},
    [1252281]={product=250532,skill=95,yellow=125,green=140,gray=155,teaching=251384,tools="Blacksmith Hammer",ingredients={[2841]=15,[3478]=6,[2842]=4,[249427]=4,[10938]=6}},
    [1252282]={product=250533,skill=145,yellow=170,green=182,gray=195,teaching=251385,tools="Blacksmith Hammer",ingredients={[3577]=12,[3859]=3,[3486]=2}},
    [1252283]={product=250534,skill=150,yellow=175,green=187,gray=200,teaching=251386,tools="Blacksmith Hammer",ingredients={[3577]=6,[3859]=2,[3486]=2,[4234]=2}},
    [1252284]={product=250535,skill=160,yellow=185,green=197,gray=210,teaching=251387,tools="Blacksmith Hammer",ingredients={[3577]=6,[3859]=1,[3486]=2}},
    [1252285]={product=250536,skill=165,yellow=190,green=202,gray=215,teaching=251388,tools="Blacksmith Hammer",ingredients={[3577]=10,[3859]=2,[3486]=2}},
    [1252286]={product=250537,skill=170,yellow=195,green=207,gray=220,teaching=251389,tools="Blacksmith Hammer",ingredients={[3577]=10,[3859]=2,[3486]=2}},
    [1252287]={product=250538,skill=175,yellow=200,green=212,gray=225,teaching=251390,tools="Blacksmith Hammer",ingredients={[3577]=8,[3859]=2,[3486]=2}},
    [1252288]={product=250539,skill=175,yellow=200,green=212,gray=225,teaching=251391,tools="Blacksmith Hammer",ingredients={[3577]=8,[3859]=2,[3486]=2}},
    [1252289]={product=250540,skill=195,yellow=215,green=225,gray=235,teaching=251392,tools="Blacksmith Hammer",ingredients={[3860]=8,[6037]=9,[3486]=2,[7971]=2}},
    [1252290]={product=250541,skill=195,yellow=215,green=225,gray=235,teaching=251393,tools="Blacksmith Hammer",ingredients={[3860]=6,[6037]=3,[3486]=2,[4304]=2}},
    [1252291]={product=250542,skill=200,yellow=220,green=230,gray=240,teaching=251394,tools="Blacksmith Hammer",ingredients={[3860]=4,[6037]=3,[3486]=2,[4304]=4}},
    [1252292]={product=250543,skill=215,yellow=235,green=245,gray=255,teaching=251395,tools="Blacksmith Hammer",ingredients={[3860]=8,[6037]=9,[3486]=2,[7075]=1}},
    [1252293]={product=250544,skill=220,yellow=240,green=250,gray=260,teaching=251396,tools="Blacksmith Hammer",ingredients={[3860]=6,[6037]=9,[3486]=2,[7075]=1}},
    [1252294]={product=250545,skill=220,yellow=240,green=250,gray=260,teaching=251397,tools="Blacksmith Hammer",ingredients={[3860]=5,[6037]=6,[3486]=2,[7909]=2}},
    [1252295]={product=250546,skill=200,yellow=205,green=205,gray=205,teaching=251398,tools="Blacksmith Hammer",ingredients={[3859]=4,[3486]=4,[1529]=4}},
    [1252296]={product=250547,skill=200,yellow=205,green=205,gray=205,teaching=251399,tools="Blacksmith Hammer",ingredients={[3859]=4,[3486]=4,[8831]=4}},
    [1252297]={product=250548,skill=200,yellow=205,green=205,gray=205,teaching=251400,tools="Blacksmith Hammer",ingredients={[3859]=4,[3486]=4,[7971]=4}},
    [1252298]={product=250549,skill=200,yellow=205,green=205,gray=205,teaching=251401,tools="Blacksmith Hammer",ingredients={[3859]=4,[3486]=4,[13926]=1}},
    [1252299]={product=250550,skill=200,yellow=205,green=205,gray=205,teaching=251402,tools="Blacksmith Hammer",ingredients={[3859]=4,[3486]=4,[7079]=4}},
    [1252300]={product=250551,skill=250,yellow=255,green=255,gray=255,teaching=251403,tools="Blacksmith Hammer",ingredients={[12359]=8,[7966]=4,[1529]=4}},
    [1252301]={product=250552,skill=250,yellow=255,green=255,gray=255,teaching=251404,tools="Blacksmith Hammer",ingredients={[12359]=8,[7966]=4,[8831]=4}},
    [1252302]={product=250553,skill=250,yellow=255,green=255,gray=255,teaching=251405,tools="Blacksmith Hammer",ingredients={[12359]=8,[7966]=4,[7971]=4}},
    [1252303]={product=250554,skill=250,yellow=255,green=255,gray=255,teaching=251406,tools="Blacksmith Hammer",ingredients={[12359]=8,[7966]=4,[13926]=1}},
    [1252304]={product=250555,skill=250,yellow=255,green=255,gray=255,teaching=251407,tools="Blacksmith Hammer",ingredients={[12359]=8,[7966]=4,[7079]=4}},
    [1252305]={product=250556,skill=150,yellow=155,green=155,gray=155,teaching=251408,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[3486]=2,[1529]=2}},
    [1252306]={product=250557,skill=150,yellow=155,green=155,gray=155,teaching=251409,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[3486]=2,[8831]=2}},
    [1252307]={product=250558,skill=150,yellow=155,green=155,gray=155,teaching=251410,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[3486]=2,[7971]=2}},
    [1252308]={product=250559,skill=150,yellow=155,green=155,gray=155,teaching=251411,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[3486]=2,[13926]=1}},
    [1252309]={product=250560,skill=150,yellow=155,green=155,gray=155,teaching=251412,tools="Blacksmith Hammer",trainer=true,ingredients={[3575]=6,[3486]=2,[7079]=2}},
    [1252310]={product=250561,skill=240,yellow=260,green=270,gray=280,teaching=251413,tools="Blacksmith Hammer",ingredients={[12359]=12,[7966]=3,[249432]=4,[249410]=4,[1529]=6,[249427]=4}},
    [1252311]={product=250562,skill=240,yellow=260,green=270,gray=280,teaching=251414,tools="Blacksmith Hammer",ingredients={[12359]=12,[7966]=3,[249432]=4,[249410]=4,[8831]=6,[249427]=4}},
    [1252312]={product=250563,skill=240,yellow=260,green=270,gray=280,teaching=251415,tools="Blacksmith Hammer",ingredients={[12359]=12,[7966]=3,[249432]=4,[249410]=4,[7971]=3,[249427]=4}},
    [1252313]={product=250564,skill=240,yellow=260,green=270,gray=280,teaching=251416,tools="Blacksmith Hammer",ingredients={[12359]=12,[7966]=3,[249432]=4,[249410]=4,[13926]=1,[249427]=4}},
    [1252314]={product=250565,skill=240,yellow=260,green=270,gray=280,teaching=251417,tools="Blacksmith Hammer",ingredients={[12359]=12,[7966]=3,[249432]=4,[249410]=4,[7079]=3,[249427]=4}},
    [1252315]={product=250566,skill=175,yellow=200,green=212,gray=225,teaching=251418,tools="Blacksmith Hammer",ingredients={[3859]=10,[3486]=4,[249432]=4,[249410]=2,[1529]=4}},
    [1252316]={product=250567,skill=175,yellow=200,green=212,gray=225,teaching=251419,tools="Blacksmith Hammer",ingredients={[3859]=10,[3486]=4,[249432]=4,[249410]=2,[8831]=4}},
    [1252317]={product=250568,skill=175,yellow=200,green=212,gray=225,teaching=251420,tools="Blacksmith Hammer",ingredients={[3859]=10,[3486]=4,[249432]=4,[249410]=2,[7971]=2}},
    [1252318]={product=250569,skill=175,yellow=200,green=212,gray=225,teaching=251421,tools="Blacksmith Hammer",ingredients={[3859]=10,[3486]=4,[249432]=4,[249410]=2,[13926]=1}},
    [1252319]={product=250570,skill=175,yellow=200,green=212,gray=225,teaching=251422,tools="Blacksmith Hammer",ingredients={[3859]=10,[3486]=4,[249432]=4,[249410]=2,[7079]=2}},
    [1252320]={product=250571,skill=250,yellow=270,green=280,gray=290,teaching=251423,tools="Blacksmith Hammer",ingredients={[12359]=16,[7966]=4,[249432]=6,[249410]=6,[1529]=10}},
    [1252321]={product=250572,skill=250,yellow=270,green=280,gray=290,teaching=251424,tools="Blacksmith Hammer",ingredients={[12359]=16,[7966]=4,[249432]=6,[249410]=6,[8831]=10}},
    [1252322]={product=250573,skill=250,yellow=270,green=280,gray=290,teaching=251425,tools="Blacksmith Hammer",ingredients={[12359]=16,[7966]=4,[249432]=6,[249410]=6,[7971]=5}},
    [1252323]={product=250574,skill=250,yellow=270,green=280,gray=290,teaching=251426,tools="Blacksmith Hammer",ingredients={[12359]=16,[7966]=4,[249432]=6,[249410]=6,[13926]=1}},
    [1252324]={product=250575,skill=250,yellow=270,green=280,gray=290,teaching=251427,tools="Blacksmith Hammer",ingredients={[12359]=16,[7966]=4,[249432]=6,[249410]=6,[7079]=5}},
    [1252325]={product=250576,skill=210,yellow=230,green=240,gray=250,teaching=251428,tools="Blacksmith Hammer",ingredients={[3860]=12,[7966]=2,[249432]=6,[249410]=4,[1529]=8,[11139]=1}},
    [1252326]={product=250577,skill=210,yellow=230,green=240,gray=250,teaching=251429,tools="Blacksmith Hammer",ingredients={[3860]=12,[7966]=2,[249432]=6,[249410]=4,[8831]=8,[11139]=1}},
    [1252327]={product=250578,skill=210,yellow=230,green=240,gray=250,teaching=251430,tools="Blacksmith Hammer",ingredients={[3860]=12,[7966]=2,[249432]=6,[249410]=4,[7971]=4,[11139]=1}},
    [1252328]={product=250579,skill=210,yellow=230,green=240,gray=250,teaching=251431,tools="Blacksmith Hammer",ingredients={[3860]=12,[7966]=2,[249432]=6,[249410]=4,[13926]=1,[11139]=1}},
    [1252329]={product=250580,skill=210,yellow=230,green=240,gray=250,teaching=251432,tools="Blacksmith Hammer",ingredients={[3860]=12,[7966]=2,[249432]=6,[249410]=4,[7079]=4,[11139]=1}},
    [1252330]={product=250581,skill=225,yellow=250,green=262,gray=275,teaching=251433,tools="Blacksmith Hammer",ingredients={[12359]=10,[7966]=2,[249432]=6,[249410]=4,[1529]=6,[11139]=1}},
    [1252331]={product=250582,skill=225,yellow=250,green=262,gray=275,teaching=251434,tools="Blacksmith Hammer",ingredients={[12359]=10,[7966]=2,[249432]=6,[249410]=4,[8831]=6,[11139]=1}},
    [1252332]={product=250583,skill=225,yellow=250,green=262,gray=275,teaching=251435,tools="Blacksmith Hammer",ingredients={[12359]=10,[7966]=2,[249432]=6,[249410]=4,[7971]=3,[11139]=1}},
    [1252333]={product=250584,skill=225,yellow=250,green=262,gray=275,teaching=251436,tools="Blacksmith Hammer",ingredients={[12359]=10,[7966]=2,[249432]=6,[249410]=4,[13926]=1,[11139]=1}},
    [1252334]={product=250585,skill=225,yellow=250,green=262,gray=275,teaching=251437,tools="Blacksmith Hammer",ingredients={[12359]=10,[7966]=2,[249432]=6,[249410]=4,[7079]=3,[11139]=1}},
    [1252335]={product=250586,skill=240,yellow=260,green=270,gray=280,teaching=251438,tools="Blacksmith Hammer",ingredients={[12359]=20,[12361]=1,[8170]=6}},
    [1252336]={product=250587,skill=240,yellow=260,green=270,gray=280,teaching=251439,tools="Blacksmith Hammer",ingredients={[12359]=24,[12361]=1,[8170]=6}},
    [1252337]={product=250588,skill=245,yellow=265,green=275,gray=285,teaching=251440,tools="Blacksmith Hammer",ingredients={[12359]=20,[12361]=2}},
    [1252338]={product=250589,skill=255,yellow=275,green=285,gray=295,teaching=251441,tools="Blacksmith Hammer",ingredients={[12359]=24,[7910]=1}},
    [1252339]={product=250590,skill=255,yellow=275,green=285,gray=295,teaching=251442,tools="Blacksmith Hammer",ingredients={[12359]=16,[12361]=1}},
    [1252340]={product=250591,skill=270,teaching=251443,tools="Blacksmith Hammer",ingredients={[12359]=40,[12361]=2}},
    [1252341]={product=250592,skill=270,teaching=251444,tools="Blacksmith Hammer",ingredients={[12359]=18,[12361]=1,[7071]=1,[8170]=6}},
    [1252342]={product=250593,skill=275,teaching=251445,tools="Blacksmith Hammer",ingredients={[12359]=30,[12361]=2}},
    [1252343]={product=250594,skill=280,teaching=251446,tools="Blacksmith Hammer",ingredients={[12359]=36,[12361]=2}},
    [1252344]={product=250595,skill=300,teaching=251447,tools="Blacksmith Hammer",ingredients={[251290]=8,[251291]=16,[7082]=4,[7078]=4,[249726]=4}},
    [1252345]={product=250596,skill=300,teaching=251448,tools="Blacksmith Hammer",ingredients={[251290]=10,[251291]=12,[7082]=6,[249726]=3}},
    [1252346]={product=250597,skill=300,teaching=251449,tools="Blacksmith Hammer",ingredients={[251290]=6,[251291]=10,[7078]=6,[249726]=3}},
    [1252347]={product=250598,skill=300,teaching=251450,tools="Blacksmith Hammer",ingredients={[251290]=12,[251291]=20,[7082]=10,[13512]=2}},
    [1252348]={product=250599,skill=300,teaching=251451,tools="Blacksmith Hammer",ingredients={[251290]=12,[12359]=80,[7910]=10,[12800]=4,[7971]=20}},
    [1252349]={product=250600,skill=300,teaching=251452,tools="Blacksmith Hammer",ingredients={[251290]=12,[251291]=20,[7078]=10,[13511]=2}},
    [1252350]={product=250601,skill=300,teaching=251453,tools="Blacksmith Hammer",ingredients={[251290]=12,[12359]=80,[12361]=10,[12800]=4,[12662]=20}},
    [1252351]={product=250602,skill=80,yellow=110,green=125,gray=140,teaching=251454,tools="Blacksmith Hammer",ingredients={[2841]=6,[2880]=4,[3470]=2,[1210]=2,[2319]=1}},
    [1252352]={product=250603,skill=95,yellow=125,green=140,gray=155,teaching=251455,tools="Blacksmith Hammer",ingredients={[2841]=8,[2880]=4,[2319]=1}},
    [1252353]={product=250604,skill=130,yellow=155,green=167,gray=180,teaching=251456,tools="Blacksmith Hammer",ingredients={[3575]=6,[3466]=2,[3486]=1,[2842]=2,[4234]=2}},
    [1252354]={product=250605,skill=160,yellow=185,green=197,gray=210,teaching=251457,tools="Blacksmith Hammer",ingredients={[3859]=10,[3466]=2,[7069]=1,[3486]=4,[4234]=1}},
    [1252355]={product=250606,skill=165,yellow=190,green=202,gray=215,teaching=251458,tools="Blacksmith Hammer",ingredients={[3575]=14,[3466]=2,[3486]=2,[3864]=4,[4234]=2}},
    [1252356]={product=250607,skill=180,yellow=200,green=210,gray=220,teaching=251459,tools="Blacksmith Hammer",ingredients={[3860]=8,[3466]=2,[3486]=2,[1705]=4,[4234]=2}},
    [1252357]={product=250608,skill=190,yellow=210,green=220,gray=230,teaching=251460,tools="Blacksmith Hammer",ingredients={[3860]=12,[3864]=2,[7966]=1,[4234]=4}},
    [1252358]={product=250609,skill=195,yellow=215,green=225,gray=235,teaching=251461,tools="Blacksmith Hammer",ingredients={[3860]=8,[1529]=1,[7966]=1,[4234]=2}},
    [1252359]={product=250610,skill=195,yellow=215,green=225,gray=235,teaching=251462,tools="Blacksmith Hammer",ingredients={[3860]=16,[3577]=6,[7966]=2,[4234]=4}},
    [1252360]={product=250611,skill=210,yellow=230,green=240,gray=250,teaching=251463,tools="Blacksmith Hammer",ingredients={[3860]=16,[1210]=6,[3577]=2,[7966]=1}},
    [1252361]={product=250612,skill=215,yellow=235,green=245,gray=255,teaching=251464,tools="Blacksmith Hammer",ingredients={[3860]=20,[7082]=6,[7966]=4,[4234]=4}},
    [1252362]={product=250613,skill=250,yellow=270,green=280,gray=290,teaching=251465,tools="Blacksmith Hammer",ingredients={[12359]=18,[251291]=4,[7076]=4,[249726]=10,[12644]=2}},
    [1252363]={product=250614,skill=250,yellow=270,green=280,gray=290,teaching=251466,tools="Blacksmith Hammer",ingredients={[12359]=12,[251291]=6,[7082]=4,[249726]=10,[12644]=1}},
    [1252364]={product=250615,skill=260,teaching=251467,tools="Blacksmith Hammer",ingredients={[12359]=20,[251291]=6,[249726]=10,[12803]=4,[8170]=4}},
    [1252365]={product=250616,skill=270,teaching=251468,tools="Blacksmith Hammer",ingredients={[12359]=30,[7082]=4,[249726]=10,[8170]=4}},
    [1252366]={product=250617,skill=300,teaching=251469,tools="Blacksmith Hammer",ingredients={[251290]=20,[249726]=10,[12644]=2}},
    [1252367]={product=250618,skill=300,teaching=251470,tools="Blacksmith Hammer",ingredients={[251290]=10,[251291]=10,[249726]=10,[7910]=4,[12361]=4}},
    [1252368]={product=250619,skill=300,teaching=251471,tools="Blacksmith Hammer",ingredients={[251290]=15,[251291]=6,[249726]=10,[248820]=4,[248822]=1}},
    [1252566]={product=251525,skill=85,yellow=125,green=145,gray=165,teaching=251526,ingredients={[251524]=1,[2678]=1}},
    [1254965]={product=252488,skill=235,yellow=235,green=245,gray=255,teaching=252942,ingredients={[15564]=1,[11176]=2,[9206]=2,[249429]=1,[248824]=1}},
    [1254966]={product=252487,skill=235,yellow=235,green=245,gray=255,teaching=252941,ingredients={[15564]=1,[11176]=2,[13444]=2,[249429]=1,[248824]=1}},
    [1254967]={product=252606,skill=300,teaching=252940,ingredients={[8170]=20,[15408]=40,[12810]=12,[15407]=4,[249429]=10,[14341]=2,[248825]=20}},
    [1254968]={product=252605,skill=300,teaching=252939,ingredients={[8170]=20,[15416]=40,[12810]=12,[15407]=4,[249429]=10,[14341]=2,[248825]=20}},
    [1254969]={product=252604,skill=300,teaching=252938,ingredients={[8170]=20,[15415]=40,[12810]=12,[15407]=6,[249429]=10,[14341]=2,[248825]=20}},
    [1254970]={product=252603,skill=300,teaching=252937,ingredients={[8170]=20,[15414]=40,[12810]=12,[15407]=4,[249429]=10,[14341]=2,[248825]=20}},
    [1254971]={product=252602,skill=280,teaching=252936,ingredients={[8170]=12,[15408]=14,[14341]=1,[7069]=2}},
    [1254972]={product=252601,skill=280,teaching=252935,ingredients={[8170]=20,[15408]=10,[14341]=1}},
    [1254973]={product=252600,skill=270,teaching=252934,ingredients={[8170]=12,[15408]=14,[14341]=1,[7069]=2}},
    [1254974]={product=252599,skill=270,teaching=252933,ingredients={[8170]=20,[15408]=10,[14341]=1}},
    [1254975]={product=252598,skill=260,yellow=280,green=290,gray=300,teaching=252932,ingredients={[8170]=6,[15408]=12,[14341]=1,[7069]=2}},
    [1254976]={product=252597,skill=260,yellow=280,green=290,gray=300,teaching=252931,ingredients={[8170]=11,[15408]=10,[14341]=1}},
    [1254977]={product=252596,skill=255,yellow=275,green=285,gray=295,teaching=252930,ingredients={[8170]=4,[15408]=8,[14341]=1,[7069]=2}},
    [1254978]={product=252595,skill=255,yellow=275,green=285,gray=295,teaching=252929,ingredients={[8170]=9,[15408]=6,[14341]=1}},
    [1254979]={product=252594,skill=255,yellow=275,green=285,gray=295,teaching=252928,ingredients={[8170]=6,[15408]=8,[14341]=1}},
    [1254980]={product=252593,skill=255,yellow=275,green=285,gray=295,teaching=252927,ingredients={[8170]=2,[15408]=4,[14341]=1,[7069]=2}},
    [1254981]={product=252592,skill=255,yellow=275,green=285,gray=295,teaching=252926,ingredients={[8170]=9,[15408]=6,[14341]=1}},
    [1254982]={product=252591,skill=250,yellow=270,green=280,gray=290,teaching=252925,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[5500]=8,[249427]=5}},
    [1254983]={product=252590,skill=250,yellow=270,green=280,gray=290,teaching=252924,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[3864]=8,[249427]=5}},
    [1254984]={product=252589,skill=250,yellow=270,green=280,gray=290,teaching=252923,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[7070]=3,[249427]=5}},
    [1254985]={product=252588,skill=250,yellow=270,green=280,gray=290,teaching=252922,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[7069]=3,[249427]=5}},
    [1254986]={product=252587,skill=250,yellow=255,green=255,gray=255,teaching=252921,ingredients={[4304]=16,[8172]=2,[5500]=4}},
    [1254987]={product=252586,skill=250,yellow=255,green=255,gray=255,teaching=252920,ingredients={[4304]=16,[8172]=2,[3864]=4}},
    [1254988]={product=252585,skill=250,yellow=255,green=255,gray=255,teaching=252919,ingredients={[4304]=16,[8172]=2,[7070]=2}},
    [1254989]={product=252584,skill=250,yellow=255,green=255,gray=255,teaching=252918,ingredients={[4304]=16,[8172]=2,[7069]=2}},
    [1254990]={product=252583,skill=250,yellow=270,green=280,gray=290,teaching=252917,ingredients={[8170]=4,[15408]=8,[14341]=1,[7069]=2}},
    [1254991]={product=252582,skill=250,yellow=270,green=280,gray=290,teaching=252916,ingredients={[8170]=7,[15408]=2,[14341]=1}},
    [1254992]={product=252581,skill=240,yellow=260,green=270,gray=280,teaching=252915,ingredients={[8170]=4,[15408]=6,[14341]=1,[7069]=2}},
    [1254993]={product=252580,skill=240,yellow=260,green=270,gray=280,teaching=252914,ingredients={[8170]=9,[15408]=4,[14341]=1}},
    [1254994]={product=252579,skill=235,yellow=255,green=265,gray=275,teaching=252913,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[5500]=6,[249427]=4}},
    [1254995]={product=252578,skill=235,yellow=255,green=265,gray=275,teaching=252912,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[3864]=6,[249427]=4}},
    [1254996]={product=252577,skill=235,yellow=255,green=265,gray=275,teaching=252911,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[7070]=2,[249427]=4}},
    [1254997]={product=252576,skill=235,yellow=255,green=265,gray=275,teaching=252910,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[7069]=2,[249427]=4}},
    [1254998]={product=252575,skill=230,yellow=250,green=260,gray=270,teaching=252909,ingredients={[8170]=6,[15408]=6,[14341]=1}},
    [1254999]={product=252574,skill=230,yellow=250,green=260,gray=270,teaching=252908,ingredients={[8170]=12,[15408]=4,[14341]=1}},
    [1255000]={product=252573,skill=225,teaching=252907,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[5500]=4,[249427]=3}},
    [1255001]={product=252572,skill=225,teaching=252906,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[3864]=4,[249427]=3}},
    [1255002]={product=252571,skill=225,teaching=252905,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[7070]=1,[249427]=3}},
    [1255003]={product=252570,skill=225,teaching=252904,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[7069]=1,[249427]=3}},
    [1255004]={product=252569,skill=210,yellow=220,green=230,gray=240,teaching=252903,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[5500]=3,[249427]=2}},
    [1255005]={product=252568,skill=210,yellow=220,green=230,gray=240,teaching=252902,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[3864]=3,[249427]=2}},
    [1255006]={product=252567,skill=210,yellow=220,green=230,gray=240,teaching=252901,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[7070]=1,[249427]=2}},
    [1255007]={product=252566,skill=210,yellow=220,green=230,gray=240,teaching=252900,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[7069]=1,[249427]=2}},
    [1255008]={product=252565,skill=200,yellow=205,green=205,gray=205,teaching=252899,ingredients={[4234]=8,[4233]=2,[5500]=2}},
    [1255009]={product=252564,skill=200,yellow=205,green=205,gray=205,teaching=252898,ingredients={[4234]=8,[4233]=2,[3864]=2}},
    [1255010]={product=252563,skill=200,yellow=205,green=205,gray=205,teaching=252897,ingredients={[4234]=8,[4233]=2,[7070]=2}},
    [1255011]={product=252562,skill=200,yellow=205,green=205,gray=205,teaching=252896,ingredients={[4234]=8,[4233]=2,[7069]=2}},
    [1255012]={product=252486,skill=300,teaching=252895,ingredients={[8170]=20,[15420]=120,[1529]=4,[15407]=2,[14341]=4,[249429]=10,[248825]=20}},
    [1255013]={product=252485,skill=300,teaching=252894,ingredients={[8170]=20,[15419]=20,[14341]=4,[15407]=2,[249429]=10,[248825]=20}},
    [1255014]={product=252484,skill=300,teaching=252893,ingredients={[12810]=6,[12804]=20,[12803]=20,[249429]=10,[15407]=4,[14341]=10,[248825]=20}},
    [1255015]={product=252483,skill=300,teaching=252892,ingredients={[12810]=6,[12809]=10,[7080]=20,[249429]=10,[15407]=4,[14341]=10,[248825]=20}},
    [1255016]={product=252561,skill=300,teaching=252891,ingredients={[8170]=20,[12803]=20,[7080]=20,[249429]=10,[15407]=4,[14341]=10,[248825]=20}},
    [1255017]={product=252482,skill=280,teaching=252890,ingredients={[8170]=16,[14341]=1,[6260]=4}},
    [1255018]={product=252560,skill=280,teaching=252889,ingredients={[8170]=18,[14341]=1,[6261]=1,[15407]=1}},
    [1255019]={product=252559,skill=275,teaching=252888,ingredients={[8170]=10,[14341]=1,[6260]=1}},
    [1255020]={product=252558,skill=275,teaching=252887,ingredients={[8170]=12,[14341]=1,[6261]=1,[15407]=1}},
    [1255021]={product=252481,skill=270,teaching=252886,ingredients={[8170]=14,[14341]=1,[6260]=2}},
    [1255022]={product=252557,skill=270,teaching=252885,ingredients={[8170]=10,[14341]=1,[6261]=1}},
    [1255023]={product=252556,skill=270,teaching=252884,ingredients={[8170]=12,[14341]=1,[2325]=1,[15407]=1}},
    [1255024]={product=252480,skill=265,teaching=252883,ingredients={[8170]=14,[15407]=2,[14341]=2,[6260]=4,[15415]=6}},
    [1255025]={product=252555,skill=265,teaching=252882,ingredients={[8170]=14,[14341]=1,[6261]=1}},
    [1255026]={product=252554,skill=260,yellow=280,green=290,gray=300,teaching=252881,ingredients={[8170]=10,[14341]=1,[6260]=2}},
    [1255027]={product=252553,skill=260,yellow=280,green=290,gray=300,teaching=252880,ingredients={[8170]=10,[14341]=1,[6261]=1}},
    [1255028]={product=252479,skill=260,yellow=280,green=290,gray=300,teaching=252879,ingredients={[8170]=10,[14341]=1,[2325]=1}},
    [1255029]={product=252478,skill=255,yellow=275,green=285,gray=295,teaching=252878,ingredients={[8170]=14,[14341]=1,[6260]=3,[15407]=1}},
    [1255030]={product=252552,skill=255,yellow=275,green=285,gray=295,teaching=252877,ingredients={[8170]=16,[14341]=1,[6261]=3,[15407]=2,[13423]=6}},
    [1255031]={product=252477,skill=250,yellow=270,green=280,gray=290,teaching=252876,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[5500]=8,[249427]=5}},
    [1255032]={product=252476,skill=250,yellow=270,green=280,gray=290,teaching=252875,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[7070]=3,[249427]=5}},
    [1255033]={product=252475,skill=250,yellow=270,green=280,gray=290,teaching=252874,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[7067]=3,[249427]=5}},
    [1255034]={product=252474,skill=250,yellow=270,green=280,gray=290,teaching=252873,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[3182]=8,[249427]=5}},
    [1255035]={product=252473,skill=250,yellow=270,green=280,gray=290,teaching=252872,ingredients={[8170]=12,[8172]=4,[249428]=10,[8343]=2,[1529]=8,[249427]=5}},
    [1255036]={product=252551,skill=250,yellow=255,green=255,gray=255,teaching=252871,ingredients={[4304]=16,[8172]=2,[5500]=4}},
    [1255037]={product=252550,skill=250,yellow=255,green=255,gray=255,teaching=252870,ingredients={[4304]=16,[8172]=2,[7070]=2}},
    [1255038]={product=252549,skill=250,yellow=255,green=255,gray=255,teaching=252869,ingredients={[4304]=16,[8172]=2,[7067]=2}},
    [1255039]={product=252548,skill=250,yellow=255,green=255,gray=255,teaching=252868,ingredients={[4304]=16,[8172]=2,[3182]=4}},
    [1255040]={product=252547,skill=250,yellow=255,green=255,gray=255,teaching=252867,ingredients={[4304]=16,[8172]=2,[1529]=4}},
    [1255041]={product=252546,skill=240,yellow=260,green=270,gray=280,teaching=252866,ingredients={[8170]=8,[14341]=1,[6260]=1}},
    [1255042]={product=252545,skill=240,yellow=260,green=270,gray=280,teaching=252865,ingredients={[8170]=8,[14341]=1,[6261]=1}},
    [1255043]={product=252472,skill=235,yellow=255,green=265,gray=275,teaching=252864,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[5500]=6,[249427]=4}},
    [1255044]={product=252471,skill=235,yellow=255,green=265,gray=275,teaching=252863,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[7070]=2,[249427]=4}},
    [1255045]={product=252470,skill=235,yellow=255,green=265,gray=275,teaching=252862,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[7067]=2,[249427]=4}},
    [1255046]={product=252469,skill=235,yellow=255,green=265,gray=275,teaching=252861,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[3182]=6,[249427]=4}},
    [1255047]={product=252468,skill=235,yellow=255,green=265,gray=275,teaching=252860,ingredients={[4304]=16,[8172]=2,[249428]=8,[8343]=2,[1529]=6,[249427]=4}},
    [1255048]={product=252467,skill=235,yellow=255,green=265,gray=275,teaching=252859,ingredients={[8170]=8,[14341]=1,[6260]=1}},
    [1255049]={product=252544,skill=235,yellow=255,green=265,gray=275,teaching=252858,ingredients={[8170]=8,[14341]=1,[6261]=1}},
    [1255050]={product=252543,skill=225,yellow=245,green=255,gray=265,teaching=252857,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[5500]=4,[249427]=3}},
    [1255051]={product=252542,skill=225,yellow=245,green=255,gray=265,teaching=252856,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[7070]=2,[249427]=3}},
    [1255052]={product=252541,skill=225,yellow=245,green=255,gray=265,teaching=252855,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[7067]=2,[249427]=3}},
    [1255053]={product=252540,skill=225,yellow=245,green=255,gray=265,teaching=252854,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[3182]=4,[249427]=3}},
    [1255054]={product=252539,skill=225,yellow=245,green=255,gray=265,teaching=252853,ingredients={[4304]=12,[4236]=4,[249428]=6,[8343]=2,[1529]=4,[249427]=3}},
    [1255055]={product=252538,skill=210,yellow=230,green=240,gray=250,teaching=252852,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[5500]=3,[249427]=2}},
    [1255056]={product=252537,skill=210,yellow=230,green=240,gray=250,teaching=252851,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[7070]=1,[249427]=2}},
    [1255057]={product=252536,skill=210,yellow=230,green=240,gray=250,teaching=252850,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[7067]=1,[249427]=2}},
    [1255058]={product=252535,skill=210,yellow=230,green=240,gray=250,teaching=252849,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[3182]=3,[249427]=2}},
    [1255059]={product=252534,skill=210,yellow=230,green=240,gray=250,teaching=252848,ingredients={[4304]=10,[4236]=3,[249428]=4,[4291]=2,[1529]=3,[249427]=2}},
    [1255060]={product=252533,skill=200,yellow=205,green=205,gray=205,teaching=252847,ingredients={[4234]=8,[4233]=2,[5500]=2}},
    [1255061]={product=252532,skill=200,yellow=205,green=205,gray=205,teaching=252846,ingredients={[4234]=8,[4233]=2,[7070]=2}},
    [1255062]={product=252466,skill=200,yellow=205,green=205,gray=205,teaching=252845,ingredients={[4234]=8,[4233]=2,[7067]=2}},
    [1255063]={product=252531,skill=200,yellow=205,green=205,gray=205,teaching=252844,ingredients={[4234]=8,[4233]=2,[3182]=2}},
    [1255064]={product=252465,skill=200,yellow=205,green=205,gray=205,teaching=252843,ingredients={[4234]=8,[4233]=2,[1529]=2}},
    [1255065]={product=252530,skill=175,yellow=195,green=205,gray=215,teaching=252842,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[5500]=2,[249427]=1}},
    [1255066]={product=252529,skill=175,yellow=195,green=205,gray=215,teaching=252841,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[7070]=1,[249427]=1}},
    [1255067]={product=252528,skill=175,yellow=195,green=205,gray=215,teaching=252840,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[3864]=2,[249427]=1}},
    [1255068]={product=252527,skill=175,yellow=195,green=205,gray=215,teaching=252839,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[7067]=1,[249427]=1}},
    [1255069]={product=252526,skill=175,yellow=195,green=205,gray=215,teaching=252838,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[7069]=1,[249427]=1}},
    [1255070]={product=252525,skill=175,yellow=195,green=205,gray=215,teaching=252837,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[3182]=2,[249427]=1}},
    [1255071]={product=252524,skill=175,yellow=195,green=205,gray=215,teaching=252836,ingredients={[4234]=16,[4236]=2,[249428]=2,[4291]=2,[1529]=2,[249427]=1}},
    [1255073]={product=252463,skill=185,yellow=205,green=215,gray=225,teaching=252834,ingredients={[8173]=1,[11137]=2,[3391]=2}},
    [1255074]={product=252462,skill=185,yellow=205,green=215,gray=225,teaching=252833,ingredients={[8173]=1,[11137]=2,[3827]=2}},
    [1255075]={product=252523,skill=150,yellow=155,green=155,gray=155,teaching=252832,trainer=true,ingredients={[4234]=8,[4233]=2,[5500]=1}},
    [1255076]={product=252522,skill=150,yellow=155,green=155,gray=155,teaching=252831,trainer=true,ingredients={[4234]=8,[4233]=2,[7070]=1}},
    [1255077]={product=252461,skill=150,yellow=155,green=155,gray=155,teaching=252830,trainer=true,ingredients={[4234]=8,[4233]=2,[3864]=1}},
    [1255078]={product=252460,skill=150,yellow=155,green=155,gray=155,teaching=252829,trainer=true,ingredients={[4234]=8,[4233]=2,[7067]=1}},
    [1255079]={product=252521,skill=150,yellow=155,green=155,gray=155,teaching=252828,trainer=true,ingredients={[4234]=8,[4233]=2,[7069]=1}},
    [1255080]={product=252520,skill=150,yellow=155,green=155,gray=155,teaching=252827,trainer=true,ingredients={[4234]=8,[4233]=2,[3182]=1}},
    [1255081]={product=252459,skill=150,yellow=155,green=155,gray=155,teaching=252826,trainer=true,ingredients={[4234]=8,[4233]=2,[1529]=1}},
    [1255082]={product=252519,skill=125,yellow=150,green=160,gray=170,teaching=252825,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[5498]=8}},
    [1255083]={product=252518,skill=125,yellow=150,green=160,gray=170,teaching=252824,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[249409]=1}},
    [1255084]={product=252458,skill=125,yellow=150,green=160,gray=170,teaching=252823,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[249410]=4}},
    [1255085]={product=252457,skill=125,yellow=150,green=160,gray=170,teaching=252822,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[2458]=8}},
    [1255086]={product=252517,skill=125,yellow=150,green=160,gray=170,teaching=252821,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[6470]=8}},
    [1255087]={product=252516,skill=125,yellow=150,green=160,gray=170,teaching=252820,ingredients={[2319]=12,[4233]=4,[249427]=8,[2321]=3,[1210]=8}},
    [1255088]={product=252515,skill=125,yellow=130,green=130,gray=130,teaching=252819,ingredients={[2319]=12,[4233]=2,[5498]=3}},
    [1255089]={product=252514,skill=125,yellow=130,green=130,gray=130,teaching=252818,ingredients={[2319]=12,[4233]=2,[249409]=1}},
    [1255090]={product=252456,skill=125,yellow=130,green=130,gray=130,teaching=252817,ingredients={[2319]=12,[4233]=2,[249410]=3}},
    [1255091]={product=252455,skill=125,yellow=130,green=130,gray=130,teaching=252816,ingredients={[2319]=12,[4233]=2,[2458]=3}},
    [1255092]={product=252513,skill=125,yellow=130,green=130,gray=130,teaching=252815,ingredients={[2319]=12,[4233]=2,[6470]=3}},
    [1255093]={product=252512,skill=125,yellow=130,green=130,gray=130,teaching=252814,ingredients={[2319]=12,[4233]=2,[1210]=3}},
    [1255095]={product=252453,skill=135,yellow=155,green=165,gray=175,teaching=252812,ingredients={[4265]=1,[11083]=2,[6662]=2}},
    [1255096]={product=252452,skill=135,yellow=155,green=165,gray=175,teaching=252811,ingredients={[4265]=1,[11083]=2,[3385]=2}},
    [1255097]={product=252511,skill=110,yellow=135,green=147,gray=160,teaching=252810,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[5498]=6}},
    [1255098]={product=252510,skill=110,yellow=135,green=147,gray=160,teaching=252809,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[249409]=1}},
    [1255099]={product=252451,skill=110,yellow=135,green=147,gray=160,teaching=252808,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[249410]=3}},
    [1255100]={product=252450,skill=110,yellow=135,green=147,gray=160,teaching=252807,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[2458]=6}},
    [1255101]={product=252509,skill=110,yellow=135,green=147,gray=160,teaching=252806,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[6470]=6}},
    [1255102]={product=252508,skill=110,yellow=135,green=147,gray=160,teaching=252805,ingredients={[2319]=10,[4233]=3,[249427]=6,[2321]=3,[1210]=6}},
    [1255103]={product=252449,skill=110,yellow=135,green=147,gray=160,teaching=252804,ingredients={[4233]=1,[2319]=6,[2321]=1}},
    [1255104]={product=252507,skill=100,yellow=125,green=137,gray=150,teaching=252803,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[5498]=4}},
    [1255105]={product=252506,skill=100,yellow=125,green=137,gray=150,teaching=252802,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[249409]=1}},
    [1255106]={product=252448,skill=100,yellow=125,green=137,gray=150,teaching=252801,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[249410]=2}},
    [1255107]={product=252447,skill=100,yellow=125,green=137,gray=150,teaching=252800,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[2458]=4}},
    [1255108]={product=252505,skill=100,yellow=125,green=137,gray=150,teaching=252799,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[6470]=4}},
    [1255109]={product=252504,skill=100,yellow=125,green=137,gray=150,teaching=252798,ingredients={[2319]=8,[4233]=2,[249427]=4,[2321]=2,[1210]=4}},
    [1255110]={product=252503,skill=100,yellow=105,green=105,gray=105,teaching=252797,ingredients={[2319]=8,[4231]=4,[5498]=2}},
    [1255111]={product=252502,skill=100,yellow=105,green=105,gray=105,teaching=252796,ingredients={[2319]=8,[4231]=4,[249409]=1}},
    [1255112]={product=252446,skill=100,yellow=105,green=105,gray=105,teaching=252795,ingredients={[2319]=8,[4231]=4,[249410]=2}},
    [1255113]={product=252445,skill=100,yellow=105,green=105,gray=105,teaching=252794,ingredients={[2319]=8,[4231]=4,[2458]=2}},
    [1255114]={product=252501,skill=100,yellow=105,green=105,gray=105,teaching=252793,ingredients={[2319]=8,[4231]=4,[6470]=2}},
    [1255115]={product=252500,skill=100,yellow=105,green=105,gray=105,teaching=252792,ingredients={[2319]=8,[4231]=4,[1210]=2}},
    [1255116]={product=252444,skill=85,yellow=110,green=122,gray=135,teaching=252791,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[5498]=3}},
    [1255117]={product=252443,skill=85,yellow=110,green=122,gray=135,teaching=252790,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[249409]=1}},
    [1255118]={product=252442,skill=85,yellow=110,green=122,gray=135,teaching=252789,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[249410]=2}},
    [1255119]={product=252441,skill=85,yellow=110,green=122,gray=135,teaching=252788,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[2458]=3}},
    [1255120]={product=252440,skill=85,yellow=110,green=122,gray=135,teaching=252787,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[6470]=3}},
    [1255121]={product=252439,skill=85,yellow=110,green=122,gray=135,teaching=252786,ingredients={[2318]=14,[4231]=4,[249427]=3,[2321]=1,[1210]=3}},
    [1255123]={product=252437,skill=80,yellow=95,green=102,gray=110,teaching=252784,ingredients={[2313]=1,[10940]=2,[2454]=2}},
    [1255124]={product=252436,skill=80,yellow=95,green=102,gray=110,teaching=252783,ingredients={[2313]=1,[10940]=2,[2455]=2}},
    [1255125]={product=252499,skill=75,yellow=100,green=112,gray=125,teaching=252782,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[5498]=2}},
    [1255126]={product=252498,skill=75,yellow=100,green=112,gray=125,teaching=252781,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[249409]=1}},
    [1255127]={product=252497,skill=75,yellow=100,green=112,gray=125,teaching=252780,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[249410]=1}},
    [1255128]={product=252496,skill=75,yellow=100,green=112,gray=125,teaching=252779,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[2458]=2}},
    [1255129]={product=252495,skill=75,yellow=100,green=112,gray=125,teaching=252778,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[6470]=2}},
    [1255130]={product=252494,skill=75,yellow=100,green=112,gray=125,teaching=252777,ingredients={[2318]=12,[4231]=3,[249427]=2,[2321]=1,[1210]=2}},
    [1255131]={product=252493,skill=75,yellow=80,green=80,gray=80,teaching=252776,ingredients={[2318]=16,[4231]=2,[5498]=1}},
    [1255132]={product=252492,skill=75,yellow=80,green=80,gray=80,teaching=252775,ingredients={[2318]=16,[4231]=2,[249409]=1}},
    [1255133]={product=252435,skill=75,yellow=80,green=80,gray=80,teaching=252774,ingredients={[2318]=16,[4231]=2,[249410]=1}},
    [1255134]={product=252434,skill=75,yellow=80,green=80,gray=80,teaching=252773,ingredients={[2318]=16,[4231]=2,[2458]=1}},
    [1255135]={product=252491,skill=75,yellow=80,green=80,gray=80,teaching=252772,ingredients={[2318]=16,[4231]=2,[6470]=1}},
    [1255136]={product=252490,skill=75,yellow=80,green=80,gray=80,teaching=252771,ingredients={[2318]=16,[4231]=2,[1210]=1}},
    [1255137]={product=252433,skill=60,yellow=90,green=105,gray=120,teaching=252770,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[5498]=1}},
    [1255138]={product=252432,skill=60,yellow=90,green=105,gray=120,teaching=252769,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[249409]=1}},
    [1255139]={product=252431,skill=60,yellow=90,green=105,gray=120,teaching=252768,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[249410]=1}},
    [1255140]={product=252430,skill=60,yellow=90,green=105,gray=120,teaching=252767,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[2458]=1}},
    [1255141]={product=252429,skill=60,yellow=90,green=105,gray=120,teaching=252766,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[6470]=1}},
    [1255142]={product=252428,skill=60,yellow=90,green=105,gray=120,teaching=252765,ingredients={[2318]=10,[4231]=2,[249427]=2,[2320]=1,[1210]=1}},
    [1255143]={product=252427,skill=35,yellow=40,green=40,gray=40,teaching=252764,trainer=true,ingredients={[2318]=12,[4231]=2,[5498]=1}},
    [1255144]={product=252426,skill=35,yellow=40,green=40,gray=40,teaching=252763,trainer=true,ingredients={[2318]=12,[4231]=2,[5784]=4}},
    [1255145]={product=252425,skill=35,yellow=40,green=40,gray=40,teaching=252762,trainer=true,ingredients={[2318]=24,[4231]=2,[4340]=1}},
    [1255146]={product=252424,skill=35,yellow=40,green=40,gray=40,teaching=252761,trainer=true,ingredients={[2318]=12,[4231]=2,[7286]=2}},
    [1257013]={product=253664,skill=5,yellow=30,green=47,gray=65,teaching=253665,ingredients={[2996]=6,[2320]=6}},
    [1257017]={product=253667,skill=70,yellow=75,green=92,gray=110,teaching=253668,ingredients={[2997]=3,[2321]=1,[249409]=1}},
    [1257368]={product=253885,skill=50,yellow=55,green=55,gray=55,teaching=253886,trainer=true,ingredients={[2996]=8,[2321]=2,[2455]=2}},
    [1257369]={product=253887,skill=50,yellow=55,green=55,gray=55,teaching=253888,trainer=true,ingredients={[2996]=8,[2321]=2,[118]=2}},
    [1257370]={product=253889,skill=60,yellow=85,green=102,gray=120,teaching=253890,ingredients={[2997]=8,[2321]=2,[249409]=2,[249427]=1}},
    [1257371]={product=253891,skill=60,yellow=85,green=102,gray=120,teaching=253892,ingredients={[2997]=8,[2321]=2,[249409]=2,[3182]=1}},
    [1257372]={product=253893,skill=60,yellow=85,green=102,gray=120,teaching=253894,ingredients={[2997]=8,[2321]=2,[249409]=2,[6371]=1}},
    [1257373]={product=253895,skill=60,yellow=85,green=102,gray=120,teaching=253896,ingredients={[2997]=8,[2321]=2,[249409]=2,[1210]=1}},
    [1257374]={product=253897,skill=60,yellow=85,green=102,gray=120,teaching=253898,ingredients={[2997]=8,[2321]=2,[249409]=2,[5498]=1}},
    [1257375]={product=253899,skill=60,yellow=85,green=102,gray=120,teaching=253900,ingredients={[2997]=8,[2321]=2,[249409]=2,[249391]=1}},
    [1257376]={product=253901,skill=75,yellow=80,green=80,gray=80,teaching=253902,ingredients={[2997]=8,[2321]=4,[249409]=1,[249427]=2}},
    [1257377]={product=253903,skill=75,yellow=80,green=80,gray=80,teaching=253904,ingredients={[2997]=8,[2321]=4,[249409]=1,[3182]=2}},
    [1257378]={product=253905,skill=75,yellow=80,green=80,gray=80,teaching=253906,ingredients={[2997]=8,[2321]=4,[249409]=1,[6371]=2}},
    [1257379]={product=253907,skill=75,yellow=80,green=80,gray=80,teaching=253908,ingredients={[2997]=8,[2321]=4,[249409]=1,[1210]=2}},
    [1257380]={product=253909,skill=75,yellow=80,green=80,gray=80,teaching=253910,ingredients={[2997]=8,[2321]=4,[249409]=1,[5498]=2}},
    [1257381]={product=253911,skill=75,yellow=80,green=80,gray=80,teaching=253912,ingredients={[2997]=8,[2321]=4,[249409]=1,[249391]=2}},
    [1257382]={product=253913,skill=75,yellow=100,green=117,gray=135,teaching=253914,ingredients={[2997]=6,[2321]=4,[249409]=2,[249427]=2}},
    [1257383]={product=253915,skill=75,yellow=100,green=117,gray=135,teaching=253916,ingredients={[2997]=6,[2321]=4,[249409]=2,[3182]=2}},
    [1257384]={product=253917,skill=75,yellow=100,green=117,gray=135,teaching=253918,ingredients={[2997]=6,[2321]=4,[249409]=2,[6371]=2}},
    [1257385]={product=253919,skill=75,yellow=100,green=117,gray=135,teaching=253920,ingredients={[2997]=6,[2321]=4,[249409]=2,[1210]=2}},
    [1257386]={product=253921,skill=75,yellow=100,green=117,gray=135,teaching=253922,ingredients={[2997]=6,[2321]=4,[249409]=2,[5498]=2}},
    [1257387]={product=253923,skill=75,yellow=100,green=117,gray=135,teaching=253924,ingredients={[2997]=6,[2321]=4,[249409]=2,[249391]=2}},
    [1257388]={product=253925,skill=85,yellow=110,green=127,gray=145,teaching=253926,ingredients={[4305]=4,[2321]=4,[249409]=2,[249427]=3}},
    [1257389]={product=253927,skill=85,yellow=110,green=127,gray=145,teaching=253928,ingredients={[4305]=4,[2321]=4,[249409]=2,[3182]=3}},
    [1257390]={product=253929,skill=85,yellow=110,green=127,gray=145,teaching=253930,ingredients={[4305]=4,[2321]=4,[249409]=2,[6371]=3}},
    [1257391]={product=253931,skill=85,yellow=110,green=127,gray=145,teaching=253932,ingredients={[4305]=4,[2321]=4,[249409]=2,[1210]=3}},
    [1257392]={product=253933,skill=85,yellow=110,green=127,gray=145,teaching=253934,ingredients={[4305]=4,[2321]=4,[249409]=2,[5498]=3}},
    [1257393]={product=253935,skill=85,yellow=110,green=127,gray=145,teaching=253936,ingredients={[4305]=4,[2321]=4,[249409]=2,[249391]=3}},
    [1257394]={product=253937,skill=100,yellow=105,green=105,gray=105,teaching=253938,ingredients={[4305]=8,[2321]=4,[249409]=1,[249427]=4}},
    [1257395]={product=253939,skill=100,yellow=105,green=105,gray=105,teaching=253940,ingredients={[4305]=8,[2321]=4,[249409]=1,[3182]=4}},
    [1257396]={product=253941,skill=100,yellow=105,green=105,gray=105,teaching=253942,ingredients={[4305]=8,[2321]=4,[249409]=1,[6371]=4}},
    [1257397]={product=253943,skill=100,yellow=105,green=105,gray=105,teaching=253944,ingredients={[4305]=8,[2321]=4,[249409]=1,[1210]=4}},
    [1257398]={product=253945,skill=100,yellow=105,green=105,gray=105,teaching=253946,ingredients={[4305]=8,[2321]=4,[249409]=1,[5498]=4}},
    [1257399]={product=253947,skill=100,yellow=105,green=105,gray=105,teaching=253948,ingredients={[4305]=8,[2321]=4,[249409]=1,[249391]=4}},
    [1257400]={product=253949,skill=100,yellow=125,green=142,gray=160,teaching=253950,ingredients={[4305]=6,[4291]=2,[249409]=2,[249427]=4,[2842]=1}},
    [1257401]={product=253951,skill=100,yellow=125,green=142,gray=160,teaching=253952,ingredients={[4305]=6,[4291]=2,[249409]=2,[3182]=4,[2842]=1}},
    [1257402]={product=253953,skill=100,yellow=125,green=142,gray=160,teaching=253954,ingredients={[4305]=6,[4291]=2,[249409]=2,[6371]=4,[2842]=1}},
    [1257403]={product=253955,skill=100,yellow=125,green=142,gray=160,teaching=253956,ingredients={[4305]=6,[4291]=2,[249409]=2,[1210]=4,[2842]=1}},
    [1257404]={product=253957,skill=100,yellow=125,green=142,gray=160,teaching=253958,ingredients={[4305]=6,[4291]=2,[249409]=2,[5498]=4,[2842]=1}},
    [1257405]={product=253959,skill=100,yellow=125,green=142,gray=160,teaching=253960,ingredients={[4305]=6,[4291]=2,[249409]=2,[249391]=4,[2842]=1}},
    [1257406]={product=253961,skill=110,yellow=130,green=145,gray=160,teaching=253962,ingredients={[4305]=6,[4291]=2,[249409]=4,[249427]=6,[2842]=2}},
    [1257407]={product=253963,skill=110,yellow=130,green=145,gray=160,teaching=253964,ingredients={[4305]=6,[4291]=2,[249409]=4,[3182]=6,[2842]=2}},
    [1257408]={product=253965,skill=110,yellow=130,green=145,gray=160,teaching=253966,ingredients={[4305]=6,[4291]=2,[249409]=4,[6371]=6,[2842]=2}},
    [1257409]={product=253967,skill=110,yellow=130,green=145,gray=160,teaching=253968,ingredients={[4305]=6,[4291]=2,[249409]=4,[1210]=6,[2842]=2}},
    [1257410]={product=253969,skill=110,yellow=130,green=145,gray=160,teaching=253970,ingredients={[4305]=6,[4291]=2,[249409]=4,[5498]=6,[2842]=2}},
    [1257411]={product=253971,skill=110,yellow=130,green=145,gray=160,teaching=253972,ingredients={[4305]=6,[4291]=2,[249409]=4,[249391]=6,[2842]=2}},
    [1257412]={product=253973,skill=125,yellow=135,green=137,gray=140,teaching=253974,ingredients={[4305]=3,[4234]=2,[2321]=3,[249409]=3}},
    [1257413]={product=253975,skill=125,yellow=130,green=130,gray=130,teaching=253976,ingredients={[4305]=8,[2321]=4,[249409]=1,[249427]=6}},
    [1257414]={product=253977,skill=125,yellow=130,green=130,gray=130,teaching=253978,ingredients={[4305]=8,[2321]=4,[249409]=1,[3182]=6}},
    [1257415]={product=253979,skill=125,yellow=130,green=130,gray=130,teaching=253980,ingredients={[4305]=8,[2321]=4,[249409]=1,[6371]=6}},
    [1257416]={product=253981,skill=125,yellow=130,green=130,gray=130,teaching=253982,ingredients={[4305]=8,[2321]=4,[249409]=1,[1210]=6}},
    [1257417]={product=253983,skill=125,yellow=130,green=130,gray=130,teaching=253984,ingredients={[4305]=8,[2321]=4,[249409]=1,[5498]=6}},
    [1257418]={product=253985,skill=125,yellow=130,green=130,gray=130,teaching=253986,ingredients={[4305]=8,[2321]=4,[249409]=1,[249391]=6}},
    [1257419]={product=253987,skill=125,yellow=145,green=160,gray=175,teaching=253988,ingredients={[4305]=8,[2321]=3,[249409]=4,[249427]=8,[2842]=2}},
    [1257420]={product=253989,skill=125,yellow=145,green=160,gray=175,teaching=253990,ingredients={[4305]=8,[2321]=3,[249409]=4,[3182]=8,[2842]=2}},
    [1257421]={product=253991,skill=125,yellow=145,green=160,gray=175,teaching=253992,ingredients={[4305]=8,[2321]=3,[249409]=4,[6371]=8,[2842]=2}},
    [1257422]={product=253993,skill=125,yellow=145,green=160,gray=175,teaching=253994,ingredients={[4305]=8,[2321]=3,[249409]=4,[1210]=8,[2842]=2}},
    [1257423]={product=253995,skill=125,yellow=145,green=160,gray=175,teaching=253996,ingredients={[4305]=8,[2321]=3,[249409]=4,[5498]=8,[2842]=2}},
    [1257424]={product=253997,skill=125,yellow=145,green=160,gray=175,teaching=253998,ingredients={[4305]=8,[2321]=3,[249409]=4,[249391]=8,[2842]=2}},
    [1257425]={product=253999,skill=140,yellow=160,green=175,gray=190,teaching=254000,ingredients={[4305]=4,[7067]=1,[2321]=2}},
    [1257426]={product=254001,skill=140,yellow=145,green=145,gray=145,teaching=254002,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=1,[249409]=1,[3577]=1}},
    [1257427]={product=254003,skill=140,yellow=145,green=145,gray=145,teaching=254004,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=1,[249409]=1,[7079]=1}},
    [1257428]={product=254005,skill=140,yellow=145,green=145,gray=145,teaching=254006,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=2,[249409]=1,[7077]=2}},
    [1257429]={product=254007,skill=140,yellow=145,green=145,gray=145,teaching=254008,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=1,[249409]=1,[7971]=2}},
    [1257430]={product=254009,skill=140,yellow=145,green=145,gray=145,teaching=254010,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=1,[249409]=1,[13926]=1}},
    [1257431]={product=254011,skill=140,yellow=145,green=145,gray=145,teaching=254012,trainer=true,ingredients={[4339]=8,[8343]=4,[249430]=1,[249409]=1,[11178]=1}},
    [1257432]={product=254013,skill=145,yellow=165,green=180,gray=195,teaching=254014,ingredients={[4305]=4,[7067]=1,[2321]=2,[4234]=2}},
    [1257433]={product=254015,skill=150,yellow=170,green=185,gray=200,teaching=254016,ingredients={[4305]=4,[7067]=2,[2321]=2}},
    [1257434]={product=254017,skill=160,yellow=180,green=195,gray=210,teaching=254018,ingredients={[4305]=5,[7067]=2,[4291]=2}},
    [1257435]={product=254019,skill=165,yellow=185,green=200,gray=215,teaching=254020,ingredients={[4305]=4,[7067]=1,[4291]=1}},
    [1257436]={product=254021,skill=165,yellow=185,green=200,gray=215,teaching=254022,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[3577]=4}},
    [1257437]={product=254023,skill=165,yellow=185,green=200,gray=215,teaching=254024,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[7079]=2}},
    [1257438]={product=254025,skill=165,yellow=185,green=200,gray=215,teaching=254026,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[7077]=2}},
    [1257439]={product=254027,skill=165,yellow=185,green=200,gray=215,teaching=254028,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[7971]=2}},
    [1257440]={product=254029,skill=165,yellow=185,green=200,gray=215,teaching=254030,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[13926]=1}},
    [1257441]={product=254031,skill=165,yellow=185,green=200,gray=215,teaching=254032,ingredients={[4339]=6,[8343]=4,[249430]=2,[249409]=1,[11178]=2}},
    [1257442]={product=254033,skill=170,yellow=185,green=200,gray=215,teaching=254034,ingredients={[4305]=6,[7067]=2,[4291]=3}},
    [1257443]={product=254035,skill=190,yellow=205,green=210,gray=215,teaching=254036,ingredients={[4339]=2,[8343]=2,[249430]=1,[249409]=1}},
    [1257444]={product=254037,skill=190,yellow=195,green=195,gray=195,teaching=254038,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[3577]=6}},
    [1257445]={product=254039,skill=190,yellow=195,green=195,gray=195,teaching=254040,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[7079]=6}},
    [1257446]={product=254041,skill=190,yellow=195,green=195,gray=195,teaching=254042,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[7077]=6}},
    [1257447]={product=254043,skill=190,yellow=195,green=195,gray=195,teaching=254044,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[7971]=6}},
    [1257448]={product=254045,skill=190,yellow=195,green=195,gray=195,teaching=254046,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[13926]=1}},
    [1257449]={product=254047,skill=190,yellow=195,green=195,gray=195,teaching=254048,ingredients={[4339]=8,[8343]=4,[249430]=3,[249409]=2,[11178]=2}},
    [1257450]={product=254049,skill=195,yellow=210,green=225,gray=240,teaching=254050,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[3577]=4}},
    [1257451]={product=254051,skill=195,yellow=210,green=225,gray=240,teaching=254052,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[7079]=4}},
    [1257452]={product=254053,skill=195,yellow=210,green=225,gray=240,teaching=254054,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[7077]=4}},
    [1257453]={product=254055,skill=195,yellow=210,green=225,gray=240,teaching=254056,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[7971]=4}},
    [1257454]={product=254057,skill=195,yellow=210,green=225,gray=240,teaching=254058,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[13926]=1}},
    [1257455]={product=254059,skill=195,yellow=210,green=225,gray=240,teaching=254060,ingredients={[4339]=8,[8343]=3,[249430]=2,[249409]=2,[11178]=2}},
    [1257456]={product=254061,skill=205,yellow=220,green=235,gray=250,teaching=254062,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[3577]=6}},
    [1257457]={product=254063,skill=205,yellow=220,green=235,gray=250,teaching=254064,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[7079]=6}},
    [1257458]={product=254065,skill=205,yellow=220,green=235,gray=250,teaching=254066,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[7077]=6}},
    [1257459]={product=254067,skill=205,yellow=220,green=235,gray=250,teaching=254068,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[7971]=6}},
    [1257460]={product=254069,skill=205,yellow=220,green=235,gray=250,teaching=254070,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[13926]=1}},
    [1257461]={product=254071,skill=205,yellow=220,green=235,gray=250,teaching=254072,ingredients={[4339]=10,[8343]=3,[249430]=4,[249409]=2,[11178]=2}},
    [1257462]={product=254073,skill=215,yellow=230,green=245,gray=260,teaching=254074,ingredients={[14048]=4,[9210]=1,[14227]=1,[14341]=1}},
    [1257463]={product=254075,skill=215,yellow=230,green=245,gray=260,teaching=254076,ingredients={[14048]=6,[7076]=1,[14341]=1}},
    [1257464]={product=254077,skill=215,yellow=230,green=245,gray=260,teaching=254078,ingredients={[14048]=4,[7076]=2,[14341]=1}},
    [1257465]={product=254079,skill=215,yellow=230,green=245,gray=260,teaching=254080,ingredients={[14048]=4,[8170]=2,[14341]=1,[249431]=1}},
    [1257466]={product=254081,skill=215,yellow=230,green=245,gray=260,teaching=254082,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[3577]=6}},
    [1257467]={product=254083,skill=215,yellow=230,green=245,gray=260,teaching=254084,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[7079]=6}},
    [1257468]={product=254085,skill=215,yellow=230,green=245,gray=260,teaching=254086,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[7077]=6}},
    [1257469]={product=254087,skill=215,yellow=230,green=245,gray=260,teaching=254088,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[7971]=6}},
    [1257470]={product=254089,skill=215,yellow=230,green=245,gray=260,teaching=254090,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[13926]=2}},
    [1257471]={product=254091,skill=215,yellow=230,green=245,gray=260,teaching=254092,ingredients={[14048]=4,[8343]=4,[249430]=4,[249409]=4,[11178]=2}},
    [1257472]={product=254093,skill=225,yellow=240,green=255,gray=270,teaching=254094,ingredients={[14048]=4,[7076]=2,[8170]=2,[14341]=1}},
    [1257473]={product=254095,skill=235,yellow=240,green=240,gray=240,teaching=254096,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[3577]=2}},
    [1257474]={product=254097,skill=235,yellow=240,green=240,gray=240,teaching=254098,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[7079]=2}},
    [1257475]={product=254099,skill=235,yellow=240,green=240,gray=240,teaching=254100,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[7077]=4}},
    [1257476]={product=254101,skill=235,yellow=240,green=240,gray=240,teaching=254102,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[7971]=4}},
    [1257477]={product=254103,skill=235,yellow=240,green=240,gray=240,teaching=254104,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[13926]=1}},
    [1257478]={product=254105,skill=235,yellow=240,green=240,gray=240,teaching=254106,ingredients={[14048]=8,[8343]=4,[249430]=2,[249409]=2,[11178]=1}},
    [1257479]={product=254107,skill=235,yellow=250,green=265,gray=280,teaching=254108,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[3577]=6,[249427]=4}},
    [1257480]={product=254109,skill=235,yellow=250,green=265,gray=280,teaching=254110,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[7079]=6,[249427]=4}},
    [1257481]={product=254111,skill=235,yellow=250,green=265,gray=280,teaching=254112,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[7077]=6,[249427]=4}},
    [1257482]={product=254113,skill=235,yellow=250,green=265,gray=280,teaching=254114,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[7971]=6,[249427]=4}},
    [1257483]={product=254115,skill=235,yellow=250,green=265,gray=280,teaching=254116,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[13926]=2,[249427]=4}},
    [1257484]={product=254117,skill=235,yellow=250,green=265,gray=280,teaching=254118,ingredients={[14048]=6,[8343]=4,[249430]=6,[249409]=4,[11178]=2,[249427]=4}},
    [1257485]={product=254119,skill=240,yellow=255,green=270,gray=285,teaching=254120,ingredients={[14048]=6,[7076]=1,[14341]=1}},
    [1257486]={product=254121,skill=250,yellow=265,green=280,gray=295,teaching=254122,ingredients={[14048]=8,[7076]=1,[14341]=1}},
    [1257487]={product=254123,skill=250,yellow=265,green=280,gray=295,teaching=254124,ingredients={[14048]=5,[14227]=1,[14341]=1}},
    [1257488]={product=254125,skill=245,yellow=260,green=275,gray=290,teaching=254126,ingredients={[14048]=6,[7076]=2,[14341]=1}},
    [1257489]={product=254127,skill=250,yellow=265,green=280,gray=295,teaching=254128,ingredients={[14048]=5,[9210]=3,[14227]=1,[14341]=1}},
    [1257490]={product=254129,skill=255,yellow=265,green=280,gray=295,teaching=254130,ingredients={[14048]=4,[9210]=2,[14227]=1,[8170]=2,[14341]=1}},
    [1257491]={product=254131,skill=255,yellow=270,green=285,gray=300,teaching=254132,ingredients={[14048]=5,[7076]=1,[14341]=1}},
    [1257492]={product=254133,skill=255,yellow=270,green=285,gray=300,teaching=254134,ingredients={[14048]=4,[14342]=1,[14341]=1,[249431]=10,[249430]=1,[249409]=1}},
    [1257493]={product=254135,skill=260,teaching=254136,ingredients={[14048]=6,[9210]=3,[14227]=2,[14341]=1}},
    [1257494]={product=254137,skill=260,teaching=254138,ingredients={[14048]=6,[7076]=3,[14341]=1}},
    [1257495]={product=254139,skill=300,teaching=254140,ingredients={[14048]=8,[14342]=4,[14344]=2,[249427]=5,[14341]=2,[249428]=5,[249429]=5}},
    [1259341]={product=255715,skill=215,yellow=230,green=260,gray=290,teaching=255728,ingredients={[255645]=1}},
    [1259342]={product=255716,yellow=90,green=125,gray=160,trainer=true,ingredients={[3174]=1,[2678]=1,[2723]=1}},
    [1259343]={product=255717,skill=140,yellow=160,green=190,gray=220,teaching=255724,ingredients={[1468]=1,[3713]=1,[2686]=1}},
    [1259344]={product=255718,skill=210,yellow=225,green=255,gray=285,teaching=255727,ingredients={[7070]=1,[2692]=1,[2596]=1}},
    [1259345]={product=255719,skill=280,teaching=255731,ingredients={[7080]=1,[2692]=1,[2594]=1}},
    [1259347]={product=255720,yellow=120,green=155,gray=190,trainer=true,ingredients={[2592]=2,[2321]=2}},
    [1259348]={product=255721,skill=200,yellow=220,green=250,gray=280,teaching=255726,ingredients={[4304]=2,[4291]=2}},
    [1259349]={product=255722,skill=265,teaching=255730,ingredients={[8170]=2,[14047]=2,[8343]=2}},
    [1262975]={product=279948,skill=140,yellow=140,green=140,gray=140,teaching=273097,ingredients={[2838]=2,[2772]=1,[2842]=1}},
    [1262978]={product=279957,skill=140,yellow=145,green=145,gray=145,teaching=273102,ingredients={[12037]=2,[12204]=1,[3713]=1}},
    [1262980]={product=279964,skill=140,yellow=140,green=140,gray=140,teaching=273106,ingredients={[4470]=2,[8836]=1,[8831]=1}},
    [1262982]={product=279938,skill=300,yellow=300,green=300,gray=300,teaching=273109,ingredients={[4470]=2,[4234]=4,[3575]=1}},
    [1262985]={product=279969,skill=140,yellow=140,green=140,gray=140,teaching=273098,ingredients={[2319]=3,[5784]=2,[2321]=1}},
    [1262990]={product=279965,skill=140,yellow=140,green=140,gray=140,teaching=273141,ingredients={[4470]=2,[8925]=1,[8365]=2}},
    [1262996]={product=279940,skill=140,yellow=140,green=140,gray=140,teaching=273105,ingredients={[6452]=1,[8544]=2,[4470]=2}},
    [1262998]={product=279966,skill=300,yellow=300,green=300,gray=300,teaching=273119,ingredients={[4470]=5,[14048]=2,[273295]=1}},
    [1263001]={product=279951,skill=300,yellow=300,green=300,gray=300,teaching=273118,ingredients={[4470]=2,[6453]=2,[14530]=5}},
    [1263005]={product=279970,skill=140,yellow=140,green=140,gray=140,teaching=273085,ingredients={[3372]=1,[3356]=1,[2452]=1}},
    [1263031]={product=279941,skill=125,yellow=125,green=125,gray=125,teaching=273096,ingredients={[2319]=5,[2321]=3,[4470]=2}},
    [1263032]={product=279943,skill=140,yellow=140,green=140,gray=140,teaching=273099,ingredients={[4470]=2,[4305]=5,[2321]=3}},
    [1263034]={product=279949,skill=140,yellow=140,green=140,gray=140,teaching=273092,tools="Arclight Spanner",ingredients={[4375]=2,[4371]=1,[4234]=1}},
    [1263041]={product=279988,skill=140,yellow=140,green=140,gray=140,teaching=273086,ingredients={[2841]=5,[3478]=2,[2319]=2}},
    [1263056]={product=279985,skill=140,yellow=140,green=140,gray=140,teaching=273103,tools="Runed Golden Rod",ingredients={[11137]=2,[11174]=1}},
    [1263067]={product=279982,skill=300,yellow=300,green=300,gray=300,teaching=273115,ingredients={[10284]=10,[159]=5,[3713]=4}},
    [1263070]={product=279947,skill=300,yellow=300,green=300,gray=300,teaching=273120,ingredients={[13465]=4,[8925]=1,[14047]=2}},
    [1263071]={product=279952,skill=300,yellow=300,green=300,gray=300,teaching=273122,ingredients={[12359]=5,[12365]=2,[6037]=1}},
    [1263073]={product=279955,skill=300,yellow=300,green=300,gray=300,teaching=273113,ingredients={[273127]=1,[12359]=5,[8170]=2}},
    [1263078]={product=279990,skill=300,yellow=300,green=300,gray=300,teaching=273112,ingredients={[273125]=1,[8925]=1,[13463]=2}},
    [1263079]={product=279945,skill=300,yellow=300,green=300,gray=300,teaching=273121,ingredients={[273130]=1,[8170]=5,[14341]=1}},
    [1263080]={product=279959,skill=300,yellow=300,green=300,gray=300,teaching=273124,ingredients={[273131]=1,[14048]=4,[4470]=4}},
    [1263082]={product=279987,skill=300,yellow=300,green=300,gray=300,teaching=273116,ingredients={[273128]=1,[14344]=2,[16203]=4}},
    [1263083]={product=279989,skill=300,yellow=300,green=300,gray=300,teaching=273117,tools="Arclight Spanner",ingredients={[273129]=1,[15994]=2}},
    [1263425]={product=279973,yellow=20,green=20,gray=20,ingredients={[2996]=1,[2320]=1}},
    [1266893]={product=260784,skill=25,yellow=25,green=27,gray=30,teaching=264201,ingredients={[2589]=1,[249409]=1}},
    [1266905]={product=260792,skill=25,yellow=25,green=30,gray=35,teaching=264202,ingredients={[4357]=2,[2589]=1}},
    [1266906]={product=260793,skill=55,yellow=55,green=60,gray=65,teaching=264203,tools="Blacksmith Hammer",ingredients={[2840]=1,[4359]=1,[4357]=2,[2589]=1,[260784]=2}},
    [1266907]={product=260794,skill=100,yellow=100,green=102,gray=105,teaching=264204,ingredients={[2592]=1,[249410]=1}},
    [1266908]={product=260795,skill=130,yellow=130,green=155,gray=180,teaching=264205,tools="Blacksmith Hammer",ingredients={[2840]=3,[4364]=4,[4404]=1,[260794]=1}},
    [1266909]={product=260796,skill=145,yellow=145,green=147,gray=150,teaching=264206,ingredients={[4234]=1,[249430]=1}},
    [1266910]={product=260797,skill=145,yellow=145,green=170,gray=195,teaching=264207,tools="Blacksmith Hammer",ingredients={[4364]=4,[2841]=2,[4404]=1,[2592]=1,[260796]=1}},
    [1266911]={product=260798,skill=150,yellow=150,green=160,gray=170,teaching=264208,ingredients={[4377]=2,[2592]=1,[260796]=1}},
    [1266912]={product=260799,skill=175,yellow=175,green=177,gray=180,teaching=264209,tools="Blacksmith Hammer",ingredients={[2841]=2,[249432]=1}},
    [1266913]={product=260800,skill=175,yellow=200,green=212,gray=225,teaching=264210,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4382]=1,[4375]=1,[4377]=2,[2592]=2,[260799]=1}},
    [1266914]={product=260801,skill=190,yellow=190,green=192,gray=195,teaching=264211,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4404]=1,[249428]=1}},
    [1266915]={product=260802,skill=190,yellow=210,green=220,gray=230,teaching=264212,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4371]=4,[4387]=1,[4377]=4,[2319]=4,[260801]=1}},
    [1266916]={product=260803,skill=200,yellow=200,green=220,gray=240,teaching=264213,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3575]=1,[4377]=1,[4306]=1,[260801]=1}},
    [1266917]={product=260804,skill=215,yellow=215,green=217,gray=220,teaching=264214,tools="Blacksmith Hammer",ingredients={[10561]=1,[4234]=1}},
    [1266918]={product=260805,skill=215,yellow=215,green=230,gray=245,teaching=264215,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3575]=3,[4377]=3,[4404]=1,[260804]=1}},
    [1266919]={product=260806,skill=225,yellow=245,green=255,gray=265,teaching=264216,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4397]=1,[260804]=1}},
    [1266920]={product=260807,skill=225,yellow=230,green=232,gray=235,teaching=264217,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[4234]=10,[10559]=10,[11175]=2,[10558]=1}},
    [1266921]={product=260808,skill=240,yellow=240,green=242,gray=245,teaching=264218,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[6037]=1,[249431]=1}},
    [1266922]={product=260809,skill=240,yellow=240,green=260,gray=280,teaching=264219,ingredients={[10561]=1,[10560]=1,[10505]=1,[260808]=1}},
    [1266923]={product=260810,skill=250,yellow=270,green=280,gray=290,teaching=264220,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[10518]=1,[260804]=1}},
    [1266924]={product=260811,skill=250,yellow=250,green=252,gray=255,teaching=264221,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[10561]=1,[10558]=1,[15994]=2}},
    [1266925]={product=260812,skill=275,yellow=275,green=277,gray=280,teaching=264222,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[12359]=5,[16203]=5}},
    [1266926]={product=260813,skill=275,yellow=275,green=277,gray=280,teaching=264223,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[12359]=1,[249726]=1}},
    [1266927]={product=260814,skill=275,yellow=275,green=285,gray=295,teaching=264224,tools="Blacksmith Hammer",ingredients={[15992]=2,[14047]=3,[260813]=1}},
    [1266928]={product=260815,skill=285,yellow=285,green=287,gray=290,teaching=264225,tools="Blacksmith Hammer",ingredients={[12359]=2,[249429]=1}},
    [1266929]={product=260816,skill=285,teaching=264226,tools="Blacksmith Hammer",ingredients={[15994]=1,[12359]=3,[15992]=3,[14047]=3,[260815]=1}},
    [1266930]={product=260817,skill=300,teaching=264227,tools="Blacksmith Hammer",ingredients={[15994]=2,[11371]=1,[15992]=3,[14047]=3,[260815]=1}},
    [1266931]={product=260818,skill=300,teaching=264228,tools="Blacksmith Hammer",ingredients={[16006]=1,[12359]=3,[14047]=1,[260815]=1}},
    [1266932]={product=260819,skill=300,teaching=264229,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[18986]=1,[260815]=1}},
    [1266933]={product=260820,skill=300,teaching=264230,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[18984]=1,[260813]=2}},
    [1266934]={product=260821,skill=300,teaching=264231,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[260823]=1,[260815]=1,[260813]=1}},
    [1266935]={product=260822,skill=300,teaching=264232,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[249410]=2,[249426]=1,[249431]=1,[12359]=2,[3860]=1,[248822]=1}},
    [1266936]={product=260823,skill=300,teaching=264233,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[3860]=10,[18631]=1,[7075]=4,[7082]=4,[251290]=2}},
    [1266937]={product=260824,skill=300,teaching=264234,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[16204]=10,[14344]=2,[249726]=2,[251290]=2}},
    [1266938]={product=260825,skill=300,teaching=264235,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[249431]=2,[249726]=2,[249429]=8,[12359]=6}},
    [1266939]={product=260826,skill=300,teaching=264236,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[7076]=2,[7078]=2,[7082]=2,[7080]=2,[248822]=2}},
    [1266940]={product=260827,skill=300,teaching=264237,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[15994]=2,[16204]=2,[15992]=2}},
    [1266941]={product=260828,skill=300,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238787]=1,[260813]=2}},
    [1266942]={product=260829,skill=300,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238788]=1,[260815]=1}},
    [1266943]={product=260830,skill=300,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[238786]=1,[260813]=2}},
    [1270633]={product=263509,skill=25,yellow=30,green=37,gray=45,teaching=263511,ingredients={[6889]=1,[2678]=1}},
    [1270635]={product=263512,skill=35,yellow=40,green=47,gray=55,teaching=263513,ingredients={[2675]=1,[2678]=1}},
    [1283400]={product=279961,skill=90,yellow=95,green=95,gray=95,teaching=273087,tools="Flint and Tinder",ingredients={[11291]=1}},
    [1286792]={product=269900,skill=190,yellow=190,green=197,gray=205,teaching=269901,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4387]=6,[4389]=2,[10558]=4,[4234]=30}},
    [1286796]={product=269902,skill=140,yellow=150,green=155,gray=160,teaching=269903,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4387]=3,[4382]=2,[4389]=1,[10558]=1,[4234]=4}},
    [1291341]={product=279974,skill=200,yellow=205,green=205,gray=205,teaching=273101,tools="Flint and Tinder",ingredients={[272941]=1}},
    [1292920]={product=273884,skill=300,teaching=273952,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292921]={product=273885,skill=300,teaching=273953,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292923]={product=273886,skill=300,teaching=273954,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292924]={product=273887,skill=300,teaching=273955,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292925]={product=273888,skill=300,teaching=273956,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292926]={product=273889,skill=300,teaching=273957,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292927]={product=273890,skill=300,teaching=273958,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292928]={product=273891,skill=300,teaching=273959,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292929]={product=273892,skill=300,teaching=273960,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292930]={product=273893,skill=300,teaching=273961,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292931]={product=273894,skill=300,teaching=273962,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292932]={product=273895,skill=300,teaching=273963,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292933]={product=273896,skill=300,teaching=273964,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292934]={product=273897,skill=300,teaching=273965,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292935]={product=273898,skill=300,teaching=273966,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292936]={product=273899,skill=300,teaching=273967,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292937]={product=273900,skill=300,teaching=273968,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292938]={product=273901,skill=300,teaching=273969,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292939]={product=273902,skill=300,teaching=273970,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292940]={product=273903,skill=300,teaching=273971,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292941]={product=273904,skill=300,teaching=273972,ingredients={[274030]=5,[14342]=3,[14048]=22,[14341]=8}},
    [1292942]={product=273905,skill=300,teaching=273973,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292943]={product=273906,skill=300,teaching=273974,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292944]={product=273907,skill=300,teaching=273975,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292945]={product=273908,skill=300,teaching=273976,tools="Blacksmith Hammer",ingredients={[274030]=5,[12360]=4,[251291]=18,[18567]=1}},
    [1292946]={product=273909,skill=300,teaching=273977,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292947]={product=273910,skill=300,teaching=273978,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292948]={product=273911,skill=300,teaching=273979,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292949]={product=273912,skill=300,teaching=273980,tools="Blacksmith Hammer",ingredients={[274030]=5,[12360]=4,[251291]=18,[18567]=1}},
    [1292950]={product=273913,skill=300,teaching=273981,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292951]={product=273914,skill=300,teaching=273982,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292952]={product=273915,skill=300,teaching=273983,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292953]={product=273916,skill=300,teaching=273984,tools="Blacksmith Hammer",ingredients={[274030]=5,[12360]=4,[251291]=18,[18567]=1}},
    [1292954]={product=273917,skill=300,teaching=273985,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292955]={product=273918,skill=300,teaching=273986,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292956]={product=273919,skill=300,teaching=273987,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292957]={product=273920,skill=300,teaching=273988,ingredients={[274030]=5,[14342]=3,[14048]=22,[14341]=8}},
    [1292958]={product=273921,skill=300,teaching=273989,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292959]={product=273922,skill=300,teaching=273990,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292960]={product=273923,skill=300,teaching=273991,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292961]={product=273924,skill=300,teaching=273992,ingredients={[274030]=5,[14342]=3,[14048]=22,[14341]=8}},
    [1292962]={product=273925,skill=300,teaching=273993,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292963]={product=273926,skill=300,teaching=273994,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292964]={product=273927,skill=300,teaching=273995,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292965]={product=273928,skill=300,teaching=273996,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292966]={product=273929,skill=300,teaching=273997,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292967]={product=273930,skill=300,teaching=273998,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292968]={product=273931,skill=300,teaching=273999,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292969]={product=273932,skill=300,teaching=274000,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292970]={product=273933,skill=300,teaching=274001,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292971]={product=273934,skill=300,teaching=274002,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292972]={product=273935,skill=300,teaching=274003,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292973]={product=273936,skill=300,teaching=274004,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1292974]={product=273937,skill=300,teaching=274005,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292975]={product=273938,skill=300,teaching=274006,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292976]={product=273939,skill=300,teaching=274007,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1292977]={product=273940,skill=300,teaching=274008,ingredients={[274030]=5,[14342]=3,[14048]=22,[14341]=8}},
    [1292978]={product=273941,skill=300,teaching=274009,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292979]={product=273942,skill=300,teaching=274010,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292980]={product=273943,skill=300,teaching=274011,ingredients={[274030]=3,[14342]=2,[14048]=16,[14341]=8}},
    [1292981]={product=273944,skill=300,teaching=274012,tools="Blacksmith Hammer",ingredients={[274030]=5,[12360]=4,[251291]=18,[18567]=1}},
    [1292982]={product=273945,skill=300,teaching=274013,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292983]={product=273946,skill=300,teaching=274014,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292984]={product=273947,skill=300,teaching=274015,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292985]={product=273948,skill=300,teaching=274016,tools="Blacksmith Hammer",ingredients={[274030]=5,[12360]=4,[251291]=18,[18567]=1}},
    [1292986]={product=273949,skill=300,teaching=274017,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292987]={product=273950,skill=300,teaching=274018,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1292988]={product=273951,skill=300,teaching=274019,tools="Blacksmith Hammer",ingredients={[274030]=3,[12360]=2,[251291]=12,[18567]=1}},
    [1293088]={product=274048,skill=125,yellow=125,green=135,gray=145,teaching=274049,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[249409]=1,[249391]=1,[3575]=1}},
    [1293559]={product=274273,skill=300,teaching=274277,ingredients={[248822]=1,[248821]=12,[13464]=9,[18256]=1}},
    [1293560]={product=274274,skill=300,teaching=274278,ingredients={[248822]=1,[248821]=18,[13465]=6,[18256]=1}},
    [1293561]={product=274275,skill=300,teaching=274279,ingredients={[248822]=1,[248823]=12,[13463]=9,[18256]=1}},
    [1293562]={product=274276,skill=300,teaching=274280,ingredients={[248822]=1,[248823]=18,[13467]=6,[18256]=1}},
    [1293849]={product=274387,skill=300,teaching=274389,ingredients={[251291]=8,[17056]=5,[7069]=1}},
    [1293850]={product=274388,skill=300,teaching=274390,ingredients={[251291]=8,[12365]=8,[7067]=1}},
    [1294014]={product=267341,skill=275,yellow=280,green=282,gray=285,teaching=274415,ingredients={[249796]=3,[3713]=1}},
    [1294054]={skill=295,yellow=295,green=297,gray=300,teaching=274424,tools="Runed Arcanite Rod",ingredients={[248822]=1,[14343]=2,[16204]=12,[16202]=4}},
    [1294289]={product=274490,skill=165,yellow=170,green=175,gray=180,teaching=274491,ingredients={[4304]=12,[8343]=2}},
    [1295805]={product=274971,skill=200,yellow=220,green=230,gray=240,teaching=274972,ingredients={[730]=2,[12206]=1,[2692]=1}},
    [1295834]={product=274976,skill=185,yellow=200,green=215,gray=230,teaching=274977,ingredients={[769]=2,[2678]=1}},
    [1297120]={product=275604,skill=285,yellow=290,green=292,gray=295,teaching=275580,ingredients={[14048]=4,[14343]=1,[7082]=3,[14341]=6}},
    [1297121]={product=275605,skill=290,yellow=295,green=297,gray=300,teaching=275581,ingredients={[14048]=6,[14343]=1,[7082]=3,[14341]=6}},
    [1297122]={product=275606,skill=295,yellow=295,green=297,gray=300,teaching=275582,ingredients={[14048]=5,[14343]=1,[7082]=3,[14341]=6}},
    [1297123]={product=275607,skill=285,yellow=290,green=292,gray=295,teaching=275583,ingredients={[14048]=4,[14343]=1,[7080]=3,[14341]=6}},
    [1297124]={product=275608,skill=290,yellow=295,green=297,gray=300,teaching=275584,ingredients={[14048]=6,[14343]=1,[7080]=3,[14341]=6}},
    [1297125]={product=275609,skill=295,yellow=295,green=297,gray=300,teaching=275585,ingredients={[14048]=5,[14343]=1,[7080]=3,[14341]=6}},
    [1297126]={product=275610,skill=285,yellow=290,green=292,gray=295,teaching=275586,ingredients={[8170]=12,[12810]=3,[7082]=3,[14341]=6}},
    [1297127]={product=275611,skill=290,yellow=295,green=297,gray=300,teaching=275587,ingredients={[8170]=18,[12810]=3,[7082]=3,[14341]=6}},
    [1297128]={product=275612,skill=295,yellow=295,green=297,gray=300,teaching=275588,ingredients={[8170]=15,[12810]=3,[7082]=3,[14341]=6}},
    [1297129]={product=275613,skill=285,yellow=290,green=292,gray=295,teaching=275589,ingredients={[8170]=12,[12810]=3,[7076]=3,[14341]=6}},
    [1297130]={product=275614,skill=290,yellow=295,green=297,gray=300,teaching=275590,ingredients={[8170]=18,[12810]=3,[7076]=3,[14341]=6}},
    [1297131]={product=275615,skill=295,yellow=295,green=297,gray=300,teaching=275591,ingredients={[8170]=15,[12810]=3,[7076]=3,[14341]=6}},
    [1297132]={product=275616,skill=285,yellow=290,green=292,gray=295,teaching=275592,ingredients={[15408]=5,[12810]=3,[7078]=3,[14341]=6}},
    [1297133]={product=275617,skill=290,yellow=295,green=297,gray=300,teaching=275593,ingredients={[15408]=7,[12810]=3,[7078]=3,[14341]=6}},
    [1297134]={product=275618,skill=295,yellow=295,green=297,gray=300,teaching=275594,ingredients={[15408]=6,[12810]=3,[7078]=3,[14341]=6}},
    [1297135]={product=275619,skill=285,yellow=290,green=292,gray=295,teaching=275595,ingredients={[15408]=5,[12810]=3,[7080]=3,[14341]=6}},
    [1297136]={product=275620,skill=290,yellow=295,green=297,gray=300,teaching=275596,ingredients={[15408]=7,[12810]=3,[7080]=3,[14341]=6}},
    [1297137]={product=275621,skill=295,yellow=295,green=297,gray=300,teaching=275597,ingredients={[15408]=6,[12810]=3,[7080]=3,[14341]=6}},
    [1297138]={product=275622,skill=285,yellow=290,green=292,gray=295,teaching=275598,tools="Blacksmith Hammer",ingredients={[12359]=7,[12655]=5,[7078]=3,[18567]=1}},
    [1297139]={product=275623,skill=290,yellow=295,green=297,gray=300,teaching=275599,tools="Blacksmith Hammer",ingredients={[12359]=11,[12655]=5,[7078]=3,[18567]=1}},
    [1297140]={product=275624,skill=295,yellow=295,green=297,gray=300,teaching=275600,tools="Blacksmith Hammer",ingredients={[12359]=9,[12655]=5,[7078]=3,[18567]=1}},
    [1297141]={product=275625,skill=285,yellow=290,green=292,gray=295,teaching=275601,tools="Blacksmith Hammer",ingredients={[12359]=7,[12655]=5,[7076]=3,[18567]=1}},
    [1297142]={product=275626,skill=290,yellow=295,green=297,gray=300,teaching=275602,tools="Blacksmith Hammer",ingredients={[12359]=11,[12655]=5,[7076]=3,[18567]=1}},
    [1297143]={product=275627,skill=295,yellow=295,green=297,gray=300,teaching=275603,tools="Blacksmith Hammer",ingredients={[12359]=9,[12655]=5,[7076]=3,[18567]=1}},
    [1299914]={product=276538,skill=300,teaching=276542,ingredients={[274030]=5,[15407]=4,[248825]=24,[14341]=8}},
    [1299915]={product=276539,skill=300,teaching=276543,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1299916]={product=276540,skill=300,teaching=276544,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1299917]={product=276541,skill=300,teaching=276545,ingredients={[274030]=3,[15407]=2,[248825]=18,[14341]=8}},
    [1301421]={product=276992,skill=60,yellow=65,green=67,gray=70,teaching=276928,ingredients={[2840]=8,[2880]=1}},
    [1301422]={product=276993,skill=50,yellow=55,green=57,gray=60,teaching=276929,tools="Blacksmith Hammer",ingredients={[2840]=5}},
    [1301423]={product=276994,skill=55,yellow=60,green=62,gray=65,teaching=276930,tools="Blacksmith Hammer",ingredients={[2840]=7}},
    [1301424]={product=276995,skill=50,yellow=55,green=57,gray=60,teaching=276931,tools="Blacksmith Hammer",ingredients={[2840]=6}},
    [1301425]={product=276996,skill=60,yellow=65,green=67,gray=70,teaching=276932,tools="Blacksmith Hammer",ingredients={[2840]=8,[2880]=1}},
    [1301426]={product=276997,skill=55,yellow=60,green=62,gray=65,teaching=276933,tools="Blacksmith Hammer",ingredients={[2840]=7}},
    [1301427]={product=276998,skill=60,yellow=65,green=67,gray=70,teaching=276934,ingredients={[2318]=7,[4231]=1,[2320]=2}},
    [1301428]={product=276999,skill=50,yellow=55,green=57,gray=60,teaching=276935,ingredients={[2318]=4,[2320]=3}},
    [1301429]={product=277000,skill=55,yellow=60,green=62,gray=65,teaching=276936,ingredients={[2318]=6,[2320]=4}},
    [1301430]={product=277001,skill=50,yellow=55,green=57,gray=60,teaching=276937,ingredients={[2318]=5,[2320]=3}},
    [1301431]={product=277002,skill=60,yellow=65,green=67,gray=70,teaching=276938,ingredients={[2318]=7,[2320]=2}},
    [1301432]={product=277003,skill=55,yellow=60,green=62,gray=65,teaching=276939,ingredients={[2318]=6,[2320]=3}},
    [1301433]={product=277004,skill=60,yellow=65,green=67,gray=70,teaching=276940,ingredients={[2318]=7,[4231]=1,[2320]=2}},
    [1301434]={product=277005,skill=50,yellow=55,green=57,gray=60,teaching=276941,ingredients={[2318]=4,[2320]=3}},
    [1301435]={product=277006,skill=55,yellow=60,green=62,gray=65,teaching=276942,ingredients={[2318]=6,[2320]=4}},
    [1301436]={product=277007,skill=50,yellow=55,green=57,gray=60,teaching=276943,ingredients={[2318]=5,[2320]=3}},
    [1301437]={product=277008,skill=60,yellow=65,green=67,gray=70,teaching=276944,ingredients={[2318]=7,[2320]=2}},
    [1301438]={product=277009,skill=55,yellow=60,green=62,gray=65,teaching=276945,ingredients={[2318]=6,[2320]=3}},
    [1301439]={product=277010,skill=60,yellow=65,green=67,gray=70,teaching=276946,ingredients={[2996]=5,[2320]=2}},
    [1301440]={product=277011,skill=50,yellow=55,green=57,gray=60,teaching=276947,ingredients={[2996]=3,[2320]=3}},
    [1301441]={product=277012,skill=55,yellow=60,green=62,gray=65,teaching=276948,ingredients={[2996]=4,[2320]=4}},
    [1301442]={product=277013,skill=50,yellow=55,green=57,gray=60,teaching=276949,ingredients={[2996]=3,[2320]=3}},
    [1301443]={product=277014,skill=60,yellow=65,green=67,gray=70,teaching=276950,ingredients={[2996]=5,[2320]=2}},
    [1301444]={product=277015,skill=55,yellow=60,green=62,gray=65,teaching=276951,ingredients={[2996]=4,[2320]=3}},
    [1301445]={product=277016,skill=60,yellow=65,green=67,gray=70,teaching=276952,tools="Blacksmith Hammer",ingredients={[2840]=8,[2880]=1}},
    [1301446]={product=277017,skill=50,yellow=55,green=57,gray=60,teaching=276953,tools="Blacksmith Hammer",ingredients={[2840]=5}},
    [1301447]={product=277018,skill=55,yellow=60,green=62,gray=65,teaching=276954,tools="Blacksmith Hammer",ingredients={[2840]=7}},
    [1301448]={product=277019,skill=50,yellow=55,green=57,gray=60,teaching=276955,tools="Blacksmith Hammer",ingredients={[2840]=6}},
    [1301449]={product=277020,skill=60,yellow=65,green=67,gray=70,teaching=276956,tools="Blacksmith Hammer",ingredients={[2840]=8,[2880]=1}},
    [1301450]={product=277021,skill=55,yellow=60,green=62,gray=65,teaching=276957,tools="Blacksmith Hammer",ingredients={[2840]=7}},
    [1301451]={product=277022,skill=60,yellow=65,green=67,gray=70,teaching=276958,ingredients={[2318]=7,[4231]=1,[2320]=2}},
    [1301452]={product=277023,skill=50,yellow=55,green=57,gray=60,teaching=276959,ingredients={[2318]=4,[2320]=3}},
    [1301453]={product=277024,skill=55,yellow=60,green=62,gray=65,teaching=276960,ingredients={[2318]=6,[2320]=4}},
    [1301454]={product=277025,skill=50,yellow=55,green=57,gray=60,teaching=276961,ingredients={[2318]=5,[2320]=3}},
    [1301455]={product=277026,skill=60,yellow=65,green=67,gray=70,teaching=276962,ingredients={[2318]=7,[2320]=2}},
    [1301456]={product=277027,skill=55,yellow=60,green=62,gray=65,teaching=276963,ingredients={[2318]=6,[2320]=3}},
    [1301457]={product=277028,skill=60,yellow=65,green=67,gray=70,teaching=276964,ingredients={[2318]=7,[4231]=1,[2320]=2}},
    [1301458]={product=277029,skill=50,yellow=55,green=57,gray=60,teaching=276965,ingredients={[2318]=4,[2320]=3}},
    [1301459]={product=277030,skill=55,yellow=60,green=62,gray=65,teaching=276966,ingredients={[2318]=6,[2320]=4}},
    [1301460]={product=277031,skill=50,yellow=55,green=57,gray=60,teaching=276967,ingredients={[2318]=5,[2320]=3}},
    [1301461]={product=277032,skill=60,yellow=65,green=67,gray=70,teaching=276968,ingredients={[2318]=7,[2320]=2}},
    [1301462]={product=277033,skill=55,yellow=60,green=62,gray=65,teaching=276969,ingredients={[2318]=6,[2320]=3}},
    [1301463]={product=277034,skill=60,yellow=65,green=67,gray=70,teaching=276970,ingredients={[2996]=5,[2320]=2}},
    [1301464]={product=277035,skill=50,yellow=55,green=57,gray=60,teaching=276971,ingredients={[2996]=3,[2320]=3}},
    [1301465]={product=277036,skill=55,yellow=60,green=62,gray=65,teaching=276972,ingredients={[2996]=4,[2320]=4}},
    [1301466]={product=277037,skill=50,yellow=55,green=57,gray=60,teaching=276973,ingredients={[2996]=3,[2320]=3}},
    [1301468]={product=277038,skill=60,yellow=65,green=67,gray=70,teaching=276974,ingredients={[2996]=5,[2320]=2}},
    [1301469]={product=277039,skill=55,yellow=60,green=62,gray=65,teaching=276975,ingredients={[2996]=4,[2320]=3}},
    [1301526]={product=277040,skill=175,yellow=185,green=187,gray=190,teaching=276976,tools="Blacksmith Hammer",ingredients={[3575]=18,[3486]=5,[5498]=1}},
    [1301527]={product=277041,skill=175,yellow=185,green=187,gray=190,teaching=276977,tools="Blacksmith Hammer",ingredients={[3575]=14,[3486]=3,[5498]=1}},
    [1301528]={product=277042,skill=175,yellow=185,green=187,gray=190,teaching=276978,ingredients={[4234]=15,[4236]=3,[8343]=1,[2324]=8}},
    [1301529]={product=277043,skill=175,yellow=185,green=187,gray=190,teaching=276979,ingredients={[4234]=12,[4236]=2,[8343]=1,[2324]=6}},
    [1301530]={product=277044,skill=175,yellow=185,green=187,gray=190,teaching=276980,ingredients={[4234]=15,[4236]=3,[8343]=1,[2324]=8}},
    [1301531]={product=277045,skill=175,yellow=185,green=187,gray=190,teaching=276981,ingredients={[4234]=12,[4236]=2,[8343]=1,[2324]=6}},
    [1301532]={product=277046,skill=175,yellow=185,green=187,gray=190,teaching=276982,ingredients={[4305]=7,[11134]=2,[8343]=1,[2324]=8}},
    [1301533]={product=277047,skill=175,yellow=185,green=187,gray=190,teaching=276983,ingredients={[4305]=5,[11134]=1,[8343]=1,[2324]=6}},
    [1301534]={product=277048,skill=175,yellow=185,green=187,gray=190,teaching=276984,tools="Blacksmith Hammer",ingredients={[3575]=18,[3486]=5,[7909]=1}},
    [1301535]={product=277049,skill=175,yellow=185,green=187,gray=190,teaching=276985,tools="Blacksmith Hammer",ingredients={[3575]=14,[3486]=3,[7909]=1}},
    [1301536]={product=277050,skill=175,yellow=185,green=187,gray=190,teaching=276986,ingredients={[4234]=15,[4236]=3,[8343]=1,[6260]=4}},
    [1301537]={product=277051,skill=175,yellow=185,green=187,gray=190,teaching=276987,ingredients={[4234]=12,[4236]=2,[8343]=1,[6260]=3}},
    [1301538]={product=277052,skill=175,yellow=185,green=187,gray=190,teaching=276988,ingredients={[4234]=15,[4236]=3,[8343]=1,[6260]=4}},
    [1301539]={product=277053,skill=175,yellow=185,green=187,gray=190,teaching=276989,ingredients={[4234]=12,[4236]=2,[8343]=1,[6260]=3}},
    [1301540]={product=277054,skill=175,yellow=185,green=187,gray=190,teaching=276990,ingredients={[4305]=7,[11134]=2,[8343]=1,[6260]=4}},
    [1301541]={product=277055,skill=175,yellow=185,green=187,gray=190,teaching=276991,ingredients={[4305]=5,[11134]=1,[8343]=1,[6260]=3}},
    [1302161]={product=277132,skill=65,yellow=65,green=72,gray=80,teaching=277470,tools="Blacksmith Hammer, Arclight Spanner",ingredients={[255007]=4,[4363]=2,[4405]=1}},
    [1302598]={product=277672,skill=50,yellow=60,green=65,gray=70,teaching=277673,tools="Blacksmith Hammer",ingredients={[2840]=9}},
    [1302604]={product=277715,skill=30,yellow=40,green=45,gray=50,teaching=277716,ingredients={[2318]=8,[4231]=1,[2320]=3}},
    [1306126]={product=251291,trainer=true,ingredients={[248815]=1}},
    [1306520]={product=279246,skill=300,teaching=279295,ingredients={[274030]=2,[20725]=1,[14344]=6,[16202]=5}},
    [1306521]={product=279247,skill=300,teaching=279296,ingredients={[274030]=1,[20725]=1,[16203]=2,[16204]=12}},
    [1306522]={product=279248,skill=300,teaching=279297,ingredients={[274030]=1,[20725]=1,[16203]=2,[16204]=12}},
    [1306523]={product=279249,skill=300,teaching=279298,ingredients={[274030]=1,[20725]=1,[16203]=2,[16204]=12}},
    [1306524]={product=279250,skill=300,teaching=279299,ingredients={[274030]=1,[20725]=1,[16203]=2,[16204]=12}},
    [1306525]={product=279251,skill=300,teaching=279300,ingredients={[274030]=1,[20725]=1,[16203]=2,[16204]=12}},
    [1306526]={product=279252,skill=300,teaching=279301,ingredients={[274030]=2,[248824]=1,[248825]=12}},
    [1306527]={product=279253,skill=300,teaching=279302,ingredients={[274030]=3,[248824]=2,[248825]=22}},
    [1306528]={product=279254,skill=300,teaching=279303,ingredients={[274030]=3,[248824]=2,[248825]=18}},
    [1306529]={product=279255,skill=300,teaching=279304,ingredients={[274030]=2,[248824]=1,[248825]=12}},
    [1306530]={product=279256,skill=300,teaching=279305,ingredients={[274030]=1,[248824]=1,[248825]=10}},
    [1306531]={product=279257,skill=300,teaching=279306,ingredients={[274030]=2,[248824]=1,[248825]=12}},
    [1306532]={product=279258,skill=300,teaching=279307,ingredients={[248825]=22,[14341]=3}},
    [1306533]={product=279259,skill=300,teaching=279308,tools="Blacksmith Hammer",ingredients={[274030]=2,[251290]=1,[251291]=14}},
    [1306534]={product=279260,skill=300,teaching=279309,tools="Blacksmith Hammer",ingredients={[274030]=4,[251290]=1,[251291]=20}},
    [1306535]={product=279261,skill=300,teaching=279310,tools="Blacksmith Hammer",ingredients={[274030]=2,[251290]=1,[251291]=16}},
    [1306536]={product=279262,skill=300,teaching=279311,tools="Blacksmith Hammer",ingredients={[274030]=2,[251290]=1,[251291]=10}},
    [1306537]={product=279263,skill=300,teaching=279312,tools="Blacksmith Hammer",ingredients={[274030]=2,[251290]=1,[251291]=12}},
    [1306538]={product=279264,skill=300,teaching=279313,tools="Blacksmith Hammer",ingredients={[274030]=2,[251290]=1,[251291]=14}},
    [1306539]={product=279265,skill=300,teaching=279314,tools="Blacksmith Hammer",ingredients={[274030]=3,[251290]=1,[251291]=18}},
    [1306540]={product=279266,skill=300,teaching=279315,ingredients={[274030]=3,[14342]=3,[14048]=9}},
    [1306541]={product=279267,skill=300,teaching=279316,ingredients={[274030]=2,[14342]=2,[14048]=7}},
    [1306542]={product=279268,skill=300,teaching=279317,ingredients={[274030]=2,[14342]=2,[14048]=7}},
    [1306543]={product=279269,skill=300,teaching=279318,ingredients={[274030]=1,[14342]=1,[14048]=5}},
    [1306544]={product=279270,skill=300,teaching=279319,ingredients={[274030]=1,[14342]=1,[14048]=5}},
    [1306545]={product=279271,skill=300,teaching=279320,ingredients={[14256]=8,[14048]=6}},
    [1306546]={product=279272,skill=300,teaching=279321,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[251290]=1,[251291]=12}},
    [1306547]={product=279273,skill=300,teaching=279322,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[274030]=4,[251290]=2,[251291]=10,[12800]=1}},
    [1308178]={product=280306,skill=175,yellow=180,green=182,gray=185,teaching=280321,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4382]=2,[4375]=1,[4305]=2}},
    [1308179]={product=280307,skill=175,yellow=180,green=182,gray=185,teaching=280322,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4375]=2,[4382]=1,[2319]=4}},
    [1308180]={product=280308,skill=175,yellow=180,green=182,gray=185,teaching=280323,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[4371]=2,[4363]=1,[2319]=4}},
    [1308183]={product=280310,skill=200,yellow=205,green=207,gray=210,teaching=280325,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[5507]=1,[4389]=1,[4339]=2}},
    [1308184]={product=280311,skill=200,yellow=205,green=207,gray=210,teaching=280326,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[5507]=1,[4389]=1,[4234]=8}},
    [1308185]={product=280312,skill=200,yellow=205,green=207,gray=210,teaching=280327,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[5507]=1,[4389]=1,[4234]=8}},
    [1308186]={product=280313,skill=200,yellow=205,green=207,gray=210,teaching=280328,tools="Arclight Spanner, Gyromatic Micro-Adjustor",ingredients={[5507]=1,[4389]=1,[3860]=2}},
    [1317270]={product=284869,skill=260,yellow=280,green=290,gray=300,teaching=284870,tools="Blacksmith Hammer",ingredients={[18631]=1,[12359]=1,[15992]=3,[14047]=2}},
    [1317279]={product=251290,skill=275,yellow=275,green=282,gray=290,teaching=284871,tools="Philosopher's Stone",ingredients={[251291]=1,[248819]=1}},
    [1317958]={product=285275,skill=85,yellow=90,green=92,gray=95,teaching=285285,ingredients={[4360]=20,[2318]=6,[4359]=4}},
    [1317959]={product=285276,skill=165,yellow=170,green=172,gray=175,teaching=285286,ingredients={[4380]=20,[2319]=6,[4375]=1}},
    [1317960]={product=285277,skill=230,yellow=235,green=237,gray=240,teaching=285287,ingredients={[4394]=20,[4304]=6,[4389]=1}},
    [1317961]={product=285278,skill=285,yellow=290,green=292,gray=295,teaching=285288,ingredients={[16005]=20,[8170]=6,[10560]=1}},
    [1317962]={product=285279,skill=110,yellow=115,green=117,gray=120,teaching=285289,ingredients={[2841]=18,[2842]=2,[818]=1}},
    [1317963]={product=285280,skill=195,yellow=200,green=202,gray=205,teaching=285290,ingredients={[3860]=10,[3577]=2,[7910]=1}},
    [1317964]={product=285281,skill=270,yellow=275,green=277,gray=280,teaching=285291,ingredients={[11371]=4,[12360]=1,[12361]=1}},
    [1319154]={product=21560,skill=125,yellow=125,green=137,gray=150,teaching=286076,ingredients={[4364]=1,[2319]=1}},
    [1319155]={product=21561,skill=125,yellow=125,green=137,gray=150,teaching=286077,ingredients={[4364]=1,[2319]=1}},
    [1319156]={product=21562,skill=125,yellow=125,green=137,gray=150,teaching=286078,ingredients={[4364]=1,[2319]=1}},
    [1319157]={product=21591,skill=175,yellow=175,green=187,gray=200,teaching=286079,ingredients={[4377]=1,[4234]=1}},
    [1319158]={product=21593,skill=175,yellow=175,green=187,gray=200,teaching=286080,ingredients={[4377]=1,[4234]=1}},
    [1319159]={product=21595,skill=175,yellow=175,green=187,gray=200,teaching=286081,ingredients={[4377]=1,[4234]=1}},
    [1319160]={product=21575,skill=225,yellow=225,green=237,gray=250,teaching=286082,ingredients={[10505]=1,[4304]=1}},
    [1319161]={product=21577,skill=225,yellow=225,green=237,gray=250,teaching=286083,ingredients={[10505]=1,[4304]=1}},
    [1319162]={product=21578,skill=225,yellow=225,green=237,gray=250,teaching=286084,ingredients={[10505]=1,[4304]=1}},
    [1319163]={product=21717,skill=275,yellow=275,green=280,gray=285,teaching=286085,ingredients={[15992]=1,[8170]=1}},
    [1319164]={product=21719,skill=275,yellow=275,green=280,gray=285,teaching=286086,ingredients={[15992]=1,[8170]=1}},
    [1319165]={product=21720,skill=275,yellow=275,green=280,gray=285,teaching=286087,ingredients={[15992]=1,[8170]=1}},
    [1319313]={product=286152,skill=225,yellow=245,green=250,gray=255,teaching=286153,ingredients={[13890]=1,[3713]=1}},
    [1328948]={skill=280,yellow=280,green=290,gray=300,teaching=289560,tools="Runed Truesilver Rod",ingredients={[11178]=2,[11176]=8,[11175]=2,[12361]=1}},
}
