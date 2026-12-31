local _, NS = ...

-- ForeverGuide Talent Advisor (Classic / WoW Forever 10-60 Leveling & Gold Farming Builds)
-- Features:
-- 1. Build dropdown per class (Leveling + Gold Farming + Role specs)
-- 2. Level Order view AND Visual Tree View (point split per tree + every talent's target rank)
-- 3. Live Blizzard Talent Frame overlay (glowing NEXT border + target badges right on talent icons!)
local Talents = {}
NS.Talents = Talents

local Z_BG       = { 0.08, 0.085, 0.10, 0.96 }
local Z_HEADER   = { 0.06, 0.065, 0.08, 0.98 }
local Z_ROW      = { 0.12, 0.13, 0.16, 0.95 }
local Z_BORDER   = { 0.22, 0.24, 0.30, 1 }
local Z_ORANGE   = { 0.96, 0.65, 0.14, 1 }
local Z_ORANGE_D = { 0.24, 0.17, 0.06, 0.96 }
local Z_GREEN_D  = { 0.08, 0.20, 0.12, 0.92 }

-- Canonical Classic/Forever 3-tree names per class (for Tree View order & split display)
Talents.CLASS_TREES = {
  PALADIN = { "Holy", "Protection", "Retribution" },
  WARLOCK = { "Affliction", "Demonology", "Destruction" },
  MAGE    = { "Arcane", "Fire", "Frost" },
  WARRIOR = { "Arms", "Fury", "Protection" },
  ROGUE   = { "Assassination", "Combat", "Subtlety" },
  HUNTER  = { "Beast Mastery", "Marksmanship", "Survival" },
  PRIEST  = { "Discipline", "Holy", "Shadow" },
  DRUID   = { "Balance", "Feral Combat", "Restoration" },
  SHAMAN  = { "Elemental", "Enhancement", "Restoration" },
}

-- Each step: { tree, name, points, note }
-- Total points per build <= 51 (levels 10-60)
Talents.BUILDS = {
  PALADIN = {
    {
      id = "pal_ret_level",
      name = "Leveling — Retribution (2H Fast)",
      summary = "Fastest 10-60 solo leveling: Pursuit of Justice run speed, Seal of Command, Vengeance, then Consecration.",
      steps = {
        { "Retribution", "Benediction", 5, "Cuts Seal & Judgement mana cost by 15%." },
        { "Retribution", "Improved Judgement", 2, "Shorter Judgement CD for smoother kills." },
        { "Retribution", "Deflection", 3, "Extra Parry = less downtime while leveling." },
        { "Retribution", "Seal of Command", 1, "Huge slow-2H burst proc — core Ret leveling seal." },
        { "Retribution", "Pursuit of Justice", 2, "+8% movement & mount speed — saves hours leveling!" },
        { "Retribution", "Conviction", 5, "+5% melee crit to fuel Vengeance." },
        { "Retribution", "Sanctity Aura", 1, "+10% Holy damage (Seal of Command & Judgement)." },
        { "Retribution", "Two-Handed Weapon Specialization", 3, "+6% damage with all 2H weapons." },
        { "Retribution", "Deflection", 2, "Finish 5/5 Deflection." },
        { "Retribution", "Vengeance", 5, "+15% Physical & Holy damage after crits." },
        { "Retribution", "Repentance", 1, "Clutch 6s incapacitate for interrupts & tough pulls." },
        { "Holy", "Divine Strength", 5, "+10% Strength scales melee & block." },
        { "Holy", "Spiritual Focus", 5, "70% pushback protection when healing mid-fight." },
        { "Holy", "Consecration", 1, "Essential AoE ground damage for multi-mob pulls." },
        { "Protection", "Redoubt", 5, "Big block boost if you swap to shield." },
        { "Protection", "Precision", 3, "+3% Hit reduces misses on higher-level mobs." },
        { "Protection", "Toughness", 2, "Extra armor for solo & dungeons." },
      },
    },
    {
      id = "pal_prot_aoe",
      name = "Gold Farm & Tank — Prot AoE (11/31/9)",
      summary = "Dungeon tanking & Krol'dok / Demon Forged AoE gold farming (DME, SM, Hearthglen, EPL): Consecration + BoS + Holy Shield.",
      steps = {
        { "Holy", "Divine Strength", 5, "+10% Strength for threat & block value." },
        { "Holy", "Spiritual Focus", 5, "Uninterrupted emergency heals." },
        { "Holy", "Consecration", 1, "Core AoE threat & farming spell." },
        { "Protection", "Redoubt", 5, "+30% Block chance when struck." },
        { "Protection", "Precision", 3, "+3% melee Hit for steady threat." },
        { "Protection", "Toughness", 5, "+10% Armor from plate & shield." },
        { "Protection", "Blessing of Sanctuary", 1, "Flat damage reduction + Holy thorns on every block!" },
        { "Protection", "Improved Righteous Fury", 3, "+50% Holy threat for dungeon tanking." },
        { "Protection", "Shield Specialization", 3, "+30% Block Value." },
        { "Protection", "Reckoning", 5, "Extra melee swings when hit — huge threat & seal procs." },
        { "Protection", "One-Handed Weapon Specialization", 5, "+10% 1H damage." },
        { "Protection", "Holy Shield", 1, "+30% Block + Holy damage on every block!" },
        { "Retribution", "Benediction", 5, "15% cheaper Seals & Judgements." },
        { "Retribution", "Deflection", 4, "+4% Parry." },
      },
    },
    {
      id = "pal_holy_shock",
      name = "Gold Farm / Solo — Holy Shockadin (31/20/0)",
      summary = "Deep Holy (Illumination + Holy Shock) + Prot (Blessing of Sanctuary + Reckoning) for high-sustain solo & boss farming.",
      steps = {
        { "Holy", "Divine Intellect", 5, "+10% Intellect for big mana pool." },
        { "Holy", "Spiritual Focus", 5, "Zero pushback on Holy Light / Flash of Light." },
        { "Holy", "Consecration", 1, "AoE damage & threat." },
        { "Holy", "Improved Lay on Hands", 2, "Bonus armor & shorter CD." },
        { "Holy", "Illumination", 5, "Massive mana refund on every crit heal." },
        { "Holy", "Improved Blessing of Wisdom", 2, "Stronger passive MP5." },
        { "Holy", "Divine Favor", 1, "Guaranteed crit on next heal or Holy Shock." },
        { "Holy", "Sanctified Light", 3, "+6% crit on Holy Light." },
        { "Holy", "Holy Power", 5, "+5% Holy spell crit." },
        { "Holy", "Lasting Judgement", 1, "Longer Judgement of Wisdom / Light." },
        { "Holy", "Holy Shock", 1, "Instant-cast heal or Holy nuke!" },
        { "Protection", "Redoubt", 5, "+30% Block chance." },
        { "Protection", "Precision", 3, "+3% melee Hit." },
        { "Protection", "Toughness", 5, "+10% Armor." },
        { "Protection", "Blessing of Sanctuary", 1, "Flat mitigation + block thorns." },
        { "Protection", "Shield Specialization", 3, "+30% Block Value." },
        { "Protection", "Reckoning", 3, "Bonus melee swings for weapon/trinket procs." },
      },
    },
  },
  WARLOCK = {
    {
      id = "lock_aff_level",
      name = "Leveling & Gold Farm — Affliction Drain-Tank",
      summary = "Zero-downtime 10-60 leveling & Maraudon/DME solo farming: Instant Corruption, Siphon Life, Nightfall & Dark Pact.",
      steps = {
        { "Affliction", "Improved Corruption", 5, "Makes Corruption instant cast — #1 Warlock talent!" },
        { "Affliction", "Suppression", 3, "+6% Affliction Hit so DoTs & Fear land cleanly." },
        { "Affliction", "Improved Drain Soul", 2, "Big mana regen burst when finishing mobs." },
        { "Affliction", "Improved Life Tap", 2, "+20% mana per Life Tap — infinite sustain." },
        { "Affliction", "Improved Drain Life", 3, "Boosts Drain Life healing while facetanking." },
        { "Affliction", "Fel Concentration", 5, "70% pushback protection on Drain Life & Drain Soul!" },
        { "Affliction", "Nightfall", 2, "Free instant-cast Shadow Bolts from Corruption & Drain Life." },
        { "Affliction", "Grim Reach", 2, "+20% range on all Affliction spells." },
        { "Affliction", "Siphon Life", 1, "Extra DoT that heals you every tick — zero downtime!" },
        { "Affliction", "Shadow Mastery", 5, "+10% all Shadow damage & Drain Life healing." },
        { "Affliction", "Dark Pact", 1, "Drain pet mana instead of drinking!" },
        { "Demonology", "Improved Healthstone", 2, "Bigger emergency heal." },
        { "Demonology", "Demonic Embrace", 3, "+9% Stamina for bigger HP & Life Tap pool." },
        { "Demonology", "Improved Voidwalker", 3, "Stronger Voidwalker Torment & Sacrifice shield." },
        { "Demonology", "Fel Intellect", 5, "Huge pet mana pool to feed Dark Pact." },
        { "Demonology", "Fel Stamina", 5, "Tankier pet for multi-mob pulls." },
        { "Demonology", "Demonic Embrace", 2, "Finish 5/5 Demonic Embrace." },
      },
    },
    {
      id = "lock_demo_level",
      name = "Leveling & Solo — Demonology (Soul Link)",
      summary = "Ultra-safe pet-tanking & Soul Link build for soloing tough elites and DME Satyrs.",
      steps = {
        { "Affliction", "Improved Corruption", 5, "Always grab instant Corruption first." },
        { "Demonology", "Demonic Embrace", 5, "+15% Stamina." },
        { "Demonology", "Improved Voidwalker", 3, "Stronger Voidwalker threat & Sacrifice." },
        { "Demonology", "Fel Intellect", 2, "More pet mana." },
        { "Demonology", "Fel Stamina", 5, "Much tankier pet." },
        { "Demonology", "Fel Domination", 1, "Emergency 0.5s pet resummon." },
        { "Demonology", "Master Summoner", 2, "Cheaper, faster pet summons." },
        { "Demonology", "Unholy Power", 5, "+20% pet damage." },
        { "Demonology", "Master Demonologist", 5, "Huge pet-based damage/mitigation buffs." },
        { "Demonology", "Soul Link", 1, "30% of all damage taken transfers to your pet!" },
        { "Affliction", "Improved Life Tap", 2, "+20% mana from Life Tap." },
        { "Affliction", "Suppression", 3, "+6% Affliction Hit." },
        { "Affliction", "Fel Concentration", 5, "Uninterrupted Drain Life." },
        { "Affliction", "Nightfall", 2, "Instant Shadow Bolt procs." },
        { "Affliction", "Grim Reach", 2, "+20% Affliction range." },
        { "Affliction", "Improved Drain Soul", 3, "Extra mana regen." },
      },
    },
  },
  MAGE = {
    {
      id = "mage_frost_level",
      name = "Leveling — Frost (Single-Target Safe)",
      summary = "Best 10-60 Mage leveling: control, Shatter crits, Cold Snap, Ice Block & Ice Barrier.",
      steps = {
        { "Frost", "Improved Frostbolt", 5, "Faster 2.5s Frostbolts." },
        { "Frost", "Elemental Precision", 3, "+6% Frost/Fire Hit & cheaper spells." },
        { "Frost", "Ice Shards", 5, "+100% Frost crit damage bonus." },
        { "Frost", "Frostbite", 3, "15% chance to freeze targets in place." },
        { "Frost", "Piercing Ice", 3, "+6% Frost damage." },
        { "Frost", "Cold Snap", 1, "Resets all Frost cooldowns (Nova, Ice Block, Barrier)." },
        { "Frost", "Shatter", 5, "+50% crit chance against frozen targets!" },
        { "Frost", "Arctic Reach", 2, "+20% Frost range." },
        { "Frost", "Ice Block", 1, "Immunity panic button." },
        { "Frost", "Winter's Chill", 2, "Stacks extra Frost crit." },
        { "Frost", "Ice Barrier", 1, "Huge absorb shield — zero spell pushback!" },
        { "Arcane", "Arcane Subtlety", 2, "Less threat in dungeons." },
        { "Arcane", "Arcane Focus", 3, "+6% Arcane Hit." },
        { "Arcane", "Arcane Concentration", 5, "Clearcasting free spells!" },
        { "Arcane", "Arcane Meditation", 3, "15% mana regen while casting." },
        { "Frost", "Frost Channeling", 3, "-15% Frost mana cost." },
        { "Frost", "Permafrost", 4, "Longer, stronger Chill slows." },
      },
    },
    {
      id = "mage_aoe_gold",
      name = "Gold Farm — Frost AoE (DME / Maraudon)",
      summary = "Dedicated AoE gold farm spec (NO Frostbite so pulls stay tightly grouped!): Imp. Blizzard, Permafrost, Clearcasting & Ice Barrier.",
      steps = {
        { "Frost", "Elemental Precision", 3, "+6% Frost Hit & cheaper Blizzards." },
        { "Frost", "Improved Frost Nova", 2, "Shorter Nova CD for safe resets." },
        { "Frost", "Permafrost", 3, "Stronger, longer Blizzard slows." },
        { "Frost", "Improved Blizzard", 3, "Adds chill slow to every Blizzard tick — core AoE talent!" },
        { "Frost", "Piercing Ice", 3, "+6% Frost AoE damage." },
        { "Frost", "Arctic Reach", 2, "+20% Blizzard & Cone of Cold radius." },
        { "Frost", "Frost Channeling", 3, "-15% Frost mana cost." },
        { "Frost", "Cold Snap", 1, "Double Frost Nova / Ice Barrier / Ice Block." },
        { "Frost", "Improved Cone of Cold", 3, "+35% Cone of Cold AoE burst." },
        { "Frost", "Ice Block", 1, "Gather-pull immunity." },
        { "Frost", "Shatter", 5, "Massive Cone of Cold & Flamestrike crits on Nova." },
        { "Frost", "Ice Shards", 4, "+80% crit damage." },
        { "Frost", "Ice Barrier", 1, "Absorb shield while gathering packs." },
        { "Arcane", "Arcane Subtlety", 2, "Unlock Arcane Concentration." },
        { "Arcane", "Arcane Focus", 3, "Unlock Arcane Concentration." },
        { "Arcane", "Arcane Concentration", 5, "10% free Clearcasting Blizzard/Arcane Explosion!" },
        { "Arcane", "Improved Arcane Explosion", 3, "+6% Arcane Explosion crit for DME Lashers." },
        { "Arcane", "Evocation / Arcane Meditation", 4, "Faster mana recovery between pulls." },
      },
    },
  },
  WARRIOR = {
    {
      id = "war_arms_level",
      name = "Leveling & Gold Farm — Arms (2H Sweeping Strikes)",
      summary = "Top 10-60 Warrior leveling & open-world farming: Tactical Mastery, Sweeping Strikes cleave, Mortal Strike & Fury Cruelty.",
      steps = {
        { "Arms", "Deflection", 5, "+5% Parry reduces damage taken." },
        { "Arms", "Improved Rend", 3, "Strong early bleed." },
        { "Arms", "Tactical Mastery", 5, "Keep 25 Rage when stance-dancing!" },
        { "Arms", "Improved Overpower", 2, "+50% crit on Overpower." },
        { "Arms", "Anger Management", 1, "Passive Rage generation in combat." },
        { "Arms", "Deep Wounds", 3, "Crits apply bleed damage." },
        { "Arms", "Impale", 2, "+20% crit damage on abilities." },
        { "Arms", "Two-Handed Weapon Specialization", 5, "+5% 2H damage." },
        { "Arms", "Sweeping Strikes", 1, "Melt 2 mobs at once!" },
        { "Arms", "Axe / Sword / Polearm Specialization", 3, "+3% weapon mastery bonus." },
        { "Arms", "Mortal Strike", 1, "Signature hard-hitting instant attack." },
        { "Fury", "Cruelty", 5, "+5% melee crit." },
        { "Fury", "Unbridled Wrath", 5, "Extra Rage on melee hits." },
        { "Fury", "Blood Craze", 3, "Passive regen when crit." },
        { "Fury", "Improved Battle Shout", 5, "Stronger AP buff." },
        { "Fury", "Enrage", 2, "Big damage boost when crit." },
      },
    },
  },
  ROGUE = {
    {
      id = "rog_combat_level",
      name = "Leveling — Combat Swords",
      summary = "Fastest 10-60 Rogue leveling: Riposte, Dual Wield Spec, Blade Flurry, Sword Spec & Adrenaline Rush.",
      steps = {
        { "Combat", "Improved Sinister Strike", 2, "40 Energy Sinister Strike." },
        { "Combat", "Lightning Reflexes", 3, "+3% Dodge." },
        { "Combat", "Deflection", 5, "+5% Parry to unlock Riposte." },
        { "Combat", "Precision", 5, "+5% Hit — huge for dual-wielding!" },
        { "Combat", "Riposte", 1, "10 Energy counterattack + disarm." },
        { "Combat", "Dual Wield Specialization", 5, "+50% off-hand damage." },
        { "Combat", "Blade Flurry", 1, "Cleave 2 mobs + 20% attack speed!" },
        { "Combat", "Sword Specialization", 5, "Extra swing procs." },
        { "Combat", "Weapon Expertise", 2, "+5 Weapon Skill." },
        { "Combat", "Aggression", 3, "+6% Sinister Strike & Eviscerate damage." },
        { "Combat", "Adrenaline Rush", 1, "Double Energy regen burst CD." },
        { "Assassination", "Malice", 5, "+5% Crit." },
        { "Assassination", "Murder", 2, "+2% damage vs humanoids/beasts." },
        { "Assassination", "Improved Slice and Dice", 3, "Longer attack speed buff." },
        { "Assassination", "Relentless Strikes", 1, "Energy refund on finishers." },
        { "Assassination", "Lethality", 5, "+30% crit damage on combo builders." },
        { "Assassination", "Ruthlessness", 2, "Free combo points after finishers." },
      },
    },
    {
      id = "rog_brd_gold",
      name = "Gold Farm — BRD Pickpocket Stealth (Subtlety)",
      summary = "Zero-gear BRD Pickpocket & Coffer gold farm: Master of Deception, Camouflage, Elusiveness & Preparation.",
      steps = {
        { "Subtlety", "Master of Deception", 5, "Nearly invisible to BRD dwarves." },
        { "Subtlety", "Camouflage", 5, "+15% Stealth movement speed & faster re-stealth." },
        { "Subtlety", "Elusiveness", 2, "Shorter Vanish & Blind cooldowns." },
        { "Subtlety", "Improved Sap", 3, "90% chance to stay in stealth when Sapping!" },
        { "Subtlety", "Setup / Initiative", 3, "Filler toward Preparation." },
        { "Subtlety", "Improved Ambush", 2, "Filler toward Preparation." },
        { "Subtlety", "Preparation", 1, "Instantly resets Vanish, Sprint & Evasion!" },
        { "Combat", "Improved Gouge", 3, "Extra control if a pickpocket resists." },
        { "Combat", "Improved Sinister Strike", 2, "Filler." },
        { "Combat", "Lightning Reflexes", 5, "Extra Dodge while sprinting away." },
        { "Combat", "Improved Sprint", 2, "Breaks roots/snares when escaping!" },
        { "Combat", "Deflection", 5, "Extra survival." },
        { "Combat", "Endurance", 2, "Shorter Sprint & Evasion cooldowns!" },
        { "Combat", "Precision", 5, "Hit rating." },
        { "Assassination", "Malice", 5, "Crit." },
        { "Assassination", "Remorseless Attacks", 1, "Extra point." },
      },
    },
  },
  HUNTER = {
    {
      id = "hun_bm_level",
      name = "Leveling & Maraudon Gold — Beast Mastery",
      summary = "Easiest 10-60 solo leveling & Maraudon Princess gold farming: tanky high-DPS pet + Bestial Wrath.",
      steps = {
        { "Beast Mastery", "Improved Aspect of the Hawk", 5, "Haste procs on ranged attacks." },
        { "Beast Mastery", "Endurance Training", 5, "+15% pet HP." },
        { "Beast Mastery", "Thick Hide", 3, "+30% pet armor." },
        { "Beast Mastery", "Improved Revive Pet", 2, "Fast cheap pet rez." },
        { "Beast Mastery", "Unleashed Fury", 5, "+20% pet damage." },
        { "Beast Mastery", "Ferocity", 5, "+15% pet crit." },
        { "Beast Mastery", "Intimidation", 1, "Pet stun + massive threat!" },
        { "Beast Mastery", "Bestial Discipline", 2, "+20% pet Focus regen." },
        { "Beast Mastery", "Frenzy", 4, "30% pet attack speed after crits." },
        { "Beast Mastery", "Bestial Wrath", 1, "Big red pet — 50% damage + CC immune!" },
        { "Marksmanship", "Efficiency", 5, "-10% shot mana cost." },
        { "Marksmanship", "Lethal Shots", 5, "+5% ranged crit." },
        { "Marksmanship", "Hawk Eye", 3, "+6 yd ranged reach." },
        { "Marksmanship", "Aimed Shot", 1, "Big opener shot." },
        { "Marksmanship", "Mortal Shots", 4, "+24% ranged crit damage." },
      },
    },
  },
  PRIEST = {
    {
      id = "pri_shad_level",
      name = "Leveling — Shadow + Wand Spec",
      summary = "Zero-drinking 10-60 Priest leveling: 5/5 Spirit Tap + 5/5 Wand Spec, then full Shadowform.",
      steps = {
        { "Shadow", "Spirit Tap", 5, "+100% Spirit & 50% combat mana regen after every kill!" },
        { "Discipline", "Wand Specialization", 5, "+25% Wand damage — your #1 leveling filler!" },
        { "Shadow", "Improved Shadow Word: Pain", 2, "Longer DoT duration." },
        { "Shadow", "Shadow Focus", 3, "+6% Shadow Hit." },
        { "Shadow", "Mind Flay", 1, "Cheap channeled slow + damage." },
        { "Shadow", "Improved Mind Blast", 5, "Shorter Mind Blast CD." },
        { "Shadow", "Shadow Weaving", 5, "Stacks +15% Shadow damage." },
        { "Shadow", "Shadow Reach", 3, "+20% Shadow range." },
        { "Shadow", "Vampiric Embrace", 1, "Heals you for 20% of Shadow damage!" },
        { "Shadow", "Darkness", 5, "+10% all Shadow damage." },
        { "Shadow", "Shadowform", 1, "+15% Shadow damage & -15% Physical damage taken!" },
        { "Discipline", "Improved Power Word: Shield", 3, "Stronger shield." },
        { "Discipline", "Improved Power Word: Fortitude", 2, "More Stamina." },
        { "Discipline", "Meditation", 3, "15% mana regen while casting." },
        { "Discipline", "Inner Focus", 1, "Free +25% crit spell." },
        { "Shadow", "Blackout", 5, "Extra stun utility." },
        { "Shadow", "Silence", 1, "Interrupt casters." },
      },
    },
    {
      id = "pri_dme_gold",
      name = "Gold Farm — Holy Nova DME Lashers",
      summary = "Private DME Lasher farming spec: Holy Nova spam + Power Word: Shield + Meditation + Mental Strength.",
      steps = {
        { "Discipline", "Unbreakable Will", 5, "Filler to reach Mental Agility." },
        { "Discipline", "Improved Power Word: Shield", 3, "Stronger pull shield." },
        { "Discipline", "Improved Power Word: Fortitude", 2, "More HP." },
        { "Discipline", "Mental Agility", 5, "-10% mana cost on instant spells (Holy Nova!)." },
        { "Discipline", "Meditation", 3, "15% mana regen while casting." },
        { "Discipline", "Inner Focus", 1, "Free crit Holy Nova." },
        { "Discipline", "Mental Strength", 5, "+10% max Mana — crucial for DME Lashers!" },
        { "Discipline", "Divine Spirit", 1, "Extra Spirit regen." },
        { "Holy", "Healing Focus", 2, "Pushback protection." },
        { "Holy", "Improved Renew", 3, "Stronger HoT." },
        { "Holy", "Holy Specialization", 5, "+5% Holy Nova crit." },
        { "Holy", "Spell Warding", 5, "-10% spell damage taken." },
        { "Holy", "Holy Nova", 1, "Core DME Lasher AoE damage + self-heal!" },
        { "Holy", "Divine Fury", 5, "Faster Smite/Heals." },
        { "Holy", "Spiritual Guidance", 5, "25% Spirit converted to Spell Power!" },
      },
    },
  },
  DRUID = {
    {
      id = "dru_feral_level",
      name = "Leveling & Stealth Gold — Feral (Cat / Bear)",
      summary = "Fastest 10-60 Druid leveling & stealth Maraudon/DME gathering: Feral Swiftness, Heart of the Wild & Omen of Clarity.",
      steps = {
        { "Feral Combat", "Ferocity", 5, "-5 Energy/Rage on Claw, Rake, Maul, Swipe." },
        { "Feral Combat", "Feral Aggression", 5, "Stronger Ferocious Bite." },
        { "Feral Combat", "Feral Swiftness", 2, "+30% outdoor Cat movement speed at Lv 21!" },
        { "Feral Combat", "Feral Charge", 1, "Bear charge & interrupt." },
        { "Feral Combat", "Sharpened Claws", 3, "+6% Cat/Bear crit." },
        { "Feral Combat", "Predatory Strikes", 3, "Big AP boost scaling with level." },
        { "Feral Combat", "Blood Frenzy", 2, "Extra combo points on crits." },
        { "Feral Combat", "Savage Fury", 2, "+20% Claw/Rake/Maul/Swipe damage." },
        { "Feral Combat", "Faerie Fire (Feral)", 1, "Free ranged pull & armor debuff." },
        { "Feral Combat", "Heart of the Wild", 5, "+20% Int & +20% Str/Stam in forms!" },
        { "Feral Combat", "Leader of the Pack", 1, "+3% party melee crit aura." },
        { "Restoration", "Furor", 5, "Instant Rage/Energy on shapeshift." },
        { "Balance", "Nature's Grasp", 1, "Free root panic button." },
        { "Balance", "Improved Nature's Grasp", 4, "100% root proc." },
        { "Balance", "Natural Weapons", 5, "+10% all physical damage!" },
        { "Balance", "Omen of Clarity", 1, "Free Energy/Rage Clearcasting procs!" },
        { "Restoration", "Natural Shapeshifter", 5, "Cheaper shifting." },
      },
    },
  },
  SHAMAN = {
    {
      id = "sha_enh_level",
      name = "Leveling & Gold Farm — Enhancement",
      summary = "Smooth 10-60 Shaman leveling & open-world farming: Instant Ghost Wolf, Flurry, Stormstrike & Elemental Devastation.",
      steps = {
        { "Enhancement", "Ancestral Knowledge", 5, "+5% max Mana." },
        { "Enhancement", "Shield Specialization", 5, "+5% Block & +25% Block Value." },
        { "Enhancement", "Improved Ghost Wolf", 2, "1-second Ghost Wolf travel at Lv 20!" },
        { "Enhancement", "Thundering Strikes", 5, "+5% melee crit." },
        { "Enhancement", "Two-Handed Axes and Maces", 1, "Unlock 2H leveling weapons." },
        { "Enhancement", "Flurry", 5, "+30% attack speed after every crit!" },
        { "Enhancement", "Parry", 1, "Unlock Parry." },
        { "Enhancement", "Weapon Mastery", 5, "+10% weapon damage." },
        { "Enhancement", "Toughness", 2, "Extra armor." },
        { "Enhancement", "Stormstrike", 1, "Signature instant strike + +20% Nature damage!" },
        { "Elemental", "Concussion", 5, "+5% Shock & Lightning damage." },
        { "Elemental", "Convection", 5, "-10% Shock & Lightning mana cost." },
        { "Elemental", "Elemental Focus", 1, "Clearcasting free shocks!" },
        { "Elemental", "Call of Flame", 3, "Stronger Fire totems." },
        { "Elemental", "Elemental Devastation", 3, "+9% melee crit after spell crits." },
        { "Elemental", "Reverberation", 2, "Shorter Shock CD." },
      },
    },
  },
}

Talents._viewMode = "order" -- "order" | "tree"
Talents._selectedTreeIdx = 1

local function MakeBackdrop(frame, bg, border)
  if not frame.SetBackdrop and _G.BackdropTemplateMixin then Mixin(frame, BackdropTemplateMixin) end
  if frame.SetBackdrop then
    frame:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8x8",
      edgeFile = "Interface\\Buttons\\WHITE8x8",
      edgeSize = 1,
    })
    frame:SetBackdropColor(unpack(bg or Z_BG))
    frame:SetBackdropBorderColor(unpack(border or Z_BORDER))
  end
