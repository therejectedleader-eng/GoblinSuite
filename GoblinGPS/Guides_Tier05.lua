local _, NS = ...

-- Verified WoW Forever Tier 0.5 (Dungeon Set 2) & Tier 0 Checklist Data
-- Includes Horde Paladin (97411-97414), Alliance Shaman (97447-97450), and Forever's Ash of Asharell (279415).
local EP = {
  Alliance = { DRUID = 84147, HUNTER = 84148, MAGE = 84149, PALADIN = 84150, PRIEST = 84151, ROGUE = 84152, WARLOCK = 84153, WARRIOR = 84154, SHAMAN = 97447 },
  Horde = { DRUID = 84155, HUNTER = 84156, MAGE = 84157, PRIEST = 84158, ROGUE = 84159, SHAMAN = 84160, WARLOCK = 84161, WARRIOR = 84162, PALADIN = 97411 },
}
local JC = {
  Alliance = { DRUID = 84163, HUNTER = 84164, MAGE = 84165, PALADIN = 84166, PRIEST = 84167, ROGUE = 84168, WARLOCK = 84169, WARRIOR = 84170, SHAMAN = 97448 },
  Horde = { DRUID = 84171, HUNTER = 84172, MAGE = 84173, PRIEST = 84174, ROGUE = 84175, SHAMAN = 84176, WARLOCK = 84177, WARRIOR = 84178, PALADIN = 97412 },
}
local PW = {
  Alliance = { DRUID = 84179, HUNTER = 84180, MAGE = 84181, PALADIN = 84182, PRIEST = 84183, ROGUE = 84184, WARLOCK = 84185, WARRIOR = 84186, SHAMAN = 97449 },
  Horde = { DRUID = 84187, HUNTER = 84188, MAGE = 84189, PRIEST = 84190, ROGUE = 84191, SHAMAN = 84192, WARLOCK = 84193, WARRIOR = 84194, PALADIN = 97413 },
}
local SB = {
  Alliance = { DRUID = 84195, HUNTER = 84196, MAGE = 84197, PALADIN = 84198, PRIEST = 84199, ROGUE = 84200, WARLOCK = 84201, WARRIOR = 84202, SHAMAN = 97450 },
  Horde = { DRUID = 84203, HUNTER = 84204, MAGE = 84205, PRIEST = 84206, ROGUE = 84207, SHAMAN = 84208, WARLOCK = 84209, WARRIOR = 84210, PALADIN = 97414 },
}
local OLD_EP = {
  Alliance = { DRUID = 8905, HUNTER = 8906, MAGE = 8907, PALADIN = 8908, PRIEST = 8909, ROGUE = 8910, WARLOCK = 8911, WARRIOR = 8912 },
  Horde = { DRUID = 8913, HUNTER = 8914, MAGE = 8915, PRIEST = 8916, ROGUE = 8917, SHAMAN = 8918, WARLOCK = 8919, WARRIOR = 8920 },
}
local OLD_JC = {
  Alliance = { DRUID = 8926, HUNTER = 8931, MAGE = 8932, PALADIN = 8933, PRIEST = 8934, ROGUE = 8935, WARLOCK = 8936, WARRIOR = 8937 },
  Horde = { DRUID = 8927, HUNTER = 8938, MAGE = 8939, PRIEST = 8940, ROGUE = 8941, SHAMAN = 8942, WARLOCK = 8943, WARRIOR = 8944 },
}
local OLD_PW = {
  Alliance = { DRUID = 8951, HUNTER = 8952, MAGE = 8953, PALADIN = 8954, PRIEST = 8955, ROGUE = 8956, WARLOCK = 8958, WARRIOR = 8959 },
  Horde = { SHAMAN = 8957, DRUID = 9016, HUNTER = 9017, MAGE = 9018, PRIEST = 9019, ROGUE = 9020, WARLOCK = 9021, WARRIOR = 9022 },
}
local OLD_SB = {
  Alliance = { DRUID = 8999, HUNTER = 9000, MAGE = 9001, PALADIN = 9002, PRIEST = 9003, ROGUE = 9004, WARLOCK = 9005, WARRIOR = 9006 },
  Horde = { DRUID = 9007, HUNTER = 9008, PRIEST = 9009, ROGUE = 9010, SHAMAN = 9011, WARLOCK = 9012, WARRIOR = 9013, MAGE = 9014 },
}

