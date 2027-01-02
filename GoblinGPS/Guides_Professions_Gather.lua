local _, NS = ...

-- Complete 1-300 Leveling Guides for all 3 Gathering & 3 Secondary Professions
-- Uses live WoW Forever profession skill checks (GetProfessions / GetSkillLineInfo fallback)
function NS:RegisterGatheringProfessionGuides()
  local isHorde = (self:GetPlayerFaction() ~= "Alliance")

  -- 7. Herbalism (1-300)
  local herbStart = isHorde
    and { mapID = 1411, x = 0.515, y = 0.415, label = "Durotar / Tirisfal — Starter Herbs" }
    or { mapID = 1429, x = 0.438, y = 0.658, label = "Elwynn / Dun Morogh — Starter Herbs" }
  local herbMid = isHorde
    and { mapID = 1413, x = 0.515, y = 0.303, label = "The Barrens / Silverpine — Mageroyal & Briarthorn" }
    or { mapID = 1439, x = 0.363, y = 0.456, label = "Darkshore / Westfall — Mageroyal & Briarthorn" }

  NS:RegisterGuide({
    id = "prof_herbalism",
    title = "Herbalism (1-300)",
    category = "Professions (1-300)",
    profName = "Herbalism",
    desc = "Best Classic/Forever farming zones from 1 to 300 with live skill auto-check.",
    steps = {
      {
        tag = "COLLECT", targetSkill = 50,
        title = "1-50: Peacebloom, Silverleaf & Earthroot",
        text = "Loop your starter zone (Durotar/Tirisfal/Mulgore or Elwynn/Dun Morogh/Teldrassil). Turn on Find Herbs!",
        waypoint = herbStart,
      },
      {
        tag = "COLLECT", targetSkill = 100,
        title = "50-100: Mageroyal & Briarthorn",
        text = "Train Journeyman at 50. Farm Mageroyal & Briarthorn in " .. (isHorde and "The Barrens / Silverpine." or "Westfall / Darkshore / Loch Modan."),
        waypoint = herbMid,
      },
      {
        tag = "COLLECT", targetSkill = 150,
        title = "100-150: Bruiseweed, Stranglekelp & Wild Steelbloom",
        text = "Train Expert at 125! Farm Hillsbrad Foothills (rivers & hills), Stonetalon Mountains, or Ashenvale coasts (Stranglekelp sells great!).",
        waypoint = { mapID = 1424, x = 0.560, y = 0.350, label = "Hillsbrad Foothills — Herbs" },
      },
      {
        tag = "COLLECT", targetSkill = 200,
        title = "150-200: Kingsblood, Liferoot, Fadeleaf & Goldthorn",
        text = "Circle Stranglethorn Vale, Swamp of Sorrows, and Arathi Highlands. Watch for Fadeleaf & Goldthorn for high AH value!",
        waypoint = { mapID = 1434, x = 0.356, y = 0.320, label = "Stranglethorn Vale — Herbs" },
      },
      {
        tag = "COLLECT", targetSkill = 250,
        title = "200-250: Sungrass, Purple Lotus & Blindweed",
        text = "Train Artisan at 200+! Farm Swamp of Sorrows (Blindweed!), Feralas, and The Hinterlands (great Sungrass loop).",
        waypoint = { mapID = 1435, x = 0.620, y = 0.450, label = "Swamp of Sorrows — Blindweed" },
      },
      {
        tag = "COLLECT", targetSkill = 300,
        title = "250-300: Golden Sansam, Dreamfoil, Plaguebloom & Icecap",
        text = "Loop Un'Goro Crater (Golden Sansam/Dreamfoil/Mountain Silversage), Felwood, Western/Eastern Plaguelands (Plaguebloom + Black Lotus!), or Winterspring (Icecap!).",
        waypoint = { mapID = 1449, x = 0.520, y = 0.480, label = "Un'Goro Crater — Endgame Herbs" },
      },
    },
  })

  -- 8. Mining (1-300)
  local mineStart = isHorde
    and { mapID = 1411, x = 0.420, y = 0.530, label = "Durotar — Copper Veins" }
    or { mapID = 1426, x = 0.474, y = 0.525, label = "Dun Morogh — Copper Veins" }
  local mineMid = isHorde
    and { mapID = 1413, x = 0.460, y = 0.350, label = "The Barrens — Tin & Silver" }
    or { mapID = 1433, x = 0.306, y = 0.594, label = "Redridge / Wetlands — Tin & Silver" }

  NS:RegisterGuide({
    id = "prof_mining",
    title = "Mining (1-300)",
    category = "Professions (1-300)",
    profName = "Mining",
    desc = "Best Classic/Forever Mining node loops (1-300) plus Smelting tips for free skill-ups.",
    steps = {
      {
        tag = "COLLECT", targetSkill = 65,
        title = "1-65: Copper Veins (+ Smelt Copper)",
        text = "Grab a Mining Pick & Find Minerals. Circle starter zone edges and smelt every Copper Ore into Copper Bars for free points!",
        waypoint = mineStart,
      },
      {
        tag = "COLLECT", targetSkill = 125,
        title = "65-125: Tin & Silver Veins (+ Smelt Bronze)",
        text = "Train Journeyman at 50. Farm Tin & Silver along mountain rims in " .. (isHorde and "The Barrens / Hillsbrad / Silverpine." or "Redridge / Wetlands.") .. " Smelt Bronze Bars (Copper + Tin)!",
        waypoint = mineMid,
      },
      {
        tag = "COLLECT", targetSkill = 175,
        title = "125-175: Iron & Gold Veins",
        text = "Train Expert Mining at 125! Circle Arathi Highlands, Thousand Needles, and Desolace. Smelt Iron & Gold bars along the way.",
        waypoint = { mapID = 1417, x = 0.520, y = 0.460, label = "Arathi Highlands — Iron Veins" },
      },
      {
        tag = "COLLECT", targetSkill = 245,
        title = "175-245: Mithril & Truesilver Veins",
        text = "Train Artisan Mining at 200+! Badlands outer loop is king — also check The Hinterlands, Tanaris, and Searing Gorge.",
        waypoint = { mapID = 1418, x = 0.480, y = 0.520, label = "Badlands — Mithril Loop" },
      },
      {
        tag = "COLLECT", targetSkill = 275,
        title = "245-275: Small Thorium Veins",
        text = "Loop Un'Goro Crater perimeter (huge density + Crystal nodes!), Felwood, and Burning Steppes. Don't skip Truesilver!",
        waypoint = { mapID = 1449, x = 0.450, y = 0.500, label = "Un'Goro Crater — Thorium" },
      },
      {
        tag = "COLLECT", targetSkill = 300,
        title = "275-300: Rich Thorium Veins (+ Arcane Crystals!)",
        text = "Circle Eastern Plaguelands, Winterspring (south yeti caves & Frostwhisper Gorge), Silithus hives, or Azshara. Also learn Smelt Dark Iron at the Seven in BRD!",
        waypoint = { mapID = 1452, x = 0.600, y = 0.650, label = "Winterspring — Rich Thorium" },
      },
    },
  })

  -- 9. Skinning (1-300)
  local skinStart = isHorde
    and { mapID = 1411, x = 0.515, y = 0.415, label = "Durotar / Mulgore — Starter Beasts" }
    or { mapID = 1429, x = 0.438, y = 0.658, label = "Elwynn / Dun Morogh — Starter Beasts" }

  NS:RegisterGuide({
    id = "prof_skinning",
    title = "Skinning (1-300)",
    category = "Professions (1-300)",
    profName = "Skinning",
    desc = "Fastest 1-300 Skinning zones (just buy a Skinning Knife and grind beasts while leveling!).",
    steps = {
      {
        tag = "COLLECT", targetSkill = 75,
        title = "1-75: Starter Zone Beasts",
        text = "Keep a Skinning Knife in your bags! Skin every boar, raptor, wolf, and bear in your starter zone. Train Journeyman at 50.",
        waypoint = skinStart,
      },
      {
        tag = "COLLECT", targetSkill = 150,
        title = "75-150: Barrens / Hillsbrad / Westfall / Wetlands",
        text = "Train Expert at 125! Farm plainstriders, raptors, lions, and yetis (Light -> Medium -> Heavy Leather).",
        waypoint = isHorde
          and { mapID = 1413, x = 0.515, y = 0.303, label = "The Barrens — Beasts" }
          or { mapID = 1437, x = 0.250, y = 0.480, label = "Wetlands — Beasts" },
      },
      {
        tag = "COLLECT", targetSkill = 205,
        title = "150-205: Stranglethorn Vale / Desolace",
        text = "Skin Nesingwary tigers, panthers, and raptors in STV (matches leveling quests!). Train Artisan at 200+.",
        waypoint = { mapID = 1434, x = 0.356, y = 0.150, label = "STV Safari — Skinning" },
      },
      {
        tag = "COLLECT", targetSkill = 250,
        title = "205-250: Tanaris / Feralas / Hinterlands",
        text = "Feralas yetis (Feral Scar Vale) and Tanaris hyenas/basilisks give nonstop Thick & Rugged Leather.",
        waypoint = { mapID = 1444, x = 0.550, y = 0.560, label = "Feral Scar Vale — Yetis" },
      },
      {
        tag = "COLLECT", targetSkill = 300,
        title = "250-300: Un'Goro Devilsaurs & Winterspring Yetis",
        text = "Un'Goro raptors/devilsaurs (huge gold from Devilsaur Leather!) and Winterspring Ice Thistle Yetis take you straight to 300.",
        note = "Tip: Pair Finkle's Skinner (+10) with +5 Skinning gloves to skin 315 Core Hounds in Molten Core!",
        waypoint = { mapID = 1449, x = 0.500, y = 0.550, label = "Un'Goro Crater — Devilsaurs" },
      },
    },
  })

  -- 10. Cooking (1-300)
  local cookBook = isHorde
    and { mapID = 1443, x = 0.262, y = 0.697, label = "Wulan — Shadowprey (Expert Cookbook)", npc = "Wulan" }
    or { mapID = 1440, x = 0.495, y = 0.671, label = "Shandrina — Ashenvale (Expert Cookbook)", npc = "Shandrina" }
  local cookArt = { mapID = 1446, x = 0.526, y = 0.281, label = "Dirge Quikcleave — Gadgetzan (Clamlette Surprise)", npc = "Dirge Quikcleave" }

  NS:RegisterGuide({
    id = "prof_cooking",
    title = "Cooking (1-300)",
    category = "Professions (1-300)",
    profName = "Cooking",
    desc = "Fastest 1-300 Cooking guide including Expert Cookbook, Artisan Clamlette Surprise (6610) & Smoked Desert Dumplings.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 40,
        title = "1-40: Spice Bread",
        text = "Buy Simple Flour + Mild Spices from the Cooking Supply vendor and cook Spice Bread straight to 40!",
        items = {
          { id = 30817, name = "Simple Flour", qty = 45, buyable = true },
          { id = 2678, name = "Mild Spices", qty = 45, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 85,
        title = "40-85: Smoked Bear Meat / Brilliant Smallfish",
        text = "Cook Stringy Wolf Meat / Smoked Bear Meat or Raw Brilliant Smallfish (pairs great with leveling Fishing!). Train Journeyman at 50.",
        items = {
          { id = 2672, name = "Stringy Wolf Meat", qty = 45, buyable = true },
          { id = 6291, name = "Raw Brilliant Smallfish", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 130,
        title = "85-130: Boiled Clams / Longjaw Mud Snapper",
        text = "Cook Clam Meat into Boiled Clams or Raw Longjaw Mud Snappers until 130.",
        items = {
          { id = 5503, name = "Clam Meat", qty = 50, buyable = true },
          { id = 6289, name = "Raw Longjaw Mud Snapper", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 175, useItem = 16072,
        title = "130-175: Expert Cookbook & Curiously Tasty Omelet",
        text = "Buy & use Expert Cookbook from " .. cookBook.npc .. " (125+ unlocks 225 cap). Cook Curiously Tasty Omelet (Raptor Eggs) to 175.",
        waypoint = cookBook, npc = cookBook.npc,
        items = {
          { id = 16072, name = "Expert Cookbook", qty = 1, buyable = true, learnedByMaxSkill = 225, waypoint = cookBook },
          { id = 3685, name = "Raptor Egg", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 225,
        title = "175-225: Roast Raptor / Spider Sausage",
        text = "Buy Recipe: Roast Raptor (" .. (isHorde and "Nerrist, Grom'gol" or "Corporal Bluth, Rebel Camp") .. ") and cook to 225.",
        items = { { id = 12184, name = "Raptor Flesh", qty = 60, buyable = true } },
      },
      {
        tag = "QUEST", targetMaxSkill = 300, questId = 6610,
        title = "225+: Artisan Quest — Clamlette Surprise (6610)",
        text = "Bring 12x Giant Egg, 10x Zesty Clam Meat & 20x Alterac Swiss to Dirge Quikcleave in Gadgetzan to unlock 300 Cooking!",
        waypoint = cookArt, npc = cookArt.npc,
        items = {
          { id = 12207, name = "Giant Egg", qty = 12, buyable = true },
          { id = 7974, name = "Zesty Clam Meat", qty = 10, buyable = true },
          { id = 8932, name = "Alterac Swiss", qty = 20, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 285,
        title = "225-285: Monster Omelet / Tender Wolf Steak",
        text = "Cook Monster Omelet (Giant Egg) or Tender Wolf Steak (Tender Wolf Meat) up to 285.",
        waypoint = cookArt, npc = cookArt.npc,
        items = {
          { id = 12207, name = "Giant Egg", qty = 40, buyable = true },
          { id = 12208, name = "Tender Wolf Meat", qty = 40, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "285-300: Baked Salmon / Smoked Desert Dumplings",
        text = "Cook Baked Salmon (Raw Whitescale Salmon) or complete Silithus quest 8313 for Smoked Desert Dumplings (+20 Str!).",
        waypoint = { mapID = 1451, x = 0.495, y = 0.365, label = "Cenarion Hold — Silithus" },
        items = { { id = 13889, name = "Raw Whitescale Salmon", qty = 25, buyable = true } },
      },
    },
  })

  -- 11. First Aid (1-300)
  local faExp = isHorde
    and { mapID = 1445, x = 0.365, y = 0.304, label = "Balai Lok'Wein — Brackenwall (Expert First Aid)", npc = "Balai Lok'Wein" }
    or { mapID = 1417, x = 0.270, y = 0.588, label = "Deneb Walker — Stromgarde (Expert First Aid)", npc = "Deneb Walker" }
  local faArt = isHorde
    and { mapID = 1417, x = 0.734, y = 0.368, label = "Doctor Gregory Victor — Hammerfall (Triage!)", npc = "Doctor Gregory Victor", qid = 6622 }
    or { mapID = 1445, x = 0.678, y = 0.490, label = "Doctor Gustaf VanHowzen — Theramore (Triage!)", npc = "Doctor Gustaf VanHowzen", qid = 6624 }

  NS:RegisterGuide({
    id = "prof_firstaid",
    title = "First Aid (1-300)",
    category = "Professions (1-300)",
    profName = "First Aid",
    desc = "Fastest 1-300 First Aid route including Expert books & Artisan Triage quest with exact cloth counts.",
    steps = {
      {
        tag = "CRAFT", targetSkill = 40,
        title = "1-40: Linen Bandage",
        text = "Craft Linen Bandages straight to 40.",
        items = { { id = 2589, name = "Linen Cloth", qty = 50, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 80,
        title = "40-80: Heavy Linen Bandage",
        text = "Train Journeyman at 50 and craft Heavy Linen Bandages to 80.",
        items = { { id = 2589, name = "Linen Cloth", qty = 90, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 115,
        title = "80-115: Wool Bandage",
        text = "Craft Wool Bandages to 115.",
        items = { { id = 2592, name = "Wool Cloth", qty = 60, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 150,
        title = "115-150: Heavy Wool Bandage",
        text = "Craft Heavy Wool Bandages to 150 (stop at 150 until you buy Expert First Aid!).",
        items = { { id = 2592, name = "Wool Cloth", qty = 90, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 180, useItem = 16084,
        title = "150-180: Expert Book & Silk Bandage",
        text = "Buy & use 'Expert First Aid - Under Wraps' from " .. faExp.npc .. " (125+ unlocks 225 cap). Craft Silk Bandages to 180.",
        waypoint = faExp, npc = faExp.npc,
        items = {
          { id = 16084, name = "Expert First Aid - Under Wraps", qty = 1, buyable = true, learnedByMaxSkill = 225, waypoint = faExp },
          { id = 4306, name = "Silk Cloth", qty = 50, buyable = true },
        },
      },
      {
        tag = "CRAFT", targetSkill = 210,
        title = "180-210: Heavy Silk Bandage",
        text = "Learn Heavy Silk Bandage from the vendor manual and craft to 210.",
        waypoint = faExp, npc = faExp.npc,
        items = { { id = 4306, name = "Silk Cloth", qty = 80, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 225,
        title = "210-225: Mageweave Bandage",
        text = "Learn Mageweave Bandage from the manual and craft to 225 (at level 35+, go do Artisan Triage!).",
        items = { { id = 4338, name = "Mageweave Cloth", qty = 40, buyable = true } },
      },
      {
        tag = "QUEST", targetSkill = 240, questId = faArt.qid,
        title = "225-240: Artisan Triage Quest & Heavy Mageweave",
        text = "Save 15 patients (Critically -> Badly -> Injured priority!) for " .. faArt.npc .. ", then craft Heavy Mageweave Bandages to 240.",
        waypoint = faArt, npc = faArt.npc,
        items = { { id = 4338, name = "Mageweave Cloth", qty = 50, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 260,
        title = "240-260: Runecloth Bandage",
        text = "Train Runecloth Bandage at " .. faArt.npc .. " and craft to 260.",
        waypoint = faArt, npc = faArt.npc,
        items = { { id = 14047, name = "Runecloth", qty = 40, buyable = true } },
      },
      {
        tag = "CRAFT", targetSkill = 300,
        title = "260-300: Heavy Runecloth Bandage",
        text = "Train Heavy Runecloth Bandage at " .. faArt.npc .. " (290+) and craft straight to 300!",
        waypoint = faArt, npc = faArt.npc,
        items = { { id = 14047, name = "Runecloth", qty = 90, buyable = true } },
      },
    },
  })

  -- 12. Fishing (1-300)
  local fishStart = isHorde
    and { mapID = 1454, x = 0.698, y = 0.296, label = "Lumak — Orgrimmar Fishing", npc = "Lumak" }
    or { mapID = 1453, x = 0.550, y = 0.696, label = "Arnold Leland — Stormwind Fishing", npc = "Arnold Leland" }
  local fishBook = { mapID = 1434, x = 0.274, y = 0.769, label = "Old Man Heming — Booty Bay (Expert Fishing)", npc = "Old Man Heming" }
  local fishArt = { mapID = 1445, x = 0.586, y = 0.601, label = "Nat Pagle — Dustwallow Marsh (Artisan Fishing)", npc = "Nat Pagle" }

  NS:RegisterGuide({
    id = "prof_fishing",
    title = "Fishing (1-300)",
    category = "Professions (1-300)",
    profName = "Fishing",
    desc = "Fastest 1-300 Fishing route including Expert Fishing book, Nat Pagle quest (6607) & gold-making fish spots!",
    steps = {
      {
        tag = "COLLECT", targetSkill = 75,
        title = "1-75: Starter Waters (+ Shiny Bauble Lures)",
        text = "Buy a Fishing Pole and stack Shiny Baubles (+25 fishing!). Fish right in " .. (isHorde and "Orgrimmar / Undercity / Durotar." or "Stormwind / Ironforge / Elwynn."),
        waypoint = fishStart, npc = fishStart.npc,
        items = { { id = 6529, name = "Shiny Bauble", qty = 10, buyable = true } },
      },
      {
        tag = "COLLECT", targetSkill = 150,
        title = "75-150: Barrens Oases (Deviate Fish!) / Hillsbrad",
        text = "Train Journeyman at 50. Fish Barrens oases (Stagnant/Lushwater/Forgotten Pools) for Deviate Fish (great AH gold!). Use Nightcrawlers (+50).",
        waypoint = { mapID = 1413, x = 0.556, y = 0.427, label = "The Stagnant Oasis — Deviate Fish" },
        items = { { id = 6530, name = "Nightcrawler", qty = 10, buyable = true } },
      },
      {
        tag = "COLLECT", targetSkill = 225, useItem = 16083,
        title = "150-225: Expert Fishing Book (Booty Bay) & Oily Blackmouth",
        text = "Buy & read 'Expert Fishing - The Bass and You' from Old Man Heming in Booty Bay (unlocks 225 cap), then fish the STV Wild Shore / coast for Oily Blackmouth & Firefin Snapper to 225!",
        waypoint = { mapID = 1434, x = 0.252, y = 0.732, label = "STV Coast — Oily Blackmouth & Firefin (Fish to 225)" },
        turninWaypoint = { mapID = 1434, x = 0.252, y = 0.732, label = "STV Coast — Oily Blackmouth & Firefin (Fish to 225)" },
        npc = fishBook.npc,
        items = { { id = 16083, name = "Expert Fishing - The Bass and You", qty = 1, buyable = true, learnedByMaxSkill = 225, waypoint = fishBook } },
      },
      {
        tag = "QUEST", targetMaxSkill = 300, questId = 6607,
        title = "225+: Nat Pagle, Angler Extreme (6607)",
        text = "Visit Nat Pagle in Dustwallow Marsh (58.6, 60.1, req Lv 35 & Fishing 225). Catch the 4 quest fish: Feralas (Verdantis River), STV (Savage Coast), Desolace (Sar'theris Strand), and Swamp of Sorrows (Misty Reed Strand).",
        waypoint = fishArt, npc = fishArt.npc,
        items = { { id = 6532, name = "Bright Baubles", qty = 10, buyable = true } },
      },
      {
        tag = "COLLECT", targetSkill = 300,
        title = "225-300: Azshara / Tanaris / Winterspring (Gold Spots!)",
        text = "Fish Azshara Bay of Storms (Stonescale Eels — huge AH gold!), Tanaris Steamwheedle Port, or EPL/Winterspring lakes (Nightfin Snapper at night!) to 300.",
        waypoint = { mapID = 1447, x = 0.620, y = 0.600, label = "Bay of Storms — Azshara (Eels!)" },
      },
    },
  })
end