end

local function MakeButton(parent, text, w, h, onClick, accent)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h)
  MakeBackdrop(b, accent and Z_ORANGE or Z_ROW, accent and Z_ORANGE or Z_BORDER)
  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  fs:SetPoint("CENTER")
  fs:SetText(text)
  if accent then fs:SetTextColor(0.06, 0.06, 0.07) else fs:SetTextColor(0.90, 0.91, 0.95) end
  b.text = fs
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

function Talents:GetClassBuilds(classToken)
  local tok = classToken or (NS.GetPlayerClass and NS:GetPlayerClass()) or "PALADIN"
  return self.BUILDS[tok] or self.BUILDS.PALADIN
end

function Talents:GetSelectedBuild(classToken)
  local builds = self:GetClassBuilds(classToken)
  local savedId = NS.charDB and NS.charDB.talentBuild
  if savedId then
    for _, b in ipairs(builds) do
      if b.id == savedId then return b end
    end
  end
  return builds[1]
end

function Talents:SelectBuild(buildId)
  if NS.charDB then
    NS.charDB.talentBuild = buildId
  end
  self:Refresh()
  self:UpdateBlizzardOverlay()
end

function Talents:GetSpentAndUnspentPoints()
  local lv = NS.GetPlayerLevel and NS:GetPlayerLevel() or 1
  local maxEarned = math.max(0, lv - 9)
  local spent = 0
  local readTabs = false

  if type(_G.GetNumTalentTabs) == "function" and type(_G.GetTalentTabInfo) == "function" then
    local okN, numTabs = pcall(_G.GetNumTalentTabs)
    if okN and type(numTabs) == "number" and numTabs > 0 then
      for t = 1, numTabs do
        local okT, _, _, pts = pcall(_G.GetTalentTabInfo, t)
        if okT and type(pts) == "number" then
          spent = spent + pts
          readTabs = true
        end
      end
    end
  end

  local unspent = 0
  if type(_G.UnitCharacterPoints) == "function" then
    local okU, u = pcall(_G.UnitCharacterPoints, "player")
    if okU and type(u) == "number" and u >= 0 then
      unspent = u
    end
  elseif readTabs then
    unspent = math.max(0, maxEarned - spent)
  end

  if not readTabs then
    spent = math.max(0, maxEarned - unspent)
  end
  return spent, unspent, maxEarned
