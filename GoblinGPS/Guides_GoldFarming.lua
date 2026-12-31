local _, NS = ...

-- Dedicated Gold Farming Guides broken down by Class, Spec, and Gear Requirements
-- Supports all 9 classes + universal [Any Class] routes.
function NS:RegisterGoldFarmingGuides()
  -- =========================================================================
  -- UNIVERSAL [ANY CLASS] ROUTES
  -- =========================================================================

  -- 1. Any Class — Noxious Glade & Zul'Mashar (EPL)
  NS:RegisterGuide({
    id = "gold_any_epl_glade",
    title = "[Any Class · Fresh 60] EPL: Noxious Glade & Zul'Mashar",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 56,
    maxLevel = 60,
    desc = "Chill | Any DPS/Tank/Hybrid | Gear: Quest greens/blues OK | Thorium, Chests, Runecloth & lvl 56-59 BoE Epics.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Class, Spec & Gear Requirements",
        text = "Classes: ANY (Paladin/Warlock/Hunter/Mage/Rogue/Warrior/Priest/Druid/Shaman). Gear: Fresh 60 quest greens/blues are plenty. Bring water/food & 25+ empty bag slots. Mining 275+ is a huge bonus here.",
        waypoint = { mapID = 1423, x = 0.802, y = 0.570, label = "Light's Hope Chapel (Prep)" },
      },
      {
        tag = "GOLD", action = "objective", title = "Noxious Glade — 3 Ziggurats Loop (76, 36)",
        text = "Circle the 3 Scourge Ziggurats. Grab every Rich/Small Thorium Vein & Solid Chest. Kill Ghouls/Flayers/Dark Adepts/Shadowmages (LoS casters behind ziggurat walls). Skip Death Singers & road patrols.",
        waypoint = { mapID = 1423, x = 0.760, y = 0.360, label = "Noxious Glade (3 Ziggurats)" },
      },
      {
        tag = "GOLD", action = "objective", title = "Zul'Mashar — Quiet Troll Ruins (67, 15)",
        text = "If Noxious Glade is busy, ride north to Zul'Mashar. Lvl 55-59 non-elite Trolls (Hand of Edward the Odd / Skullflame / Destiny bracket) + Thorium + Chests. Stop low-HP runners & skip Infiltrator Hameya at the pyramid top.",
        waypoint = { mapID = 1423, x = 0.670, y = 0.150, label = "Zul'Mashar Trolls" },
      },
    },
  })

  -- 2. Any Class — The Weeping Cave (WPL All-Melee)
  NS:RegisterGuide({
    id = "gold_any_weeping_cave",
    title = "[Any Class · Fresh 55+] WPL: The Weeping Cave",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 54,
    maxLevel = 60,
    desc = "Very Easy | Any Class/Spec | Gear: Greens/Blues OK | Zero casters! Oozing Bags (Disgusting Oozeling), Behemoths & Thorium.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Class, Spec & Gear Requirements",
        text = "Classes: ANY (especially great for melee/tanks/kiting casters since there are ZERO enemy casters). Gear: Level 54+ quest greens/blues. Bring Cure Disease/Poison or bandages if needed.",
        waypoint = { mapID = 1422, x = 0.635, y = 0.405, label = "The Weeping Cave Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Clear Slimes, Horrors & Rotting Behemoths",
        text = "Kill Rotting Slimes for Oozing Bags (chance at Disgusting Oozeling pet!), Horrors, and lvl 55-57 Rotting Behemoths in the back. Scoop up every Thorium node & Solid Chest inside.",
        waypoint = { mapID = 1422, x = 0.648, y = 0.388, label = "Weeping Cave Interior" },
      },
    },
  })

  -- 3. Any Class — Gathering Loop (Rich Thorium / Arcane Crystals)
  NS:RegisterGuide({
    id = "gold_any_thorium_loop",
    title = "[Any Class · Mining 275+] Rich Thorium & Arcane Crystals",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Chill | Any Class w/ Mining 275+ | Gear: 60% or 100% Mount + Carrot/Mithril Spurs | Arcane Crystals & Blue Sapphires.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Requirements & Mount Speed Prep",
        text = "Req: Mining 275+ (300 ideal). Gear: Any! Equip Carrot on a Stick + Mithril Spurs + Minor Speed/Riding Gloves to beat other miners to nodes. Small Thorium = ~1% Arcane Crystal, Rich Thorium = ~3%.",
        waypoint = { mapID = 1423, x = 0.760, y = 0.360, label = "EPL — Noxious Glade Veins" },
      },
      {
        tag = "GOLD", action = "goto", title = "EPL Loop: Noxious Glade -> Pestilent Scar -> Tyr's Hand",
        text = "Sweep the 3 Ziggurats (76, 36) -> Zul'Mashar hills (67, 15) -> Pestilent Scar (52, 55) -> cliffs outside Tyr's Hand (82, 78).",
        waypoint = { mapID = 1423, x = 0.520, y = 0.550, label = "EPL — Pestilent Scar" },
      },
      {
        tag = "GOLD", action = "goto", title = "Winterspring Loop: Ice Thistle Hills & Gorge",
        text = "If EPL is crowded, fly to Everlook and circle Ice Thistle Hills (69, 43) -> Mazthoril (58, 63) -> Frostwhisper Gorge (61, 71).",
        waypoint = { mapID = 1452, x = 0.690, y = 0.430, label = "Winterspring — Ice Thistle" },
      },
      {
        tag = "GOLD", action = "goto", title = "Silithus Loop: Hives & Twilight Camps",
        text = "Silithus Hives (56, 75) & Twilight Camps (41, 42) have Rich Thorium + lvl 57-60 Twilight Cultists (Encrypted Twilight Texts + top BoE epic bracket).",
        waypoint = { mapID = 1451, x = 0.410, y = 0.420, label = "Silithus — Twilight Camps" },
      },
    },
  })

  -- =========================================================================
  -- PALADIN (PROT AoE) ROUTES
  -- =========================================================================

  -- 4. Paladin (Prot AoE) — Dire Maul East Lashers & Satyrs
  NS:RegisterGuide({
    id = "gold_pal_dme",
    title = "[Paladin · Prot AoE] Solo Instance: Dire Maul East",
    category = "Gold Farming",
    goldClasses = { "PALADIN" },
    minLevel = 58,
    maxLevel = 60,
    desc = "Chill Private Instance | Spec: Prot AoE (11/31/9) | Gear: Plate + Thorium Shield Spike (Krol'dok/Demon Forged ideal).",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Paladin — Prot AoE)",
        text = "Spec: 11/31/9 (Consecration + Blessing of Sanctuary + Holy Shield). Min Gear: 60 dungeon plate + Shield w/ Thorium Shield Spike (Krol'dok 4pc + Demon Forged + Crest of Retribution melts this effortlessly). Bring water & Wizard Oil.",
        waypoint = { mapID = 1444, x = 0.754, y = 0.444, label = "Camp Mojache (Vendor & Repair)" },
      },
      {
        tag = "GOTO", action = "goto", title = "Enter Dire Maul East (59.4, 43.9 Feralas)",
        text = "Ride north into Dire Maul ruins and enter the East conservatory entrance. 100% private instance — zero competition!",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Dire Maul East Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "AoE Garden Lasher Packs",
        text = "Drop into the courtyard and AoE all Lasher packs with Consecration + Holy Shield + Ret Aura + BoS. Loot herbs (Dreamfoil, Gromsblood), vendor greys, greens & Traveler's Backpacks.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "DME Courtyard Lashers" },
      },
      {
        tag = "GOLD", action = "objective", title = "Kill Lvl 57-58 Satyrs & Reset",
        text = "Clear non-boss Satyr packs for Felcloth, Demonic Runes & lvl 57-60 BoE epics (Hand of Edward the Odd, Skullflame). Step outside -> Reset All Instances.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Reset DME Outside" },
      },
    },
  })

  -- 5. Paladin (Prot AoE) — Scarlet Monastery Armory & Cathedral
  NS:RegisterGuide({
    id = "gold_pal_sm",
    title = "[Paladin · Prot AoE] Solo Instance: SM Armory & Cath",
    category = "Gold Farming",
    goldClasses = { "PALADIN" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Very Easy Private Instance | Spec: Prot AoE | Gear: Any lvl 55+ Plate + Shield Spike | Zero-death Silk, greens & vendor gold.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Paladin — Prot AoE)",
        text = "Spec: Any Prot build with Consecration + Blessing of Sanctuary. Min Gear: Fresh 55-60 plate + Thorium Shield Spike (optional Weapon Chain for disarmers). Clear 40+ bag slots!",
        waypoint = { mapID = 1420, x = 0.854, y = 0.324, label = "Scarlet Monastery" },
      },
      {
        tag = "GOLD", action = "objective", title = "Melt SM Armory & Cathedral",
        text = "Gather massive packs in Armory (2-3 pulls) and Cathedral courtyard, melt with Consecration + Shield Spike + Ret Aura. Loot Silk Cloth, greens, blues & high-vendor weapons, then reset outside.",
        waypoint = { mapID = 1420, x = 0.856, y = 0.316, label = "SM Armory / Cathedral" },
      },
    },
  })

  -- =========================================================================
  -- MAGE (FROST AoE) ROUTES
  -- =========================================================================

  -- 6. Mage (Frost AoE) — DME Lashers & Maraudon / SM AoE
  NS:RegisterGuide({
    id = "gold_mage_frost_aoe",
    title = "[Mage · Frost AoE] Solo Instance: DME Lashers & Maraudon",
    category = "Gold Farming",
    goldClasses = { "MAGE" },
    minLevel = 56,
    maxLevel = 60,
    desc = "High Gold Private Instance | Spec: Deep Frost (Imp. Blizzard + Ice Barrier) | Gear: 'of the Eagle' Int/Stam greens/blues (5.5k+ mana).",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Mage — Frost AoE)",
        text = "Spec: Deep Frost (Improved Blizzard 3/3, Permafrost 3/3, Ice Barrier, Cold Snap, Arcane Concentration). Min Gear: Fresh 60 'of the Eagle' (Int/Stam) greens/blues aiming for 5,500+ mana. Bring Ice Armor & Mana Ruby/Citrine.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Dire Maul East Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "DME Lasher Pulls (Arcane Explosion / Blizzard)",
        text = "Pop Ice Barrier + Mana Shield, body-pull 1-2 Lasher packs together, Frost Nova, step back -> Flamestrike + Cone of Cold + Arcane Explosion. Loot herbs, greys, greens & Traveler's Backpacks, then reset!",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "DME Courtyard Lashers" },
      },
      {
        tag = "GOLD", action = "objective", title = "Alternative: Maraudon Purple/Orange AoE",
        text = "Enter Maraudon (29.1, 62.5 Desolace) to kite-Blizzard snakes, larvas & satyrs for Solid Stone, Elemental Earth, Ghost Mushrooms & huge vendor/cloth volume.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Entrance" },
      },
    },
  })

  -- =========================================================================
  -- WARLOCK (AFFLICTION / DEMO) ROUTES
  -- =========================================================================

  -- 7. Warlock — Maraudon Princess/Elementals & DME Satyrs
  NS:RegisterGuide({
    id = "gold_lock_mara_dme",
    title = "[Warlock · Affliction/Demo] Solo: Maraudon & DME Satyrs",
    category = "Gold Farming",
    goldClasses = { "WARLOCK" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Chill Private Instance | Spec: Affliction Drain-Tank or Demo Soul Link | Gear: Fresh 60 Shadow/Stam/Int greens/blues.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Warlock)",
        text = "Spec: Affliction (Siphon Life + Fel Concentration + Dark Pact) or Demo (Soul Link). Min Gear: Quest greens/blues with Stamina/Int/Shadow Power (Minor Speed on boots helps kiting!). Bring Soul Shards & Voidwalker/Imp.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Maraudon: Rock Elementals & Princess/Tinkerer",
        text = "Clear Maraudon Rock Elementals (Elemental Earth + Solid Stone) and kite-DoT Tinkerer Gizlock & Princess Theradras for guaranteed 4-6g vendor blues + BoEs every run!",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Solo Bosses" },
      },
      {
        tag = "GOLD", action = "objective", title = "Alternative: Dire Maul East Satyrs (Felcloth & Runes)",
        text = "Use Enslave Demon on a DME Satyr to tank/kill other Satyrs effortlessly! Drops Felcloth, Demonic Runes, Runecloth & lvl 57-60 BoE epics (Hand of Edward the Odd).",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Dire Maul East Satyrs" },
      },
    },
  })

  -- =========================================================================
  -- HUNTER (BM / MM) ROUTES
  -- =========================================================================

  -- 8. Hunter — Dire Maul North Tribute & Maraudon Princess
  NS:RegisterGuide({
    id = "gold_hunter_dmn_mara",
    title = "[Hunter · BM/MM] Solo Instance: Maraudon & DM North",
    category = "Gold Farming",
    goldClasses = { "HUNTER" },
    minLevel = 58,
    maxLevel = 60,
    desc = "Top Solo Gold | Spec: BM (easy) or MM (DMN Tribute) | Gear: Fresh 60 blues + Pet food + Invis/Swiftness potions for DMN.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Hunter)",
        text = "Spec: Beast Mastery (easiest for Maraudon) or MM/Surv with Improved Feign Death (for DM North Tribute). Min Gear: Fresh 60 dungeon blues (Warmonger/Barbarous Blade/Crossbow). Bring arrows, pet food & Minor Speed boots.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Entrance" },
      },
      {
        tag = "GOLD", action = "objective", title = "Chill Route: Maraudon Princess + Rotgrip + Gizlock",
        text = "Use Scepter of Celebras to skip straight to Inner Maraudon. Pet-tank + kite Princess Theradras, Tinkerer Gizlock & Rotgrip for 10-15g in guaranteed vendor blues per 12-min run.",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Inner" },
      },
      {
        tag = "GOLD", action = "objective", title = "Advanced Route: Dire Maul North Tribute Solo",
        text = "Bring Seaforium/Key + Large/Lesser Invisibility Potion to stealth/FD past guards, solo King Gordok with pet pull + ledge kiting, and loot the Gordok Tribute Chest (Major Mana/Health pots + blues + Ace of Warlords!).",
        waypoint = { mapID = 1444, x = 0.625, y = 0.249, label = "Dire Maul North Entrance" },
      },
    },
  })

  -- =========================================================================
  -- ROGUE & DRUID (STEALTH) ROUTES
  -- =========================================================================

  -- 9. Rogue / Druid — BRD Pickpocket / Coffer & Stealth Mining
  NS:RegisterGuide({
    id = "gold_stealth_brd",
    title = "[Rogue / Druid · Stealth] Solo: BRD Pickpocket & Coffers",
    category = "Gold Farming",
    goldClasses = { "ROGUE", "DRUID" },
    minLevel = 54,
    maxLevel = 60,
    desc = "Zero-Gear Stealth Gold | Spec: Sub/Combat Rogue or Feral Druid | Gear: Naked/Greens OK for Pickpocket! Raw gold, lockboxes & Dark Iron.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Rogue / Druid Stealth)",
        text = "Rogue: Master of Deception (Subtlety) + Preparation — can literally farm BRD Pickpocket in lvl 54 greens! Druid: Feral Stealth + Mining/Herb for private Dark Iron Ore / Ghost Mushroom stealth runs.",
        waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "Blackrock Mountain — BRD" },
      },
      {
        tag = "GOLD", action = "objective", title = "Rogue: BRD Arena + Bar Pickpocket & Coffer Loop",
        text = "Stealth through the Prison -> Ring of Law crowd -> Grim Guzzler bar pickpocketing every Dark Iron Dwarf for raw silver, Heavy Junkboxes, Healing Potions & Relic Coffer Keys. Reset & repeat!",
        waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "BRD Stealth Loop" },
      },
      {
        tag = "GOLD", action = "objective", title = "Druid: Stealth Mining/Herbing in Maraudon / DME / SM",
        text = "Stealth past all trash in Maraudon (Ghost Mushrooms + Mithril/Truesilver) or SM Graveyard (Grave Moss + Fadeleaf) or DME (Dreamfoil + Gromsblood + Thorium) with zero combat!",
        waypoint = { mapID = 1443, x = 0.291, y = 0.625, label = "Maraudon Stealth Gather" },
      },
    },
  })

  -- =========================================================================
  -- PRIEST / CASTER ROUTES
  -- =========================================================================

  -- 10. Priest / Caster — DME Lashers (Holy Nova) & Felwood Satyrs
  NS:RegisterGuide({
    id = "gold_priest_caster",
    title = "[Priest / Caster] DME Holy Nova & Felwood Satyrs",
    category = "Gold Farming",
    goldClasses = { "PRIEST", "MAGE", "WARLOCK", "DRUID", "SHAMAN" },
    minLevel = 55,
    maxLevel = 60,
    desc = "Chill | Spec: Holy/Disc (Holy Nova) or Shadow/Ele/Balance | Gear: 5.5k+ Mana for DME, or quest greens/blues for Felwood Satyrs.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Priest / Caster)",
        text = "Priest DME Lashers: Holy Nova + Power Word: Shield + 5,500+ mana (pre-raid Int/Spirit gear). Shadow Priest / Ele Shaman / Boomkin: Quest greens/blues are plenty for Felwood Satyrs.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "Dire Maul East (Holy Nova)" },
      },
      {
        tag = "GOLD", action = "objective", title = "Priest: DME Lashers (Holy Nova Spam)",
        text = "Power Word: Shield up, pull 1 Lasher pack, spam Holy Nova (heals you while melting them with zero pushback!). Drink between pulls, loot herbs/greens/greys, reset.",
        waypoint = { mapID = 1444, x = 0.594, y = 0.439, label = "DME Courtyard Lashers" },
      },
      {
        tag = "GOLD", action = "objective", title = "All Casters: Felwood Satyrs (Felcloth & Demonic Runes)",
        text = "Farm Jadefire Run (42, 18) or Jaedenar Satyrs in Felwood — easy lvl 52-55 non-elites that drop Felcloth, Demonic Runes, Runecloth & greens.",
        waypoint = { mapID = 1448, x = 0.420, y = 0.180, label = "Felwood — Jadefire Run" },
      },
    },
  })

  -- =========================================================================
  -- MELEE DPS / TANK (WARRIOR / RET / ENHANCE / ROGUE) OPEN-WORLD ROUTES
  -- =========================================================================

  -- 11. Melee / Tank — Hearthglen, Crusader Tower & Tyr's Hand
  NS:RegisterGuide({
    id = "gold_melee_scarlet",
    title = "[Warrior / Ret / Melee] Hearthglen, Crusader & Tyr's Hand",
    category = "Gold Farming",
    goldClasses = { "WARRIOR", "PALADIN", "ROGUE", "SHAMAN", "DRUID" },
    minLevel = 57,
    maxLevel = 60,
    desc = "Medium-Hard | Spec: Arms/Fury, Ret, Prot, Combat, Enhance | Gear: Pre-raid blues + solid weapon + Bandages/Food.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Spec & Gear Check (Melee / Tank)",
        text = "Classes: Warrior, Paladin (Ret/Prot), Rogue, Enhance Shaman, Feral Druid. Min Gear: Level 58+ dungeon blues & a strong weapon (for Tyr's Hand elites, solid plate/leather + Healing Pots & Heavy Runecloth Bandages).",
        waypoint = { mapID = 1422, x = 0.550, y = 0.230, label = "WPL — Crusader Watchtower" },
      },
      {
        tag = "GOLD", action = "objective", title = "Crusader Tower (55, 23 WPL) & Hearthglen Workers",
        text = "Kill non-elite Scarlet Spellbinders at the watchtower for Formula: Enchant Weapon - Crusader! If camped, head north into Hearthglen (45.5, 16.5) for fast Scarlet Workers (Runecloth + Skullflame/Destiny/Stockade Pauldrons).",
        waypoint = { mapID = 1422, x = 0.455, y = 0.165, label = "Hearthglen — Scarlet Workers" },
      },
      {
        tag = "GOLD", action = "objective", title = "Geared 60s: Tyr's Hand Courtyard Elites (83, 81 EPL)",
        text = "Focus melee elites (Praetorians, Wardens, Cavaliers) — interrupt/stop runners at 25% HP! Only pull Scarlet Archmages solo with Fire Resist / interrupts ready. Check wall corners & Abbey for Rich Thorium Veins.",
        waypoint = { mapID = 1423, x = 0.830, y = 0.810, label = "Tyr's Hand Courtyard" },
      },
    },
  })

  -- =========================================================================
  -- ELEMENTAL & MATS FARM (ANY DPS / HYBRID — GREAT FOR ALTS 45-60)
  -- =========================================================================

  -- 12. Any DPS/Hybrid (45-60) — Elemental Earth, Fire & Twilight Texts
  NS:RegisterGuide({
    id = "gold_any_elementals",
    title = "[Any Class · Lv 45-60] Elemental Earth & Silithus Cultists",
    category = "Gold Farming",
    goldClasses = { "ALL" },
    minLevel = 45,
    maxLevel = 60,
    desc = "Easy | Any Class/Spec (great for alts 45+!) | Gear: Leveling greens OK | Elemental Earth, Solid Stone & Twilight Texts.",
    steps = {
      {
        tag = "GOLD", action = "goto", title = "Class, Spec & Gear Requirements",
        text = "Classes: ANY (works great even on leveling alts Lv 45-55!). Gear: Standard leveling greens/blues. Elemental Earth & Encrypted Twilight Texts always sell fast on the AH.",
        waypoint = { mapID = 1418, x = 0.170, y = 0.780, label = "Badlands — Rock Elementals" },
      },
      {
        tag = "GOLD", action = "objective", title = "Lv 45-55: Badlands Rock Elementals (Elemental Earth)",
        text = "Farm Greater Rock Elementals in southwest Badlands (17, 78) or Arathi Highlands (Circle of Outer Binding 52, 50) for high-value Elemental Earth & Solid Stone.",
        waypoint = { mapID = 1418, x = 0.170, y = 0.780, label = "Badlands Elementals" },
      },
      {
        tag = "GOLD", action = "objective", title = "Lv 57-60: Silithus Twilight Cultists (Texts & Epics)",
        text = "Farm lvl 57-60 non-elite Twilight Cultists in Silithus camps (41, 42 / 26, 35) for Encrypted Twilight Texts, Twilight Cultist sets, Runecloth & full lvl 57-60 BoE epic chances (Hand of Edward the Odd).",
        waypoint = { mapID = 1451, x = 0.410, y = 0.420, label = "Silithus — Twilight Camps" },
      },
    },
  })
end
