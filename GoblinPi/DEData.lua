local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

-- Classic Era / WoW Forever Disenchant probability tables.
-- Entry format: { matItemId, matName, chance (0..1), minQty, maxQty }
local UNCOMMON_ARMOR = {
  { 1, 15, { {10940, "Strange Dust", 0.80, 1, 2}, {10938, "Lesser Magic Essence", 0.20, 1, 2} } },
  { 16, 20, { {10940, "Strange Dust", 0.75, 2, 3}, {10939, "Greater Magic Essence", 0.20, 1, 2}, {10978, "Small Glimmering Shard", 0.05, 1, 1} } },
  { 21, 25, { {10940, "Strange Dust", 0.75, 4, 6}, {10998, "Lesser Astral Essence", 0.15, 1, 2}, {10978, "Small Glimmering Shard", 0.10, 1, 1} } },
  { 26, 30, { {11083, "Soul Dust", 0.75, 1, 2}, {11082, "Greater Astral Essence", 0.20, 1, 2}, {11084, "Large Glimmering Shard", 0.05, 1, 1} } },
  { 31, 35, { {11083, "Soul Dust", 0.75, 2, 5}, {11134, "Lesser Mystic Essence", 0.20, 1, 2}, {11138, "Small Glowing Shard", 0.05, 1, 1} } },
  { 36, 40, { {11137, "Vision Dust", 0.75, 1, 2}, {11135, "Greater Mystic Essence", 0.20, 1, 2}, {11139, "Large Glowing Shard", 0.05, 1, 1} } },
  { 41, 45, { {11137, "Vision Dust", 0.75, 2, 5}, {11174, "Lesser Nether Essence", 0.20, 1, 2}, {11177, "Small Radiant Shard", 0.05, 1, 1} } },
  { 46, 50, { {11176, "Dream Dust", 0.75, 1, 2}, {11175, "Greater Nether Essence", 0.20, 1, 2}, {11178, "Large Radiant Shard", 0.05, 1, 1} } },
  { 51, 55, { {11176, "Dream Dust", 0.75, 2, 5}, {16202, "Lesser Eternal Essence", 0.22, 1, 2}, {14343, "Small Brilliant Shard", 0.03, 1, 1} } },
  { 56, 65, { {16204, "Illusion Dust", 0.75, 1, 2}, {16203, "Greater Eternal Essence", 0.22, 1, 2}, {14344, "Large Brilliant Shard", 0.03, 1, 1} } },
  { 66, 99, { {16204, "Illusion Dust", 0.75, 2, 5}, {16203, "Greater Eternal Essence", 0.22, 2, 3}, {14344, "Large Brilliant Shard", 0.03, 1, 1} } },
}

local UNCOMMON_WEAPON = {
  { 1, 15, { {10938, "Lesser Magic Essence", 0.80, 1, 2}, {10940, "Strange Dust", 0.20, 1, 2} } },
  { 16, 20, { {10939, "Greater Magic Essence", 0.75, 1, 2}, {10940, "Strange Dust", 0.20, 2, 3}, {10978, "Small Glimmering Shard", 0.05, 1, 1} } },
  { 21, 25, { {10998, "Lesser Astral Essence", 0.75, 1, 2}, {10940, "Strange Dust", 0.15, 4, 6}, {10978, "Small Glimmering Shard", 0.10, 1, 1} } },
  { 26, 30, { {11082, "Greater Astral Essence", 0.75, 1, 2}, {11083, "Soul Dust", 0.20, 1, 2}, {11084, "Large Glimmering Shard", 0.05, 1, 1} } },
  { 31, 35, { {11134, "Lesser Mystic Essence", 0.75, 1, 2}, {11083, "Soul Dust", 0.20, 2, 5}, {11138, "Small Glowing Shard", 0.05, 1, 1} } },
  { 36, 40, { {11135, "Greater Mystic Essence", 0.75, 1, 2}, {11137, "Vision Dust", 0.20, 1, 2}, {11139, "Large Glowing Shard", 0.05, 1, 1} } },
  { 41, 45, { {11174, "Lesser Nether Essence", 0.75, 1, 2}, {11137, "Vision Dust", 0.20, 2, 5}, {11177, "Small Radiant Shard", 0.05, 1, 1} } },
  { 46, 50, { {11175, "Greater Nether Essence", 0.75, 1, 2}, {11176, "Dream Dust", 0.20, 1, 2}, {11178, "Large Radiant Shard", 0.05, 1, 1} } },
  { 51, 55, { {16202, "Lesser Eternal Essence", 0.75, 1, 2}, {11176, "Dream Dust", 0.22, 2, 5}, {14343, "Small Brilliant Shard", 0.03, 1, 1} } },
  { 56, 65, { {16203, "Greater Eternal Essence", 0.75, 1, 2}, {16204, "Illusion Dust", 0.22, 1, 2}, {14344, "Large Brilliant Shard", 0.03, 1, 1} } },
  { 66, 99, { {16203, "Greater Eternal Essence", 0.75, 2, 3}, {16204, "Illusion Dust", 0.22, 2, 5}, {14344, "Large Brilliant Shard", 0.03, 1, 1} } },
}

