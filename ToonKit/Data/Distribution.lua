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
