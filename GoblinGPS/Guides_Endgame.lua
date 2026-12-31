local _, NS = ...

function NS:RegisterEndgameGuides()
  local fac = self:GetPlayerFaction()
  local isHorde = (fac == "Horde")

  -- 1. Onyxia's Lair Attunement (Horde & Alliance)
  local onySteps
  if isHorde then
    onySteps = {
      {
        tag = "DUNGEON",
        title = "1. Warlord's Command (LBRS)",
        questId = 4903,
        text = "Kill Highlord Omokk, War Master Voone, and Overlord Wyrmthalak in LBRS, and loot Important Blackrock Documents. Starts from Warlord Goretooth in Kargath, Badlands.",
        waypoint = { mapID = 1418, x = 0.058, y = 0.475, label = "Warlord Goretooth — Kargath", npc = "Warlord Goretooth" },
        npc = "Warlord Goretooth",
      },
      {
        tag = "GOTO",
        title = "2. Eitrigg's Wisdom",
        questId = 4941,
        text = "Travel to Orgrimmar and speak with Eitrigg inside Grommash Hold, then talk to Thrall.",
        waypoint = { mapID = 1454, x = 0.344, y = 0.391, label = "Eitrigg — Orgrimmar", npc = "Eitrigg" },
        npc = "Eitrigg",
      },
      {
        tag = "RAID",
        title = "3. For The Horde! (UBRS)",
        questId = 4974,
        text = "Slay Warchief Rend Blackhand in Upper Blackrock Spire and return his head to Thrall in Orgrimmar.",
        waypoint = { mapID = 1454, x = 0.317, y = 0.378, label = "Thrall — Orgrimmar", npc = "Thrall" },
        npc = "Thrall",
      },
      {
        tag = "GOTO",
        title = "4. What the Wind Carries -> The Champion of the Horde",
        questId = 6566,
        altQuestIds = { 6567 },
        text = "Listen to Thrall, then travel to Rexxar patrolling the road between Stonetalon Pass and Feralas in Desolace.",
        waypoint = { mapID = 1443, x = 0.560, y = 0.480, label = "Rexxar — Desolace Patrol", npc = "Rexxar" },
        npc = "Rexxar",
      },
      {
        tag = "GOTO",
        title = "5. Mistress of Deception -> Oculus Illusions",
        questId = 6568,
        altQuestIds = { 6569 },
        text = "Visit Myranda the Hag in Western Plaguelands (50.8, 77.8), then collect 20 Black Dragonspawn Eyes in UBRS.",
        waypoint = { mapID = 1422, x = 0.508, y = 0.778, label = "Myranda the Hag — WPL", npc = "Myranda the Hag" },
        npc = "Myranda the Hag",
      },
      {
        tag = "QUEST",
        title = "6. Emberstrife & The Test of Skulls",
        questId = 6570,
        anyQuestIds = { 6582, 6583, 6584, 6585 },
        text = "Wear the Amulet of Draconic Subversion and visit Emberstrife in Dustwallow Marsh. Kill Scryer (Winterspring), Somnus (Swamp of Sorrows), Chronalis (Tanaris), and Axtroz (Wetlands).",
        waypoint = { mapID = 1445, x = 0.568, y = 0.872, label = "Emberstrife — Dustwallow Marsh", npc = "Emberstrife" },
        npc = "Emberstrife",
      },
      {
        tag = "GOTO",
        title = "7. Ascension... -> Blood of the Black Dragon Champion",
        questId = 6601,
        altQuestIds = { 6602 },
        text = "Return to Rexxar, kill General Drakkisath in UBRS for his blood, and bring it back to Rexxar to receive your Drakefire Amulet!",
        waypoint = { mapID = 1443, x = 0.560, y = 0.480, label = "Rexxar — Desolace Patrol", npc = "Rexxar" },
        npc = "Rexxar",
      },
    }
  else
    onySteps = {
      {
        tag = "QUEST",
        title = "1. Dragonkin Menace (Burning Steppes)",
        questId = 4182,
        text = "Pick up Dragonkin Menace from Helendis Riverhorn at Morgan's Vigil and slay Black Broodlings, Dragonspawn, Drakes, and Wyrmkin.",
        waypoint = { mapID = 1428, x = 0.858, y = 0.690, label = "Helendis Riverhorn — Morgan's Vigil", npc = "Helendis Riverhorn" },
        npc = "Helendis Riverhorn",
      },
      {
        tag = "GOTO",
        title = "2. The True Masters Chain (Lakeshire -> Stormwind)",
        questId = 4183,
        altQuestIds = { 4184, 4185, 4186, 4223, 4224 },
        text = "Deliver the report through Magistrate Solomon (Lakeshire), Highlord Bolvar Fordragon, Lady Katrana Prestor, and Marshal Maxwell (Morgan's Vigil).",
        waypoint = { mapID = 1433, x = 0.300, y = 0.444, label = "Magistrate Solomon — Lakeshire", npc = "Magistrate Solomon" },
        npc = "Magistrate Solomon",
      },
      {
        tag = "DUNGEON",
        title = "3. Marshal Windsor & Abandoned Hope (BRD)",
        questId = 4241,
        altQuestIds = { 4242, 4264, 4282 },
        text = "Enter Blackrock Depths, find Marshal Windsor in the Detention Block, loot A Crumpled Up Note from trash, and defeat General Angerforge & Golem Lord Argelmach.",
        waypoint = { mapID = 1427, x = 0.348, y = 0.840, label = "Blackrock Mountain Entrance" },
        npc = "Marshal Windsor",
      },
      {
        tag = "DUNGEON",
        title = "4. Jail Break! (BRD Escort)",
        questId = 4322,
        text = "Escort Marshal Windsor out of the Blackrock Depths prison. Return to Marshal Maxwell at Morgan's Vigil.",
        waypoint = { mapID = 1428, x = 0.847, y = 0.690, label = "Marshal Maxwell — Morgan's Vigil", npc = "Marshal Maxwell" },
        npc = "Marshal Maxwell",
      },
      {
        tag = "QUEST",
        title = "5. Stormwind Rendezvous & The Great Masquerade",
        questId = 6402,
        altQuestIds = { 6403 },
        text = "Meet Squire Rowe at the Stormwind gates, escort Marshal Windsor to Stormwind Keep, and defeat the Dragonkin guards.",
        waypoint = { mapID = 1453, x = 0.784, y = 0.178, label = "Stormwind Keep — Bolvar Fordragon", npc = "Highlord Bolvar Fordragon" },
        npc = "Highlord Bolvar Fordragon",
      },
      {
        tag = "RAID",
        title = "6. The Dragon's Eye -> Drakefire Amulet (UBRS)",
        questId = 6501,
        altQuestIds = { 6502 },
        text = "Visit Haleh at the top of Mazthoril cave in Winterspring, kill General Drakkisath in UBRS for his blood, and return to Haleh for your Drakefire Amulet!",
        waypoint = { mapID = 1452, x = 0.544, y = 0.512, label = "Haleh — Mazthoril, Winterspring", npc = "Haleh" },
        npc = "Haleh",
      },
    }
  end

  NS:RegisterGuide({
    id = "onyxia_attune",
    title = "Onyxia's Lair Attunement (" .. fac .. ")",
    category = "Attunements & Raids",
    desc = "Complete step-by-step chain to unlock the Drakefire Amulet.",
    steps = onySteps,
  })

  -- 2. Molten Core & Blackwing Lair Attunements
  NS:RegisterGuide({
    id = "mc_bwl_attune",
    title = "Molten Core & BWL Attunements",
    category = "Attunements & Raids",
    desc = "Quick unlock guide for both Blackrock Mountain raids.",
    steps = {
      {
        tag = "DUNGEON",
        title = "Molten Core: Attunement to the Core",
        questId = 7848,
        text = "Speak to Lothos Riftwaker in Blackrock Mountain (down the chains near the Molten Core window), enter BRD, grab a Core Fragment near the MC portal inside, and return to Lothos.",
        waypoint = { mapID = 1428, x = 0.295, y = 0.376, label = "Blackrock Mountain — Burning Steppes" },
        npc = "Lothos Riftwaker",
      },
      {
        tag = "DUNGEON",
        title = "BWL: Blackhand's Command",
        questId = 7761,
        text = "Kill Scarshield Quartermaster on the ledge right outside the LBRS/UBRS entrance to loot Blackhand's Command, clear UBRS, and touch the Orb of Command behind General Drakkisath.",
        waypoint = { mapID = 1427, x = 0.348, y = 0.840, label = "Scarshield Quartermaster — BRM", npc = "Scarshield Quartermaster" },
        npc = "Scarshield Quartermaster",
      },
    },
  })

  -- 3. WoW Forever Exclusive Raids & Dungeons
  NS:RegisterGuide({
    id = "forever_raids_dungeons",
    title = "WoW Forever Raids & New Dungeons",
    category = "Attunements & Raids",
    desc = "Quest chains for Hyjal Summit & Barrow Deeps plus exact entrance pins for all 6 new WoW Forever dungeons.",
    steps = {
      {
        tag = "FOREVER",
        title = "Hyjal Summit: The Gods of the Summit",
        questId = 93314,
        text = "WoW Forever raid chain inside Hyjal Summit (leading into The Darkness Below -> 99602).",
        waypoint = { mapID = 2482, x = 0.686, y = 0.476, label = "Mount Hyjal — Loren Ravenlock", npc = "Loren Ravenlock" },
        npc = "Loren Ravenlock",
      },
      {
        tag = "FOREVER",
        title = "Hyjal Summit: The Darkness Below",
        questId = 99600,
        altQuestIds = { 99602 },
        text = "Follow-up WoW Forever chain connecting Hyjal Summit and the depths below.",
        waypoint = { mapID = 2482, x = 0.686, y = 0.476, label = "Mount Hyjal" },
      },
      {
        tag = "FOREVER",
        title = "Barrow Deeps: Secret of the Barrow Deeps",
        questId = 97252,
        altQuestIds = { 96265, 96266 },
        text = "Starts from the Corrupted Gemstone inside Barrow Deeps.",
        waypoint = { mapID = 2482, x = 0.686, y = 0.476, label = "Mount Hyjal / Barrow Deeps" },
      },
      {
        tag = "FOREVER",
        title = "Barrow Deeps: The Darkened Glaive",
        questId = 97273,
        altQuestIds = { 97269, 97272 },
        text = "Starts from Sonya's Darkened Glaive (dropped by Sonya Darkhallow in Barrow Deeps).",
        waypoint = { mapID = 2482, x = 0.686, y = 0.476, label = "Mount Hyjal / Barrow Deeps" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: Shaper's Terrace (Un'Goro)",
        text = "Northern rim of Un'Goro Crater, on the hill right above Marshal's Refuge. Drops Tier 1 Chest quest hearts!",
        waypoint = { mapID = 1449, x = 0.481, y = 0.061, label = "Shaper's Terrace Entrance" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: Krol'dok Stronghold (Riverglades)",
        text = "Northern Riverglades, on the hill above Sunnyglade.",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Entrance" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: Alcaz Prison (Dustwallow)",
        text = "From the Alcaz Island dock, follow the path up the hill to the prison at the north end.",
        waypoint = { mapID = 1445, x = 0.753, y = 0.141, label = "Alcaz Prison Entrance" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: Blackmaw Hold (Azshara)",
        text = "Western Azshara furbolg stronghold dungeon.",
        waypoint = { mapID = 1447, x = 0.386, y = 0.332, label = "Blackmaw Hold Entrance" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: City of Dalaran (Alterac)",
        text = "Enter through the city sewers on the western edge of Dalaran.",
        waypoint = { mapID = 1416, x = 0.085, y = 0.593, label = "City of Dalaran Entrance" },
      },
      {
        tag = "DUNGEON",
        title = "Entrance: The Drowned City (Stranglethorn)",
        text = "Underwater entrance off the western coast of Stranglethorn Vale.",
        waypoint = { mapID = 1434, x = 0.214, y = 0.279, label = "The Drowned City Entrance" },
      },
    },
  })
end
