local _, NS = ...

function NS:RegisterClassGuides()
  local cls = self:GetPlayerClass()
  local showAll = (self.db and self.db.showAllClasses == true)
  local fac = self:GetPlayerFaction()
  local isHorde = (fac == "Horde")

  -- 1. Paladin: Epic Charger, Class Books & BiS Chains
  if cls == "PALADIN" or showAll then
    NS:RegisterGuide({
      id = "class_paladin",
      title = "Paladin: Charger, Books & BiS Chains",
      category = "Class Quests",
      desc = "Epic Charger mount materials (with live GoblinPi AH prices), Dire Maul class book, In Dreams & Quel'Serrar.",
      steps = {
        {
          tag = "COLLECT",
          title = "Epic Charger: Core Materials",
          text = "Buy/gather the main Charger materials (plus ~150g vendor turn-in for Collection of Goods and 50g for Blessed Horse Feed).",
          note = "Click 'Mats' to view live GoblinPi AH prices for everything you still need!",
          items = {
            { id = 12360, name = "Arcanite Bar", qty = 6, buyable = true },
            { id = 14342, name = "Mooncloth", qty = 2, buyable = true },
            { id = 12800, name = "Azerothian Diamond", qty = 1, buyable = true },
            { id = 18335, name = "Pristine Black Diamond", qty = 1, buyable = true },
            { id = 11371, name = "Dark Iron Bar", qty = 5, buyable = true },
            { id = 12644, name = "Dense Grinding Stone", qty = 1, buyable = true },
          },
          goldFee = 2000000,
        },
        {
          tag = "DUNGEON",
          title = "Stratholme Holy Water & Scholo Final Event",
          text = "Use the Censer in Stratholme (undead courtyard) for Holy Water, then complete the Dire Maul West / Scholomance summoning finale for your Summon Charger spell.",
          waypoint = { mapID = 1423, x = 0.261, y = 0.113, label = "Stratholme Entrance" },
        },
        {
          tag = "QUEST",
          title = "Dire Maul Class Book: The Light and How to Swing It",
          questId = 7505,
          text = "Loot 'The Light and How to Swing It' (Dire Maul or AH) and turn it in to Lorekeeper Lydros in the Dire Maul West Athenaeum for your Royal Seal of Eldre'Thalas.",
          waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West Entrance", npc = "Lorekeeper Lydros" },
          npc = "Lorekeeper Lydros",
          items = {
            { id = 18361, name = "The Light and How to Swing It", qty = 1, buyable = true },
          },
        },
        {
          tag = "QUEST",
          title = "In Dreams (Mark of Fordring BiS Neck)",
          questId = 5944,
          text = "Follow Tirion Fordring's chain at Thondroril River (EPL) into Hearthglen (disguise escort) for Mark of Fordring.",
          waypoint = { mapID = 1423, x = 0.076, y = 0.437, label = "Tirion Fordring — EPL", npc = "Tirion Fordring" },
          npc = "Tirion Fordring",
        },
        {
          tag = "QUEST",
          title = "Order Must Be Restored (Fordring's Seal)",
          questId = 6187,
          text = "Complete the Stratholme Live / Scarlet Crusade follow-up chain for Nathanos / Tirion rewards.",
          waypoint = { mapID = 1423, x = 0.076, y = 0.437, label = "Tirion Fordring — EPL", npc = "Tirion Fordring" },
          npc = "Tirion Fordring",
        },
        {
          tag = "RAID",
          title = "The Forging of Quel'Serrar",
          questId = 7509,
          altQuestIds = { 7507, 7508 },
          text = "Turn in Foror's Compendium of Dragon Slaying to Lorekeeper Lydros (DM West), temper the Unfired Ancient Blade in Onyxia's breath, and slay her!",
          waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
          npc = "Lorekeeper Lydros",
        },
      },
    })
  end

  -- 2. Warlock: Demon Quests (10-40), Dreadsteed & Class Book
  if cls == "WARLOCK" or showAll then
    NS:RegisterGuide({
      id = "class_warlock",
      title = "Warlock: Demons, Mounts & Class Books",
      category = "Class Quests",
      desc = "Lv 10-40 Warlock demon/mount chains (Voidwalker, Succubus, Orb of Soran'ruk, Felhunter, Felsteed), Dreadsteed mats, and DM book.",
      steps = {
        {
          tag = "QUEST",
          title = "Lv 10: Summon Voidwalker",
          anyQuestIds = { 1470, 1506, 1501, 1685 },
          text = "Complete your race's Voidwalker summoning quest in Undercity, Orgrimmar, Stormwind, or Ironforge to unlock Summon Voidwalker.",
        },
        {
          tag = "QUEST",
          title = "Lv 20: Summon Succubus",
          anyQuestIds = { 1513, 1474, 1795 },
          text = "Complete the Succubus quest chain (The Binding / Devourer of Souls) starting from your capital city Warlock trainer.",
        },
        {
          tag = "QUEST",
          title = "Lv 20: Orb of Soran'ruk / Enchanted Gold Bloodrobe",
          anyQuestIds = { 1738, 1758, 1799, 4962 },
          text = "Classic Warlock dungeon quest chain spanning Shadowfang Keep & Blackfathom Deeps for the Enchanted Gold Bloodrobe / Orb of Soran'ruk.",
          waypoint = { mapID = 1421, x = 0.448, y = 0.678, label = "Shadowfang Keep Entrance" },
        },
        {
          tag = "QUEST",
          title = "Lv 30: Summon Felhunter",
          anyQuestIds = { 1805, 1804, 1795 },
          text = "Complete Tome of the Cabal (Ratchet / Wetlands / Hillsbrad) to unlock Summon Felhunter.",
        },
        {
          tag = "QUEST",
          title = "Lv 40: Summon Felsteed",
          anyQuestIds = { 4490, 4489 },
          text = "Visit Strahad Farsan in Ratchet (62.6, 35.5) at level 40 for your free Summon Felsteed mount!",
          waypoint = { mapID = 1413, x = 0.626, y = 0.355, label = "Strahad Farsan — Ratchet", npc = "Strahad Farsan" },
          npc = "Strahad Farsan",
        },
        {
          tag = "COLLECT",
          title = "Lv 60 Dreadsteed: Core Materials",
          text = "Gather the tradable materials for the Dreadsteed ritual (plus 150g + 100g + 150g vendor fees if doing it solo).",
          items = {
            { id = 12360, name = "Arcanite Bar", qty = 3, buyable = true },
            { id = 14344, name = "Large Brilliant Shard", qty = 6, buyable = true },
            { id = 14227, name = "Ironweb Spider Silk", qty = 3, buyable = true },
            { id = 9260, name = "Elixir of Shadow Power", qty = 10, buyable = true },
          },
        },
        {
          tag = "DUNGEON",
          title = "Dire Maul West: Immol'thar Summoning Event",
          text = "Bring the J'eevee's Jar, Black Lodestone, and Xorothian Glyphs to Immol'thar's prison in DM West to summon and slay Lord Hel'nurath.",
          waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West Entrance" },
        },
        {
          tag = "QUEST",
          title = "Dire Maul Class Book: Harnessing Shadows",
          questId = 7502,
          text = "Turn in Harnessing Shadows to Lorekeeper Lydros in the Dire Maul West Athenaeum.",
          waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
          npc = "Lorekeeper Lydros",
        },
      },
    })
  end

  -- 3. Mage & WoW Forever Library Book Quests
  if cls == "MAGE" or showAll then
    local libNpc = isHorde
      and { mapID = 1458, x = 0.734, y = 0.326, label = "Owen Thadd — Undercity", npc = "Owen Thadd" }
      or { mapID = 1453, x = 0.852, y = 0.312, label = "Garion Wendell — Stormwind", npc = "Garion Wendell" }
    NS:RegisterGuide({
      id = "class_mage_library",
      title = "Mage & Forever Library Books",
      category = "Class Quests",
      desc = "WoW Forever Library book turn-ins (Friend / Greater Friend of the Library) plus Dire Maul class book.",
      steps = {
        {
          tag = "FOREVER",
          title = "Friend of the Library (Forever Book Quests)",
          questId = 78150,
          altQuestIds = { 79536, 82208, 84394 },
          text = "Turn in WoW Forever library books (Nar'thalas Almanac, Dalaran Digest, Bewitchments and Glamours, etc.) to " .. libNpc.npc .. ".",
          waypoint = libNpc,
          npc = libNpc.npc,
        },
        {
          tag = "FOREVER",
          title = "First Wave Books (78124–78149)",
          anyQuestIds = { 78124, 78127, 78142, 78143, 78145, 78146, 78147, 78148, 78149 },
          text = "Collect books scattered across dungeons and open world (e.g., Secrets of the Dreamers just outside Wailing Caverns) and turn in at " .. libNpc.npc .. ".",
          waypoint = libNpc,
          npc = libNpc.npc,
        },
        {
          tag = "QUEST",
          title = "Dire Maul Class Book: The Arcanist's Cookbook",
          questId = 7500,
          text = "Turn in The Arcanist's Cookbook to Lorekeeper Lydros in the Dire Maul West Athenaeum.",
          waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
          npc = "Lorekeeper Lydros",
        },
      },
    })
  end

  -- 4. Other Classes (Warrior / Rogue / Hunter / Priest / Druid / Shaman)
  NS:RegisterGuide({
    id = "class_other",
    title = "All Classes: DM Books & Special Quests",
    category = "Class Quests",
    desc = "Dire Maul class books (7498–7506), Quel'Serrar, and Rogue's Forever quest Ground to Keep.",
    steps = {
      {
        tag = "QUEST",
        title = "Warrior: Codex of Defense & Quel'Serrar",
        questId = 7498,
        altQuestIds = { 7509 },
        text = "Turn in Codex of Defense (or Foror's Compendium for Quel'Serrar) at Lorekeeper Lydros in DM West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
      {
        tag = "FOREVER",
        title = "Rogue: Ground to Keep (WoW Forever)",
        questId = 92867,
        text = "WoW Forever Rogue-exclusive quest chain.",
      },
      {
        tag = "QUEST",
        title = "Rogue: Garona: A Study on Stealth and Treachery",
        questId = 7499,
        text = "Turn in at Lorekeeper Lydros in Dire Maul West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
      {
        tag = "QUEST",
        title = "Hunter: The Greatest Race of Hunters",
        questId = 7503,
        text = "Turn in at Lorekeeper Lydros in Dire Maul West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
      {
        tag = "QUEST",
        title = "Priest: Holy Bologna: What the Light Won't Tell You",
        questId = 7501,
        text = "Turn in at Lorekeeper Lydros in Dire Maul West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
      {
        tag = "QUEST",
        title = "Druid: The Emerald Dream...",
        questId = 7504,
        text = "Turn in at Lorekeeper Lydros in Dire Maul West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
      {
        tag = "QUEST",
        title = "Shaman: The Shocking Truth",
        questId = 7506,
        text = "Turn in at Lorekeeper Lydros in Dire Maul West.",
        waypoint = { mapID = 1444, x = 0.606, y = 0.302, label = "Dire Maul West — Lydros", npc = "Lorekeeper Lydros" },
        npc = "Lorekeeper Lydros",
      },
    },
  })
end