local RARE_TABLE = {
  { 1, 25, { {10978, "Small Glimmering Shard", 1.00, 1, 1} } },
  { 26, 30, { {11084, "Large Glimmering Shard", 1.00, 1, 1} } },
  { 31, 35, { {11138, "Small Glowing Shard", 1.00, 1, 1} } },
  { 36, 40, { {11139, "Large Glowing Shard", 1.00, 1, 1} } },
  { 41, 45, { {11177, "Small Radiant Shard", 1.00, 1, 1} } },
  { 46, 50, { {11178, "Large Radiant Shard", 1.00, 1, 1} } },
  { 51, 55, { {14343, "Small Brilliant Shard", 1.00, 1, 1} } },
  { 56, 99, { {14344, "Large Brilliant Shard", 0.995, 1, 1}, {20725, "Nexus Crystal", 0.005, 1, 1} } },
}

local EPIC_TABLE = {
  { 40, 45, { {11177, "Small Radiant Shard", 1.00, 2, 4} } },
  { 46, 50, { {11178, "Large Radiant Shard", 1.00, 2, 4} } },
  { 51, 55, { {14343, "Small Brilliant Shard", 1.00, 2, 4} } },
  { 56, 99, { {20725, "Nexus Crystal", 1.00, 1, 2} } },
}

local function FindBracket(tbl, ilvl)
  for _, row in ipairs(tbl) do
    if ilvl >= row[1] and ilvl <= row[2] then
      return row[3]
    end
  end
  return nil
end

function NS:GetDisenchantInfo(itemLink, buyout)
  if not itemLink then return nil end
  local _, _, quality, itemLevel, _, _, _, _, _, _, _, classID = GetItemInfo(itemLink)
  if not quality or not itemLevel then return nil end
  if quality < 2 or quality > 4 then return nil end
  -- classID 2 = Weapon, 4 = Armor (fallback check if nil)
  if classID and classID ~= 2 and classID ~= 4 then return nil end

  local tbl
  if quality == 2 then
    tbl = (classID == 2) and UNCOMMON_WEAPON or UNCOMMON_ARMOR
  elseif quality == 3 then
    tbl = RARE_TABLE
  else
    tbl = EPIC_TABLE
  end

  local entries = FindBracket(tbl, itemLevel)
  if not entries then return nil end

  local expected = 0
  local profitChance = 0
  local bestChance = 0
  local breakdown = {}
  local hasPrice = false

  for _, e in ipairs(entries) do
    local matId, matName, chance, minQ, maxQ = e[1], e[2], e[3], e[4], e[5]
    local avgQ = (minQ + maxQ) / 2
    local unitPrice = self:GetSafePrice(matId)
    if unitPrice > 0 then hasPrice = true end
    local avgNet = avgQ * unitPrice * self.AH_CUT
    expected = expected + chance * avgNet
    if chance > bestChance then bestChance = chance end
    if buyout and buyout > 0 and avgNet >= buyout then
      profitChance = profitChance + chance
    end
    table.insert(breakdown, {
      itemId = matId,
      name = matName,
      chancePct = math.floor(chance * 1000 + 0.5) / 10,
      minQty = minQ,
      maxQty = maxQ,
      unitPrice = unitPrice,
      expectedNet = math.floor(chance * avgNet + 0.5),
    })
  end

  if not hasPrice then return nil end
  return {
    expectedCopper = math.floor(expected + 0.5),
    bestChancePct = math.floor(bestChance * 1000 + 0.5) / 10,
    profitChancePct = math.floor(profitChance * 1000 + 0.5) / 10,
    breakdown = breakdown,
  }
end
