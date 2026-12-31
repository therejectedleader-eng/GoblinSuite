local _, NS = ...

-- Seasonal Holidays & Recurring World Events Guides (Classic / WoW Forever)
function NS:RegisterEventGuides()
  local fac = NS:GetPlayerFaction()
  local isHorde = (fac ~= "Alliance")

  -- 1. Darkmoon Faire (Monthly)
  NS:RegisterGuide({
    id = "event_darkmoon_faire",
    title = "Darkmoon Faire (Monthly — Decks & +10% Buff)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Monthly event (1st full week): Turn in Darkmoon Decks (Heroism/Blue Dragon/Maelstrom), grab Sayge's +10% Damage buff & tickets.",
    steps = {
      {
        tag = "EVENT", action = "goto", title = "Travel to Darkmoon Faire (Mulgore / Elwynn)",
        text = "Darkmoon Faire alternates monthly between Mulgore (south of Thunder Bluff, 37.0, 39.0) and Elwynn Forest (south of Goldshire, 41.5, 69.5).",
        waypoint = isHorde
          and { mapID = 1412, x = 0.370, y = 0.390, label = "Darkmoon Faire — Mulgore" }
          or  { mapID = 1429, x = 0.415, y = 0.695, label = "Darkmoon Faire — Elwynn" },
      },
      {
        tag = "QUEST", action = "objective", title = "Grab Sayge's World Buff (+10% Damage / Stats)",
        text = "Talk to Sayge for a 2-hour world buff! For +10% Damage: choose Option 1 -> Option 1. For +10% Armor: Option 1 -> Option 2. For +10% Stamina: Option 3 -> Option 1.",
        waypoint = isHorde
          and { mapID = 1412, x = 0.372, y = 0.394, label = "Sayge — Darkmoon Faire", npc = "Sayge" }
          or  { mapID = 1429, x = 0.418, y = 0.692, label = "Sayge — Darkmoon Faire", npc = "Sayge" },
        npc = "Sayge",
      },
      {
        tag = "COLLECT", action = "turnin", title = "Turn In Darkmoon Decks (Professor Thaddeus Paleo)",
        text = "Combine Ace-Eight of Warlords (Darkmoon Card: Heroism), Beasts (Blue Dragon), Elementals (Maelstrom), or Portals (Twisting Nether) and turn them in to Professor Thaddeus Paleo!",
        waypoint = isHorde
          and { mapID = 1412, x = 0.365, y = 0.388, label = "Professor Thaddeus Paleo", npc = "Professor Thaddeus Paleo" }
          or  { mapID = 1429, x = 0.412, y = 0.698, label = "Professor Thaddeus Paleo", npc = "Professor Thaddeus Paleo" },
        npc = "Professor Thaddeus Paleo",
      },
      {
        tag = "COLLECT", action = "objective", title = "Ticket Turn-Ins & Darkmoon Storage Box",
        text = "Turn in Thorium Widgets, Dense Grinding Stones, Rugged Armor Kits, Glowing Scorpid Blood, or Evil Bat Eyes for Prize Tickets (1200 tickets = Amulet of the Darkmoon / Orb of the Darkmoon; 50 tickets = 14-slot Darkmoon Storage Box).",
        waypoint = isHorde
          and { mapID = 1412, x = 0.368, y = 0.392, label = "Gelvas Grimegate (Tickets)", npc = "Gelvas Grimegate" }
          or  { mapID = 1429, x = 0.415, y = 0.695, label = "Gelvas Grimegate (Tickets)", npc = "Gelvas Grimegate" },
        npc = "Gelvas Grimegate",
      },
    },
  })

  -- 2. Feast of Winter Veil (Dec 15 - Jan 2)
  NS:RegisterGuide({
    id = "event_winter_veil",
    title = "Feast of Winter Veil (Dec-Jan — Greench & Presents)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Greatfather Winter cookies, Metzen the Reindeer, The Abominable Greench (Smokeywood gift & Winter's Might) & Dec 25 presents.",
    steps = {
      {
        tag = "EVENT", action = "accept", title = "Visit Greatfather Winter (Orgrimmar / Ironforge)",
        text = "Pick up 'Treats for Greatfather Winter' (5 Gingerbread Cookies + 1 Ice Cold Milk) and 'Stolen Winter Veil Treats' / 'Metzen the Reindeer' from Smokywood Pastures vendors.",
        waypoint = isHorde
          and { mapID = 1454, x = 0.525, y = 0.695, label = "Greatfather Winter — Orgrimmar", npc = "Greatfather Winter" }
          or  { mapID = 1455, x = 0.330, y = 0.670, label = "Greatfather Winter — Ironforge", npc = "Greatfather Winter" },
        npc = "Greatfather Winter",
      },
      {
        tag = "QUEST", action = "objective", title = "Defeat The Abominable Greench (Alterac Mountains)",
        text = "Head to Growless Cave in Alterac Mountains (35.5, 72.5). Kill The Abominable Greench (lvl 36 Elite) and loot the Stolen Treats from the nearby crate. Return for a Smokywood Pastures Special Gift (chance at Snowmaster 9000 / Formula: Winter's Might / Green Helper Box!).",
        waypoint = { mapID = 1416, x = 0.355, y = 0.725, label = "The Abominable Greench — Alterac" },
      },
      {
        tag = "QUEST", action = "objective", title = "Rescue Metzen the Reindeer (Searing Gorge / Tanaris)",
        text = "Find Metzen at the Dark Iron camp in Searing Gorge (68.0, 34.0) or Southsea Pirate camp in Tanaris (73.0, 48.0), sprinkle Reindeer Dust on him, and return for Preserved Holly!",
        waypoint = { mapID = 1427, x = 0.680, y = 0.340, label = "Metzen — Searing Gorge" },
      },
      {
        tag = "EVENT", action = "turnin", title = "Open Presents Under the Tree (Dec 25 - Jan 2)",
        text = "Starting December 25, loot all 6 Winter Veil Presents under the tree in Orgrimmar / Ironforge for Snowman Kit, Clockwork Rocket Bot, Red/Green Helper Box & Winter Veil toys!",
        waypoint = isHorde
          and { mapID = 1454, x = 0.525, y = 0.695, label = "Winter Veil Tree — Orgrimmar" }
          or  { mapID = 1455, x = 0.330, y = 0.670, label = "Winter Veil Tree — Ironforge" },
      },
    },
  })

  -- 3. Lunar Festival (Jan - Feb)
  NS:RegisterGuide({
    id = "event_lunar_festival",
    title = "Lunar Festival (Jan-Feb — Omen & +10% Stats)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Collect Coins of Ancestry from Elders, summon & defeat Omen in Moonglade for Elune's Blessing (+10% All Stats buff!), and buy Lunar patterns.",
    steps = {
      {
        tag = "EVENT", action = "accept", title = "Start Lunar Festival & Grab Lunar Invitation",
        text = "Talk to the Lunar Festival Harbinger outside your capital city to pick up 'The Lunar Festival' and receive your Lunar Festival Invitation (teleports straight to Moonglade!).",
        waypoint = isHorde
          and { mapID = 1454, x = 0.440, y = 0.380, label = "Lunar Harbinger — Orgrimmar" }
          or  { mapID = 1455, x = 0.290, y = 0.650, label = "Lunar Harbinger — Ironforge" },
      },
      {
        tag = "QUEST", action = "objective", title = "Collect Coins of Ancestry & Buy Patterns in Moonglade",
        text = "Use your Lunar Invitation to teleport to Moonglade (53.5, 35.5). Spend Coins of Ancestry at Valadar Starsong for Festive Dress/Suit patterns, Everlasting Fireworks & Elune's Lantern.",
        waypoint = { mapID = 1450, x = 0.535, y = 0.355, label = "Valadar Starsong — Moonglade", npc = "Valadar Starsong" },
        npc = "Valadar Starsong",
      },
      {
        tag = "RAID", action = "objective", title = "Defeat Omen in Moonglade (Elune's Blessing +10% Stats)",
        text = "Join a raid group at Lake Elune'ara (63.5, 62.5 Moonglade). Fire Cluster Rockets at the rocket launchers to summon Omen, defeat him, and step into the moonlight beam for Elune's Blessing (+10% All Stats for 1 hr)!",
        waypoint = { mapID = 1450, x = 0.635, y = 0.625, label = "Omen Spawn — Moonglade" },
      },
    },
  })

  -- 4. Love is in the Air (February)
  NS:RegisterGuide({
    id = "event_love_is_in_the_air",
    title = "Love is in the Air (Feb — +30 AP / +45 SP Buffs)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Grab Perfume/Cologne, trade Love Tokens with guards for Gift of Adoration, Lovely Black Dress & massive 1-hour raid buffs.",
    steps = {
      {
        tag = "EVENT", action = "goto", title = "Buy Cologne / Perfume & Collect Love Tokens",
        text = "Buy Cologne or Perfume from any Innkeeper, spray yourself, and talk to city guards/NPCs every hour to collect Love Tokens & Gift of Adoration boxes.",
        waypoint = isHorde
          and { mapID = 1454, x = 0.540, y = 0.685, label = "Orgrimmar Innkeeper" }
          or  { mapID = 1453, x = 0.525, y = 0.655, label = "Stormwind Innkeeper" },
      },
      {
        tag = "COLLECT", action = "turnin", title = "Turn In Pledges & Stockpile Chocolate Buffs",
        text = "Open Gift of Adoration boxes for Box of Chocolates (+30 AP, +45 Spell Power, +15 Stamina, or +2% Hit buffs!), Silver Shafted Arrow (Peddlefeet pet), and Lovely Dresses.",
        waypoint = isHorde
          and { mapID = 1454, x = 0.340, y = 0.380, label = "Kwee Q. Peddlefeet — Orgrimmar" }
          or  { mapID = 1453, x = 0.620, y = 0.750, label = "Kwee Q. Peddlefeet — Stormwind" },
      },
    },
  })

  -- 5. Children's Week (May)
  NS:RegisterGuide({
    id = "event_childrens_week",
    title = "Children's Week (May — Free Companion Pet + Gold)",
    category = "Holidays & Events",
    minLevel = 10,
    maxLevel = 60,
    desc = "Quick sight-seeing quest chain with your Orphan Whistle for Speedy (turtle), Whiskers (rat), Mr. Wiggles (pig), or 5g.",
    steps = {
      {
        tag = "EVENT", action = "accept", title = "Pick Up Orphan Whistle (Orgrimmar / Stormwind)",
        text = isHorde
          and "Talk to Orphan Matron Battlewail in The Drag, Orgrimmar (70.8, 25.4) to get your Orcish Orphan Whistle."
          or  "Talk to Orphan Matron Nightingale in Cathedral Square, Stormwind (47.4, 38.6) to get your Human Orphan Whistle.",
        waypoint = isHorde
          and { mapID = 1454, x = 0.708, y = 0.254, label = "Orphan Matron Battlewail", npc = "Orphan Matron Battlewail" }
          or  { mapID = 1453, x = 0.474, y = 0.386, label = "Orphan Matron Nightingale", npc = "Orphan Matron Nightingale" },
      },
      {
        tag = "QUEST", action = "objective", title = "Complete Orphan Sight-Seeing Tour & Ice Cream",
        text = "Summon your orphan at each required landmark (Frontier / Lordaeron / Ratchet / Thousand Needles / Westfall / Loch Modan) and grab Tigule and Foror's Strawberry Ice Cream.",
        waypoint = { mapID = 1413, x = 0.631, y = 0.372, label = "Ratchet — The Barrens" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Return Orphan & Choose Your Pet",
        text = "Turn in 'A Warden of the Horde' / 'A Warden of the Alliance' back at the Orphan Matron to choose Speedy, Whiskers the Rat, Mr. Wiggles, or Curmudgeon's Payoff (5g)!",
        waypoint = isHorde
          and { mapID = 1454, x = 0.708, y = 0.254, label = "Orphan Matron Battlewail", npc = "Orphan Matron Battlewail" }
          or  { mapID = 1453, x = 0.474, y = 0.386, label = "Orphan Matron Nightingale", npc = "Orphan Matron Nightingale" },
      },
    },
  })

  -- 6. Midsummer Fire Festival (Jun - Jul)
  NS:RegisterGuide({
    id = "event_midsummer",
    title = "Midsummer Fire Festival (Jun-Jul — +10% XP & Crit Buff)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Spin the Ribbon Pole for +10% XP, toss Burning Blossoms for +3% Spell/Melee Crit & Fire Resist, and honor/desecrate bonfires.",
    steps = {
      {
        tag = "EVENT", action = "goto", title = "Visit Capital Bonfire & Spin Ribbon Pole (+10% XP!)",
        text = "Click the Midsummer Ribbon Pole next to your capital bonfire for 60 seconds to stack up to a 1-hour +10% XP buff (insane for leveling alts!).",
        waypoint = isHorde
          and { mapID = 1454, x = 0.465, y = 0.380, label = "Midsummer Bonfire — Orgrimmar" }
          or  { mapID = 1455, x = 0.645, y = 0.245, label = "Midsummer Bonfire — Ironforge" },
      },
      {
        tag = "COLLECT", action = "objective", title = "Honor Bonfires & Grab Fire Festival Buffs",
        text = "Visit zone bonfires for Burning Blossoms and buy Fire-toasted Bun (+2% Hit!), Midsummer Sausage (+23 SP!), Toasted Smorc (+4 MP5), and Elderberry Pie (+30 Stam).",
        waypoint = isHorde
          and { mapID = 1413, x = 0.520, y = 0.280, label = "Bonfire — Crossroads" }
          or  { mapID = 1436, x = 0.450, y = 0.620, label = "Bonfire — Westfall" },
      },
    },
  })

  -- 7. Hallow's End (Oct 18 - Nov 1)
  NS:RegisterGuide({
    id = "event_hallows_end",
    title = "Hallow's End (Oct-Nov — +25% Stam/Spirit Wickerman)",
    category = "Holidays & Events",
    minLevel = 1,
    maxLevel = 60,
    desc = "Grab the massive +25% Stamina & Spirit Wickerman world buff, Trick-or-Treat innkeepers hourly, and collect masks/wands.",
    steps = {
      {
        tag = "EVENT", action = "goto", title = "Grab the Wickerman Buff (+25% Stamina & Spirit!)",
        text = "Visit the Wickerman Festival outside Undercity (62.0, 67.5 Tirisfal Glades) at night (8pm+) to receive Invocation of the Wickerman (+25% HP/Mana regen & +25% Stamina/Spirit for 2 hours!).",
        waypoint = { mapID = 1420, x = 0.620, y = 0.675, label = "Wickerman — Tirisfal Glades" },
      },
      {
        tag = "COLLECT", action = "objective", title = "Trick-or-Treat Innkeepers & Stink Bomb Quests",
        text = "Speak to any Innkeeper once per hour for a Treat Bag (Weighted Jack-o'-Lanterns, Hallowed Wands, Masks & Candy). Check your capital's Orphan/Festival NPC for Stink Bomb & Candy quests.",
        waypoint = isHorde
          and { mapID = 1458, x = 0.675, y = 0.380, label = "Undercity Innkeeper" }
          or  { mapID = 1453, x = 0.525, y = 0.655, label = "Stormwind Innkeeper" },
      },
    },
  })

  -- 8. Stranglethorn Fishing Extravaganza (Weekly — Sunday 2pm)
  NS:RegisterGuide({
    id = "event_stv_fishing",
    title = "STV Fishing Extravaganza (Sundays 2:00 PM)",
    category = "Holidays & Events",
    minLevel = 30,
    maxLevel = 60,
    desc = "Weekly Sunday tournament: catch 40 Speckled Tastyfish first for Arcanite Fishing Pole / Hook of the Master Angler, plus Lucky Fishing Hat!",
    steps = {
      {
        tag = "EVENT", action = "goto", title = "Set Hearth to Booty Bay Before 2:00 PM Sunday",
        text = "Bind your Hearthstone to the Booty Bay Inn (27.1, 77.3 STV) so you can instant-hearth the moment you catch 40 Speckled Tastyfish! Bring Aquadynamic Fish Attractors.",
        waypoint = { mapID = 1434, x = 0.271, y = 0.773, label = "Booty Bay Inn & Riggle Bassbait", npc = "Riggle Bassbait" },
        npc = "Riggle Bassbait",
      },
      {
        tag = "COLLECT", action = "objective", title = "Fish Schools of Tastyfish Along the STV Coast",
        text = "At 2:00 PM server time, fish Schools of Tastyfish along the western & southern STV beaches (avoid mobs, mount between pools). Watch for rare Keefer's Angelfish (Lucky Fishing Hat!), Dezian Queenfish, and Brownell's Blue Striped Racer.",
        waypoint = { mapID = 1434, x = 0.245, y = 0.450, label = "STV Western Coast Pools" },
      },
      {
        tag = "QUEST", action = "turnin", title = "Hearth & Turn In to Riggle Bassbait / Fishbot 5000",
        text = "Hearth straight to Booty Bay and turn in 40 Speckled Tastyfish to Riggle Bassbait (winner gets Arcanite Fishing Pole or Hook of the Master Angler!), or trade rare fish to Fishbot 5000 for Lucky Fishing Hat / Nat Pagle's Extreme Anglin' Boots!",
        waypoint = { mapID = 1434, x = 0.271, y = 0.773, label = "Riggle Bassbait — Booty Bay", npc = "Riggle Bassbait" },
        npc = "Riggle Bassbait",
      },
    },
  })
end
