local _, NS = ...

-- Dedicated WoW Forever Custom Zones, Custom Dungeons & Custom Endgame Guides
-- (Content unique to WoW Forever 1.60.1 that standard Classic guides don't cover!)
function NS:RegisterForeverCustomGuides()
  local fac = NS:GetPlayerFaction()
  local isHorde = (fac ~= "Alliance")

  -- 1. The Riverglades (Lv 35-45 Custom Zone & Krol'dok Stronghold)
  NS:RegisterGuide({
    id = "forever_riverglades",
    title = "Zone: The Riverglades (Lv 35-45) & Krol'dok",
    category = "WoW Forever",
    minLevel = 35,
    maxLevel = 46,
    desc = "Full WoW Forever custom outdoor zone (east of Redridge/Swamp of Sorrows) — Rog'mar / Farholde Keep hubs & Krol'dok Stronghold!",
    steps = {
      {
        tag = "FOREVER", action = "goto", title = "Travel to The Riverglades (Eastern Kingdoms)",
        text = isHorde
          and "Fly to Stonard (Swamp of Sorrows) or Grom'gol (STV) and head northeast into The Riverglades toward the Horde hub Rog'mar."
          or  "Fly to Lakeshire (Redridge) or Darkshire (Duskwood) and head east into The Riverglades toward the Alliance hub Farholde Keep.",
        waypoint = isHorde
          and { mapID = 1435, x = 0.461, y = 0.548, label = "Stonard -> The Riverglades" }
          or  { mapID = 1433, x = 0.306, y = 0.594, label = "Lakeshire -> The Riverglades" },
      },
      {
        tag = "GOTO", action = "goto", title = isHorde and "Unlock Rog'mar Hub & Flight Path" or "Unlock Farholde Keep Hub & Flight Path",
        text = isHorde
          and "Enter The Riverglades (map 2548), grab the Rog'mar Flight Path & Innkeeper, and pick up all opening quests in camp."
          or  "Enter The Riverglades (map 2548), grab the Farholde Keep Flight Path & Innkeeper, and pick up all opening quests in camp.",
        waypoint = { mapID = 2548, x = 0.500, y = 0.500, label = isHorde and "Rog'mar — Riverglades" or "Farholde Keep — Riverglades" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear Riverglades Riverbanks & Camps (Lv 35-42)",
        text = "Work outward from your faction hub clearing the river valley quest hubs — super dense XP, great green/blue gear upgrades, and high gold/hr for your Level 40 mount!",
        waypoint = { mapID = 2548, x = 0.450, y = 0.420, label = "Riverglades Quest Loops" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Dungeon: Krol'dok Stronghold (Lv 40-47)",
        text = "Head to northern Riverglades on the hill above Sunnyglade (37.5, 37.3) to enter Krol'dok Stronghold! Drops the famous Krol'dok plate AoE set (Helm, Shoulders, Legs, Gloves) & strong 40-47 blues.",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Entrance" },
      },
    },
  })

  -- 2. City of Dalaran (Lv 28-35 Custom Dungeon)
  NS:RegisterGuide({
    id = "forever_dalaran_dungeon",
    title = "Dungeon: City of Dalaran (Lv 28-35)",
    category = "WoW Forever",
    minLevel = 28,
    maxLevel = 36,
    desc = "WoW Forever custom 5-man dungeon under Dalaran in Alterac Mountains — pre-quests, sewer entrance & caster/melee drops.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = isHorde and "Grab Dalaran Quests at Tarren Mill" or "Grab Dalaran Quests at Southshore",
        text = isHorde
          and "Check Tarren Mill (62.3, 20.3 Hillsbrad) for Dalaran dungeon quests before riding north into Alterac Mountains."
          or  "Check Southshore (49.3, 52.3 Hillsbrad) for Dalaran dungeon quests before riding north into Alterac Mountains.",
        waypoint = isHorde
          and { mapID = 1424, x = 0.623, y = 0.203, label = "Tarren Mill — Dalaran Quests" }
          or  { mapID = 1424, x = 0.493, y = 0.523, label = "Southshore — Dalaran Quests" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Enter City of Dalaran Sewers (8.5, 59.3 Alterac)",
        text = "Ride northwest along the Dalaran crater rim in Alterac Mountains and enter the western city sewer grate at (8.5, 59.3). Watch for arcane casters & interrupts inside!",
        waypoint = { mapID = 1416, x = 0.085, y = 0.593, label = "City of Dalaran Entrance" },
      },
    },
  })

  -- 3. The Drowned City (Lv 35-42 Custom Dungeon)
  NS:RegisterGuide({
    id = "forever_drowned_city",
    title = "Dungeon: The Drowned City (Lv 35-42)",
    category = "WoW Forever",
    minLevel = 35,
    maxLevel = 43,
    desc = "Underwater Naga/ruins 5-man off the coast of Stranglethorn Vale — great pre-40 blues and gold!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Prep Water Breathing & Travel to STV Coast",
        text = "Bring Elixir of Water Breathing (or a Warlock/Shaman/Undead!) and head to the western coast of Stranglethorn Vale near Grom'gol Base Camp (32.5, 29.4).",
        waypoint = { mapID = 1434, x = 0.325, y = 0.294, label = "Grom'gol Base Camp — STV" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Dive to The Drowned City Entrance (21.4, 27.9 STV)",
        text = "Swim west off the coast of Grom'gol and dive down to the sunken ruins portal at (21.4, 27.9 STV).",
        waypoint = { mapID = 1434, x = 0.214, y = 0.279, label = "The Drowned City Entrance" },
      },
    },
  })

  -- 4. Alcaz Prison (Lv 48-55 Custom Dungeon)
  NS:RegisterGuide({
    id = "forever_alcaz_prison",
    title = "Dungeon: Alcaz Prison (Lv 48-55)",
    category = "WoW Forever",
    minLevel = 48,
    maxLevel = 60,
    desc = "WoW Forever 5-man prison dungeon on Alcaz Island off Dustwallow Marsh — home of The Questioner & Varian lore!",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Dustwallow Marsh Coast",
        text = isHorde
          and "Fly to Brackenwall Village (35.6, 31.9 Dustwallow Marsh) and ride/swim northeast across the bay toward Alcaz Island."
          or  "Fly to Theramore Isle (67.5, 51.3 Dustwallow Marsh) and swim north across the channel to Alcaz Island.",
        waypoint = isHorde
          and { mapID = 1445, x = 0.356, y = 0.319, label = "Brackenwall Village FP" }
          or  { mapID = 1445, x = 0.675, y = 0.513, label = "Theramore Isle FP" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Enter Alcaz Prison (77.5, 17.5 Dustwallow)",
        text = "Clear or swim around the Naga/Hydras on Alcaz Island to reach the Alcaz Prison entrance (77.5, 17.5). Watch for The Questioner (drops Girdle of Extracted Answers!).",
        waypoint = { mapID = 1445, x = 0.775, y = 0.175, label = "Alcaz Prison Entrance" },
      },
    },
  })

  -- 5. Endgame Custom Dungeons: Blackmaw Hold & Shaper's Terrace (Lv 55-60)
  NS:RegisterGuide({
    id = "forever_endgame_dungeons",
    title = "Endgame Dungeons: Blackmaw Hold & Shaper's Terrace",
    category = "WoW Forever",
    minLevel = 55,
    maxLevel = 60,
    desc = "Level 60 WoW Forever custom 5-man dungeons for pre-raid BiS gear, custom recipes & Merchant's Favor!",
    steps = {
      {
        tag = "FOREVER", action = "dungeon", title = "Blackmaw Hold (Lv 55-60 — Azshara)",
        text = "Fly to Valormok / Talrendis Point in Azshara and head north to Blackmaw Hold (38.6, 33.2 Azshara). Great pre-raid 60 upgrades!",
        waypoint = { mapID = 1447, x = 0.386, y = 0.332, label = "Blackmaw Hold Entrance" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Shaper's Terrace (Lv 60 — Un'Goro Crater)",
        text = "Fly to Marshal's Refuge in northern Un'Goro Crater and head just east to the Titan entrance of Shaper's Terrace (48.1, 6.1 Un'Goro).",
        waypoint = { mapID = 1449, x = 0.481, y = 0.061, label = "Shaper's Terrace Entrance" },
      },
    },
  })

  -- 6. Mount Hyjal (Lv 60 Custom Zone & Hyjal Summit 20-Man Raid)
  NS:RegisterGuide({
    id = "forever_mount_hyjal",
    title = "Endgame Zone & Raid: Mount Hyjal (Lv 60)",
    category = "WoW Forever",
    minLevel = 60,
    maxLevel = 60,
    desc = "Open-world Level 60 Mount Hyjal zone (south of Winterspring) and Hyjal Summit 20-player endgame raid.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Fly to Everlook (Winterspring)",
        text = "Fly to Everlook (60.5, 36.3 Winterspring), repair, stock consumables, and ride south through Darkwhisper Gorge.",
        waypoint = { mapID = 1452, x = 0.605, y = 0.363, label = "Everlook FP — Winterspring" },
      },
      {
        tag = "FOREVER", action = "goto", title = "Enter Mount Hyjal (Southern Winterspring 60.2, 87.5)",
        text = "Follow the southern road through Darkwhisper Gorge to the Mount Hyjal gate (60.2, 87.5 Winterspring) to enter the Level 60 Mount Hyjal zone (map 2482).",
        waypoint = { mapID = 1452, x = 0.602, y = 0.875, label = "Mount Hyjal Gate" },
      },
      {
        tag = "RAID", action = "dungeon", title = "Hyjal Summit (20-Man Endgame Raid)",
        text = "Explore Mount Hyjal's Level 60 quest hubs & gather with your 20-man raid at Hyjal Summit inside Mount Hyjal!",
        waypoint = { mapID = 2482, x = 0.500, y = 0.500, label = "Mount Hyjal — Hyjal Summit" },
      },
    },
  })
end