-- { id, name, where } in order: Helm, Shoulders, Chest, Bracers, Gloves, Belt, Legs, Boots
local T0 = {
  WARRIOR = {
    set = "Battlegear of Valor", t05 = "Battlegear of Heroism",
    { 16731, "Helm of Valor", "Darkmaster Gandling, Scholomance" },
    { 16733, "Spaulders of Valor", "Warchief Rend Blackhand, UBRS" },
    { 16730, "Breastplate of Valor", "General Drakkisath, UBRS" },
    { 16735, "Bracers of Valor", "Trash / BoE, Blackrock Spire" },
    { 16737, "Gauntlets of Valor", "Ramstein the Gorger, Stratholme UD" },
    { 16736, "Belt of Valor", "Highlord Omokk, LBRS" },
    { 16732, "Legplates of Valor", "Baron Rivendare, Stratholme UD" },
    { 16734, "Boots of Valor", "Kirtonos the Herald, Scholomance" },
  },
  PALADIN = {
    set = "Lightforge Armor", t05 = "Soulforge Armor",
    { 16727, "Lightforge Helm", "Darkmaster Gandling, Scholomance" },
    { 16729, "Lightforge Spaulders", "The Beast, UBRS" },
    { 16726, "Lightforge Breastplate", "General Drakkisath, UBRS" },
    { 16722, "Lightforge Bracers", "Trash / BoE, Scholomance" },
    { 16724, "Lightforge Gauntlets", "Emperor Dagran Thaurissan, BRD" },
    { 16723, "Lightforge Belt", "Trash / BoE, Stratholme" },
    { 16728, "Lightforge Legplates", "Baron Rivendare, Stratholme UD" },
    { 16725, "Lightforge Boots", "Balnazzar, Stratholme Live" },
  },
  HUNTER = {
    set = "Beaststalker Armor", t05 = "Beastmaster Armor",
    { 16677, "Beaststalker's Cap", "Darkmaster Gandling, Scholomance" },
    { 16679, "Beaststalker's Mantle", "Overlord Wyrmthalak, LBRS" },
    { 16674, "Beaststalker's Tunic", "General Drakkisath, UBRS" },
    { 16681, "Beaststalker's Bindings", "Trash / BoE, Stratholme" },
    { 16676, "Beaststalker's Gloves", "War Master Voone, LBRS" },
    { 16680, "Beaststalker's Belt", "Trash / BoE, LBRS" },
    { 16678, "Beaststalker's Pants", "Baron Rivendare, Stratholme UD" },
    { 16675, "Beaststalker's Boots", "Nerub'enkan, Stratholme UD" },
  },
  ROGUE = {
    set = "Shadowcraft Armor", t05 = "Darkmantle Armor",
    { 16707, "Shadowcraft Cap", "Darkmaster Gandling, Scholomance" },
    { 16708, "Shadowcraft Spaulders", "Cannon Master Willey, Stratholme Live" },
    { 16721, "Shadowcraft Tunic", "General Drakkisath, UBRS" },
    { 16710, "Shadowcraft Bracers", "Trash / BoE, Scholomance" },
    { 16712, "Shadowcraft Gloves", "Shadow Hunter Vosh'gajin, LBRS" },
    { 16713, "Shadowcraft Belt", "Trash / BoE, Blackrock Spire" },
    { 16709, "Shadowcraft Pants", "Baron Rivendare, Stratholme UD" },
    { 16711, "Shadowcraft Boots", "Rattlegore, Scholomance" },
  },
  PRIEST = {
    set = "Vestments of the Devout", t05 = "Vestments of the Virtuous",
    { 16693, "Devout Crown", "Darkmaster Gandling, Scholomance" },
    { 16695, "Devout Mantle", "Solakar Flamewreath, UBRS" },
    { 16690, "Devout Robe", "General Drakkisath, UBRS" },
    { 16697, "Devout Bracers", "Trash / BoE, Stratholme" },
    { 16692, "Devout Gloves", "Archivist Galford, Stratholme Live" },
    { 16696, "Devout Belt", "Trash / BoE, LBRS" },
    { 16694, "Devout Skirt", "Baron Rivendare, Stratholme UD" },
    { 16691, "Devout Sandals", "Maleki the Pallid, Stratholme UD" },
  },
  SHAMAN = {
    set = "The Elements", t05 = "The Five Thunders",
    { 16667, "Coif of Elements", "Darkmaster Gandling, Scholomance" },
    { 16669, "Pauldrons of Elements", "Gyth, UBRS" },
    { 16666, "Vest of Elements", "General Drakkisath, UBRS" },
    { 16671, "Bindings of Elements", "Trash / BoE, Stratholme" },
    { 16672, "Gauntlets of Elements", "Pyroguard Emberseer, UBRS" },
    { 16673, "Cord of Elements", "Trash / BoE, Blackrock Spire" },
    { 16668, "Kilt of Elements", "Baron Rivendare, Stratholme UD" },
    { 16670, "Boots of Elements", "Highlord Omokk, LBRS" },
  },
  MAGE = {
    set = "Magister's Regalia", t05 = "Sorcerer's Regalia",
    { 16686, "Magister's Crown", "Darkmaster Gandling, Scholomance" },
    { 16689, "Magister's Mantle", "Ras Frostwhisper, Scholomance" },
    { 16688, "Magister's Robes", "General Drakkisath, UBRS" },
    { 16683, "Magister's Bindings", "Trash / BoE, Blackrock Spire" },
    { 16684, "Magister's Gloves", "Doctor Theolen Krastinov, Scholomance" },
    { 16685, "Magister's Belt", "Trash / BoE, Stratholme" },
    { 16687, "Magister's Leggings", "Baron Rivendare, Stratholme UD" },
    { 16682, "Magister's Boots", "Hearthsinger Forresten, Stratholme Live" },
  },
  WARLOCK = {
    set = "Dreadmist Raiment", t05 = "Deathmist Raiment",
    { 16698, "Dreadmist Mask", "Darkmaster Gandling, Scholomance" },
    { 16701, "Dreadmist Mantle", "Jandice Barov, Scholomance" },
    { 16700, "Dreadmist Robe", "General Drakkisath, UBRS" },
    { 16703, "Dreadmist Bracers", "Trash / BoE, Blackrock Spire" },
    { 16705, "Dreadmist Wraps", "Lorekeeper Polkelt, Scholomance" },
    { 16702, "Dreadmist Belt", "Trash / BoE, Stratholme" },
    { 16699, "Dreadmist Leggings", "Baron Rivendare, Stratholme UD" },
    { 16704, "Dreadmist Sandals", "Baroness Anastari, Stratholme UD" },
  },
  DRUID = {
    set = "Wildheart Raiment", t05 = "Feralheart Raiment",
    { 16720, "Wildheart Cowl", "Darkmaster Gandling, Scholomance" },
    { 16718, "Wildheart Spaulders", "Gizrul the Slavener, LBRS" },
    { 16706, "Wildheart Vest", "General Drakkisath, UBRS" },
    { 16714, "Wildheart Bracers", "Trash / BoE, Stratholme" },
    { 16717, "Wildheart Gloves", "The Unforgiven, Stratholme Live" },
    { 16716, "Wildheart Belt", "Trash / BoE, Blackrock Spire" },
    { 16719, "Wildheart Kilt", "Baron Rivendare, Stratholme UD" },
    { 16715, "Wildheart Boots", "Mother Smolderweb, LBRS" },
  },
}

