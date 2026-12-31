local _, NS = ...

-- Complete Horde 1-60 Leveling Guides — Zygor-style granular Accept -> Objective -> Turn-in steps
-- Supports WoW Forever custom dungeons + live server quest sync
function NS:RegisterHordeLevelingGuides()
  -- 1. Undead 1-12 Tirisfal Glades
  NS:RegisterGuide({
    id = "lvl_h_tirisfal",
    title = "1-12 Tirisfal Glades (Undead)",
    category = "Leveling (1-60)",
    faction = "Horde",
    races = { "Scourge" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_h_barrens_12_20",
    desc = "Deathknell -> Brill -> Undercity fast Accept/Kill/Turn-in route.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: Rude Awakening", questId = 363,
        text = "Talk to Undertaker Mordo right in front of you in Deathknell.",
        waypoint = { mapID = 1420, x = 0.302, y = 0.717, label = "Undertaker Mordo — Deathknell", npc = "Undertaker Mordo" }, npc = "Undertaker Mordo",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Rude Awakening", questId = 363,
        text = "Head inside the Deathknell chapel and turn in to Shadow Priest Sarvis.",
        waypoint = { mapID = 1420, x = 0.308, y = 0.662, label = "Shadow Priest Sarvis — Deathknell", npc = "Shadow Priest Sarvis" }, npc = "Shadow Priest Sarvis",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: The Mindless Ones", questId = 364,
        text = "Accept The Mindless Ones from Shadow Priest Sarvis.",
        waypoint = { mapID = 1420, x = 0.308, y = 0.662, label = "Shadow Priest Sarvis — Deathknell", npc = "Shadow Priest Sarvis" }, npc = "Shadow Priest Sarvis",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Mindless Ones & Wretched Zombies", questId = 364,
        text = "Slay 8 Mindless Ones and 8 Wretched Zombies north of Deathknell.",
        waypoint = { mapID = 1420, x = 0.330, y = 0.650, label = "Mindless Ones — Deathknell" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: The Mindless Ones", questId = 364,
        text = "Return to Shadow Priest Sarvis and pick up The Damned & Marla's Last Wish.",
        waypoint = { mapID = 1420, x = 0.308, y = 0.662, label = "Shadow Priest Sarvis — Deathknell", npc = "Shadow Priest Sarvis" }, npc = "Shadow Priest Sarvis",
      },
      {
        tag = "QUEST", action = "objective", title = "Objective: The Damned & Marla's Last Wish", questId = 376, altQuestIds = { 6395 },
        text = "Collect Duskbat Pelts / Scavenger Paws and Samuel Fipps's remains (36.7, 61.8) for Marla's grave.",
        waypoint = { mapID = 1420, x = 0.367, y = 0.618, label = "Samuel Fipps — Deathknell" }, npc = "Novice Elreth",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Night Web's Hollow & Scarlet Camp", questId = 380, altQuestIds = { 381, 382, 383 },
        text = "Clear Night Web Spiders in the northwest cave (27.6, 58.3), then Scarlet Converts & Meven Korgal east.",
        waypoint = { mapID = 1420, x = 0.276, y = 0.583, label = "Night Web's Hollow" }, npc = "Executor Arren",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Brill — Set Hearthstone",
        text = "Run east to Brill and set your Hearthstone at Innkeeper Renee.",
        waypoint = { mapID = 1420, x = 0.617, y = 0.520, label = "Innkeeper Renee — Brill", npc = "Innkeeper Renee" }, npc = "Innkeeper Renee", useItem = 6948,
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Brill Hub Quests", questId = 8, altQuestIds = { 404, 365 },
        text = "Grab A Rogue's Deal, A Putrid Task, and Fields of Grief around Brill.",
        waypoint = { mapID = 1420, x = 0.606, y = 0.517, label = "Executor Zygand — Brill", npc = "Executor Zygand" }, npc = "Executor Zygand",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Agamand Mills & Fields of Grief", questId = 365, altQuestIds = { 407, 427, 374, 370, 371, 372, 362, 354, 358 },
        text = "Grab Pumpkins at Fields of Grief, clear Scarlet Crusade camps, and finish Agamand Mills (47.2, 36.6).",
        waypoint = { mapID = 1420, x = 0.472, y = 0.366, label = "Agamand Mills" }, npc = "Coleman Farthing",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Brill Finale & Undercity FP", questId = 366, altQuestIds = { 368, 369, 445, 426, 5481, 5482 },
        text = "Finish north-coast Murlocs & Gunther's Retreat (68.4, 42.1), turn in at Brill, and grab Undercity FP.",
        waypoint = { mapID = 1420, x = 0.684, y = 0.421, label = "Gunther Arcanus — Tirisfal" }, npc = "Gunther Arcanus",
      },
      {
        tag = "GOTO", action = "fly", title = "Take Zeppelin to Orgrimmar",
        text = "Ride to the Zeppelin Tower outside Brill (60.6, 58.8) and board the zeppelin to Durotar/Orgrimmar.",
        waypoint = { mapID = 1420, x = 0.606, y = 0.588, label = "Zeppelin Tower — Orgrimmar" }, useItem = 6948,
      },
    },
  })

  -- 2. Orc & Troll 1-12 Durotar
  NS:RegisterGuide({
    id = "lvl_h_durotar",
    title = "1-12 Durotar (Orc & Troll)",
    category = "Leveling (1-60)",
    faction = "Horde",
    races = { "Orc", "Troll" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_h_barrens_12_20",
    desc = "Valley of Trials -> Sen'jin -> Razor Hill -> Orgrimmar.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: Your Place in the World", questId = 4641,
        text = "Talk to Kaltunk right in front of you in the Valley of Trials.",
        waypoint = { mapID = 1411, x = 0.433, y = 0.685, label = "Kaltunk — Valley of Trials", npc = "Kaltunk" }, npc = "Kaltunk",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Your Place in the World", questId = 4641,
        text = "Turn in to Gornek in the Valley of Trials camp.",
        waypoint = { mapID = 1411, x = 0.421, y = 0.684, label = "Gornek — Valley of Trials", npc = "Gornek" }, npc = "Gornek",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Cutting Teeth", questId = 788,
        text = "Accept Cutting Teeth from Gornek.",
        waypoint = { mapID = 1411, x = 0.421, y = 0.684, label = "Gornek — Valley of Trials", npc = "Gornek" }, npc = "Gornek",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Mottled Boars", questId = 788,
        text = "Slay 10 Mottled Boars around the Valley of Trials.",
        waypoint = { mapID = 1411, x = 0.435, y = 0.655, label = "Mottled Boars — Valley of Trials" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Cutting Teeth", questId = 788,
        text = "Return to Gornek to turn in Cutting Teeth.",
        waypoint = { mapID = 1411, x = 0.421, y = 0.684, label = "Gornek — Valley of Trials", npc = "Gornek" }, npc = "Gornek",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Sarkoth", questId = 790,
        text = "Talk to Hana'zua west of the camp to pick up Sarkoth.",
        waypoint = { mapID = 1411, x = 0.406, y = 0.626, label = "Hana'zua — Valley of Trials", npc = "Hana'zua" }, npc = "Hana'zua",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Sarkoth", questId = 790,
        text = "Head up the hill south and slay Sarkoth for his claw.",
        waypoint = { mapID = 1411, x = 0.406, y = 0.671, label = "Sarkoth — Valley of Trials" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Sarkoth", questId = 790,
        text = "Return Sarkoth's claw to Hana'zua.",
        waypoint = { mapID = 1411, x = 0.406, y = 0.626, label = "Hana'zua — Valley of Trials", npc = "Hana'zua" }, npc = "Hana'zua",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Scorpids, Peons & Burning Blade Coven", questId = 789, altQuestIds = { 4402, 5441, 792, 794 },
        text = "Wake lazy peons, gather Cactus Apples, kill Scorpids, and clear Burning Blade Coven (42.8, 52.8).",
        waypoint = { mapID = 1411, x = 0.428, y = 0.528, label = "Burning Blade Coven" }, npc = "Zuretha Fargaze", useItem = 16114,
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Razor Hill — Set Hearthstone",
        text = "Stop by Sen'jin Village (55.9, 74.7), then run north to Razor Hill and set Hearthstone.",
        waypoint = { mapID = 1411, x = 0.516, y = 0.416, label = "Innkeeper Grosk — Razor Hill", npc = "Innkeeper Grosk" }, npc = "Innkeeper Grosk", useItem = 6948,
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Razor Hill & Sen'jin Loop", questId = 805, altQuestIds = { 784, 791, 837 },
        text = "Pick up Encroachment, Practical Prey, Break a Few Eggs, and Tiragarde Keep quests.",
        waypoint = { mapID = 1411, x = 0.520, y = 0.435, label = "Gar'Thok — Razor Hill", npc = "Gar'Thok" }, npc = "Gar'Thok",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Tiragarde Keep & Echo Isles", questId = 784, altQuestIds = { 825, 815, 806, 816, 834, 835 },
        text = "Clear Kul Tiras sailors (58.4, 55.6), then slay Zalazane & loot Minshina's Skull on Echo Isles (67.4, 87.8).",
        waypoint = { mapID = 1411, x = 0.674, y = 0.878, label = "Zalazane — Echo Isles", npc = "Zalazane" }, npc = "Master Gadrin",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Razor Hill & Grab Conscript (840)", questId = 812, altQuestIds = { 840 },
        text = "Turn in completed quests at Razor Hill/Sen'jin and accept Conscript of the Horde.",
        waypoint = { mapID = 1411, x = 0.508, y = 0.438, label = "Takrin Pathseeker — Razor Hill" },
      },
      {
        tag = "GOTO", action = "goto", title = "Cross West into The Barrens", questId = 840,
        text = "Cross Southfury River into The Barrens and turn in at Kargal Battlescar (62.3, 19.4).",
        waypoint = { mapID = 1413, x = 0.623, y = 0.194, label = "Kargal Battlescar — Barrens", npc = "Kargal Battlescar" }, npc = "Kargal Battlescar",
      },
    },
  })

  -- 3. Tauren 1-12 Mulgore
  NS:RegisterGuide({
    id = "lvl_h_mulgore",
    title = "1-12 Mulgore (Tauren)",
    category = "Leveling (1-60)",
    faction = "Horde",
    races = { "Tauren" },
    minLevel = 1,
    maxLevel = 12,
    nextGuideId = "lvl_h_barrens_12_20",
    desc = "Camp Narache -> Bloodhoof Village -> Thunder Bluff -> The Barrens.",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: The Hunt Begins", questId = 747,
        text = "Talk to Grull Hawkwind in Camp Narache.",
        waypoint = { mapID = 1412, x = 0.449, y = 0.771, label = "Grull Hawkwind — Camp Narache", npc = "Grull Hawkwind" }, npc = "Grull Hawkwind",
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: A Humble Task", questId = 752,
        text = "Talk to Chief Hawkwind nearby in Camp Narache.",
        waypoint = { mapID = 1412, x = 0.442, y = 0.761, label = "Chief Hawkwind — Camp Narache", npc = "Chief Hawkwind" }, npc = "Chief Hawkwind",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: A Humble Task (Grab Follow-up)", questId = 752,
        text = "Turn in to Greatmother Hawkwind southeast and accept the water pitcher follow-up.",
        waypoint = { mapID = 1412, x = 0.500, y = 0.811, label = "Greatmother Hawkwind — Camp Narache", npc = "Greatmother Hawkwind" }, npc = "Greatmother Hawkwind",
      },
      {
        tag = "QUEST", action = "objective", title = "Kill: Plainstriders & Fetch Well Water", questId = 747, altQuestIds = { 753 },
        text = "Hunt Plainstriders and fetch well water southeast (53.6, 80.7).",
        waypoint = { mapID = 1412, x = 0.536, y = 0.807, label = "Camp Narache Well" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: The Hunt Begins & Well Water", questId = 747, altQuestIds = { 753 },
        text = "Return to Grull Hawkwind and Chief Hawkwind in Camp Narache.",
        waypoint = { mapID = 1412, x = 0.449, y = 0.771, label = "Grull Hawkwind — Camp Narache", npc = "Grull Hawkwind" }, npc = "Grull Hawkwind",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Bristleback Quilboar & Sharptusk", questId = 755, altQuestIds = { 757, 780, 3376, 763 },
        text = "Clear Quilboar south (58, 85) and slay Chief Sharptusk Thornmantle (64.6, 77.9).",
        waypoint = { mapID = 1412, x = 0.646, y = 0.779, label = "Chief Sharptusk — Mulgore", npc = "Chief Sharptusk Thornmantle" }, npc = "Chief Hawkwind",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Bloodhoof Village — Set Hearthstone",
        text = "Follow the road north to Bloodhoof Village and set Hearthstone at Innkeeper Kauth.",
        waypoint = { mapID = 1412, x = 0.468, y = 0.609, label = "Innkeeper Kauth — Bloodhoof", npc = "Innkeeper Kauth" }, npc = "Innkeeper Kauth", useItem = 6948,
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Bloodhoof Hub Quests", questId = 745, altQuestIds = { 748, 761, 746 },
        text = "Grab Sharing the Land, Poison Water, Swoop Hunting, and Dwarven Digging.",
        waypoint = { mapID = 1412, x = 0.475, y = 0.602, label = "Baine Bloodhoof — Bloodhoof", npc = "Baine Bloodhoof" }, npc = "Baine Bloodhoof",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Windfury Harpies & Venture Co. Mine", questId = 743, altQuestIds = { 756, 754, 759, 766, 771, 772, 773 },
        text = "Purify wells, clear northwest Harpies, and finish Venture Co. Mine (61.5, 47.4).",
        waypoint = { mapID = 1412, x = 0.615, y = 0.474, label = "Venture Co. Mine" }, npc = "Mull Thunderhorn",
      },
      {
        tag = "GOTO", action = "fly", title = "Thunder Bluff FP -> Ride to Crossroads", questId = 833, altQuestIds = { 861 },
        text = "Grab the Thunder Bluff FP (47.0, 49.8), train skills, and ride east into The Barrens.",
        waypoint = { mapID = 1413, x = 0.515, y = 0.303, label = "The Crossroads — Barrens" },
      },
    },
  })

  -- 4. 12-20 The Barrens & Silverpine (RFC / WC)
  NS:RegisterGuide({
    id = "lvl_h_barrens_12_20",
    title = "12-20 The Barrens & Silverpine (RFC/WC)",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 12,
    maxLevel = 20,
    nextGuideId = "lvl_h_20_26",
    desc = "Crossroads hub, Ratchet, Ragefire Chasm, Wailing Caverns, and optional Silverpine circuit.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Crossroads: Grab FP & Set Hearthstone",
        text = "Pick up the Crossroads Flight Path (51.5, 30.3) and bind Hearthstone at Innkeeper Boorand.",
        waypoint = { mapID = 1413, x = 0.515, y = 0.303, label = "Crossroads FP — Barrens", npc = "Devrak" }, npc = "Innkeeper Boorand Plainswind", useItem = 6948,
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Crossroads Hub Quests", questId = 844, altQuestIds = { 869, 870 },
        text = "Accept Plainstrider Menace, Raptor Thieves, and The Forgotten Pools.",
        waypoint = { mapID = 1413, x = 0.522, y = 0.310, label = "Sergra Darkthorn — Crossroads", npc = "Sergra Darkthorn" }, npc = "Sergra Darkthorn",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Northern Barrens & Forgotten Pools", questId = 869, altQuestIds = { 870, 871, 872, 850, 855 },
        text = "Inspect Forgotten Pools (45.1, 22.5), kill Kolkar leaders, Razormanes & northwest Harpies.",
        waypoint = { mapID = 1413, x = 0.451, y = 0.225, label = "The Forgotten Pools" }, npc = "Tonga Runetotem",
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Crossroads Northern Loop", questId = 844, altQuestIds = { 845, 870, 871 },
        text = "Turn in completed quests at Crossroads and grab follow-ups.",
        waypoint = { mapID = 1413, x = 0.522, y = 0.310, label = "Crossroads — Barrens" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Ratchet & Grab FP",
        text = "Ride east to Ratchet and pick up the Flight Path (63.1, 37.2).",
        waypoint = { mapID = 1413, x = 0.631, y = 0.372, label = "Ratchet FP — Barrens" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Ratchet Quests", questId = 887, altQuestIds = { 895, 896, 890 },
        text = "Pick up Southsea Freebooters, WANTED: Baron Longshore, Miner's Fortune, and The Missing Shipment.",
        waypoint = { mapID = 1413, x = 0.626, y = 0.362, label = "Gazlowe — Ratchet", npc = "Gazlowe" }, npc = "Gazlowe",
      },
      {
        tag = "QUEST", action = "objective", title = "Objective: Southsea Pirates & Sludge Fen", questId = 894, altQuestIds = { 895, 896, 887 },
        text = "Clear Southsea Freebooters south of Ratchet, then finish Samophlange at Sludge Fen (52.4, 11.6).",
        waypoint = { mapID = 1413, x = 0.524, y = 0.116, label = "Sludge Fen — Barrens" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Ragefire Chasm (Lv 13-18)", questId = 5728, altQuestIds = { 5726, 5727 },
        text = "Grab Hidden Enemies (Thrall) & RFC quests. Clear Ragefire Chasm inside Orgrimmar (52.6, 49.0).",
        waypoint = { mapID = 1454, x = 0.526, y = 0.490, label = "Ragefire Chasm — Orgrimmar" }, npc = "Thrall",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Stagnant Oasis & Echeyakee", questId = 875, altQuestIds = { 876, 880, 881, 903, 848, 865 },
        text = "Finish The Stagnant Oasis (55.6, 42.7), Altered Beings, Harpy Lieutenants, and Echeyakee.",
        waypoint = { mapID = 1413, x = 0.556, y = 0.427, label = "The Stagnant Oasis" }, npc = "Tonga Runetotem",
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Wailing Caverns (Lv 17-24)", questId = 914, altQuestIds = { 1489, 1490 },
        text = "Grab Leaders of the Fang, Deviate Hides, Smart Drinks & Trouble at the Docks. Clear WC (46.0, 35.7).",
        waypoint = { mapID = 1413, x = 0.460, y = 0.357, label = "Wailing Caverns Entrance" }, npc = "Nara Wildmane",
      },
      {
        tag = "QUEST", action = "objective", title = "Optional: Silverpine Sepulcher Bonus Loop", questId = 421, altQuestIds = { 422, 423, 424, 435, 447, 477, 478, 480, 481, 482 },
        text = "Clear Sepulcher quests (Prove Your Worth, Arugal's Folly, Ivar the Foul) for extra XP before Stonetalon.",
        waypoint = { mapID = 1421, x = 0.442, y = 0.409, label = "The Sepulcher — Silverpine", npc = "Dalar Dawnweaver" }, npc = "Dalar Dawnweaver",
      },
    },
  })

  -- 5. 20-26 Stonetalon / Southern Barrens / Hillsbrad (14 granular Zygor steps!)
  NS:RegisterGuide({
    id = "lvl_h_20_26",
    title = "20-26 Stonetalon / S. Barrens / Hillsbrad",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 20,
    maxLevel = 26,
    nextGuideId = "lvl_h_26_32",
    desc = "Granular Zygor-style Camp Taurajo -> Stonetalon -> SFK -> Tarren Mill -> BFD route.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Camp Taurajo & Grab FP",
        text = "Ride south down the Barrens road to Camp Taurajo and grab the Flight Path (44.5, 59.2).",
        waypoint = { mapID = 1413, x = 0.445, y = 0.592, label = "Camp Taurajo FP" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Camp Taurajo Quests", questId = 878, altQuestIds = { 882, 899 },
        text = "Accept Tribes at War, Ishamuhale, and Consumed by Hatred.",
        waypoint = { mapID = 1413, x = 0.445, y = 0.592, label = "Mangletooth — Camp Taurajo", npc = "Mangletooth" }, npc = "Mangletooth",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Quilboars & Southern Barrens Beasts", questId = 878, altQuestIds = { 879, 882, 883, 884, 885, 897, 899 },
        text = "Clear Bristleback Quilboars east/south of Taurajo, kill Lakota'mani & Ishamuhale, and collect Blood Shards.",
        waypoint = { mapID = 1413, x = 0.470, y = 0.675, label = "Southern Barrens Quilboars" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Camp Taurajo Quests", questId = 878, altQuestIds = { 879, 882, 899 },
        text = "Return to Mangletooth and Jorn Skyseer at Camp Taurajo to turn in.",
        waypoint = { mapID = 1413, x = 0.445, y = 0.592, label = "Camp Taurajo — Turn In" }, npc = "Mangletooth",
      },
      {
        tag = "GOTO", action = "goto", title = "Ride to Sun Rock Retreat (Stonetalon)",
        text = "Head northwest through Honor's Stand into Stonetalon Mountains and grab the Sun Rock FP (45.1, 59.8).",
        waypoint = { mapID = 1442, x = 0.451, y = 0.598, label = "Sun Rock Retreat FP" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Sun Rock Retreat Quests", questId = 1061, altQuestIds = { 6282 },
        text = "Pick up Spirits of Stonetalon and Harpies Threaten at Sun Rock Retreat.",
        waypoint = { mapID = 1442, x = 0.472, y = 0.611, label = "Maggran Earthbinder — Sun Rock", npc = "Maggran Earthbinder" }, npc = "Maggran Earthbinder",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Windshear Crag (Venture Co.)", questId = 1062, altQuestIds = { 1068, 1093, 1094, 1095 },
        text = "Slay Venture Co. Loggers & Operators in Windshear Crag and grab Shredder Operating Manuals.",
        waypoint = { mapID = 1442, x = 0.630, y = 0.520, label = "Windshear Crag — Stonetalon" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Harpies & Deepmoss Spiders", questId = 6282, altQuestIds = { 6284, 6421 },
        text = "Clear Harpies in the Charred Vale / northwest ridges and collect Deepmoss Eggs for Arachnophobia.",
        waypoint = { mapID = 1442, x = 0.540, y = 0.720, label = "Deepmoss Spiders — Stonetalon" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Sun Rock Retreat Quests", questId = 1062, altQuestIds = { 1068, 6282, 6284, 6421 },
        text = "Turn in your Stonetalon quests at Sun Rock Retreat.",
        waypoint = { mapID = 1442, x = 0.451, y = 0.598, label = "Sun Rock Retreat — Turn In" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Shadowfang Keep (Lv 20-30)", questId = 1013, altQuestIds = { 1014, 1098 },
        text = "Grab Deathstalkers in Shadowfang (Sepulcher), Arugal Must Die, and The Book of Ur. Clear SFK!",
        waypoint = { mapID = 1421, x = 0.448, y = 0.678, label = "Shadowfang Keep Entrance" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Tarren Mill & Grab FP",
        text = "Ride east from Silverpine into Hillsbrad Foothills and grab the Tarren Mill FP (60.1, 18.6).",
        waypoint = { mapID = 1424, x = 0.601, y = 0.186, label = "Tarren Mill FP — Hillsbrad" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Tarren Mill Quests", questId = 496, altQuestIds = { 527, 549, 567 },
        text = "Accept Elixir of Suffering, Battle of Hillsbrad, WANTED: Syndicate Personnel, and Dangerous!.",
        waypoint = { mapID = 1424, x = 0.623, y = 0.203, label = "High Executor Darthalia", npc = "High Executor Darthalia" }, npc = "High Executor Darthalia",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Hillsbrad Fields & Syndicate", questId = 498, altQuestIds = { 502, 509, 527, 528, 529, 549, 567 },
        text = "Run Battle of Hillsbrad, clear Hillsbrad Farms/Southshore guards, and hunt Bears/Mountain Lions.",
        waypoint = { mapID = 1424, x = 0.360, y = 0.460, label = "Hillsbrad Fields" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Blackfathom Deeps (Lv 24-32)", questId = 6561, altQuestIds = { 6562, 6563, 6564, 6565, 6921 },
        text = "Grab Blackfathom Villainy & Allegiance to the Old Gods. Clear BFD on Zoram Strand (14.6, 13.8 Ashenvale).",
        waypoint = { mapID = 1440, x = 0.146, y = 0.138, label = "Blackfathom Deeps Entrance" },
      },
    },
  })

  -- 6. 26-32 Thousand Needles / Alterac / Dalaran (RFK)
  NS:RegisterGuide({
    id = "lvl_h_26_32",
    title = "26-32 Needles / Alterac / Dalaran (RFK)",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 26,
    maxLevel = 32,
    nextGuideId = "lvl_h_32_40",
    desc = "Freewind Post, Shimmering Flats, RFK, Hammerfall & City of Dalaran.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Freewind Post & Grab FP",
        text = "Ride south through Barrens down the Great Lift to Freewind Post (45.1, 49.1).",
        waypoint = { mapID = 1441, x = 0.451, y = 0.491, label = "Freewind Post FP" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Freewind Post Quests", questId = 4841, altQuestIds = { 4767, 4821, 4865, 5147 },
        text = "Accept Pacify the Centaur, Wind Rider, Alien Egg, Serpent Wild, and Test of Faith.",
        waypoint = { mapID = 1441, x = 0.456, y = 0.506, label = "Cliffwatcher Longhorn", npc = "Cliffwatcher Longhorn" }, npc = "Cliffwatcher Longhorn",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Freewind & Test of Faith", questId = 4841, altQuestIds = { 4767, 4821, 4865, 5147 },
        text = "Complete Centaur camps, Wyvern Eggs, and jump off the ledge for Test of Faith!",
        waypoint = { mapID = 1441, x = 0.520, y = 0.440, label = "Thousand Needles Camps" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Shimmering Flats Race Track", questId = 1104, altQuestIds = { 1105, 1110, 1111, 1175, 1176 },
        text = "Pick up all Mirage Raceway quests — super dense loop XP!",
        waypoint = { mapID = 1441, x = 0.781, y = 0.771, label = "Mirage Raceway — Pozzik", npc = "Pozzik" }, npc = "Pozzik",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Shimmering Flats Salt Flats Loop", questId = 1104, altQuestIds = { 1105, 1110, 1111, 1112, 1175, 1176, 1178 },
        text = "Circle the flats collecting Scorpid Venom, Shells, Rocket Car Parts, and Vulture Gizzards.",
        waypoint = { mapID = 1441, x = 0.800, y = 0.650, label = "Shimmering Flats" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Razorfen Kraul (Lv 28-35)", questId = 1101, altQuestIds = { 1102, 1109, 1142, 1144 },
        text = "Enter southern Barrens (42.9, 90.2) for Willix the Importer, Blueleaf Tubers, and A Vengeful Fate.",
        waypoint = { mapID = 1413, x = 0.429, y = 0.902, label = "Razorfen Kraul Entrance" },
      },
      {
        tag = "QUEST", action = "objective", title = "Alterac Finale & Hammerfall FP", questId = 533, altQuestIds = { 544, 545, 552, 553, 556, 557, 655, 671, 672, 674 },
        text = "Finish Prison Break In, Helcular's Revenge, and unlock Hammerfall FP in Arathi (73.1, 32.7).",
        waypoint = { mapID = 1417, x = 0.731, y = 0.327, label = "Hammerfall FP — Arathi", npc = "Tor'gan" }, npc = "Tor'gan",
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Forever: City of Dalaran Dungeon (28-35)",
        text = "Enter through the western city sewers of Dalaran (Alterac Mountains 8.5, 59.3).",
        waypoint = { mapID = 1416, x = 0.085, y = 0.593, label = "City of Dalaran Entrance" },
      },
    },
  })

  -- 7. 32-40 STV / Desolace / Arathi / Riverglades (SM & Drowned City)
  NS:RegisterGuide({
    id = "lvl_h_32_40",
    title = "32-40 STV / Desolace / Riverglades (SM & Drowned)",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 32,
    maxLevel = 40,
    nextGuideId = "lvl_h_40_48",
    desc = "Granular Nesingwary Safari, Grom'gol, Desolace, Riverglades (35+), Scarlet Monastery & The Drowned City.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Zeppelin to Grom'gol & Grab FP",
        text = "Take the Zeppelin from Orgrimmar to Grom'gol Base Camp (32.5, 29.4 STV) and grab the Flight Path.",
        waypoint = { mapID = 1434, x = 0.325, y = 0.294, label = "Grom'gol Base Camp FP" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Nesingwary's Expedition Safari", questId = 185, altQuestIds = { 190, 194, 583 },
        text = "Ride north to Nesingwary's Camp (35.6, 10.6 STV) and accept Welcome to the Jungle, Tiger Mastery, Panther Mastery, and Raptor Mastery.",
        waypoint = { mapID = 1434, x = 0.356, y = 0.106, label = "Hemet Nesingwary — STV", npc = "Hemet Nesingwary" }, npc = "Hemet Nesingwary",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Northern STV Safari & Bloodscalp", questId = 185, altQuestIds = { 190, 194, 581, 582, 584, 585, 586, 568, 570 },
        text = "Hunt Tigers, Panthers & Raptors around northern STV, plus Bloodscalp Trolls & Grom'gol defense quests.",
        waypoint = { mapID = 1434, x = 0.310, y = 0.180, label = "Northern STV Hunting Grounds" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Turn in: Nesingwary & Grom'gol Quests", questId = 185, altQuestIds = { 190, 194, 568, 570 },
        text = "Turn in your completed Safari quests at Nesingwary's Camp and troll quests at Grom'gol.",
        waypoint = { mapID = 1434, x = 0.356, y = 0.106, label = "Nesingwary's Expedition — Turn In", npc = "Hemet Nesingwary" }, npc = "Hemet Nesingwary",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Shadowprey Village (Desolace) & Grab FP",
        text = "Ride southwest through Stonetalon into Desolace and grab the Shadowprey Village FP (21.6, 74.1).",
        waypoint = { mapID = 1443, x = 0.216, y = 0.741, label = "Shadowprey Village FP" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Shadowprey Village Quests", questId = 1365, altQuestIds = { 1368, 1380, 1432, 5381 },
        text = "Pick up Khan Dez'hepah, Gelkis/Magram Alliance, Hand of Iruxos & Bone Collector quests.",
        waypoint = { mapID = 1443, x = 0.224, y = 0.731, label = "Shadowprey Quest Givers", npc = "Jinar'Zillen" }, npc = "Jinar'Zillen",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Desolace Centaur & Kodo Graveyard", questId = 1365, altQuestIds = { 1366, 1368, 1370, 1380, 1381, 1432, 1433, 1434, 1435, 1436 },
        text = "Clear Centaur camps, Kodo Graveyard (Bone Collector), and turn in at Shadowprey Village.",
        waypoint = { mapID = 1443, x = 0.510, y = 0.580, label = "Kodo Graveyard & Centaurs" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Arathi Highlands (Hammerfall)", questId = 676, altQuestIds = { 677, 678, 679 },
        text = "Complete Call to Arms, Foul Magics, and Raising Spirits around Hammerfall (73.1, 32.7) & Stromgarde.",
        waypoint = { mapID = 1417, x = 0.731, y = 0.327, label = "Hammerfall — Arathi" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Scarlet Monastery (GY/Lib/Arm/Cath)", questId = 1048, altQuestIds = { 1049, 1051, 1053 },
        text = "Grab Into The Scarlet Monastery (Undercity) & Hearts of Zeal. Get The Scarlet Key in Library!",
        waypoint = { mapID = 1420, x = 0.854, y = 0.324, label = "Scarlet Monastery" },
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Forever: The Drowned City (35-42) & Riverglades",
        text = "Run The Drowned City (21.4, 27.9 STV underwater) and check out the WoW Forever tab for The Riverglades (Lv 35-45) — huge gold for your Lv 40 mount!",
        waypoint = { mapID = 1434, x = 0.214, y = 0.279, label = "The Drowned City Entrance" },
      },
    },
  })

  -- 8. 40-48 Badlands / Tanaris / Feralas / Riverglades (ZF & Krol'dok)
  NS:RegisterGuide({
    id = "lvl_h_40_48",
    title = "40-48 Badlands / Tanaris / Feralas (ZF & Krol'dok)",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 40,
    maxLevel = 48,
    nextGuideId = "lvl_h_48_54",
    desc = "Granular Kargath, Gadgetzan, Camp Mojache, Zul'Farrak (Carrot!) & Krol'dok Stronghold.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Kargath (Badlands) & Grab FP",
        text = "Head to Kargath (4.0, 44.8 Badlands) and grab the Flight Path — essential Horde hub for Uldaman & BRM!",
        waypoint = { mapID = 1418, x = 0.040, y = 0.448, label = "Kargath FP — Badlands" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Badlands Quests", questId = 710, altQuestIds = { 711, 782, 1419, 2258 },
        text = "Pick up Broken Alliances, Coyote Thieves, Badlands Reagent Run, and Study of the Elements (Lotwil Veriatus 25.8, 44.9).",
        waypoint = { mapID = 1418, x = 0.258, y = 0.449, label = "Lotwil Veriatus — Badlands", npc = "Lotwil Veriatus" }, npc = "Lotwil Veriatus",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Badlands Elementals & Ogres", questId = 710, altQuestIds = { 711, 712, 713, 714, 715, 716, 782, 2258, 1418, 1419, 1420 },
        text = "Farm Rock Elementals (Elemental Earth sells great!), Buzzards, Coyotes, and Ogres; turn in at Kargath.",
        waypoint = { mapID = 1418, x = 0.170, y = 0.780, label = "Badlands Rock Elementals" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Gadgetzan (Tanaris) & Grab FP",
        text = "Head south from Thousand Needles into Tanaris and grab the Gadgetzan FP (51.6, 25.4).",
        waypoint = { mapID = 1446, x = 0.516, y = 0.254, label = "Gadgetzan FP — Tanaris" },
      },
      {
        tag = "QUEST", action = "accept", title = "Accept: Gadgetzan & Steamwheedle Quests", questId = 1690, altQuestIds = { 1707, 2781, 2875, 8365, 8366 },
        text = "Pick up Wastewander Justice, Water Pouch Bounty, WANTED: Caliph Scorpidsting, Pirate Hats Ahoy! & Southsea Shakedown.",
        waypoint = { mapID = 1446, x = 0.524, y = 0.284, label = "Chief Engineer Bilgewhizzle", npc = "Chief Engineer Bilgewhizzle" }, npc = "Chief Engineer Bilgewhizzle",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Tanaris Wastewanders & Southsea Pirates", questId = 1690, altQuestIds = { 1691, 1707, 2781, 2875, 8365, 8366 },
        text = "Clear Wastewander camps east of Gadgetzan and Southsea Pirates at Lost Rigger Cove (73, 47).",
        waypoint = { mapID = 1446, x = 0.630, y = 0.300, label = "Wastewander Camps — Tanaris" },
      },
      {
        tag = "DUNGEON", action = "dungeon", title = "Dungeon: Zul'Farrak (Lv 44-54 — Carrot on a Stick!)", questId = 2768, altQuestIds = { 2770, 2846, 2865, 3042, 3527 },
        text = "Grab Gahz'rilla (Shimmering Flats — Carrot on a Stick +3% mount speed!), Divino-matic Rod, Troll Temper & Tiara of the Deep.",
        waypoint = { mapID = 1446, x = 0.387, y = 0.200, label = "Zul'Farrak Entrance" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Camp Mojache (Feralas) & Grab FP",
        text = "Ride west from Thousand Needles into Feralas and grab the Camp Mojache FP (75.4, 44.3).",
        waypoint = { mapID = 1444, x = 0.754, y = 0.443, label = "Camp Mojache FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Feralas — Camp Mojache Quests", questId = 2973, altQuestIds = { 2974, 2975, 2976, 2987, 3121, 3122, 2862, 2863 },
        text = "Pick up and clear Gordunni Cobalt, War on the Woodpaw, The Ogres of Feralas & A New Cloak's Sheen.",
        waypoint = { mapID = 1444, x = 0.748, y = 0.428, label = "Camp Mojache Quest Loop", npc = "Hadoken Swiftstrider" }, npc = "Hadoken Swiftstrider",
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Forever: Krol'dok Stronghold (40-47 — Riverglades)",
        text = "Northern Riverglades on the hill above Sunnyglade (37.5, 37.3) — drops the Krol'dok set & strong blues!",
        waypoint = { mapID = 2548, x = 0.375, y = 0.373, label = "Krol'dok Stronghold Entrance" },
      },
    },
  })

  -- 9. 48-54 Searing Gorge / Hinterlands / Un'Goro / Felwood
  NS:RegisterGuide({
    id = "lvl_h_48_54",
    title = "48-54 Gorge / Hinterlands / Un'Goro / Felwood",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 48,
    maxLevel = 54,
    nextGuideId = "lvl_h_54_60",
    desc = "Granular Thorium Point, Revantusk (Guard Captain trinket!), Un'Goro, Felwood, Alcaz Prison & Blackmaw Hold.",
    steps = {
      {
        tag = "GOTO", action = "goto", title = "Travel to Thorium Point (Searing Gorge) & Grab FP",
        text = "Head west from Badlands into Searing Gorge and grab the Thorium Point FP (34.8, 30.8).",
        waypoint = { mapID = 1427, x = 0.348, y = 0.308, label = "Thorium Point FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Searing Gorge Quests", questId = 7722, altQuestIds = { 7723, 7724, 7727, 7728, 7729, 3441, 3442, 3443, 3452, 3453, 3454 },
        text = "Pick up & clear What the Flux?, Fiery Menace!, Incendosaurs?, Curse These Fat Fingers & Divine Retribution.",
        waypoint = { mapID = 1427, x = 0.386, y = 0.278, label = "Hansel Heavyhands — Thorium Point", npc = "Hansel Heavyhands" }, npc = "Hansel Heavyhands",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Revantusk Village (Hinterlands) & Grab FP",
        text = "Ride east across The Hinterlands to the eastern coast and grab the Revantusk Village FP (81.7, 81.8).",
        waypoint = { mapID = 1425, x = 0.817, y = 0.818, label = "Revantusk Village FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Revantusk & Jintha'Alor (Rune of the Guard Captain!)", questId = 7815, altQuestIds = { 7816, 7828, 7829, 7830, 7841, 7842, 7843, 7844, 7845 },
        text = "Clear Snapjaws, Gammerita & Jintha'Alor elites (Job Opening: Guard Captain of Revantusk Village awards BiS melee trinket Rune of the Guard Captain!).",
        waypoint = { mapID = 1425, x = 0.650, y = 0.720, label = "Jintha'Alor — Hinterlands" }, npc = "Runk Windtamer",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Marshal's Refuge (Un'Goro) & Grab FP",
        text = "Drop into Un'Goro Crater from southwestern Tanaris and grab the Marshal's Refuge FP (45.2, 5.8).",
        waypoint = { mapID = 1449, x = 0.452, y = 0.058, label = "Marshal's Refuge FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Un'Goro Crater Dense Quest Loop", questId = 4289, altQuestIds = { 4290, 4291, 4292, 3881, 3882, 3883, 3884, 4501, 4502, 4503, 4504 },
        text = "Pick up every quest at Marshal's Refuge & Torwa Pathfinder (71.6, 76.0). Collect Power Crystals, Bloodpetals, Alien Ecology & Bait for Lar'korwi.",
        waypoint = { mapID = 1449, x = 0.500, y = 0.500, label = "Un'Goro Crater Loop" }, npc = "Williden Marshal",
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Bloodvenom Post (Felwood) & Grab FP",
        text = "Ride north from Ashenvale into Felwood and grab the Bloodvenom Post FP (34.4, 54.0).",
        waypoint = { mapID = 1448, x = 0.344, y = 0.540, label = "Bloodvenom Post FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Felwood & Timbermaw Tunnel Prep", questId = 4102, altQuestIds = { 5155, 5156, 5157, 5158, 5159, 5165, 5202, 5203, 5204 },
        text = "Clear Jaedenar, Verifying the Corruption, and Deadwood Furbolgs to reach Unfriendly/Neutral with Timbermaw Hold for safe passage to Winterspring!",
        waypoint = { mapID = 1448, x = 0.380, y = 0.590, label = "Jaedenar & Timbermaw — Felwood" }, npc = "Greta Mosshoof",
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Dungeons: Maraudon / Alcaz Prison (48-55) / Blackmaw",
        text = "Run Maraudon (46-55), Sunken Temple (50-60), WoW Forever's Alcaz Prison (Dustwallow 77.5, 17.5), and Blackmaw Hold (Azshara 38.6, 33.2).",
        waypoint = { mapID = 1445, x = 0.775, y = 0.175, label = "Alcaz Prison Entrance" },
      },
    },
  })

  -- 10. 54-60 Plaguelands / Steppes / Winterspring / Silithus
  NS:RegisterGuide({
    id = "lvl_h_54_60",
    title = "54-60 Plaguelands / Winterspring / Silithus",
    category = "Leveling (1-60)",
    faction = "Horde",
    minLevel = 54,
    maxLevel = 60,
    nextGuideId = "tier05_chain",
    desc = "Final sprint to 60 — WPL Cauldrons, Tirion -> In Dreams (Mark of Fordring!), Flame Crest, Everlook & Silithus -> Tier 0.5!",
    steps = {
      {
        tag = "QUEST", action = "accept", title = "Accept: The Bulwark & Argent Dawn Commission (WPL)", questId = 5096, altQuestIds = { 5228, 5542 },
        text = "Grab your Argent Dawn Commission (wear it for Scourgestones!) and accept Scarlet Diversions & the 4 Cauldron quests at The Bulwark (26.6, 57.6 WPL).",
        waypoint = { mapID = 1422, x = 0.266, y = 0.576, label = "The Bulwark — WPL", npc = "Shadow Priestess Vandis" }, npc = "Shadow Priestess Vandis",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: WPL Cauldrons & Watchtowers", questId = 5096, altQuestIds = { 5098, 5228, 5229, 5230, 5231, 5232, 5233, 5234, 5235, 5236, 5542, 5543, 5544 },
        text = "Clear Felstone Field, Dalson's Tears, Writhing Haunt & Gahrron's Withering cauldrons for massive XP!",
        waypoint = { mapID = 1422, x = 0.460, y = 0.520, label = "WPL Scourge Cauldrons" },
      },
      {
        tag = "GOTO", action = "goto", title = "Travel to Light's Hope Chapel (EPL) & Grab FP",
        text = "Ride east into Eastern Plaguelands and grab the Light's Hope Chapel FP (80.2, 57.0).",
        waypoint = { mapID = 1423, x = 0.802, y = 0.570, label = "Light's Hope Chapel FP" },
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Tirion Fordring -> In Dreams (Mark of Fordring!)", questId = 5210, altQuestIds = { 5181, 5211, 5241, 5242, 5281, 5742, 5781, 5845, 5848, 5944 },
        text = "Visit Tirion Fordring (7.6, 43.7 EPL) and complete Redemption -> Of Love and Family -> In Dreams for BiS pre-raid melee neck Mark of Fordring!",
        waypoint = { mapID = 1423, x = 0.076, y = 0.437, label = "Tirion Fordring — EPL", npc = "Tirion Fordring" }, npc = "Tirion Fordring",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Burning Steppes (Flame Crest) & Attunements", questId = 4726, altQuestIds = { 4808, 4809, 4810 },
        text = "Grab Flame Crest FP (65.6, 24.2). Run Broodling Essence and start Onyxia (Warlord's Command 4903) + Molten Core (7848).",
        waypoint = { mapID = 1428, x = 0.656, y = 0.242, label = "Flame Crest FP — Steppes" }, npc = "Kibler",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Winterspring (Everlook) Quests", questId = 3908, altQuestIds = { 3909, 5054, 5055, 5056, 5057, 5121, 5123, 4842 },
        text = "Grab Everlook FP (60.5, 36.3). Clear Ursius, Brumeran, Shy-Rotam & High Chief Winterfall.",
        waypoint = { mapID = 1452, x = 0.605, y = 0.363, label = "Everlook FP — Winterspring" }, npc = "Salfa",
      },
      {
        tag = "QUEST", action = "objective", title = "Clear: Silithus (Cenarion Hold) to Ding 60!", questId = 8275, altQuestIds = { 8276, 8277, 8278, 8279, 8280, 8281 },
        text = "Grab Cenarion Hold FP (48.7, 36.7). Clear Taking Back Silithus & Twilight Text turn-ins to hit Level 60!",
        waypoint = { mapID = 1451, x = 0.487, y = 0.367, label = "Cenarion Hold FP — Silithus" }, npc = "Commander Mar'alith",
      },
      {
        tag = "FOREVER", action = "dungeon", title = "Hit 60 -> Tier 0.5, Shaper's Terrace & Mount Hyjal!",
        text = "Run BRD, LBRS, UBRS, Strat, Scholo, Dire Maul, Shaper's Terrace (48.1, 6.1 Un'Goro), and Mount Hyjal! Switch to the Tier Armor or WoW Forever tab next.",
        waypoint = { mapID = 1449, x = 0.481, y = 0.061, label = "Shaper's Terrace Entrance" },
      },
    },
  })
end
