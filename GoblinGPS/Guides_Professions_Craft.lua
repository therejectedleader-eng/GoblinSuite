local _, NS = ...

-- Complete 1-300 Leveling Guides for all 6 Crafting Professions
-- Auto-checks off steps as your live profession skill increases and feeds remaining mats to GoblinPi 'Mats'!
function NS:RegisterCraftingProfessionGuides()
  local isHorde = (self:GetPlayerFaction() ~= "Alliance")

  -- 1. Tailoring (1-300)
  local tailStart = isHorde
    and { mapID = 1458, x = 0.706, y = 0.303, label = "Josef Gregorian — Undercity Tailoring", npc = "Josef Gregorian" }
    or { mapID = 1453, x = 0.432, y = 0.736, label = "Georgio Bolero — Stormwind Tailoring", npc = "Georgio Bolero" }
  local tailArt = isHorde
    and { mapID = 1424, x = 0.637, y = 0.208, label = "Daryl Stack — Tarren Mill (Artisan Tailoring)", npc = "Daryl Stack" }
    or { mapID = 1445, x = 0.662, y = 0.517, label = "Timothy Worthington — Theramore (Artisan)", npc = "Timothy Worthington" }

  NS:RegisterGuide({
    id = "prof_tailoring",
    title = "Tailoring (1-300)",
    category = "Professions (1-300)",
    profName = "Tailoring",
    desc = "Fastest Classic/Forever Tailoring route (1-300) with live skill auto-check & GoblinPi remaining-mats AH pricing.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 50,
        title = "1-50: Bolts of Linen Cloth",
        text = "Train Apprentice Tailoring, then turn all your Linen Cloth into Bolts of Linen Cloth.",
        waypoint = tailStart, npc = tailStart.npc,
        items = { { id = 2589, name = "Linen Cloth", qty = 200, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 75,
        title = "50-75: Heavy Linen Gloves / Reinforced Linen Cape",
        text = "Craft Heavy Linen Gloves (50-70) or Reinforced Linen Cape (70-75). Train Journeyman at 50.",
        waypoint = tailStart, npc = tailStart.npc,
        items = { { id = 2320, name = "Coarse Thread", qty = 45, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 105,
        title = "75-105: Bolts of Woolen Cloth",
        text = "Craft Bolts of Woolen Cloth from Wool Cloth until 105.",
        waypoint = tailStart, npc = tailStart.npc,
        items = { { id = 2592, name = "Wool Cloth", qty = 180, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 125,
        title = "105-125: Gray Woolen Shirt / Double-stitched Shoulders",
        text = "Craft Gray Woolen Shirt (105-110), then Double-stitched Woolen Shoulders (110-125). Train Expert at 125!",
        waypoint = tailStart, npc = tailStart.npc,
        items = { { id = 2321, name = "Fine Thread", qty = 35, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 145,
        title = "125-145: Bolts of Silk Cloth",
        text = "Turn Silk Cloth into Bolts of Silk Cloth (save them for 145-205).",
        waypoint = tailStart, npc = tailStart.npc,
        items = { { id = 4306, name = "Silk Cloth", qty = 700, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 170,
        title = "145-170: Azure Silk Hood",
        text = "Craft Azure Silk Hoods (145-170). Buy Blue Dye & Fine Thread from the tailoring vendor.",
        waypoint = tailStart, npc = tailStart.npc,
        items = {
          { id = 6260, name = "Blue Dye", qty = 50, buyable = true },
          { id = 2324, name = "Bleach", qty = 20, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 185,
        title = "170-185: Silk Headband / Formal White Shirt",
        text = "Craft Silk Headband (170-175) then Formal White Shirt (175-185) using your remaining Silk Bolts.",
        waypoint = tailStart, npc = tailStart.npc,
      },
      {
        tag = "CRAFT", targetSkill = 205,
        title = "185-205: Bolts of Mageweave",
        text = "Turn Mageweave Cloth into Bolts of Mageweave. Visit Artisan trainer (" .. tailArt.npc .. ") at 200+!",
        waypoint = tailArt, npc = tailArt.npc,
        items = { { id = 4338, name = "Mageweave Cloth", qty = 450, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 225,
        title = "205-225: Crimson Silk Pantaloons / Black Mageweave Vest",
        text = "Craft Crimson Silk Pantaloons (205-215) then Black Mageweave Vest/Leggings (215-225).",
        waypoint = tailArt, npc = tailArt.npc,
        items = { { id = 4291, name = "Silken Thread", qty = 60, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 250,
        title = "225-250: Black Mageweave Gloves / Headband",
        text = "Craft Black Mageweave Gloves (225-230) and Black Mageweave Headband (230-250) — DE these on your Enchanter!",
        waypoint = tailArt, npc = tailArt.npc,
      },
      {
        tag = "CRAFT", targetSkill = 260,
        title = "250-260: Bolts of Runecloth",
        text = "Convert Runecloth into Bolts of Runecloth. Also buy Pattern: Mooncloth (Qia, Everlook) at 250!",
        waypoint = tailArt, npc = tailArt.npc,
        items = { { id = 14047, name = "Runecloth", qty = 900, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 280,
        title = "260-280: Runecloth Belt",
        text = "Craft Runecloth Belts from 260 to 280 (disenchant or vendor!).",
        waypoint = tailArt, npc = tailArt.npc,
        items = { { id = 14341, name = "Rune Thread", qty = 60, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "280-300: Runecloth Gloves / Headband (+ Mooncloth CD)",
        text = "Craft Runecloth Gloves (280-290) and Headbands/Boots (290-300). Turn Felcloth into Mooncloth every 4 days for easy gold!",
        note = "Tip: Mooncloth takes 2x Felcloth (14256) and sells great on AH!",
        waypoint = tailArt, npc = tailArt.npc,
        items = { { id = 14256, name = "Felcloth", qty = 2, buyable = true } },
      },
    },
  })

  -- 2. Enchanting (1-300)
  local enchStart = isHorde
    and { mapID = 1454, x = 0.538, y = 0.385, label = "Godan — Orgrimmar Enchanting", npc = "Godan" }
    or { mapID = 1453, x = 0.430, y = 0.644, label = "Lucan Cordell — Stormwind Enchanting", npc = "Lucan Cordell" }
  local enchExp = isHorde
    and { mapID = 1442, x = 0.492, y = 0.572, label = "Hgarth — Sun Rock Retreat (Expert Enchanting)", npc = "Hgarth" }
    or { mapID = 1429, x = 0.649, y = 0.707, label = "Kitta Firewind — Tower of Azora (Expert Enchanting)", npc = "Kitta Firewind" }
  local enchArt = { mapID = 1418, x = 0.443, y = 0.120, label = "Annora — Uldaman (Artisan Enchanting)", npc = "Annora" }

  NS:RegisterGuide({
    id = "prof_enchanting",
    title = "Enchanting (1-300)",
    category = "Professions (1-300)",
    profName = "Enchanting",
    desc = "Complete Classic/Forever Enchanting route (1-300) with every Runed Rod & live GoblinPi AH mat cost.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 50,
        title = "1-50: Runed Copper Rod & Minor Bracer",
        text = "Craft Runed Copper Rod (1), then disenchant cheap greens/whites and spam Enchant Bracer - Minor Health to 50.",
        waypoint = enchStart, npc = enchStart.npc,
        items = {
          { id = 6217, name = "Copper Rod", qty = 1, buyable = true },
          { id = 10940, name = "Strange Dust", qty = 120, buyable = true },
          { id = 10938, name = "Lesser Magic Essence", qty = 10, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 100,
        title = "50-100: Enchant Bracer - Minor Health / Stamina",
        text = "Use Strange Dust & Greater Magic Essence on Bracers (or Greater Magic Wand at 70-100 if cheaper). Train Journeyman at 50.",
        waypoint = enchStart, npc = enchStart.npc,
        items = { { id = 10939, name = "Greater Magic Essence", qty = 12, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 135,
        title = "100-135: Runed Silver Rod & Lesser Astral",
        text = "Craft Runed Silver Rod (100), then Enchant Bracer - Minor Agility / Lesser Stamina using Soul Dust & Lesser Astral Essence.",
        waypoint = enchExp, npc = enchExp.npc,
        items = {
          { id = 6338, name = "Silver Rod", qty = 1, buyable = true },
          { id = 10998, name = "Lesser Astral Essence", qty = 25, buyable = true },
          { id = 11083, name = "Soul Dust", qty = 130, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 155,
        title = "135-155: Runed Golden Rod & Bracer Stamina",
        text = "Train Expert Enchanting at " .. enchExp.npc .. " (125+). Craft Runed Golden Rod (150) using Greater Astral Essence & Soul Dust.",
        waypoint = enchExp, npc = enchExp.npc,
        items = {
          { id = 11128, name = "Golden Rod", qty = 1, buyable = true },
          { id = 11082, name = "Greater Astral Essence", qty = 15, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 200,
        title = "155-200: Vision Dust & Mystic Essence",
        text = "Spam Enchant Bracer - Lesser Strength / Strength (155-185) and Bracer - Spirit / Greater Strength (185-200). Pair with Tailoring greens to DE!",
        waypoint = enchExp, npc = enchExp.npc,
        items = {
          { id = 11137, name = "Vision Dust", qty = 240, buyable = true },
          { id = 11134, name = "Lesser Mystic Essence", qty = 10, buyable = true },
          { id = 11135, name = "Greater Mystic Essence", qty = 15, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 225,
        title = "200-225: Runed Truesilver Rod & Cloak Defense",
        text = "Craft Runed Truesilver Rod (200), then Enchant Cloak - Greater Defense (3x Vision Dust) to 225.",
        waypoint = enchArt, npc = enchArt.npc,
        items = {
          { id = 11144, name = "Truesilver Rod", qty = 1, buyable = true },
          { id = 11176, name = "Dream Dust", qty = 160, buyable = true },
          { id = 11174, name = "Lesser Nether Essence", qty = 10, buyable = true },
        },
      },
      {
        tag = "QUEST", targetSkill = 250,
        title = "225-250: Train Artisan (Annora in Uldaman)",
        text = "Enter Uldaman, clear the scorpion chamber to spawn Annora (Master/Artisan Enchanter). Level with Enchant Gloves - Agility / Bracer - Greater Strength.",
        waypoint = enchArt, npc = enchArt.npc,
        items = {
          { id = 11176, name = "Dream Dust", qty = 220, buyable = true },
          { id = 11175, name = "Greater Nether Essence", qty = 15, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 290,
        title = "250-290: Illusion Dust & Eternal Essences",
        text = "Buy Formula: Enchant Bracer - Greater Stamina & Shield - Greater Stamina. Craft Cloak - Superior Defense (285-290).",
        waypoint = enchArt, npc = enchArt.npc,
        items = {
          { id = 16204, name = "Illusion Dust", qty = 240, buyable = true },
          { id = 16202, name = "Lesser Eternal Essence", qty = 10, buyable = true },
          { id = 16203, name = "Greater Eternal Essence", qty = 20, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "290-300: Runed Arcanite Rod & Max 300",
        text = "Craft Runed Arcanite Rod (290) and finish 290-300 with Enchant Cloak - Superior Defense (8x Illusion Dust each). Buy recipes from Qia (Everlook) & Timbermaw!",
        waypoint = enchArt, npc = enchArt.npc,
        items = {
          { id = 16206, name = "Arcanite Rod", qty = 1, buyable = true },
          { id = 14344, name = "Large Brilliant Shard", qty = 4, buyable = true },
          { id = 16204, name = "Illusion Dust", qty = 40, buyable = true },
        },
      },
    },
  })

  -- 3. Blacksmithing (1-300)
  local bsStart = isHorde
    and { mapID = 1454, x = 0.820, y = 0.230, label = "Saru Steelfury — Orgrimmar Blacksmithing", npc = "Saru Steelfury" }
    or { mapID = 1455, x = 0.526, y = 0.408, label = "Bengus Deepforge — Ironforge Blacksmithing", npc = "Bengus Deepforge" }
  local bsArt = { mapID = 1434, x = 0.290, y = 0.754, label = "Brikk Keencraft — Booty Bay (Artisan BS)", npc = "Brikk Keencraft" }

  NS:RegisterGuide({
    id = "prof_blacksmithing",
    title = "Blacksmithing (1-300)",
    category = "Professions (1-300)",
    profName = "Blacksmithing",
    desc = "Fastest & cheapest 1-300 Blacksmithing path with GoblinPi AH bar/stone cost tracking.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 65,
        title = "1-65: Rough Sharpening & Grinding Stones",
        text = "Save every Rough Grinding Stone for later recipes! Train Journeyman at 50.",
        waypoint = bsStart, npc = bsStart.npc,
        items = { { id = 2835, name = "Rough Stone", qty = 150, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 100,
        title = "65-100: Copper Chain Belt & Rough Bronze Boots",
        text = "Craft Copper Chain Belts (65-75), Coarse Grinding Stones (75-90), then Runed Copper Belts (90-100).",
        waypoint = bsStart, npc = bsStart.npc,
        items = {
          { id = 2840, name = "Copper Bar", qty = 150, buyable = true },
          { id = 2836, name = "Coarse Stone", qty = 100, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 125,
        title = "100-125: Silver Skeleton Keys & Bronze Shoulders",
        text = "Craft Silver Skeleton Keys / Rough Bronze Shoulders to 125. Train Expert BS in your capital!",
        waypoint = bsStart, npc = bsStart.npc,
        items = {
          { id = 2841, name = "Bronze Bar", qty = 140, buyable = true },
          { id = 2842, name = "Silver Bar", qty = 10, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 150,
        title = "125-150: Heavy Grinding Stone & Patterned Bronze Bracers",
        text = "Make Heavy Grinding Stones (125-140, save them!) then Patterned Bronze Bracers (140-150).",
        waypoint = bsStart, npc = bsStart.npc,
        items = { { id = 2838, name = "Heavy Stone", qty = 150, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 200,
        title = "150-200: Green Iron Bracers & Golden Scale Bracers",
        text = "Craft Green Iron Bracers (150-165), Golden Scale Bracers (165-185), then Heavy Grinding / Green Iron Helms (185-200).",
        waypoint = bsStart, npc = bsStart.npc,
        items = {
          { id = 3575, name = "Iron Bar", qty = 230, buyable = true },
          { id = 3577, name = "Gold Bar", qty = 10, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 225,
        title = "200-225: Solid Grinding Stone & Steel Plate Helm",
        text = "Visit Brikk Keencraft in Booty Bay for Artisan BS (200+). Craft Solid Grinding Stones & Steel Plate Helms/Bracers.",
        waypoint = bsArt, npc = bsArt.npc,
        items = {
          { id = 7912, name = "Solid Stone", qty = 180, buyable = true },
          { id = 3859, name = "Steel Bar", qty = 110, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 250,
        title = "225-250: Mithril Coif & Mithril Spurs",
        text = "Craft Mithril Coif (225-235) and Mithril Spurs (235-250 — sell well on AH!).",
        waypoint = bsArt, npc = bsArt.npc,
        items = { { id = 3860, name = "Mithril Bar", qty = 320, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 275,
        title = "250-275: Dense Sharpening Stone & Thorium Bracers",
        text = "Use Dense Stone (250-260) and Thorium Bracers (260-275). At 275 you can craft Thorium Shield Spikes for big gold!",
        waypoint = bsArt, npc = bsArt.npc,
        items = {
          { id = 12365, name = "Dense Stone", qty = 120, buyable = true },
          { id = 12359, name = "Thorium Bar", qty = 220, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "275-300: Imperial Plate Belt / Bracers / Boots",
        text = "Buy Imperial Plate plans (Derotain Mudsipper, Gadgetzan) and craft Belt/Bracers/Boots straight to 300. Choose Armorsmith or Weaponsmith!",
        waypoint = bsArt, npc = bsArt.npc,
        items = { { id = 12359, name = "Thorium Bar", qty = 420, buyable = true } },
      },
    },
  })

  -- 4. Alchemy (1-300)
  local alcStart = isHorde
    and { mapID = 1454, x = 0.566, y = 0.334, label = "Yelmak — Orgrimmar Alchemy", npc = "Yelmak" }
    or { mapID = 1453, x = 0.464, y = 0.794, label = "Lilyssia Nightbreeze — Stormwind Alchemy", npc = "Lilyssia Nightbreeze" }
  local alcArt = isHorde
    and { mapID = 1435, x = 0.485, y = 0.559, label = "Rogvar — Stonard (Artisan Alchemy)", npc = "Rogvar" }
    or { mapID = 1444, x = 0.326, y = 0.438, label = "Kylanna Windwhisper — Feathermoon (Artisan)", npc = "Kylanna Windwhisper" }

  NS:RegisterGuide({
    id = "prof_alchemy",
    title = "Alchemy (1-300)",
    category = "Professions (1-300)",
    profName = "Alchemy",
    desc = "Fastest 1-300 Alchemy leveling path using cheap herbs + Transmute Arcanite at 275.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 60,
        title = "1-60: Minor Healing Potion",
        text = "Craft Minor Healing Potions to 60 (train Journeyman at 50).",
        waypoint = alcStart, npc = alcStart.npc,
        items = {
          { id = 765, name = "Silverleaf", qty = 60, buyable = true },
          { id = 2447, name = "Peacebloom", qty = 60, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 110,
        title = "60-110: Lesser Healing Potion",
        text = "Craft Minor Healing Potions into Lesser Healing Potions using Briarthorn (save Earthroot for Elixir of Minor Fortitude!).",
        waypoint = alcStart, npc = alcStart.npc,
        items = {
          { id = 2449, name = "Earthroot", qty = 50, buyable = true },
          { id = 2450, name = "Briarthorn", qty = 55, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 140,
        title = "110-140: Healing Potion",
        text = "Craft Healing Potions (Bruiseweed + Briarthorn). Train Expert at 125!",
        waypoint = alcStart, npc = alcStart.npc,
        items = {
          { id = 2453, name = "Bruiseweed", qty = 35, buyable = true },
          { id = 2450, name = "Briarthorn", qty = 35, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 155,
        title = "140-155: Lesser Mana / Strong Troll's Blood",
        text = "Craft Lesser Mana Potion (Mageroyal + Stranglekelp) to 155.",
        waypoint = alcStart, npc = alcStart.npc,
        items = {
          { id = 785, name = "Mageroyal", qty = 30, buyable = true },
          { id = 3820, name = "Stranglekelp", qty = 30, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 185,
        title = "155-185: Greater Healing Potion",
        text = "Craft Greater Healing Potions (Liferoot + Kingsblood) to 185.",
        waypoint = alcStart, npc = alcStart.npc,
        items = {
          { id = 3357, name = "Liferoot", qty = 35, buyable = true },
          { id = 3356, name = "Kingsblood", qty = 35, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 215,
        title = "185-215: Elixir of Agility & Greater Defense",
        text = "Craft Elixir of Agility (Stranglekelp + Goldthorn) or Greater Defense (Wild Steelbloom). Visit " .. alcArt.npc .. " at 200+!",
        waypoint = alcArt, npc = alcArt.npc,
        items = {
          { id = 3820, name = "Stranglekelp", qty = 35, buyable = true },
          { id = 3355, name = "Wild Steelbloom", qty = 35, buyable = true },
          { id = 3358, name = "Khadgar's Whisker", qty = 35, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 250,
        title = "215-250: Superior Healing & Elixir of Detect Undead",
        text = "Craft Superior Healing Potion (Sungrass + Khadgar's) and Detect Undead (Arthas' Tears) / Catseye Elixir.",
        waypoint = alcArt, npc = alcArt.npc,
        items = {
          { id = 8838, name = "Sungrass", qty = 60, buyable = true },
          { id = 8831, name = "Purple Lotus", qty = 40, buyable = true },
          { id = 8836, name = "Arthas' Tears", qty = 35, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 285,
        title = "250-285: Elixir of Greater Agility & Superior Mana",
        text = "Craft Greater Agility (Sungrass + Goldthorn) and Superior Mana (Sungrass + Blindweed). Buy Transmute: Arcanite at 275!",
        waypoint = alcArt, npc = alcArt.npc,
        items = {
          { id = 8838, name = "Sungrass", qty = 60, buyable = true },
          { id = 8839, name = "Blindweed", qty = 70, buyable = true },
          { id = 3821, name = "Goldthorn", qty = 40, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "285-300: Major Healing Potion / Greater Fire Protection",
        text = "Craft Major Healing Potions (Golden Sansam + Mountain Silversage) to 300. Keep Transmute: Arcanite on CD!",
        waypoint = alcArt, npc = alcArt.npc,
        items = {
          { id = 13464, name = "Golden Sansam", qty = 50, buyable = true },
          { id = 13465, name = "Mountain Silversage", qty = 35, buyable = true },
        },
      },
    },
  })

  -- 5. Engineering (1-300)
  local engStart = isHorde
    and { mapID = 1454, x = 0.758, y = 0.250, label = "Roxxik — Orgrimmar Engineering", npc = "Roxxik" }
    or { mapID = 1455, x = 0.684, y = 0.440, label = "Springspindle Fizzlegear — Ironforge Engineering", npc = "Springspindle Fizzlegear" }
  local engArt = { mapID = 1446, x = 0.523, y = 0.277, label = "Buzzek Bracketswing — Gadgetzan (Artisan Eng)", npc = "Buzzek Bracketswing" }

  NS:RegisterGuide({
    id = "prof_engineering",
    title = "Engineering (1-300)",
    category = "Professions (1-300)",
    profName = "Engineering",
    desc = "Fastest 1-300 Engineering route (saves intermediate parts!) + Gnomish/Goblin spec note.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 75,
        title = "1-75: Rough Blasting Powder, Bolts & Copper Bombs",
        text = "Craft Rough Blasting Powder -> Handful of Copper Bolts (save!) -> Rough Copper Bombs. Train Journeyman at 50.",
        waypoint = engStart, npc = engStart.npc,
        items = {
          { id = 2835, name = "Rough Stone", qty = 100, buyable = true },
          { id = 2840, name = "Copper Bar", qty = 110, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 125,
        title = "75-125: Coarse Blasting Powder, Silver Contacts & Bronze Tube",
        text = "Craft Coarse Blasting Powder (save!), Silver Contacts, and Bronze Tubes. Train Expert Engineering at 125!",
        waypoint = engStart, npc = engStart.npc,
        items = {
          { id = 2836, name = "Coarse Stone", qty = 100, buyable = true },
          { id = 2841, name = "Bronze Bar", qty = 80, buyable = true },
          { id = 2842, name = "Silver Bar", qty = 10, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 175,
        title = "125-175: Heavy Blasting Powder, Gizmos & Gold Power Core",
        text = "Make Heavy Blasting Powder, Whirring Bronze Gizmos, and Gold Power Cores.",
        waypoint = engStart, npc = engStart.npc,
        items = {
          { id = 2838, name = "Heavy Stone", qty = 120, buyable = true },
          { id = 2592, name = "Wool Cloth", qty = 30, buyable = true },
          { id = 3577, name = "Gold Bar", qty = 10, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 200,
        title = "175-200: Iron Strut & Solid Blasting Powder",
        text = "Make Solid Blasting Powder (175-195, save for bombs!) and Iron Struts / Gyrochronatoms. Visit Gadgetzan at 200+!",
        waypoint = engArt, npc = engArt.npc,
        items = {
          { id = 3575, name = "Iron Bar", qty = 40, buyable = true },
          { id = 7912, name = "Solid Stone", qty = 140, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 250,
        title = "200-250: Mithril Tubes, Triggers & Hi-Explosive Bombs",
        text = "Craft Unstable Triggers, Mithril Casings, Mithril Tubes, and Hi-Explosive Bombs to 250. Choose Gnomish or Goblin at 200!",
        waypoint = engArt, npc = engArt.npc,
        items = {
          { id = 3860, name = "Mithril Bar", qty = 200, buyable = true },
          { id = 4338, name = "Mageweave Cloth", qty = 25, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 260,
        title = "250-260: Dense Blasting Powder",
        text = "Convert Dense Stone into Dense Blasting Powder (save for Goblin Sapper Charges / Thorium Grenades!).",
        waypoint = engArt, npc = engArt.npc,
        items = { { id = 12365, name = "Dense Stone", qty = 80, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 285,
        title = "260-285: Thorium Widget",
        text = "Craft Thorium Widgets (3x Thorium Bar + 1x Runecloth) from 260 to 285.",
        waypoint = engArt, npc = engArt.npc,
        items = {
          { id = 12359, name = "Thorium Bar", qty = 150, buyable = true },
          { id = 14047, name = "Runecloth", qty = 40, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "285-300: Thorium Shells / Thorium Tube",
        text = "Finish 285-300 with Thorium Shells (sell to Hunters!) or Thorium Tubes. Congrats on 300 Engineering!",
        waypoint = engArt, npc = engArt.npc,
        items = { { id = 12359, name = "Thorium Bar", qty = 160, buyable = true } },
      },
    },
  })

  -- 6. Leatherworking (1-300)
  local lwStart = isHorde
    and { mapID = 1454, x = 0.628, y = 0.446, label = "Karolek — Orgrimmar Leatherworking", npc = "Karolek" }
    or { mapID = 1453, x = 0.672, y = 0.494, label = "Simon Tanner — Stormwind Leatherworking", npc = "Simon Tanner" }
  local lwArt = isHorde
    and { mapID = 1444, x = 0.744, y = 0.431, label = "Hahrana Ironhide — Camp Mojache (Artisan LW)", npc = "Hahrana Ironhide" }
    or { mapID = 1425, x = 0.134, y = 0.434, label = "Drakk Stonehand — Aerie Peak (Artisan LW)", npc = "Drakk Stonehand" }

  NS:RegisterGuide({
    id = "prof_leatherworking",
    title = "Leatherworking (1-300)",
    category = "Professions (1-300)",
    profName = "Leatherworking",
    desc = "Fastest 1-300 Leatherworking route with live leather counts & GoblinPi AH costs.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 55,
        title = "1-55: Light Armor Kit",
        text = "Craft Light Armor Kits to 55 (train Journeyman at 50).",
        waypoint = lwStart, npc = lwStart.npc,
        items = { { id = 2318, name = "Light Leather", qty = 80, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 100,
        title = "55-100: Embossed Leather Gloves & Cured Light Hide",
        text = "Make Embossed Leather Gloves (55-85) then Fine Leather Belts / Embossed Boots (85-100).",
        waypoint = lwStart, npc = lwStart.npc,
        items = {
          { id = 2318, name = "Light Leather", qty = 180, buyable = true },
          { id = 2320, name = "Coarse Thread", qty = 60, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 135,
        title = "100-135: Medium Leather & Fine Leather Belt",
        text = "Convert Light Leather into Medium Leather if needed, then craft Dark Leather Boots / Fine Leather Belts.",
        waypoint = lwStart, npc = lwStart.npc,
        items = {
          { id = 2319, name = "Medium Leather", qty = 120, buyable = true },
          { id = 2321, name = "Fine Thread", qty = 40, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 155,
        title = "135-155: Dark Leather Boots & Heavy Leather",
        text = "Train Expert Leatherworking at 125! Craft Dark Leather Boots to 155.",
        waypoint = lwStart, npc = lwStart.npc,
        items = {
          { id = 2319, name = "Medium Leather", qty = 100, buyable = true },
          { id = 4234, name = "Heavy Leather", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 205,
        title = "155-205: Hillman's Shoulders / Guardian Gloves",
        text = "Craft Hillman's Leather Gloves -> Hillman's Shoulders / Barbaric Shoulders -> Thick Armor Kits.",
        waypoint = lwStart, npc = lwStart.npc,
        items = {
          { id = 4234, name = "Heavy Leather", qty = 260, buyable = true },
          { id = 4291, name = "Silken Thread", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 235,
        title = "205-235: Nightscape Headband",
        text = "Train Artisan LW at " .. lwArt.npc .. " (200+). Craft Nightscape Headbands (205-235).",
        waypoint = lwArt, npc = lwArt.npc,
        items = { { id = 4304, name = "Thick Leather", qty = 200, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 250,
        title = "235-250: Nightscape Pants / Tunic",
        text = "Craft Nightscape Pants (235-250). Get Salt Shaker at 250 for Refined Deeprock Salt CD!",
        waypoint = lwArt, npc = lwArt.npc,
        items = { { id = 4304, name = "Thick Leather", qty = 140, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 265,
        title = "250-265: Wicked Leather Gauntlets",
        text = "Craft Wicked Leather Gauntlets using Rugged Leather & Rune Thread.",
        waypoint = lwArt, npc = lwArt.npc,
        items = {
          { id = 8170, name = "Rugged Leather", qty = 120, buyable = true },
          { id = 14341, name = "Rune Thread", qty = 30, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 285,
        title = "265-285: Wicked Leather Bracers",
        text = "Craft Wicked Leather Bracers (265-285). Choose Elemental, Dragonscale, or Tribal LW!",
        waypoint = lwArt, npc = lwArt.npc,
        items = { { id = 8170, name = "Rugged Leather", qty = 180, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "285-300: Wicked Leather Headband",
        text = "Finish 285-300 with Wicked Leather Headbands (sell or DE). Remember to run your Salt Shaker every 3 days!",
        waypoint = lwArt, npc = lwArt.npc,
        items = { { id = 8170, name = "Rugged Leather", qty = 200, buyable = true } },
      },
    },
  })
end