end

-- Aggregates a build into per-tree point totals and merged talent targets (for Tree View + Live Overlay)
function Talents:SummarizeBuildTrees(classToken, build)
  local treeNames = self.CLASS_TREES[classToken or "PALADIN"] or { "Tree 1", "Tree 2", "Tree 3" }
  local trees = {}
  local byTreeName = {}
  local targetByName = {} -- [lowerTalentName] = { tree, name, targetPts, note }

  for idx, tName in ipairs(treeNames) do
    local tObj = { idx = idx, name = tName, totalPts = 0, talents = {}, _byName = {} }
    trees[idx] = tObj
    byTreeName[tName:lower()] = tObj
  end

  for _, st in ipairs(build.steps or {}) do
    local tree, name, pts, note = st[1], st[2], st[3], st[4]
    local tObj = byTreeName[tostring(tree):lower()] or trees[1]
    tObj.totalPts = tObj.totalPts + pts
    local key = tostring(name):lower()
    local existing = tObj._byName[key]
    if existing then
      existing.points = existing.points + pts
    else
      local entry = { tree = tObj.name, name = name, points = pts, note = note }
      tObj._byName[key] = entry
      tObj.talents[#tObj.talents + 1] = entry
    end
    local gExist = targetByName[key]
    if gExist then
      gExist.targetPts = gExist.targetPts + pts
    else
      targetByName[key] = { tree = tObj.name, name = name, targetPts = pts, note = note }
    end
  end

  local splitStr = string.format("%d / %d / %d", trees[1].totalPts, trees[2].totalPts, trees[3].totalPts)
  return trees, splitStr, targetByName
end

function Talents:GetRecommendation(classToken, buildId, overrideSpent)
  local cls = classToken or (NS.GetPlayerClass and NS:GetPlayerClass()) or "PALADIN"
  local builds = self:GetClassBuilds(cls)
  local build = nil
  if buildId then
    for _, b in ipairs(builds) do
      if b.id == buildId then build = b; break end
    end
  end
  build = build or self:GetSelectedBuild(cls)

  local spent, unspent, maxEarned = self:GetSpentAndUnspentPoints()
  if type(overrideSpent) == "number" then
    spent = overrideSpent
  end

  local roadmap = {}
  local nextStep = nil
  local cum = 0
  for idx, st in ipairs(build.steps) do
    local tree, name, pts, note = st[1], st[2], st[3], st[4]
    local startPt = cum + 1
    local endPt = cum + pts
    local startLv = 9 + startPt
    local endLv = 9 + endPt
    local donePts = math.max(0, math.min(pts, spent - cum))
    local status = (donePts >= pts) and "DONE" or ((not nextStep) and "NEXT" or "TODO")
    local entry = {
      idx = idx,
      tree = tree,
      name = name,
      points = pts,
      donePts = donePts,
      nextRank = math.min(pts, donePts + 1),
      startLv = startLv,
      endLv = endLv,
      note = note,
      status = status,
    }
    if status == "NEXT" then
      nextStep = entry
    end
    roadmap[#roadmap + 1] = entry
    cum = endPt
  end

  local trees, splitStr, targetByName = self:SummarizeBuildTrees(cls, build)

  return {
    classToken = cls,
    build = build,
    spent = spent,
    unspent = unspent,
    maxEarned = maxEarned,
    totalBuildPts = cum,
    nextStep = nextStep,
    roadmap = roadmap,
    trees = trees,
    splitStr = splitStr,
    targetByName = targetByName,
  }
end

-- ---------- Live Blizzard Talent Frame Overlay (when pressing 'N') ----------
local function GetBlizzardTalentFrame()
  return _G.PlayerTalentFrame or _G.TalentFrame
end

local function GetTalentButtonForIndex(idx)
  return _G["PlayerTalentFrameTalent" .. idx] or _G["TalentFrameTalent" .. idx]
end

local function GetSelectedTalentTab(frame)
  if type(_G.PanelTemplates_GetSelectedTab) == "function" and frame then
    local ok, t = pcall(_G.PanelTemplates_GetSelectedTab, frame)
    if ok and type(t) == "number" and t >= 1 and t <= 3 then return t end
  end
  if frame and type(frame.selectedTab) == "number" and frame.selectedTab >= 1 and frame.selectedTab <= 3 then
    return frame.selectedTab
  end
  return 1
end

function Talents:EnsureOverlayBadge(btn)
  if btn._fgBadge then return btn._fgBadge end
  local ov = CreateFrame("Frame", nil, btn)
  ov:SetAllPoints(btn)
  ov:SetFrameLevel((btn.GetFrameLevel and btn:GetFrameLevel() or 5) + 6)
  if ov.EnableMouse then ov:EnableMouse(false) end

  -- Glowing border for NEXT recommended talent
  local glow = CreateFrame("Frame", nil, ov)
  glow:SetPoint("TOPLEFT", -2, 2)
  glow:SetPoint("BOTTOMRIGHT", 2, -2)
  MakeBackdrop(glow, { 0, 0, 0, 0 }, Z_ORANGE)
  glow:Hide()
  ov._glow = glow

  -- Top-left corner pill badge (shows target rank or NEXT)
  local pill = CreateFrame("Frame", nil, ov)
  pill:SetSize(34, 14)
  pill:SetPoint("TOPLEFT", -2, 4)
  MakeBackdrop(pill, { 0.06, 0.07, 0.09, 0.96 }, Z_ORANGE)
  local txt = pill:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  txt:SetPoint("CENTER")
  pill._txt = txt
  ov._pill = pill

  ov:Hide()
  btn._fgBadge = ov
  return ov
end

function Talents:UpdateBlizzardOverlay()
  local tf = GetBlizzardTalentFrame()
  if not tf or (tf.IsShown and not tf:IsShown()) then return end

  local rec = self:GetRecommendation()
  if not rec then return end

  -- Attach top summary bar to the Blizzard Talent Window
  if not self._blizzBar then
    local bar = CreateFrame("Frame", "ForeverGuideTalentBar", tf)
    bar:SetHeight(28)
    bar:SetPoint("BOTTOMLEFT", tf, "TOPLEFT", 16, 2)
    bar:SetPoint("BOTTOMRIGHT", tf, "TOPRIGHT", -32, 2)
    bar:SetFrameStrata("HIGH")
    MakeBackdrop(bar, Z_HEADER, Z_ORANGE)

    local lbl = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("LEFT", 8, 0)
    lbl:SetPoint("RIGHT", -92, 0)
    lbl:SetJustifyH("LEFT")
    bar._lbl = lbl

    local swBtn = MakeButton(bar, "Talent Guide", 82, 20, function()
      Talents:Toggle()
    end, true)
    swBtn:SetPoint("RIGHT", -4, 0)
    self._blizzBar = bar
  end

  local nextTxt = rec.nextStep
    and string.format("Next: |cff5dade2[%s]|r |cfff5a623%s (%d/%d)|r", rec.nextStep.tree, rec.nextStep.name, rec.nextStep.nextRank, rec.nextStep.points)
    or "|cff38d972Build Complete!|r"
  self._blizzBar._lbl:SetText(string.format("|cfff5a623GoblinGPS (%s):|r %s", rec.splitStr, nextTxt))
  self._blizzBar:Show()

  -- Annotate every visible talent icon on the active tree tab
  if type(_G.GetNumTalents) ~= "function" or type(_G.GetTalentInfo) ~= "function" then return end
  local tab = GetSelectedTalentTab(tf)
  local okN, numTalents = pcall(_G.GetNumTalents, tab)
  if not okN or type(numTalents) ~= "number" then return end

  local nextLower = rec.nextStep and tostring(rec.nextStep.name):lower() or nil
  for i = 1, numTalents do
    local btn = GetTalentButtonForIndex(i)
    if btn then
      local okI, tName, _, _, _, curRank = pcall(_G.GetTalentInfo, tab, i)
      local ov = self:EnsureOverlayBadge(btn)
      local target = (okI and type(tName) == "string") and rec.targetByName[tName:lower()] or nil
      if target then
        local rank = tonumber(curRank) or 0
        local want = target.targetPts or 1
        local isNext = (nextLower ~= nil and tName:lower() == nextLower and rank < want)
        local isDone = (rank >= want)
        ov._glow:SetShown(isNext)
        if isNext then
          MakeBackdrop(ov._pill, Z_ORANGE, Z_ORANGE)
          ov._pill._txt:SetText(string.format("NEXT"))
          ov._pill._txt:SetTextColor(0.06, 0.06, 0.07)
        elseif isDone then
          MakeBackdrop(ov._pill, Z_GREEN_D, { 0.22, 0.85, 0.45, 1 })
          ov._pill._txt:SetText(string.format("%d/%d", rank, want))
          ov._pill._txt:SetTextColor(0.22, 0.95, 0.45)
        else
          MakeBackdrop(ov._pill, Z_HEADER, { 0.36, 0.68, 0.89, 1 })
          ov._pill._txt:SetText(string.format("%d/%d", rank, want))
          ov._pill._txt:SetTextColor(0.95, 0.82, 0.30)
        end
        ov:Show()
      else
        ov:Hide()
      end
    end
  end
end

function Talents:AttachBlizzardOverlay()
  if self._blizzHooked then return end
  local tf = GetBlizzardTalentFrame()
  if not tf then return end
  self._blizzHooked = true
  if tf.HookScript then
    pcall(tf.HookScript, tf, "OnShow", function()
      Talents:UpdateBlizzardOverlay()
    end)
  end
  if type(_G.hooksecurefunc) == "function" then
    if type(_G.PlayerTalentFrame_Update) == "function" then
      pcall(_G.hooksecurefunc, "PlayerTalentFrame_Update", function() Talents:UpdateBlizzardOverlay() end)
    end
    if type(_G.TalentFrame_Update) == "function" then
      pcall(_G.hooksecurefunc, "TalentFrame_Update", function() Talents:UpdateBlizzardOverlay() end)
    end
  end
end

-- ---------- Standalone ForeverGuide Talent Advisor Window ----------
function Talents:CreateFrame()
  if self.frame then return end

  local f = CreateFrame("Frame", "ForeverGuideTalentAdvisor", UIParent)
  f:SetSize(432, 476)
  f:SetPoint("CENTER", 0, 20)
  f:SetFrameStrata("DIALOG")
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  MakeBackdrop(f, Z_BG, Z_ORANGE)
  f:Hide()

  local hdr = CreateFrame("Frame", nil, f)
  hdr:SetPoint("TOPLEFT", 0, 0)
  hdr:SetPoint("TOPRIGHT", 0, 0)
  hdr:SetHeight(30)
  MakeBackdrop(hdr, Z_HEADER, Z_BORDER)

  local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("LEFT", 10, 0)
  title:SetText("|cfff5a623GoblinGPS Talent Advisor|r")
  self.titleLbl = title

  local closeBtn = MakeButton(hdr, "X", 22, 20, function() f:Hide() end, false)
  closeBtn:SetPoint("RIGHT", -6, 0)

  -- Build Dropdown Row
  local buildRow = CreateFrame("Frame", nil, f)
  buildRow:SetPoint("TOPLEFT", 10, -38)
  buildRow:SetPoint("TOPRIGHT", -10, -38)
  buildRow:SetHeight(24)

  local buildLbl = buildRow:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  buildLbl:SetPoint("LEFT", 0, 0)
  buildLbl:SetText("Build:")
  buildLbl:SetTextColor(0.80, 0.83, 0.88)

  local dropBtn = MakeButton(buildRow, "Leveling", 366, 22, nil, false)
  dropBtn:SetPoint("LEFT", buildLbl, "RIGHT", 8, 0)
  self.dropBtn = dropBtn

  local dropMenu = CreateFrame("Frame", nil, f)
  dropMenu:SetFrameStrata("TOOLTIP")
  MakeBackdrop(dropMenu, Z_HEADER, Z_ORANGE)
  dropMenu:Hide()
  self.dropMenu = dropMenu
  self.dropItems = {}

  dropBtn:SetScript("OnClick", function()
    if dropMenu:IsShown() then
      dropMenu:Hide()
      return
    end
    local builds = Talents:GetClassBuilds()
    local sel = Talents:GetSelectedBuild()
    for _, item in ipairs(self.dropItems) do item:Hide() end
    dropMenu:ClearAllPoints()
    dropMenu:SetPoint("TOPLEFT", dropBtn, "BOTTOMLEFT", 0, -2)
    dropMenu:SetSize(366, math.max(24, #builds * 24 + 4))
    for i, b in ipairs(builds) do
      local ib = self.dropItems[i]
      if not ib then
        ib = MakeButton(dropMenu, b.name, 362, 22, nil, false)
        self.dropItems[i] = ib
      end
      ib:ClearAllPoints()
      ib:SetPoint("TOPLEFT", 2, -2 - (i - 1) * 24)
      ib.text:SetText(b.name)
      local isSel = (sel and sel.id == b.id)
      MakeBackdrop(ib, isSel and Z_ORANGE_D or Z_ROW, isSel and Z_ORANGE or Z_BORDER)
      ib.text:SetTextColor(isSel and 0.96 or 0.90, isSel and 0.65 or 0.91, isSel and 0.14 or 0.95)
      ib:SetScript("OnClick", function()
        dropMenu:Hide()
        Talents:SelectBuild(b.id)
      end)
      ib:Show()
    end
    dropMenu:Show()
  end)

  -- Summary line
  local sumLbl = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  sumLbl:SetPoint("TOPLEFT", buildRow, "BOTTOMLEFT", 0, -6)
  sumLbl:SetPoint("TOPRIGHT", buildRow, "BOTTOMRIGHT", 0, -6)
  sumLbl:SetJustifyH("LEFT")
  sumLbl:SetWordWrap(true)
  sumLbl:SetTextColor(0.68, 0.72, 0.80)
  self.sumLbl = sumLbl

  -- Pinned "NEXT RECOMMENDED POINT" Card
  local nextCard = CreateFrame("Frame", nil, f)
  nextCard:SetPoint("TOPLEFT", 10, -96)
  nextCard:SetPoint("TOPRIGHT", -10, -96)
  nextCard:SetHeight(64)
  MakeBackdrop(nextCard, Z_ORANGE_D, Z_ORANGE)
  self.nextCard = nextCard

  local nextTag = nextCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  nextTag:SetPoint("TOPLEFT", 10, -7)
  self.nextTag = nextTag

  local nextName = nextCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  nextName:SetPoint("TOPLEFT", 10, -23)
  nextName:SetWidth(392)
  nextName:SetJustifyH("LEFT")
  self.nextName = nextName

  local nextNote = nextCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  nextNote:SetPoint("TOPLEFT", 10, -42)
  nextNote:SetWidth(392)
  nextNote:SetJustifyH("LEFT")
  nextNote:SetTextColor(0.84, 0.86, 0.91)
  self.nextNote = nextNote

  -- View Mode Bar: [Level Order] [Tree View (X / Y / Z)]
  local modeRow = CreateFrame("Frame", nil, f)
  modeRow:SetPoint("TOPLEFT", nextCard, "BOTTOMLEFT", 0, -6)
  modeRow:SetPoint("TOPRIGHT", nextCard, "BOTTOMRIGHT", 0, -6)
  modeRow:SetHeight(24)

  local orderBtn = MakeButton(modeRow, "Level Order (10-60)", 198, 22, function()
    Talents._viewMode = "order"
    Talents:Refresh()
  end, false)
  orderBtn:SetPoint("LEFT", 0, 0)
  self.orderBtn = orderBtn

  local treeBtn = MakeButton(modeRow, "Tree View (Split)", 206, 22, function()
    Talents._viewMode = "tree"
    Talents:Refresh()
  end, false)
  treeBtn:SetPoint("RIGHT", 0, 0)
  self.treeBtn = treeBtn

  -- 3 Tree Sub-Tabs (shown in Tree View)
  local treeTabRow = CreateFrame("Frame", nil, f)
  treeTabRow:SetPoint("TOPLEFT", modeRow, "BOTTOMLEFT", 0, -5)
  treeTabRow:SetPoint("TOPRIGHT", modeRow, "BOTTOMRIGHT", 0, -5)
  treeTabRow:SetHeight(22)
  self.treeTabRow = treeTabRow
  self.treeTabBtns = {}
  for t = 1, 3 do
    local tb = MakeButton(treeTabRow, "Tree " .. t, 134, 20, function()
      Talents._selectedTreeIdx = t
      Talents:Refresh()
    end, false)
    tb:SetPoint("LEFT", (t - 1) * 138, 0)
    self.treeTabBtns[t] = tb
  end

  -- Scrollable List
  local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", treeTabRow, "BOTTOMLEFT", 0, -5)
  sf:SetPoint("BOTTOMRIGHT", -28, 10)
  self.scrollFrame = sf
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(386, 1)
  sf:SetScrollChild(content)
  self.content = content
  self.rows = {}

  self.frame = f
end

function Talents:Refresh()
  if not self.frame then return end
  local cls = NS.GetPlayerClass and NS:GetPlayerClass() or "PALADIN"
  local lv = NS.GetPlayerLevel and NS:GetPlayerLevel() or 1
  local rec = self:GetRecommendation(cls)

  self.titleLbl:SetText(string.format("|cfff5a623Talent Advisor|r  |cff9aa0ae(%s · Lv %d · %s)|r", cls, lv, rec.splitStr))
  self.dropBtn.text:SetText(rec.build.name .. "  v")
  self.sumLbl:SetText(rec.build.summary)

  if lv < 10 then
    self.nextTag:SetText("|cff8f96a8TALENTS UNLOCK AT LEVEL 10|r")
    self.nextName:SetText("|cffffffffFirst point at Lv 10:|r |cfff5a623" .. (rec.roadmap[1] and rec.roadmap[1].name or "—") .. "|r")
    self.nextNote:SetText(rec.roadmap[1] and ("[" .. rec.roadmap[1].tree .. "] " .. rec.roadmap[1].note) or "")
  elseif rec.nextStep then
    local ns = rec.nextStep
    local unspentStr = rec.unspent > 0
      and string.format("  |cff38d972(%d unspent point%s!)|r", rec.unspent, rec.unspent == 1 and "" or "s")
      or string.format("  |cff9aa0ae(%d/%d pts spent)|r", rec.spent, rec.totalBuildPts)
    self.nextTag:SetText("|cfff5a623NEXT RECOMMENDED POINT|r" .. unspentStr)
    self.nextName:SetText(string.format("|cff5dade2[%s]|r |cffffffff%s|r |cff38d972(%d/%d)|r", ns.tree, ns.name, ns.nextRank, ns.points))
    self.nextNote:SetText(ns.note)
  else
    self.nextTag:SetText("|cff38d972BUILD COMPLETE|r")
    self.nextName:SetText(string.format("|cffffffffAll %d talent points allocated!|r", rec.spent))
    self.nextNote:SetText("Switch builds from the dropdown above if you respec.")
  end

  local isTree = (self._viewMode == "tree")
  MakeBackdrop(self.orderBtn, (not isTree) and Z_ORANGE_D or Z_ROW, (not isTree) and Z_ORANGE or Z_BORDER)
  self.orderBtn.text:SetTextColor((not isTree) and 0.96 or 0.85, (not isTree) and 0.65 or 0.86, (not isTree) and 0.14 or 0.90)
  MakeBackdrop(self.treeBtn, isTree and Z_ORANGE_D or Z_ROW, isTree and Z_ORANGE or Z_BORDER)
  self.treeBtn.text:SetTextColor(isTree and 0.96 or 0.85, isTree and 0.65 or 0.86, isTree and 0.14 or 0.90)
  self.treeBtn.text:SetText("Tree View (" .. rec.splitStr .. ")")

  self.treeTabRow:SetShown(isTree)
  self.scrollFrame:ClearAllPoints()
  if isTree then
    self.scrollFrame:SetPoint("TOPLEFT", self.treeTabRow, "BOTTOMLEFT", 0, -5)
  else
    self.scrollFrame:SetPoint("TOPLEFT", self.orderBtn, "BOTTOMLEFT", 0, -6)
  end
  self.scrollFrame:SetPoint("BOTTOMRIGHT", -28, 10)

  for _, r in ipairs(self.rows) do r:Hide() end

  local function EnsureRow(i)
    local r = self.rows[i]
    if not r then
      r = CreateFrame("Frame", nil, self.content)
      r:SetSize(384, 38)
      MakeBackdrop(r, Z_ROW, Z_BORDER)
      r.top = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      r.top:SetPoint("TOPLEFT", 8, -5)
      r.top:SetWidth(290)
      r.top:SetJustifyH("LEFT")
      r.lv = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      r.lv:SetPoint("TOPRIGHT", -8, -5)
      r.lv:SetJustifyH("RIGHT")
      r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      r.sub:SetPoint("BOTTOMLEFT", 8, 5)
      r.sub:SetWidth(368)
      r.sub:SetJustifyH("LEFT")
      r.sub:SetTextColor(0.68, 0.72, 0.80)
      self.rows[i] = r
    end
    return r
  end

  if isTree then
    for t = 1, 3 do
      local tObj = rec.trees[t]
      local tb = self.treeTabBtns[t]
      tb.text:SetText(string.format("%s (%d)", tObj.name, tObj.totalPts))
      local act = (self._selectedTreeIdx == t)
      MakeBackdrop(tb, act and Z_ORANGE_D or Z_ROW, act and Z_ORANGE or Z_BORDER)
      tb.text:SetTextColor(act and 0.96 or 0.85, act and 0.65 or 0.86, act and 0.14 or 0.90)
    end
    local activeTree = rec.trees[self._selectedTreeIdx or 1] or rec.trees[1]
    if #activeTree.talents == 0 then
      local r = EnsureRow(1)
      r:SetPoint("TOPLEFT", 0, 0)
      MakeBackdrop(r, Z_ROW, Z_BORDER)
      r.top:SetText("|cff8f96a8No points spent in " .. activeTree.name .. " for this build.|r")
      r.lv:SetText("0 pts")
      r.sub:SetText("Pick one of the other tree tabs above to see where points go.")
      r:Show()
      self.content:SetHeight(60)
      return
    end
    for i, tl in ipairs(activeTree.talents) do
      local r = EnsureRow(i)
      r:SetPoint("TOPLEFT", 0, -(i - 1) * 42)
      MakeBackdrop(r, Z_ROW, Z_BORDER)
      r.top:SetText(string.format("|cfff5a623%s|r", tl.name))
      r.lv:SetText(string.format("|cff38d972%d / %d pts|r", tl.points, tl.points))
      r.sub:SetText(tl.note)
      r:Show()
    end
    self.content:SetHeight(math.max(60, #activeTree.talents * 42))
  else
    for i, st in ipairs(rec.roadmap) do
      local r = EnsureRow(i)
      r:SetPoint("TOPLEFT", 0, -(i - 1) * 42)
      if st.status == "DONE" then
        MakeBackdrop(r, Z_GREEN_D, { 0.18, 0.55, 0.30, 1 })
        r.top:SetText(string.format("|cff38d972[DONE]|r |cff5dade2[%s]|r %s (%d/%d)", st.tree, st.name, st.points, st.points))
      elseif st.status == "NEXT" then
        MakeBackdrop(r, Z_ORANGE_D, Z_ORANGE)
        r.top:SetText(string.format("|cfff5a623[NEXT]|r |cff5dade2[%s]|r |cffffffff%s|r (%d/%d)", st.tree, st.name, st.donePts, st.points))
      else
        MakeBackdrop(r, Z_ROW, Z_BORDER)
        r.top:SetText(string.format("|cff5dade2[%s]|r %s (%d/%d)", st.tree, st.name, st.donePts, st.points))
      end
      local lvTxt = (st.startLv == st.endLv) and ("Lv " .. st.startLv) or string.format("Lv %d-%d", st.startLv, st.endLv)
      r.lv:SetText("|cff9aa0ae" .. lvTxt .. "|r")
      r.sub:SetText(st.note)
      r:Show()
    end
    self.content:SetHeight(math.max(60, #rec.roadmap * 42))
  end
end

function Talents:Toggle()
  if not self.frame then self:CreateFrame() end
  if self.frame:IsShown() then
    if self.dropMenu then self.dropMenu:Hide() end
    self.frame:Hide()
  else
    self:Refresh()
    self.frame:Show()
  end
end

function NS:InitTalents()
  local f = CreateFrame("Frame")
  for _, ev in ipairs({
    "ADDON_LOADED",
    "PLAYER_LEVEL_UP",
    "CHARACTER_POINTS_CHANGED",
    "PLAYER_TALENT_UPDATE",
    "ACTIVE_TALENT_GROUP_CHANGED",
  }) do
    pcall(f.RegisterEvent, f, ev)
  end
  f:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
      if arg1 == "Blizzard_TalentUI" or GetBlizzardTalentFrame() then
        Talents:AttachBlizzardOverlay()
      end
      return
    end
    if Talents.frame and Talents.frame:IsShown() then
      Talents:Refresh()
    elseif event == "PLAYER_LEVEL_UP" then
      local lv = NS.GetPlayerLevel and NS:GetPlayerLevel() or 1
      if lv >= 10 then
        local rec = Talents:GetRecommendation()
        if rec and rec.nextStep then
          NS:Print(string.format("Talent point ready! Next: |cff5dade2[%s]|r |cfff5a623%s (%d/%d)|r — /fg talents", rec.nextStep.tree, rec.nextStep.name, rec.nextStep.nextRank, rec.nextStep.points))
        end
      end
    end
    Talents:UpdateBlizzardOverlay()
  end)
  Talents:AttachBlizzardOverlay()
end
