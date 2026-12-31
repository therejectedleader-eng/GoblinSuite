local _, NS = ...

-- Complete Alliance 1-60 Leveling Guides — Zygor-style granular Accept -> Objective -> Turn-in steps
function NS:RegisterAllianceLevelingGuides()
  -- 1. Human 1-12 Elwynn Forest
  NS:RegisterGuide({
    id = "lvl_a_elwynn",
    title = "1-12 Elwynn Forest (Human)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    races = { "Human" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_a_12_20",
    desc = "Northshire Abbey -> Goldshire -> Stormwind.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: A Threat Within", questId = 783,
        text = "Talk to Deputy Willem right outside Northshire Abbey.",
        waypoint = { mapID = 1429, x = 0.482, y = 0.429, label = "Deputy Willem — Northshire", npc = "Deputy Willem" }, npc = "Deputy Willem",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: A Threat Within", questId = 783,
        text = "Head inside Northshire Abbey and talk to Marshal McBride.",
        waypoint = { mapID = 1429, x = 0.489, y = 0.416, label = "Marshal McBride — Northshire", npc = "Marshal McBride" }, npc = "Marshal McBride",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Kobold Camp Cleanup", questId = 7,
        text = "Pick up Kobold Camp Cleanup from Marshal McBride.",
        waypoint = { mapID = 1429, x = 0.489, y = 0.416, label = "Marshal McBride — Northshire", npc = "Marshal McBride" }, npc = "Marshal McBride",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Kobold Vermin", questId = 7,
        text = "Slay 10 Kobold Vermin just north of Northshire Abbey.",
        waypoint = { mapID = 1429, x = 0.485, y = 0.375, label = "Kobold Vermin — Northshire" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Kobold Camp Cleanup", questId = 7,
        text = "Return to Marshal McBride inside Northshire Abbey.",
        waypoint = { mapID = 1429, x = 0.489, y = 0.416, label = "Marshal McBride — Northshire", npc = "Marshal McBride" }, npc = "Marshal McBride",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Investigate Echo Ridge", questId = 15,
        text = "Pick up Investigate Echo Ridge from Marshal McBride.",
        waypoint = { mapID = 1429, x = 0.489, y = 0.416, label = "Marshal McBride — Northshire", npc = "Marshal McBride" }, npc = "Marshal McBride",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Northshire & Garrick Padfoot", questId = 15, altQuestIds = { 21, 5261, 33, 18 },
        text = "Clear Kobold Workers, Wolves, Brotherhood of Thieves (Garrick Padfoot 57.5, 48.2), and Milly's Harvest.",
        waypoint = { mapID = 1429, x = 0.575, y = 0.482, label = "Garrick Padfoot — Northshire" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Goldshire — Set Hearthstone",
        text = "Follow the road south to Goldshire and bind Hearthstone at Innkeeper Farley.",
        waypoint = { mapID = 1429, x = 0.438, y = 0.658, label = "Innkeeper Farley — Goldshire", npc = "Innkeeper Farley" }, npc = "Innkeeper Farley", useItem = 6948,
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Goldshire Mines & Princess", questId = 60, altQuestIds = { 47, 62, 85, 86, 88, 106, 111 },
        text = "Run Kobold Candles, Gold Dust Exchange, Fargodeep Mine, and Princess Must Die!.",
        waypoint = { mapID = 1429, x = 0.422, y = 0.659, label = "Marshal Dughan — Goldshire", npc = "Marshal Dughan" }, npc = "Marshal Dughan",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Eastvale & Hogger", questId = 37, altQuestIds = { 45, 52, 5545, 83, 176 },
        text = "Run Protect the Frontier, Bundle of Trouble, and group up for Hogger (27.0, 86.5)!",
        waypoint = { mapID = 1429, x = 0.270, y = 0.865, label = "Hogger — Elwynn", npc = "Hogger" }, npc = "Marshal Dughan",
      },
      {
        tag = "GOTO", action = "goto", title = "Stormwind FP -> Westfall", questId = 109,
        text = "Visit Stormwind City to train & grab FP, then head southwest to Sentinel Hill in Westfall.",
        waypoint = { mapID = 1436, x = 0.565, y = 0.526, label = "Sentinel Hill FP — Westfall" },
      },
    },
  })

  -- 2. Dwarf & Gnome 1-12 Dun Morogh
  NS:RegisterGuide({
    id = "lvl_a_dunmorogh",
    title = "1-12 Dun Morogh (Dwarf & Gnome)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    races = { "Dwarf", "Gnome" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_a_12_20",
    desc = "Coldridge Valley -> Kharanos -> Ironforge -> Loch Modan.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: Dwarven Outfitters", questId = 179,
        text = "Talk to Sten Stoutarm right outside Anvilmar.",
        waypoint = { mapID = 1426, x = 0.299, y = 0.712, label = "Sten Stoutarm — Coldridge", npc = "Sten Stoutarm" }, npc = "Sten Stoutarm",
      },
      {
        tag = "QUEST", action = "objective", title = "Objective: Dwarven Outfitters (Tough Wolf Meat)", questId = 179,
        text = "Collect 8 Tough Wolf Meat from Ragged Young Wolves nearby.",
        waypoint = { mapID = 1426, x = 0.285, y = 0.740, label = "Wolves — Coldridge Valley" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Dwarven Outfitters", questId = 179,
        text = "Return to Sten Stoutarm outside Anvilmar.",
        waypoint = { mapID = 1426, x = 0.299, y = 0.712, label = "Sten Stoutarm — Coldridge", npc = "Sten Stoutarm" }, npc = "Sten Stoutarm",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Coldridge Valley Quests", questId = 170, altQuestIds = { 183, 233 },
        text = "Pick up A New Threat, The Boar Hunter, and Coldridge Valley Mail Delivery around Anvilmar.",
        waypoint = { mapID = 1426, x = 0.299, y = 0.712, label = "Balir Frosthammer / Sten Stoutarm", npc = "Sten Stoutarm" }, npc = "Sten Stoutarm",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Coldridge Valley", questId = 170, altQuestIds = { 183, 233, 3364, 3361, 218 },
        text = "Clear Small Crag Boars, Rockjaw Troggs, and The Stolen Journal (30.5, 80.2).",
        waypoint = { mapID = 1426, x = 0.299, y = 0.712, label = "Anvilmar — Coldridge", npc = "Sten Stoutarm" }, npc = "Sten Stoutarm",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Kharanos — Set Hearthstone",
        text = "Run east to Kharanos and set Hearthstone at Innkeeper Belm.",
        waypoint = { mapID = 1426, x = 0.474, y = 0.525, label = "Innkeeper Belm — Kharanos", npc = "Innkeeper Belm" }, npc = "Innkeeper Belm", useItem = 6948,
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Kharanos & Frostmane Hold", questId = 313, altQuestIds = { 317, 384, 400, 412, 413, 419, 432, 433 },
        text = "Clear Frostmane Hold, Beer Basted Boar Ribs, Operation Recombobulation & The Public Servant.",
        waypoint = { mapID = 1426, x = 0.467, y = 0.538, label = "Senir Whitebeard — Kharanos", npc = "Senir Whitebeard" }, npc = "Senir Whitebeard",
      },
      {
        tag = "GOTO", action = "goto", title = "Ironforge FP -> Loch Modan", questId = 224,
        text = "Grab Ironforge FP, train skills, and walk east into Loch Modan.",
        waypoint = { mapID = 1432, x = 0.339, y = 0.509, label = "Thelsamar FP — Loch Modan" },
      },
    },
  })

  -- 3. Night Elf 1-12 Teldrassil
  NS:RegisterGuide({
    id = "lvl_a_teldrassil",
    title = "1-12 Teldrassil (Night Elf)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    races = { "NightElf" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_a_12_20",
    desc = "Shadowglen -> Dolanaar -> Darnassus -> Darkshore.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: The Balance of Nature", questId = 456,
        text = "Talk to Conservator Ilthalaine at the start of Shadowglen.",
        waypoint = { mapID = 1438, x = 0.587, y = 0.443, label = "Conservator Ilthalaine — Shadowglen", npc = "Conservator Ilthalaine" }, npc = "Conservator Ilthalaine",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Young Nightsabers & Thistle Boars", questId = 456,
        text = "Slay 7 Young Nightsabers and 4 Young Thistle Boars around Shadowglen.",
        waypoint = { mapID = 1438, x = 0.615, y = 0.425, label = "Nightsabers & Boars — Shadowglen" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: The Balance of Nature", questId = 456,
        text = "Return to Conservator Ilthalaine.",
        waypoint = { mapID = 1438, x = 0.587, y = 0.443, label = "Conservator Ilthalaine — Shadowglen", npc = "Conservator Ilthalaine" }, npc = "Conservator Ilthalaine",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Shadowglen Quests", questId = 457, altQuestIds = { 458, 4495, 916 },
        text = "Pick up the follow-up Balance of Nature, The Woodland Protector, A Good Friend, and Webwood Venom.",
        waypoint = { mapID = 1438, x = 0.587, y = 0.443, label = "Conservator Ilthalaine — Shadowglen", npc = "Conservator Ilthalaine" }, npc = "Conservator Ilthalaine",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Shadowglen", questId = 457, altQuestIds = { 458, 459, 4495, 916, 917 },
        text = "Run Balance of Nature, Webwood Venom & Webwood Egg in the spider cave north (56.8, 31.7).",
        waypoint = { mapID = 1438, x = 0.587, y = 0.443, label = "Shadowglen — Teldrassil", npc = "Conservator Ilthalaine" }, npc = "Conservator Ilthalaine",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Dolanaar — Set Hearthstone",
        text = "Run south to Dolanaar and bind Hearthstone at Innkeeper Keldamyr.",
        waypoint = { mapID = 1438, x = 0.556, y = 0.598, label = "Innkeeper Keldamyr — Dolanaar", npc = "Innkeeper Keldamyr" }, npc = "Innkeeper Keldamyr", useItem = 6948,
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Dolanaar & Lord Melenas", questId = 920, altQuestIds = { 921, 922, 923, 928, 929, 932, 933, 937, 940 },
        text = "Complete Crown of the Earth, Emerald Dreamcatcher, Twisted Hatred & Tumors.",
        waypoint = { mapID = 1438, x = 0.559, y = 0.572, label = "Tallonkai Swiftroot — Dolanaar", npc = "Tallonkai Swiftroot" }, npc = "Tallonkai Swiftroot",
      },
      {
        tag = "GOTO", action = "fly", title = "Darnassus -> Boat to Auberdine",
        text = "Train in Darnassus, take portal to Rut'theran Village, grab FP (58.4, 94.0), and sail to Auberdine.",
        waypoint = { mapID = 1439, x = 0.363, y = 0.456, label = "Auberdine FP — Darkshore" },
      },
    },
  })

  -- 4. 12-20 Westfall / Loch Modan / Darkshore (Deadmines)
  NS:RegisterGuide({
    id = "lvl_a_12_20",
    title = "12-20 Westfall / Loch Modan / Darkshore (DM)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    minLevel = 12,
    maxLevel = 20,
    nextGuideId = "lvl_a_20_30",
    desc = "Westfall & Defias chain, Loch Modan, Darkshore loop & Deadmines.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Sentinel Hill: Grab FP & Set Hearthstone",
        text = "Pick up the Sentinel Hill Flight Path (56.5, 52.6).",
        waypoint = { mapID = 1436, x = 0.565, y = 0.526, label = "Sentinel Hill FP" }, useItem = 6948,
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Westfall Stew & People's Militia", questId = 36, altQuestIds = { 38, 22, 9, 12, 13, 14, 102, 151, 153 },
        text = "Complete Westfall Stew, Killing Fields, People's Militia & Red Leather Bandanas.",
        waypoint = { mapID = 1436, x = 0.563, y = 0.475, label = "Gryan Stoutmantle", npc = "Gryan Stoutmantle" }, npc = "Gryan Stoutmantle",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Loch Modan & Darkshore Coastal Loop", questId = 267, altQuestIds = { 298, 250, 954, 958, 963, 983, 984, 985, 1138 },
        text = "Run Trogg Threat in Loch Modan and Auberdine's coastal loop (Buzzbox, Tools of the Highborne).",
        waypoint = { mapID = 1439, x = 0.363, y = 0.456, label = "Auberdine — Darkshore" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: The Deadmines (Lv 17-24)", questId = 166, altQuestIds = { 214, 2040, 373 },
        text = "Finish Defias Brotherhood (VanCleef's head), Red Silk Bandanas, Underground Assault & Unsent Letter!",
        waypoint = { mapID = 1436, x = 0.425, y = 0.717, label = "The Deadmines Entrance" },
      },
    },
  })

  -- 5. 20-30 Redridge / Duskwood / Wetlands / Ashenvale
  NS:RegisterGuide({
    id = "lvl_a_20_30",
    title = "20-30 Redridge / Duskwood / Wetlands",
    category = "Leveling (1-60)",
    faction = "Alliance",
    minLevel = 20,
    maxLevel = 30,
    nextGuideId = "lvl_a_30_40",
    desc = "Lakeshire, Darkshire, Menethil Harbor, Stockades & BFD.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Lakeshire & Grab FP",
        text = "Grab the Lakeshire FP in Redridge Mountains (30.6, 59.4).",
        waypoint = { mapID = 1433, x = 0.306, y = 0.594, label = "Lakeshire FP — Redridge" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Redridge Mountains Quests", questId = 118, altQuestIds = { 120, 121, 125, 127, 129, 150, 169, 180, 246 },
        text = "Run Selling Fish, Murloc Poachers, Blackrock Menace, Shadow Magic & WANTED: Lieutenant Fangore.",
        waypoint = { mapID = 1433, x = 0.300, y = 0.444, label = "Magistrate Solomon — Lakeshire", npc = "Magistrate Solomon" }, npc = "Magistrate Solomon",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Darkshire (Duskwood) & Grab FP",
        text = "Grab Darkshire FP (77.5, 44.3) and bind Hearthstone if questing in Duskwood.",
        waypoint = { mapID = 1431, x = 0.775, y = 0.443, label = "Darkshire FP — Duskwood" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Duskwood Chains", questId = 56, altQuestIds = { 57, 58, 95, 101, 148, 149, 154, 157, 158, 225, 227, 253 },
        text = "Run The Night Watch, Sven's Revenge, Legend of Stalvan, Bride of the Embalmer & Mor'Ladim.",
        waypoint = { mapID = 1431, x = 0.739, y = 0.444, label = "Commander Althea Ebonlocke", npc = "Commander Althea Ebonlocke" }, npc = "Commander Althea Ebonlocke",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Wetlands (Menethil) & Ashenvale", questId = 276, altQuestIds = { 277, 279, 281, 288, 289, 290, 292, 469, 1010, 1020, 1025 },
        text = "Grab Menethil FP (9.5, 59.7). Run Tramping Paws, Claws from the Deep & Astranaar quests.",
        waypoint = { mapID = 1437, x = 0.095, y = 0.597, label = "Menethil Harbor FP" },
      },
    },
  })

  -- 6. 30-40 Hillsbrad / Arathi / STV / Desolace (SM & Drowned City)
  NS:RegisterGuide({
    id = "lvl_a_30_40",
    title = "30-40 STV / Arathi / Desolace (SM & Forever)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    minLevel = 30,
    maxLevel = 40,
    nextGuideId = "lvl_a_40_50",
    desc = "Southshore, Refuge Pointe, Nesingwary Safari, SM & The Drowned City.",
    steps = {
      {
        tag = "QUEST", action = "objective", title = "Clear: Southshore & Refuge Pointe", questId = 500, altQuestIds = { 504, 505, 512, 536, 555, 634, 658, 659, 681, 682, 684 },
        text = "Grab Southshore FP (49.3, 52.3) & Refuge Pointe FP (45.8, 46.1). Clear Crushridge & Syndicate.",
        waypoint = { mapID = 1424, x = 0.493, y = 0.523, label = "Southshore FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: STV Safari & Booty Bay", questId = 581, altQuestIds = { 185, 190, 194, 203, 204, 205, 207, 210, 575, 578, 605, 616 },
        text = "Run Nesingwary Mastery, Kurzen's Mystery, Supply and Demand & Singing Blue Shards.",
        waypoint = { mapID = 1434, x = 0.356, y = 0.106, label = "Nesingwary's Expedition", npc = "Hemet Nesingwary" }, npc = "Hemet Nesingwary",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Desolace — Nijel's Point", questId = 1382, altQuestIds = { 1384, 1385, 1386, 1453, 1454, 1455, 1456 },
        text = "Grab Nijel's Point FP (64.7, 10.5) and clear centaur/demon camps.",
        waypoint = { mapID = 1443, x = 0.647, y = 0.105, label = "Nijel's Point FP" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Forever: The Drowned City (35-42) & SM",
        text = "Underwater off western STV (21.4, 27.9). Also clear SM Library/Armory/Cathedral!",
        waypoint = { mapID = 1434, x = 0.214, y = 0.279, label = "The Drowned City Entrance" },
      },
    },
  })

  -- 7. 40-50 Tanaris / Feralas / Hinterlands (ZF & Krol'dok)
  NS:RegisterGuide({
    id = "lvl_a_40_50",
    title = "40-50 Tanaris / Feralas / Hinterlands (ZF & Krol'dok)",
    category = "Leveling (1-60)",
    faction = "Alliance",
    minLevel = 40,
    maxLevel = 50,
    nextGuideId = "lvl_a_50_60",
    desc = "Gadgetzan, Feathermoon, Aerie Peak, Zul'Farrak & Krol'dok Stronghold.",
    steps = {
      {
        tag = "QUEST", action = "objective", title = "Clear: Tanaris — Gadgetzan", questId = 1690, altQuestIds = { 1691, 1707, 2781, 2875, 8365, 8366, 2768, 2864 },
        text = "Grab Gadgetzan FP (51.0, 29.3). Run Wastewander Justice, Water Pouch Bounty & Southsea Shakedown.",
        waypoint = { mapID = 1446, x = 0.510, y = 0.293, label = "Gadgetzan FP — Tanaris" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Zul'Farrak (Lv 44-54)", questId = 2768, altQuestIds = { 2770, 2846, 2865, 3042, 3527 },
        text = "Run Carrot on a Stick, Divino-matic Rod, Troll Temper & Prophecy of Mosh'aru.",
        waypoint = { mapID = 1446, x = 0.387, y = 0.200, label = "Zul'Farrak Entrance" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Feralas (Feathermoon) & Hinterlands", questId = 2821, altQuestIds = { 2866, 2867, 2939, 2940, 2941, 2944, 2877, 2880, 2988 },
        text = "Grab Feathermoon FP (30.2, 43.3) & Aerie Peak FP (11.1, 46.2). Run Yetis & Witherbark Cages.",
        waypoint = { mapID = 1444, x = 0.302, y = 0.433, label = "Feathermoon Stronghold FP" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Forever: Krol'dok Stronghold (40-47)",
        text = "Northern Riverglades above Sunnyglade (37.5, 37.3).",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Entrance" },
      },
    },
  })

  -- 8. 50-60 Un'Goro / Felwood / Plaguelands / Winterspring / Silithus
  NS:RegisterGuide({
    id = "lvl_a_50_60",
    title = "50-60 Un'Goro / Plaguelands / Winterspring / Silithus",
    category = "Leveling (1-60)",
    faction = "Alliance",
    minLevel = 50,
    maxLevel = 60,
    nextGuideId = "tier05_chain",
    desc = "Final sprint to 60 — Un'Goro, Felwood, WPL/EPL, Winterspring, Silithus -> Tier 0.5!",
    steps = {
      {
        tag = "QUEST", action = "objective", title = "Clear: Un'Goro Crater & Felwood", questId = 4289, altQuestIds = { 4290, 4291, 4292, 3881, 3882, 3883, 3884, 4501, 4503, 5155, 5156 },
        text = "Run Marshal's Refuge Power Crystals, Bloodpetals & Talonbranch Glade quests.",
        waypoint = { mapID = 1449, x = 0.452, y = 0.058, label = "Marshal's Refuge FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: WPL Chillwind Camp Cauldrons", questId = 5092, altQuestIds = { 5097, 5215, 5216, 5217, 5219, 5222, 5225, 5533, 5537, 5538 },
        text = "Grab Chillwind FP (42.9, 85.1) & Argent Dawn Commission. Clear all 4 Cauldrons.",
        waypoint = { mapID = 1422, x = 0.429, y = 0.851, label = "Chillwind Camp FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: EPL Light's Hope & Tirion", questId = 5210, altQuestIds = { 5181, 5211, 5241, 5281, 5742, 5781, 5845, 5848, 5944 },
        text = "Grab Light's Hope FP (81.6, 59.3). Run Tirion Fordring -> In Dreams (Mark of Fordring BiS!).",
        waypoint = { mapID = 1423, x = 0.816, y = 0.593, label = "Light's Hope Chapel FP", npc = "Tirion Fordring" }, npc = "Tirion Fordring",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Winterspring & Silithus (56-60)", questId = 3908, altQuestIds = { 3909, 5054, 5055, 5121, 5123, 8275, 8276, 8277, 8278, 8279, 8280 },
        text = "Finish Everlook & Cenarion Hold quests plus Onyxia (4182) & MC (7848) attunements!",
        waypoint = { mapID = 1451, x = 0.487, y = 0.367, label = "Cenarion Hold FP" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Hit 60 -> Pre-BiS & Shaper's Terrace",
        text = "Run BRD, LBRS, UBRS, Strat, Scholo, Dire Maul, Alcaz Prison & Shaper's Terrace (Un'Goro 48.1, 6.1)!",
        waypoint = { mapID = 1449, x = 0.481, y = 0.061, label = "Shaper's Terrace Entrance" },
      },
    },
  })
end
