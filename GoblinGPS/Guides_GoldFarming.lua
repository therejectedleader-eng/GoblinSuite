local _, NS = ...

-- Dedicated Gold Farming Guides — 1 focused guide per farming area/instance,
-- tagged with Zone/Instance, Best Classes/Specs, and Gear Requirements.
function NS:RegisterGoldFarmingGuides()
  -- =========================================================================
  -- PRIVATE SOLO INSTANCES (ZERO COMPETITION)
  -- =========================================================================

  -- 1. Dire Maul East (Lashers & Satyrs)
  NS:RegisterGuide({
    id = "gold_area_dme",
    title = "[DME · Pal/Mage/Priest/Lock] Dire Maul East",
    category = "Gold Farming",
    goldClasses = { "PALADIN", "MAGE", "PRIEST", "WARLOCK", "DRUID" },
    minLevel = 58,
    maxLevel = 60,
    desc = "Private Instance | Prot Pal (11/31/9), Frost Mage, Holy Nova Priest, Warlock (Enslave) | Lashers, Herbs, Felcloth & Epics.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check — Dire Maul East",
        text = "Prot Pal: Plate + Shield Spike (Krol'dok/Demon Forged ideal). Frost Mage / Holy Nova Priest: 5,500+ mana (Eagle/Int gear). Warlock: Greens/blues OK (Enslave Satyrs!). Clear 35+ bag slots.",
        waypoint = { mapID = 1444, x = 0.754, y = 0.444, label = "Camp Mojache (Vendor & Repair)" },
      },
      {
        tag = "GOTO", action = "goto", title = "Enter Dire Maul East (59.4, 43.9 Feralas)",
        text = "Head north into Dire Maul ruins and enter the East conservatory entrance — 100% private lockout.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Dire Maul East Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Clear Garden Lashers & Lvl 57-58 Satyrs",
        text = "AoE all courtyard Lasher packs for Dreamfoil, Gromsblood, vendor greys, greens & Traveler's Backpacks. Kill non-boss Satyrs for Felcloth, Demonic Runes & lvl 57-60 BoE epics. Step outside & Reset All Instances.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "DME Courtyard & Satyrs" },
      },
    },
  })

  -- 2. Scarlet Monastery (Armory & Cathedral)
  NS:RegisterGuide({
    id = "gold_area_sm",
    title = "[SM · Pal/Mage] Scarlet Monastery (Armory & Cath)",
    category = "Gold Farming",
    goldClasses = { "PALADIN", "MAGE" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Private Instance (Very Easy) | Prot Paladin AoE or Frost Mage | Gear: Fresh 55+ greens/blues | Silk Cloth, greens & vendor gold.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check — Scarlet Monastery",
        text = "Prot Pal: Consecration + BoS + Shield Spike (optional Weapon Chain for disarmers). Frost Mage: Imp. Blizzard + Ice Barrier. Clear 40+ bag slots!",
        waypoint = { mapID = 1420, x = 0.854, y = 0.324, label = "Scarlet Monastery" },
      },
      {
        tag = "GOLD", action = "objective", title = "Melt SM Armory & Cathedral Courtyard",
        text = "Gather 2-3 huge pulls in Armory and Cathedral courtyard, AoE down, loot Silk Cloth, greens, blues & high-vendor weapons, then reset outside.",
        waypoint = { mapID = 1420, x = 0.856, y = 0.316, label = "SM Armory / Cathedral" },
      },
    },
  })

  -- 3. Maraudon (Princess, Elementals & Herbs)
  NS:RegisterGuide({
    id = "gold_area_maraudon",
    title = "[Maraudon · Lock/Hunter/Mage/Druid] Maraudon Solo",
    category = "Gold Farming",
    goldClasses = { "WARLOCK", "HUNTER", "MAGE", "DRUID" },
    minLevel = 54,
    maxLevel = 60,
    desc = "Private Instance | Warlock, BM Hunter, Frost Mage, Stealth Druid | Gear: Fresh 60 greens/blues | Vendor blues, Elem Earth & Ghost Mushrooms.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check — Maraudon",
        text = "Warlock/Hunter: Fresh 60 greens/blues + Minor Speed boots (Scepter of Celebras skips straight to Inner!). Frost Mage: 5k+ mana for AoE pulls. Druid: Stealth for Ghost Mushrooms & Mithril/Truesilver.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Princess, Gizlock, Rotgrip & Rock Elementals",
        text = "Kite/pet-tank Princess Theradras, Tinkerer Gizlock & Rotgrip for 10-15g in guaranteed vendor blues per run, or clear Rock Elementals for Elemental Earth + Solid Stone & Ghost Mushrooms.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Inner" },
      },
    },
  })

  -- 4. Dire Maul North (Tribute Solo)
  NS:RegisterGuide({
    id = "gold_area_dmn",
    title = "[DM North · Hunter] Dire Maul North Tribute",
    category = "Gold Farming",
    goldClasses = { "HUNTER" },
    minLevel = 60,
    maxLevel = 60,
    desc = "Private Instance (Advanced) | MM/Surv Hunter w/ Imp. Feign Death | Gear: Fresh 60 blues + Invis Pots | Major Pots, Blues & Ace of Warlords.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Prep — DM North Tribute",
        text = "Spec: Improved Feign Death + pet mend. Bring Seaforium/Gordok Key, Large/Lesser Invisibility Potions, arrows & pet food.",
        waypoint = { mapID = 1444, x = 0.625, y = 0.249, label = "Dire Maul North Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Feign Past Guards & Solo King Gordok",
        text = "Bypass guards without killing them, pull King Gordok with pet + ledge kiting, and loot the Gordok Tribute Chest (Major Mana/Health Pots, high-vendor blues & Ace of Warlords!).",
        waypoint = { mapID = 1444, x = 0.625, y = 0.249, label = "DM North — King Gordok" },
      },
    },
  })

  -- 5. Blackrock Depths (Pickpocket, Coffers & Dark Iron)
  NS:RegisterGuide({
    id = "gold_area_brd",
    title = "[BRD · Rogue/Druid/Pal] Blackrock Depths Solo",
    category = "Gold Farming",
    goldClasses = { "ROGUE", "DRUID", "PALADIN" },
    minLevel = 54,
    maxLevel = 60,
    desc = "Private Instance | Sub Rogue (greens OK!), Stealth Druid, Prot Pal | Raw silver, Junkboxes, Relic Coffers & private Dark Iron Ore.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check — Blackrock Depths",
        text = "Rogue: Master of Deception + Preparation (greens/naked OK for pickpocket!). Druid: Stealth Mining for Dark Iron Ore. Prot Pal: Prison/Arena trash for Runecloth, Dark Iron & Skullflame/Destiny bracket.",
        waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "Blackrock Mountain — BRD" },
      },
      {
        tag = "GOLD", action = "objective", title = "Run Pickpocket / Coffer / Dark Iron Loop",
        text = "Rogue: Stealth Prison -> Arena crowd -> Grim Guzzler bar pickpocketing every dwarf for silver, Heavy Junkboxes & Coffer Keys. Miners: grab uncontested Dark Iron Veins, then reset outside.",
        waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "BRD Interior Loop" },
      },
    },
  })

  -- 6. Krol'dok Stronghold (WoW Forever Custom Instance — The Riverglades)
  NS:RegisterGuide({
    id = "gold_area_kroldok",
    title = "[Krol'dok · Pal/Mage/Any 60] Krol'dok Stronghold (Forever)",
    category = "Gold Farming",
    goldClasses = { "ALL", "PALADIN", "MAGE", "WARLOCK", "HUNTER", "DRUID", "WARRIOR", "PRIEST", "ROGUE", "SHAMAN" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Private WoW Forever Instance (Zero Competition) | Prot Pal AoE, Frost Mage, or Any 60 | Fast raw gold, cloth, greens, vendor blues & Krol'dok plate set.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Fly to Rog'mar (Horde) / Farholde Keep (Alliance)",
        text = "Closest FP: Fly to Rog'mar (Horde, 59.6, 45.0 — right after Grom'gol zeppelin!) or Farholde Keep (Alliance, 60.6, 81.6). If you don't have Rog'mar FP yet, fly to Stonard and ride east into Riverglades. Vendor, repair & clear 40+ bag slots!",
        waypoint = { mapID = 2548, x = 0.596, y = 0.450, label = "Rog'mar FP & Vendor Hub (Riverglades)" },
      },
      {
        tag = "FOREVER", action = "goto", title = "Enter Krol'dok Stronghold (37.5, 37.3 Riverglades)",
        text = "Ride to northern Riverglades on the hill above Sunnyglade (37.5, 37.3) and step inside Krol'dok Stronghold — 100% private instance!",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "AoE Clear Trash & Bosses — Reset (Watch 5/hr!)",
        text = "Pull big packs of Lv 40-47 mobs for fast raw silver, Silk/Mageweave cloth, greens, high-vendor blues & Krol'dok plate set pieces. Step outside, Reset All Instances, and watch your 5/hr timer in /ggps farm.",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Solo Farm" },
      },
    },
  })

  -- 7. Zul'Farrak (Zombie Graveyard Solo)
  NS:RegisterGuide({
    id = "gold_area_zf",
    title = "[ZF · Mage/Pal] Zul'Farrak Graveyard Solo",
    category = "Gold Farming",
    goldClasses = { "MAGE", "PALADIN" },
    minLevel = 44,
    maxLevel = 60,
    desc = "Private Instance (Zero Competition) | Frost Mage or Prot Paladin | Consistent raw gold, Mageweave Cloth, greens & blues!",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Fly to Gadgetzan & Prep (Tanaris)",
        text = "Fly to Gadgetzan (Tanaris 51.6, 25.5), repair, vendor & clear 40+ bag slots. Frost Mage: Imp. Blizzard + Ice Barrier. Prot Pal: Consecration + BoS + Shield Spike.",
        waypoint = { mapID = 1446, x = 0.516, y = 0.255, label = "Gadgetzan FP & Repair" },
      },
      {
        tag = "GOTO", action = "goto", title = "Enter Zul'Farrak (38.7, 20.0 Tanaris)",
        text = "Ride northwest from Gadgetzan into the Zul'Farrak entrance portal (38.7, 20.0 Tanaris).",
        waypoint = { mapID = 1446, x = 0.387, y = 0.200, label = "Zul'Farrak Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Clear Graveyard Zombies & Scarabs — Reset",
        text = "Ride straight to the Graveyard, open all shallow graves in 1-2 big pulls, AoE down for guaranteed raw silver, Mageweave Cloth, vendor weapons & BoE greens/blues. Reset outside (watch 5/hr timer in /ggps farm!).",
        waypoint = { mapID = 1446, x = 0.387, y = 0.200, label = "ZF Zombie Graveyard" },
      },
    },
  })

  -- 8. Stratholme Live (Righteous Orbs — Duo / Small Group)
  NS:RegisterGuide({
    id = "gold_area_strat_live",
    title = "[Strat Live · Tank/Healer/Group] Stratholme Live (Righteous Orbs)",
    category = "Gold Farming",
    goldClasses = { "ALL", "PALADIN", "WARRIOR", "PRIEST", "DRUID", "SHAMAN", "MAGE", "WARLOCK", "ROGUE", "HUNTER" },
    minLevel = 58,
    maxLevel = 60,
    desc = "Private Instance (2-5 Players) | Tank + Healer + DPS | #1 farm for Righteous Orbs (Crusader), Runecloth & BoE Epics!",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Fly to Light's Hope Chapel & Form Group (EPL)",
        text = "Fly to Light's Hope Chapel (EPL 80.2, 57.0), repair & grab a Tank + Healer (+ DPS). Agree on '1st Orb HR' or Round-Robin Orbs before pulling!",
        waypoint = { mapID = 1423, x = 0.802, y = 0.570, label = "Light's Hope Chapel FP" },
      },
      {
        tag = "GOLD", action = "objective", title = "Enter Stratholme Main Gate (30.8, 14.4 EPL)",
        text = "Enter the Scarlet / Live side main gate (30.8, 14.4 EPL) and clear up to Cannon Master Willey / Balnazzar. Every Scarlet pack can drop Righteous Orbs + Runecloth + Lv 57-60 epics!",
        waypoint = { mapID = 1423, x = 0.308, y = 0.144, label = "Stratholme Main Gate (Live)" },
      },
    },
  })

  -- =========================================================================
  -- OPEN-WORLD FARMING AREAS (1 GUIDE PER SPOT)
  -- =========================================================================

  -- 6. WPL — Crusader Watchtower (Scarlet Spellbinders)
  NS:RegisterGuide({
    id = "gold_area_crusader_tower",
    title = "[WPL · Any Class] Crusader Watchtower (Spellbinders)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 56,
    maxLevel = 60,
    desc = "Enemies: Scarlet Spellbinder (57-58), Scarlet Hunter/Worker (56-57) | Drops: Crusader Formula, Edward's, Cloudkeepers & Skullflame.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Travel to Scarlet Watchtower (55.0, 23.0 WPL)",
        text = "Any class/spec in quest greens/blues can solo these easily. Ride to the Scarlet Watchtower on the road leading north into Hearthglen (55.0, 23.0 WPL).",
        waypoint = { mapID = 1422, x = 0.550, y = 0.230, label = "Scarlet Spellbinder Tower" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Scarlet Spellbinders (Lv 57-58)",
        text = "Enemies: Scarlet Spellbinder (57-58, Arcanist/Fireball), Scarlet Worker/Hunter (56-57) along the road.\nDrops: Formula: Enchant Weapon - Crusader (Spellbinders only!), Runecloth, Major Mana Pots. Lv 57-58 BoE Epics: Hand of Edward the Odd, Cloudkeeper Legplates, Skullflame Shield, Krol Blade & Destiny.",
        waypoint = { mapID = 1422, x = 0.550, y = 0.230, label = "Scarlet Spellbinders" },
      },
    },
  })

  -- 7. WPL — Hearthglen (Scarlet Workers & Thorium)
  NS:RegisterGuide({
    id = "gold_area_hearthglen",
    title = "[WPL · Pal/Melee/Any] Hearthglen (Workers & Thorium)",
    category = "Gold Farming",
    goldClasses = { "PALADIN", "WARRIOR", "ROGUE", "SHAMAN", "DRUID", "ALL" },
    minLevel = 56,
    maxLevel = 60,
    desc = "Enemies: Scarlet Worker (56-57) + Scarlet Elites (56-61) | Drops: Rich Thorium, Runecloth, Skullflame, Edward's & Teebu's (60+).",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Enter Hearthglen Lumber Mill (45.5, 16.5 WPL)",
        text = "Ride north past the watchtower into Hearthglen. Bring Water, Wizard Oil & empty bags.",
        waypoint = { mapID = 1422, x = 0.455, y = 0.165, label = "Hearthglen — Scarlet Workers" },
      },
      {
        tag = "GOLD", action = "objective", title = "AoE Scarlet Workers (56-57) & Mine Rich Thorium",
        text = "Enemies: Scarlet Worker (56-57 non-elite); Elites: Scarlet Paladin/Cleric (56-58), Scarlet Magus (58-59), Cavalier/Protector (58-60), High Protector Lorik (61).\nDrops: Runecloth, Rich Thorium (Arcane Crystal). Lv 56 Workers roll Skullflame/Krol Blade/Destiny; Lv 57-61 mobs also roll Hand of Edward the Odd, Cloudkeepers & Teebu's (60+ elites).",
        waypoint = { mapID = 1422, x = 0.425, y = 0.135, label = "Hearthglen Mine & Thorium" },
      },
    },
  })

  -- 8. WPL — The Weeping Cave (All-Melee Slimes, Horrors & Behemoths)
  NS:RegisterGuide({
    id = "gold_area_weeping_cave",
    title = "[WPL · Any Class] The Weeping Cave (All-Melee)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 54,
    maxLevel = 60,
    desc = "Enemies: Rotting Slime (54-55), Stitched Horror (55-57), Rotting Behemoth (58-59) | Drops: Oozing Bag (Oozeling), Thorium, Skullflame & Edward's.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Travel to The Weeping Cave (63.5, 40.5 WPL)",
        text = "Any class/spec in lvl 54+ greens/blues works great here — 100% melee mobs with zero casters and usually empty.",
        waypoint = { mapID = 1422, x = 0.635, y = 0.405, label = "The Weeping Cave Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Clear Slimes (54-55), Horrors (55-57) & Behemoths (58-59)",
        text = "Enemies: Rotting Slime (54-55), Stitched Horror (55-57), Rotting Behemoth (58-59, back of cave).\nDrops: Oozing Bag -> Disgusting Oozeling pet (Slimes), Thorium & Solid Chests. Lv 54-56 mobs roll Krol Blade, Stockade Pauldrons, Freezing Band & Skullflame Shield; Lv 57-59 Horrors/Behemoths roll Hand of Edward the Odd & Cloudkeepers!",
        waypoint = { mapID = 1422, x = 0.648, y = 0.388, label = "Weeping Cave Interior" },
      },
    },
  })

  -- 9. EPL — The Noxious Glade (3 Ziggurats)
  NS:RegisterGuide({
    id = "gold_area_noxious_glade",
    title = "[EPL · Any Class] The Noxious Glade (3 Ziggurats)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 56,
    maxLevel = 60,
    desc = "Enemies: Dark Adept (58-59), Shadowmage (59-60), Scourge Champion (59-60), Diseased Flayer (59-60), Cannibal Ghoul (56-57) | Greater Shadow Prot, Edward's & Thorium.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Fly to Light's Hope Chapel & Ride North Up the Hill",
        text = "Fly to Light's Hope Chapel (80.2, 57.0 EPL), repair, and ride straight north up the hill into the secluded Noxious Glade basin.",
        waypoint = { mapID = 1423, x = 0.802, y = 0.570, label = "Light's Hope Chapel FP" },
      },
      {
        tag = "GOLD", action = "objective", title = "Circle the 3 Scourge Ziggurats & Slaughterhouse (76.0, 36.0)",
        text = "Actual Enemies: Dark Adept (58-59) & Shadowmage (59-60, LoS Shadow Bolts behind ziggurat walls), Scourge Champion (59-60), Diseased Flayer (59-60), Cannibal Ghoul (56-57), Torn Screamer / Deathsinger (57-58, silence/scream), Rare: Hed'mush the Rotting (57).\nDrops: Recipe: Greater Shadow Protection Potion (~1.8% from Adepts & Shadowmages!), Essence of Undeath (Champions/Flayers), Runecloth, Invader's Scourgestones, Rich/Small Thorium (Arcane Crystal) & Solid Chests.\nBoE Epics by Level: Lv 58-60 mobs roll Hand of Edward the Odd, Cloudkeeper Legplates, Alcor's Sunrazor, Skullflame Shield & Myrmidon's Signet; Lv 56-57 Ghouls/Screamers roll Skullflame, Krol Blade & Stockade Pauldrons (57+ also rolls Edward's/Cloudkeepers).",
        waypoint = { mapID = 1423, x = 0.760, y = 0.360, label = "Noxious Glade (3 Ziggurats)" },
      },
    },
  })

  -- 10. EPL — Zul'Mashar (Quiet Troll Ruins)
  NS:RegisterGuide({
    id = "gold_area_zulmashar",
    title = "[EPL · Any Class] Zul'Mashar (Quiet Trolls 55-59)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Enemies: Mossflayer Scout/Zombie (55-56), Shadowhunter (56-57), Cannibal (57-58) | Drops: Runecloth, Thorium, Skullflame & Edward's (57+).",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Ride to Zul'Mashar (67.0, 15.0 Far NE EPL)",
        text = "Ride north past Noxious Glade into the Mossflayer Troll ruins of Zul'Mashar — usually way quieter than Hearthglen or Tyr's Hand!",
        waypoint = { mapID = 1423, x = 0.670, y = 0.150, label = "Zul'Mashar Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Mossflayer Trolls (55-58), Chests & Thorium",
        text = "Enemies: Mossflayer Scout & Mossflayer Zombie (55-56), Mossflayer Shadowhunter (56-57), Mossflayer Cannibal (57-58); skip Lv 60 Elite Infiltrator Hameya at top.\nDrops: Runecloth, Rich/Small Thorium, Solid Chests & Powerful Mojo. Lv 55-56 Trolls roll Skullflame Shield, Krol Blade, Destiny & Stockade Pauldrons; Lv 57-58 Cannibals/Shadowhunters roll Hand of Edward the Odd & Cloudkeepers!",
        waypoint = { mapID = 1423, x = 0.660, y = 0.130, label = "Zul'Mashar Ruins" },
      },
    },
  })

  -- 11. EPL — Tyr's Hand Elites
  NS:RegisterGuide({
    id = "gold_area_tyrs_hand",
    title = "[EPL · Geared 60] Tyr's Hand Elites",
    category = "Gold Farming",
    goldClasses = { "PALADIN", "WARRIOR", "ROGUE", "HUNTER", "WARLOCK" },
    minLevel = 60,
    maxLevel = 60,
    desc = "Enemies: Scarlet Warder/Enchanter/Cleric (56-58 Elite), Archmage (57-59 Elite), Praetorian (58-60 Elite) | Crusader, Edward's, Cloudkeepers & Teebu's.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Prep & Ride South to Tyr's Hand (83.0, 81.0 EPL)",
        text = "Gear Check: Pre-raid blues/plate + Water, Bandages & Major Potions. Fly to Light's Hope Chapel and ride south.",
        waypoint = { mapID = 1423, x = 0.830, y = 0.810, label = "Tyr's Hand Gate" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Courtyard Elites (56-60) & Rich Thorium",
        text = "Enemies (All Elite): Scarlet Warder (56-57), Enchanter/Cleric/Curate (56-58), Scarlet Archmage (57-59), Scarlet Praetorian (58-60). Snare runners at 25%!\nDrops: Formula: Enchant Weapon - Crusader (Scarlet Archmages!), Runecloth, Rich Thorium (Arcane Crystal), Eternium Lockboxes. Boosted Elite BoE Epics: Hand of Edward the Odd & Cloudkeepers (57+), Alcor's Sunrazor (58+), Teebu's Blazing Longsword (Lv 60 Praetorians!).",
        waypoint = { mapID = 1423, x = 0.845, y = 0.825, label = "Tyr's Hand Courtyard" },
      },
    },
  })

  -- 12. Felwood — Jadefire Run & Jaedenar Satyrs
  NS:RegisterGuide({
    id = "gold_area_felwood_satyrs",
    title = "[Felwood · Any/Caster] Jadefire Run Satyrs",
    category = "Gold Farming",
    goldClasses = { "ALL", "PRIEST", "MAGE", "WARLOCK", "SHAMAN", "DRUID" },
    minLevel = 52,
    maxLevel = 60,
    desc = "Easy Open-World | Any Class/Spec (great for casters & alts 52+!) | Gear: Greens/Blues OK | Felcloth, Demonic Runes & Runecloth.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Jadefire Run (42.0, 18.0 Felwood)",
        text = "Fly to Bloodvenom Post (or Talonbranch Glade) and ride north to Jadefire Run — easy lvl 52-55 non-elite Satyrs.",
        waypoint = { mapID = 1448, x = 0.420, y = 0.180, label = "Felwood — Jadefire Run" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Satyrs for Felcloth & Demonic Runes",
        text = "Clear Jadefire Satyrs for steady Felcloth (for Mooncloth/Tailoring!), Demonic Runes (huge mana consumable), Runecloth, and greens.",
        waypoint = { mapID = 1448, x = 0.420, y = 0.180, label = "Jadefire Satyr Camps" },
      },
    },
  })

  -- 13. Winterspring — Winterfall Village (Firewater & E'ko)
  NS:RegisterGuide({
    id = "gold_area_winterspring",
    title = "[Winterspring · Any Class] Winterfall Village",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 56,
    maxLevel = 60,
    desc = "Easy Open-World | Any Class/Spec | Gear: Fresh 60 greens/blues | Winterfall Firewater, Winterfall E'ko, Runecloth & Thorium.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Fly to Everlook & Ride East (67.0, 37.0)",
        text = "Fly to Everlook (60.5, 36.3 Winterspring) and ride just east to Winterfall Village — pure melee Furbolgs!",
        waypoint = { mapID = 1452, x = 0.670, y = 0.370, label = "Winterfall Village" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Furbolgs for Firewater, E'ko & BoE Epics",
        text = "Kill lvl 56-59 Winterfall Furbolgs for high-value Winterfall Firewater, Winterfall E'ko, Runecloth & full lvl 57-59 BoE epic chances. Swing south to Ice Thistle Hills (69, 43) for Rich Thorium Veins.",
        waypoint = { mapID = 1452, x = 0.670, y = 0.370, label = "Winterfall Furbolgs" },
      },
    },
  })

  -- 14. Silithus — Twilight Cultist Camps
  NS:RegisterGuide({
    id = "gold_area_silithus",
    title = "[Silithus · Any Class] Twilight Cultist Camps",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 57,
    maxLevel = 60,
    desc = "Chill Open-World | Any Class/Spec | Gear: Fresh 60 greens/blues | Encrypted Twilight Texts, Cultist Sets & Hand of Edward the Odd bracket.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Fly to Cenarion Hold (48.7, 36.7 Silithus)",
        text = "Fly to Cenarion Hold, repair, and head west to the Twilight Base Camp (41.0, 42.0) or northwest to Twilight Post (26.0, 35.0).",
        waypoint = { mapID = 1451, x = 0.410, y = 0.420, label = "Silithus — Twilight Base Camp" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Lvl 57-60 Twilight Cultists",
        text = "Every mob is lvl 57-60 non-elite (100% eligible for Hand of Edward the Odd, Cloudkeeper, Skullflame & Destiny!). Loot Encrypted Twilight Texts, Twilight Cultist Robes/Mantles/Cowls & Runecloth.",
        waypoint = { mapID = 1451, x = 0.260, y = 0.350, label = "Silithus — Twilight Post" },
      },
    },
  })

  -- 15. Badlands — Rock Elementals (Lv 45+ Alts)
  NS:RegisterGuide({
    id = "gold_area_badlands_earth",
    title = "[Badlands · Lv 45+ Any] Rock Elementals (Elem Earth)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 45,
    maxLevel = 60,
    desc = "Easy (Great for Lv 45+ Alts!) | Any Class/Spec | Gear: Leveling greens OK | High-value Elemental Earth & Solid Stone.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Southwest Badlands (17.0, 78.0)",
        text = "Great chill farm even for leveling alts Lv 45-55! Ride south from Kargath to the Greater Rock Elemental valley (17.0, 78.0 Badlands).",
        waypoint = { mapID = 1418, x = 0.170, y = 0.780, label = "Badlands — Rock Elementals" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Elemental Earth & Solid Stone",
        text = "Clear Greater Rock Elementals for Elemental Earth (always in high raid demand!) and Solid Stone — list straight through GoblinPi Post/Sell.",
        waypoint = { mapID = 1418, x = 0.170, y = 0.780, label = "Rock Elemental Valley" },
      },
    },
  })

  -- 16. EPL — Plaguewood (Lv 57-60 Undead & BoE Epics)
  NS:RegisterGuide({
    id = "gold_area_plaguewood",
    title = "[EPL · Pal/Any 60] Plaguewood (Lv 57-60 Epics)",
    category = "Gold Farming",
    goldClasses = { "ALL", "PALADIN", "MAGE", "WARLOCK", "HUNTER", "WARRIOR", "ROGUE", "PRIEST", "DRUID", "SHAMAN" },
    minLevel = 57,
    maxLevel = 60,
    desc = "Enemies: Plagueborn Horror (58-60), Skeletal Warlord (57-58), Ghoul Flayer (56-58), Cannibal Ghoul (56-57) | Edward's, Cloudkeepers & Essence of Undeath.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Northern Plaguewood (32.0, 26.0 EPL)",
        text = "Fly to Light's Hope Chapel (EPL) and ride northwest into Plaguewood (32.0, 26.0). Focus on the north/west half toward Stratholme where mob levels stay 57-60!",
        waypoint = { mapID = 1423, x = 0.320, y = 0.260, label = "EPL — Plaguewood (Lv 57-60)" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Warlords (57-58), Flayers (56-58) & Horrors (58-60)",
        text = "Actual Enemies: Plagueborn Horror (58-60), Skeletal Warlord (57-58), Ghoul Flayer (56-58), Cannibal Ghoul (56-57), Cursed Mage (56-57). Skip Eyeless Watchers (56-57) & roaming elites Borelgore / Nerubian Overseer (60+).\nDrops: Essence of Undeath, Invader's Scourgestones, Runecloth, Rich Thorium. Lv 57-60 BoE Epics: Hand of Edward the Odd, Cloudkeeper Legplates, Alcor's Sunrazor (58+), Skullflame Shield, Krol Blade & Stockade Pauldrons.",
        waypoint = { mapID = 1423, x = 0.350, y = 0.240, label = "Plaguewood -> Strat Approach" },
      },
    },
  })

  -- 17. EPL — Corin's Crossing (Dense Undead & Runecloth)
  NS:RegisterGuide({
    id = "gold_area_corins_crossing",
    title = "[EPL · Pal/Mage/Any] Corin's Crossing (Undead)",
    category = "Gold Farming",
    goldClasses = { "ALL", "PALADIN", "MAGE" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Enemies: Gibbering Ghoul (55-56), Cannibal Ghoul (56-57), Diseased Flayer (58-59), Deathsinger/Screamer (56-57) | Essence of Undeath, Skullflame & Edward's (57+).",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Corin's Crossing (57.0, 62.0 EPL)",
        text = "Fly to Light's Hope Chapel (EPL) and ride southwest to Corin's Crossing (57.0, 62.0) — 1 minute from vendor & repair.",
        waypoint = { mapID = 1423, x = 0.570, y = 0.620, label = "EPL — Corin's Crossing" },
      },
      {
        tag = "GOLD", action = "objective", title = "Loop Town Ruins for Ghouls (55-57) & Flayers (58-59)",
        text = "Actual Enemies: Gibbering Ghoul (55-56), Cannibal Ghoul (56-57), Diseased Flayer (58-59), Unseen Servant (55-56), Torn Screamer & Deathsinger (56-57, silence/scream).\nDrops: Essence of Undeath, Ichor of Undeath, Minion's/Invader's Scourgestones. Lv 55-56 mobs roll Skullflame Shield, Krol Blade, Stockade Pauldrons & Freezing Band; Lv 57-59 Ghouls/Flayers also roll Hand of Edward the Odd & Cloudkeepers!",
        waypoint = { mapID = 1423, x = 0.570, y = 0.620, label = "Corin's Crossing Loop" },
      },
    },
  })

  -- 18. Winterspring — Frostwhisper Gorge (Demons & Eye of Shadow)
  NS:RegisterGuide({
    id = "gold_area_frostwhisper",
    title = "[Winterspring · Any 60] Frostwhisper Gorge (Demons)",
    category = "Gold Farming",
    goldClasses = { "ALL", "HUNTER", "WARLOCK", "PALADIN", "MAGE" },
    minLevel = 58,
    maxLevel = 60,
    desc = "High-Value Elite/Demon Spot | Geared 60 or Duo | Eye of Shadow, Felcloth, Demonic Runes & Rich Thorium Veins!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel South from Everlook to Frostwhisper Gorge (60.0, 74.0)",
        text = "Fly to Everlook (Winterspring 60.5, 36.3) and ride south across the bridge into Frostwhisper Gorge / Darkwhisper Gorge (60.0, 74.0).",
        waypoint = { mapID = 1452, x = 0.600, y = 0.740, label = "Winterspring — Frostwhisper Gorge" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Demons & Frostmaul Giants + Rich Thorium",
        text = "Kill Hederine Demons for Eye of Shadow (huge Priest epic staff drop!), Felcloth & Demonic Runes, or Frostmaul Giants for Frostmaul E'ko — grab every Rich Thorium Vein in the gorge!",
        waypoint = { mapID = 1452, x = 0.590, y = 0.790, label = "Darkwhisper Gorge Demons" },
      },
    },
  })

  -- 19. Azshara — Legashi Satyrs & Bay of Storms (Felcloth / Golden Pearls / Water)
  NS:RegisterGuide({
    id = "gold_area_azshara",
    title = "[Azshara · Any 60] Legashi Satyrs & Bay of Storms",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 52,
    maxLevel = 60,
    desc = "Quiet Open-World | Any Class/Spec | Felcloth, Demonic Runes, Runecloth, Golden Pearls (Naga) & Essence of Water!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Legashi Encampment (52.0, 22.0 Azshara)",
        text = "Fly to Valormok (Horde, Azshara 22.0, 49.6) or Talrendis Point (Alliance) and ride northeast to the Legashi Satyr camps (52.0, 22.0).",
        waypoint = { mapID = 1447, x = 0.520, y = 0.220, label = "Azshara — Legashi Satyrs" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Satyrs (Felcloth) or Bay of Storms Naga (Golden Pearls)",
        text = "Clear Legashi Satyrs for Felcloth, Demonic Runes & Runecloth, or head south to the Ruins of Eldarath / Bay of Storms coast (56.0, 56.0) for Golden Pearls (Big-mouth Clams) & Essence of Water!",
        waypoint = { mapID = 1447, x = 0.560, y = 0.560, label = "Azshara — Bay of Storms" },
      },
    },
  })

  -- 20. Un'Goro Crater — Devilsaurs & Elemental Fire
  NS:RegisterGuide({
    id = "gold_area_ungoro",
    title = "[Un'Goro · Skinner/Any] Devilsaurs & Elemental Fire",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 53,
    maxLevel = 60,
    desc = "High-Demand Raid Mats | Skinning 300 (Devilsaur Leather) or Any Class (Elemental Fire) | Plus Rich Thorium & Mountain Silversage!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Fly to Marshal's Refuge (Un'Goro Crater)",
        text = "Fly to Marshal's Refuge (45.2, 5.8 Un'Goro) and ride south toward Fire Plume Ridge (50.0, 48.0).",
        waypoint = { mapID = 1449, x = 0.500, y = 0.480, label = "Un'Goro — Fire Plume Ridge" },
      },
      {
        tag = "GOLD", action = "objective", title = "Farm Fire Elementals & Patrol Devilsaur Spawns",
        text = "Kill Scorching/Living Blaze elementals on Fire Plume Ridge for Elemental Fire & Heart of Fire, and circle the outer crater for Devilsaurs (Skinning 300 -> Devilsaur Leather) and Rich Thorium Veins!",
        waypoint = { mapID = 1449, x = 0.490, y = 0.520, label = "Un'Goro — Devilsaur & Fire Loop" },
      },
    },
  })

  -- 21. Arathi Highlands — Elemental Circles (Lv 40+ Alts)
  NS:RegisterGuide({
    id = "gold_area_arathi_elem",
    title = "[Arathi · Lv 40+ Any] Elemental Circles (Fire & Earth)",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 38,
    maxLevel = 60,
    desc = "Chill Mid-Level Farm | Any Class Lv 40-60 | Elemental Fire (Circle of Outer Binding) & Elemental Earth (Circle of East Binding)!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Circle of Outer Binding (52.0, 50.0 Arathi)",
        text = "Fly to Hammerfall (Horde, 73.0, 32.7) or Refuge Pointe (Alliance, 45.8, 46.1) and ride to the Circle of Outer Binding (52.0, 50.0 Arathi).",
        waypoint = { mapID = 1417, x = 0.520, y = 0.500, label = "Arathi — Circle of Outer Binding" },
      },
      {
        tag = "GOLD", action = "objective", title = "Bounce Between Fire & Earth Elemental Circles",
        text = "Clear Burning Exiles (Elemental Fire) at Outer Binding, then ride east to Circle of East Binding (66.5, 30.0) for Rumbling Exiles (Elemental Earth) while respawns pop!",
        waypoint = { mapID = 1417, x = 0.665, y = 0.300, label = "Arathi — Circle of East Binding" },
      },
    },
  })

  -- 22. Herbalism Circuit — Black Lotus, Plaguebloom & Dreamfoil
  NS:RegisterGuide({
    id = "gold_area_herb_circuit",
    title = "[Herbalism 275+ · Any Class] Black Lotus & Plaguebloom",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Gathering Loop | Any Class w/ Herbalism 275+ | Gear: Mount + Carrot/Mithril Spurs | Plaguebloom, Dreamfoil, Icecap & Black Lotus!",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "EPL Loop: Plaguebloom, Dreamfoil & Black Lotus",
        text = "Equip Carrot on a Stick + Mithril Spurs. Sweep EPL perimeter (Noxious Glade -> Zul'Mashar -> Plaguewood -> Darrowshire) for Plaguebloom, Mountain Silversage, Dreamfoil & Black Lotus spawns.",
        waypoint = { mapID = 1423, x = 0.680, y = 0.360, label = "EPL — Plaguebloom Circuit" },
      },
      {
        tag = "GOLD", action = "goto", title = "Winterspring Loop: Icecap & Mountain Silversage",
        text = "If EPL is crowded, fly to Everlook and circle Ice Thistle Hills -> Owl Wing Thicket -> Frostwhisper Gorge for Icecap, Mountain Silversage & Black Lotus.",
        waypoint = { mapID = 1452, x = 0.650, y = 0.450, label = "Winterspring — Icecap Loop" },
      },
      {
        tag = "GOLD", action = "goto", title = "Burning Steppes Loop: Dreamfoil & Black Lotus",
        text = "Circle Dreadmaul Rock -> Ruins of Thaurissan -> Altar of Storms (Burning Steppes) for Dreamfoil, Mountain Silversage & Black Lotus.",
        waypoint = { mapID = 1428, x = 0.720, y = 0.420, label = "Burning Steppes — Herb Loop" },
      },
    },
  })

  -- 16. Mining Circuit — Rich Thorium & Arcane Crystals
  NS:RegisterGuide({
    id = "gold_area_thorium_mining",
    title = "[Mining 275+ · Any Class] Rich Thorium & Arcane Crystals",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Gathering Loop | Any Class w/ Mining 275+ | Gear: Mount + Carrot/Mithril Spurs | Arcane Crystals & Blue Sapphires.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "EPL Circuit: Noxious Glade -> Zul'Mashar -> Pestilent Scar",
        text = "Equip Carrot on a Stick + Mithril Spurs. Sweep the 3 Ziggurats (76, 36) -> Zul'Mashar (67, 15) -> Pestilent Scar (52, 55) -> Tyr's Hand outer cliffs (82, 78). Mine Small Thorium too (~1% Arcane Crystal; Rich = ~3%).",
        waypoint = { mapID = 1423, x = 0.760, y = 0.360, label = "EPL — Noxious Glade Veins" },
      },
      {
        tag = "GOLD", action = "goto", title = "Winterspring Circuit: Ice Thistle -> Mazthoril -> Gorge",
        text = "If EPL is crowded, fly to Everlook and circle Ice Thistle Hills (69, 43) -> Mazthoril (58, 63) -> Frostwhisper Gorge (61, 71).",
        waypoint = { mapID = 1452, x = 0.690, y = 0.430, label = "Winterspring — Ice Thistle" },
      },
      {
        tag = "GOLD", action = "goto", title = "Silithus Circuit: Hive'Regal & Hive'Zora",
        text = "Loop around Silithus Hives (56, 75 / 32, 52) for Rich Thorium & Ooze-Covered Rich Thorium Veins.",
        waypoint = { mapID = 1451, x = 0.560, y = 0.750, label = "Silithus — Hive'Regal Veins" },
      },
    },
  })
end