local function PairIds(newId, oldId)
  local list = {}
  if oldId then table.insert(list, oldId) end
  return list
end

function NS:RegisterTier05Guides()
  local cls = self:GetPlayerClass()
  local fac = self:GetPlayerFaction()
  local t0 = T0[cls] or T0.PALADIN
  local isHorde = (fac == "Horde")

  local wpHub = isHorde
    and { mapID = 1454, x = 0.350, y = 0.383, label = "Mokvar — Orgrimmar", npc = "Mokvar" }
    or { mapID = 1455, x = 0.435, y = 0.526, label = "Deliana — Ironforge", npc = "Deliana" }
  local hubName = isHorde and "Mokvar in Orgrimmar" or "Deliana in Ironforge"
  local wpMux = { mapID = 1446, x = 0.524, y = 0.272, label = "Mux Manascrambler — Gadgetzan", npc = "Mux Manascrambler" }
  local wpAnthion = { mapID = 1423, x = 0.261, y = 0.113, label = "Anthion Harmon — Outside Stratholme", npc = "Anthion Harmon" }
  local wpBodley = { mapID = 1427, x = 0.348, y = 0.840, label = "Bodley — Blackrock Mountain", npc = "Bodley" }

  local epId = EP[fac][cls]
  local jcId = JC[fac][cls]
  local pwId = PW[fac][cls]
  local sbId = SB[fac][cls]

  local samplesItem = isHorde
    and { id = 22381, name = "Silithus Venom Sample", qty = 15, buyable = false }
    or { id = 21928, name = "Winterspring Blood Sample", qty = 15, buyable = false }

  NS:RegisterGuide({
    id = "tier05_chain",
    title = "Tier 0.5: " .. t0.t05 .. " (Forever)",
    category = "Tier Armor",
    desc = "Full WoW Forever Dungeon Set 2 quest chain for your class & faction (includes Ash of Asharell & live mat costs).",
    steps = {
      {
        tag = "QUEST",
        title = "1. Bracers Upgrade (An Earnest Proposition)",
        questId = epId,
        altQuestIds = PairIds(epId, OLD_EP[fac][cls]),
        text = string.format("Bring 15 %s, 20g, and your %s to %s.", samplesItem.name, t0[4][2], hubName),
        note = "Pick your role version if prompted (Tank / Healer / Melee / Caster). Keep ~100g ready for steps 1, 3, and 6.",
        waypoint = wpHub,
        npc = wpHub.npc,
        items = {
          { id = t0[4][1], name = t0[4][2], qty = 1, buyable = false },
          samplesItem,
        },
        goldFee = 200000,
      },
      {
        tag = "GOTO",
        title = "2. A Supernatural Device",
        questId = isHorde and 8923 or 8922,
        text = string.format("Deliver the sealed sample container from %s to Mux Manascrambler in Gadgetzan, Tanaris.", hubName),
        waypoint = wpMux,
        npc = wpMux.npc,
      },
      {
        tag = "COLLECT",
        title = "3. The Ectoplasmic Distiller",
        questId = 8921,
        text = "Bring 1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash (Burning Steppes lava piles), and 40g to Mux.",
        waypoint = { mapID = 1428, x = 0.591, y = 0.436, label = "Volcanic Ash — Burning Steppes" },
        npc = wpMux.npc,
        items = {
          { id = 16006, name = "Delicate Arcanite Converter", qty = 1, buyable = true },
          { id = 16203, name = "Greater Eternal Essence", qty = 4, buyable = true },
          { id = 13423, name = "Stonescale Oil", qty = 10, buyable = true },
          { id = 22338, name = "Volcanic Ash", qty = 25, buyable = false },
        },
        goldFee = 400000,
      },
      {
        tag = "COLLECT",
        title = "4. Hunting for Ectoplasm",
        questId = 8924,
        text = "Use the Ectoplasmic Distiller near ghosts: 12 Scorched (Silithus), 12 Frozen (Winterspring), and 12 Stable (EPL). Return to Mux.",
        note = "Tip: While in Winterspring, visit Vi'el in Darkwhisper Gorge (58.8, 78.4) to buy the Fel Elemental Rod (40g) for Step 6!",
        waypoint = { mapID = 1451, x = 0.621, y = 0.526, label = "Southwind Village — Silithus" },
        npc = wpMux.npc,
        items = {
          { id = 21937, name = "Scorched Ectoplasm", qty = 12, buyable = false, waypoint = { mapID = 1451, x = 0.621, y = 0.526, label = "Scorched Ectoplasm — Silithus" } },
          { id = 21936, name = "Frozen Ectoplasm", qty = 12, buyable = false, waypoint = { mapID = 1452, x = 0.530, y = 0.430, label = "Frozen Ectoplasm — Winterspring" } },
          { id = 21935, name = "Stable Ectoplasm", qty = 12, buyable = false, waypoint = { mapID = 1423, x = 0.360, y = 0.680, label = "Stable Ectoplasm — EPL" } },
        },
        turninWaypoint = wpMux,
      },
      {
        tag = "QUEST",
        title = "5. A Portable Power Source",
        questId = 8925,
        text = "Kill Magma Lord Bokk in Burning Steppes and loot his Magma Core. Return to Mux.",
        waypoint = { mapID = 1428, x = 0.354, y = 0.578, label = "Magma Lord Bokk — Burning Steppes", npc = "Magma Lord Bokk" },
        npc = "Magma Lord Bokk",
        items = {
          { id = 21938, name = "Magma Core", qty = 1, buyable = false },
        },
      },
      {
        tag = "COLLECT",
        title = "6. A Shifty Merchant",
        questId = 8928,
        text = "Buy a Fel Elemental Rod (40g) from Vi'el inside the cave at Darkwhisper Gorge in southern Winterspring. Return to Mux.",
        waypoint = { mapID = 1452, x = 0.588, y = 0.784, label = "Vi'el — Darkwhisper Gorge", npc = "Vi'el" },
        npc = "Vi'el",
        items = {
          { id = 21939, name = "Fel Elemental Rod", qty = 1, buyable = false },
        },
        goldFee = 400000,
      },
      {
        tag = "GOTO",
        title = isHorde and "7. Return to Mokvar" or "7. Return to Deliana",
        questId = isHorde and 8978 or 8977,
        text = string.format("Bring the Extra-Dimensional Ghost Revealer back to %s.", hubName),
        note = "Keep the Ghost Revealer in your bags — you need it to see Anthion Harmon and Bodley.",
        waypoint = wpHub,
        npc = wpHub.npc,
      },
      {
        tag = "QUEST",
        title = "8. Gloves & Belt Upgrade (Just Compensation)",
        questId = jcId,
        altQuestIds = PairIds(jcId, OLD_JC[fac][cls]),
        text = string.format("Trade your %s and %s with %s for the Tier 0.5 upgrades.", t0[6][2], t0[5][2], hubName),
        waypoint = wpHub,
        npc = wpHub.npc,
        items = {
          { id = t0[6][1], name = t0[6][2], qty = 1, buyable = false },
          { id = t0[5][1], name = t0[5][2], qty = 1, buyable = false },
        },
      },
      {
        tag = "GOTO",
        title = "9. In Search of Anthion",
        questId = isHorde and 8930 or 8929,
        text = "Travel to the Stratholme main gate in Eastern Plaguelands and drop the Extra-Dimensional Ghost Revealer to speak with Anthion Harmon.",
        waypoint = wpAnthion,
        npc = wpAnthion.npc,
      },
      {
        tag = "DUNGEON",
        title = "10. Dead Man's Plea (45-min Strat UD)",
        questId = 8945,
        text = "Clear Stratholme Undead side and kill Baron Rivendare within 45 minutes, then speak to Ysida Harmon inside.",
        waypoint = wpAnthion,
        npc = "Ysida Harmon",
      },
      {
        tag = "QUEST",
        title = "11. Proof of Life",
        questId = 8946,
        text = "Open Ysida's Satchel in your bags and bring Ysida's Locket back to Anthion Harmon outside Stratholme.",
        waypoint = wpAnthion,
        npc = wpAnthion.npc,
      },
      {
        tag = "COLLECT",
        title = "12. Anthion's Strange Request",
        questId = 8947,
        text = "Bring 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth, and 4 Cured Rugged Hides to Anthion Harmon.",
        note = "Click 'Mats' below to see live GoblinPi AH cost for everything you're still missing!",
        waypoint = wpAnthion,
        npc = wpAnthion.npc,
        items = {
          { id = 11371, name = "Dark Iron Bar", qty = 3, buyable = true },
          { id = 12810, name = "Enchanted Leather", qty = 20, buyable = true },
          { id = 14342, name = "Mooncloth", qty = 3, buyable = true },
          { id = 15407, name = "Cured Rugged Hide", qty = 4, buyable = true },
        },
      },
      {
        tag = "DUNGEON",
        action = "objective",
        title = "13a. The Challenge (BRD Ring of Law)",
        questId = 9015,
        text = "Plant the Banner of Provocation in the Ring of Law inside Blackrock Depths, defeat Theldren's team, and loot Top Piece of Lord Valthalak's Amulet.",
        waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "Blackrock Depths (Ring of Law)" },
        items = {
          { id = 22047, name = "Top Piece of Lord Valthalak's Amulet", qty = 1, buyable = false },
        },
      },
      {
        tag = "QUEST",
        action = "turnin",
        title = "13b. Turn in: The Challenge (Anthion)",
        questId = 9015,
        text = "Return the Top Piece of Lord Valthalak's Amulet to Anthion Harmon outside Stratholme.",
        waypoint = wpAnthion,
        npc = wpAnthion.npc,
      },
      {
        tag = "QUEST",
        title = "14. Boots, Legs & Shoulders Upgrade",
        questId = pwId,
        altQuestIds = PairIds(pwId, OLD_PW[fac][cls]),
        text = string.format("Return to %s and trade your %s, %s, and %s.", hubName, t0[8][2], t0[7][2], t0[2][2]),
        waypoint = wpHub,
        npc = wpHub.npc,
        items = {
          { id = t0[8][1], name = t0[8][2], qty = 1, buyable = false },
          { id = t0[7][1], name = t0[7][2], qty = 1, buyable = false },
          { id = t0[2][1], name = t0[2][2], qty = 1, buyable = false },
        },
      },
      {
        tag = "GOTO",
        title = "15. Bodley's Unfortunate Fate",
        questId = isHorde and 9032 or 8960,
        text = "Go inside Blackrock Mountain near the BRS entrance and use the Ghost Revealer to speak with Bodley.",
        waypoint = wpBodley,
        npc = wpBodley.npc,
      },
      {
        tag = "FOREVER",
        title = "16. Three Kings of Flame (WoW Forever)",
        questId = 8961,
        text = "Bring Bodley: Incendicite of Incendius (BRD), Ember of Emberseer (UBRS), Ash of Asharell (Forever — cave near 74, 66 Burning Steppes), and a Hallowed Brazier (Argent Dawn Honored).",
        waypoint = { mapID = 1428, x = 0.740, y = 0.660, label = "Executor Asharell — Burning Steppes", npc = "Executor Asharell" },
        npc = "Executor Asharell",
        items = {
          { id = 21987, name = "Incendicite of Incendius", qty = 1, buyable = false, waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "Lord Incendius — BRD" } },
          { id = 21988, name = "Ember of Emberseer", qty = 1, buyable = false, waypoint = { mapID = 1428, x = 0.290, y = 0.375, label = "Pyroguard Emberseer — UBRS" } },
          { id = 279415, name = "Ash of Asharell", qty = 1, buyable = false, waypoint = { mapID = 1428, x = 0.740, y = 0.660, label = "Executor Asharell — Burning Steppes" } },
          { id = 22014, name = "Hallowed Brazier", qty = 1, buyable = false, waypoint = { mapID = 1423, x = 0.816, y = 0.599, label = "Hallowed Brazier — Light's Hope Quartermaster" } },
        },
        turninWaypoint = wpBodley,
      },
      {
        tag = "QUEST",
        title = "17. Relic of the Past (1 of 4)",
        anyQuestIds = { 8962, 8963, 8964, 8965 },
        text = "Complete whichever relic Bodley assigns: Hive'Regal (Silithus), Frostmaul Giants (Winterspring), Tyr's Hand (EPL), or Purgation Isle (Hillsbrad).",
        waypoint = { mapID = 1451, x = 0.590, y = 0.861, label = "Hive'Regal — Silithus" },
        npc = wpBodley.npc,
      },
      {
        tag = "DUNGEON",
        title = "18. Left Piece of Amulet (1 of 4 Summons)",
        anyQuestIds = { 8966, 8967, 8968, 8969 },
        text = "Use the Brazier of Beckoning to summon & kill the assigned boss: Mor Grayhoof (LBRS), Isalien (DM East), Jarien & Sothos (Strat Live), or Kormok (Scholo). Return Left Piece to Bodley.",
        waypoint = wpBodley,
        npc = wpBodley.npc,
        items = {
          { id = 21984, name = "Left Piece of Lord Valthalak's Amulet", qty = 1, buyable = false },
        },
      },
      {
        tag = "COLLECT",
        title = "19. Alcaz Island Bloodkelp",
        questId = 8970,
        text = "Gather 20 Bloodkelp from Strashaz naga and ground spawns on Alcaz Island, Dustwallow Marsh. Return to Bodley.",
        waypoint = { mapID = 1445, x = 0.759, y = 0.180, label = "Alcaz Island — Dustwallow Marsh" },
        npc = wpBodley.npc,
        items = {
          { id = 22094, name = "Bloodkelp", qty = 20, buyable = false },
        },
      },
      {
        tag = "COLLECT",
        title = "20. More Components of Importance",
        questId = 8994,
        text = "Bring Bodley 40 Blackrock Bracers (Blackrock Spire orcs) and 1 Flask of Supreme Power.",
        waypoint = wpBodley,
        npc = wpBodley.npc,
        items = {
          { id = 22138, name = "Blackrock Bracer", qty = 40, buyable = false },
          { id = 13512, name = "Flask of Supreme Power", qty = 1, buyable = true },
        },
      },
      {
        tag = "DUNGEON",
        title = "21. Second Relic & Right Piece of Amulet",
        anyQuestIds = { 8989, 8990, 8991, 8992 },
        text = "Complete Bodley's second relic (8985-8988) and second dungeon summon (8989-8992) to form the complete Lord Valthalak's Amulet.",
        waypoint = wpBodley,
        npc = wpBodley.npc,
        items = {
          { id = 22046, name = "Right Piece of Lord Valthalak's Amulet", qty = 1, buyable = false },
        },
      },
      {
        tag = "RAID",
        title = "22. Final Boss: Lord Valthalak (UBRS)",
        questId = 8995,
        altQuestIds = { 8996, 8997, 8998 },
        text = "In UBRS (The Beast's room), summon & kill Lord Valthalak. Use the amulet on his corpse, talk to his spirit, turn in to Bodley (8996), then report to " .. hubName .. ".",
        waypoint = wpBodley,
        npc = wpBodley.npc,
      },
      {
        tag = "QUEST",
        title = "23. Helm & Chest — Saving the Best for Last",
        questId = sbId,
        altQuestIds = PairIds(sbId, OLD_SB[fac][cls]),
        text = string.format("Trade your %s and %s with %s to finish your full %s set!", t0[1][2], t0[3][2], hubName, t0.t05),
        waypoint = wpHub,
        npc = wpHub.npc,
        items = {
          { id = t0[1][1], name = t0[1][2], qty = 1, buyable = false },
          { id = t0[3][1], name = t0[3][2], qty = 1, buyable = false },
        },
      },
    },
  })

  local t0Steps = {}
  local slotNames = { "Helm", "Shoulders", "Chest", "Bracers", "Gloves", "Belt", "Legs", "Boots" }
  for i = 1, 8 do
    local piece = t0[i]
    table.insert(t0Steps, {
      tag = "COLLECT",
      title = string.format("%s — %s", slotNames[i], piece[2]),
      ownItemId = piece[1],
      text = "Drop source: " .. piece[3] .. ".",
      note = "Auto-completes once this piece is in your bags, bank, or equipped.",
      items = {
        { id = piece[1], name = piece[2], qty = 1, buyable = (i == 4 or i == 6) },
      },
    })
  end

  NS:RegisterGuide({
    id = "tier0_checklist",
    title = "Tier 0: " .. t0.set .. " Checklist",
    category = "Tier Armor",
    desc = "Track all 8 Dungeon Set 1 pieces needed for your Tier 0.5 upgrade chain.",
    steps = t0Steps,
  })
end
