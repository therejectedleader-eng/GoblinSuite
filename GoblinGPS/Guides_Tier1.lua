local _, NS = ...

-- WoW Forever Brand-New Tier 1 Cleansing Token Quests (Loren Ravenlock, Mount Hyjal)
local LOREN = { mapID = 2482, x = 0.686, y = 0.476, label = "Loren Ravenlock — Mount Hyjal", npc = "Loren Ravenlock" }

local GROUPS = {
  HUNTER = "Warden", MAGE = "Warden", DRUID = "Warden",
  PALADIN = "Sentinel", ROGUE = "Sentinel", PRIEST = "Sentinel",
  WARRIOR = "Harbinger", SHAMAN = "Harbinger", WARLOCK = "Harbinger",
}

local SET_NAMES = {
  WARRIOR = "Battlegear / Battleplate of Glory",
  PALADIN = "Justice Battlegear / Armor / Battleplate",
  HUNTER = "Wildstalker Armor",
  ROGUE = "Grimstitch Armor",
  PRIEST = "Vestments / Raiments of Conviction",
  SHAMAN = "The Spiritcaller",
  MAGE = "Manaflare Regalia",
  WARLOCK = "Demonheart Raiment",
  DRUID = "Grovekeeper Raiment",
}

local QUEST_IDS = {
  helm = { HUNTER = 98971, MAGE = 98972, DRUID = 98970, PALADIN = 98974, ROGUE = 98976, PRIEST = 98975, SHAMAN = 98969, WARLOCK = 98968 },
  shoulders = { HUNTER = 99005, MAGE = 99006, DRUID = 99004, PALADIN = 98979, ROGUE = 98978, PRIEST = 98980, WARRIOR = 98985, SHAMAN = 98981, WARLOCK = 98982 },
  chest = { HUNTER = 99021, MAGE = 99022, DRUID = 99020, PALADIN = 99025, ROGUE = 99023, PRIEST = 99024, WARRIOR = 99016, SHAMAN = 99019, WARLOCK = 99018 },
  gloves = { HUNTER = 99009, MAGE = 99007, DRUID = 99008, PALADIN = 99010, ROGUE = 99012, PRIEST = 99011, WARRIOR = 99013, SHAMAN = 99015, WARLOCK = 99014 },
  legs = { HUNTER = 99032, MAGE = 99031, DRUID = 99033, PALADIN = 99030, ROGUE = 99028, PRIEST = 99029, WARRIOR = 99017, SHAMAN = 99027, WARLOCK = 99026 },
  boots = { HUNTER = 99041, MAGE = 99040, DRUID = 99042, PALADIN = 99039, ROGUE = 99037, PRIEST = 99038, WARRIOR = 99034, SHAMAN = 99036, WARLOCK = 99035 },
}

function NS:RegisterTier1Guides()
  local cls = self:GetPlayerClass()
  local grp = GROUPS[cls] or "Sentinel"
  local setName = SET_NAMES[cls] or "Tier 1 Set"

  NS:RegisterGuide({
    id = "tier1_cleansing",
    title = "Tier 1: " .. setName .. " (Forever)",
    category = "Tier Armor",
    desc = "WoW Forever's corrupted Tier 1 token cleansing quests turned in at Loren Ravenlock in Mount Hyjal.",
    steps = {
      {
        tag = "TIER 1",
        title = "Helm — The Eyes of the Spire",
        questId = QUEST_IDS.helm[cls],
        text = string.format("Bring your Corrupted Helm of the %s (Onyxia), Eye of Blackhand (Rend, UBRS), and Eye of Drakkisath (Drakkisath, UBRS) to Loren Ravenlock.", grp),
        waypoint = LOREN,
        npc = LOREN.npc,
        items = {
          { id = 285808, name = "Eye of Blackhand", qty = 1, buyable = false },
          { id = 285868, name = "Eye of Drakkisath", qty = 1, buyable = false },
        },
      },
      {
        tag = "TIER 1",
        title = "Shoulders — The Weight of the World",
        questId = QUEST_IDS.shoulders[cls],
        text = string.format("Bring your Corrupted Pauldrons of the %s (Kathris the Haunted, Hyjal Summit), Mantle of the Grand Crusader (Balnazzar, Strat Live), and Shattered Pauldron of Rivendare (Baron, Strat UD).", grp),
        waypoint = LOREN,
        npc = LOREN.npc,
        items = {
          { id = 285872, name = "Mantle of the Grand Crusader", qty = 1, buyable = false },
          { id = 285873, name = "Shattered Pauldron of Rivendare", qty = 1, buyable = false },
        },
      },
      {
        tag = "TIER 1",
        title = "Chest — Heart of Flesh, Heart of Stone",
        questId = QUEST_IDS.chest[cls],
        text = string.format("Bring your Corrupted Chestguard of the %s (The Wild King, Hyjal Summit), Direhorn Matriarch's Heart (Shaper's Terrace), and Stone Heart of the Watcher (Nanaya, Shaper's Terrace).", grp),
        waypoint = { mapID = 1449, x = 0.481, y = 0.061, label = "Shaper's Terrace Entrance" },
        npc = LOREN.npc,
        items = {
          { id = 285951, name = "Direhorn Matriarch's Heart", qty = 1, buyable = false },
          { id = 285952, name = "Stone Heart of the Watcher", qty = 1, buyable = false },
        },
      },
      {
        tag = "TIER 1",
        title = "Gloves — Blood Pact",
        questId = QUEST_IDS.gloves[cls],
        text = string.format("Bring your Corrupted Gloves of the %s (Ravus & Darlissa, Barrow Deeps) and Blood of Immol'thar (Immol'thar, Dire Maul West) to Loren Ravenlock.", grp),
        waypoint = LOREN,
        npc = LOREN.npc,
        items = {
          { id = 285949, name = "Blood of Immol'thar", qty = 1, buyable = false },
        },
      },
      {
        tag = "TIER 1",
        title = "Legs — A Kingly Tribute",
        questId = QUEST_IDS.legs[cls],
        text = string.format("Bring your Corrupted Leggings of the %s (Sonya Darkhallow, Barrow Deeps) and Crown Jewels of Eldre'Thalas (Gordok Tribute, Dire Maul North) to Loren Ravenlock.", grp),
        waypoint = LOREN,
        npc = LOREN.npc,
        items = {
          { id = 285953, name = "Crown Jewels of Eldre'Thalas", qty = 1, buyable = false },
        },
      },
      {
        tag = "TIER 1",
        title = "Boots — The Path of Frost",
        questId = QUEST_IDS.boots[cls],
        text = string.format("Bring your Corrupted Boots of the %s (Tracker Stillwind, Hyjal Summit), Everfrost Sample (Ras Frostwhisper, Scholomance), and Gandling's Signet Ring (Gandling, Scholomance).", grp),
        waypoint = LOREN,
        npc = LOREN.npc,
        items = {
          { id = 285960, name = "Everfrost Sample", qty = 1, buyable = false },
          { id = 285962, name = "Gandling's Signet Ring", qty = 1, buyable = false },
        },
      },
    },
  })
end
