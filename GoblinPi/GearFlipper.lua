local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

-- GoblinPi Gear Flipper — Automated Classic + WoW Forever BoE Green/Blue Suffix Scanner & Valuator
-- Evaluates armor-to-suffix synergy (Cloth/Leather/Mail/Plate/Jewelry/Weapons), level/twink brackets,
-- and sweeps live Auction House suffix queries with 1-click Load -> Buy execution.
local GF = {}
NS.GearFlipper = GF

-- WoW Forever (Classic+) & Vanilla top-performing suffixes mapped to valid armor/slot synergies
-- Weight: 1.35 = S-Tier (highest demand), 1.05 = A-Tier (strong demand)
GF.SUFFIX_DB = {
  { key = "of Shadow Wrath",   short = "Shadow Wrath",  tier = "S", mult = 1.45, slots = { Cloth = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Frozen Wrath",   short = "Frozen Wrath",  tier = "S", mult = 1.40, slots = { Cloth = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Fiery Wrath",    short = "Fiery Wrath",   tier = "S", mult = 1.35, slots = { Cloth = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Arcane Wrath",   short = "Arcane Wrath",  tier = "A", mult = 1.15, slots = { Cloth = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Nature's Wrath", short = "Nature Wrath",  tier = "A", mult = 1.15, slots = { Cloth = true, Leather = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Holy Wrath",     short = "Holy Wrath",    tier = "S", mult = 1.35, slots = { Mail = true, Plate = true, Jewelry = true, WeaponMelee = true, Shield = true } },
  { key = "of Healing",        short = "Healing",       tier = "S", mult = 1.30, slots = { Cloth = true, Leather = true, Mail = true, Plate = true, Jewelry = true, WeaponCaster = true } },
  { key = "of Magic",          short = "Magic",         tier = "S", mult = 1.35, slots = { Cloth = true, Leather = true, Jewelry = true, WeaponCaster = true } },
  { key = "of the Elder",      short = "Elder",         tier = "A", mult = 1.15, slots = { Cloth = true, Leather = true, Mail = true, Jewelry = true } },
  { key = "of the Eagle",      short = "Eagle",         tier = "S", mult = 1.25, slots = { Cloth = true, Leather = true, Mail = true, Plate = true, Jewelry = true, Shield = true } },
  { key = "of the Bandit",     short = "Bandit",        tier = "S", mult = 1.45, slots = { Leather = true, Mail = true, Plate = true, Jewelry = true, WeaponMelee = true } },
  { key = "of the Champion",   short = "Champion",      tier = "S", mult = 1.40, slots = { Mail = true, Plate = true, Jewelry = true, WeaponMelee = true, Shield = true } },
  { key = "of the Knight",     short = "Knight",        tier = "S", mult = 1.30, slots = { Mail = true, Plate = true, Shield = true, Jewelry = true } },
  { key = "of the Beast",      short = "Beast",         tier = "S", mult = 1.30, slots = { Leather = true, Mail = true, Plate = true, Jewelry = true, WeaponMelee = true } },
  { key = "of the Monkey",     short = "Monkey",        tier = "S", mult = 1.35, slots = { Leather = true, Mail = true, Jewelry = true, WeaponMelee = true } },
  { key = "of the Bear",       short = "Bear",          tier = "S", mult = 1.30, slots = { Leather = true, Mail = true, Plate = true, Shield = true, Jewelry = true, WeaponMelee = true } },
  { key = "of the Tiger",      short = "Tiger",         tier = "A", mult = 1.20, slots = { Leather = true, Mail = true, Plate = true, Jewelry = true, WeaponMelee = true } },
  { key = "of Power",          short = "Power",         tier = "A", mult = 1.15, slots = { Leather = true, Mail = true, Plate = true, Jewelry = true, WeaponMelee = true } },
}

GF.PRESETS = {
  { id = "ALL",     label = "All Top Suffixes", suffixes = {
    "of Shadow Wrath", "of Frozen Wrath", "of Fiery Wrath", "of the Bandit", "of the Champion",
    "of the Monkey", "of the Bear", "of Healing", "of Magic", "of Holy Wrath", "of the Beast", "of the Eagle",
  }},
  { id = "Cloth",   label = "Cloth", suffixes = {
    "of Shadow Wrath", "of Frozen Wrath", "of Fiery Wrath", "of Magic", "of Healing", "of the Eagle", "of the Elder", "of Arcane Wrath",
  }},
  { id = "Leather", label = "Leather", suffixes = {
    "of the Bandit", "of the Monkey", "of the Beast", "of the Tiger", "of the Bear", "of Healing", "of Magic",
  }},
  { id = "Mail",    label = "Mail", suffixes = {
    "of the Bandit", "of the Bear", "of the Champion", "of the Beast", "of Holy Wrath", "of the Knight", "of the Monkey", "of the Eagle",
  }},
  { id = "Plate",   label = "Plate", suffixes = {
    "of the Bandit", "of the Champion", "of the Knight", "of the Bear", "of the Beast", "of Holy Wrath", "of the Tiger",
  }},
  { id = "Jewelry", label = "Cloaks / Rings / Weapons", suffixes = {
    "of the Bandit", "of Shadow Wrath", "of Frozen Wrath", "of the Monkey", "of the Bear", "of the Eagle", "of Healing", "of the Tiger",
  }},
}

GF.BRACKETS = {
  { id = "ALL",   label = "All Lv (8-60)", minLv = 8,  maxLv = 60 },
  { id = "10-19", label = "Twink 10-19",   minLv = 10, maxLv = 19 },
  { id = "20-29", label = "Twink 20-29",   minLv = 20, maxLv = 29 },
  { id = "30-39", label = "Twink 30-39",   minLv = 30, maxLv = 39 },
  { id = "40-49", label = "Mid 40-49",     minLv = 40, maxLv = 49 },
  { id = "50-60", label = "Pre-BiS 50-60", minLv = 50, maxLv = 60 },
}

GF.sweep = {
  active = false,
  preset = "ALL",
  bracket = "ALL",
  queue = {},
  idx = 0,
  currentSuffix = nil,
  results = {},
  liveAuctions = {}, -- [rowKey] = { loading, auctionId, buyout, itemLink, count }
}

local SUFFIX_BY_LOWER = {}
for _, s in ipairs(GF.SUFFIX_DB) do
  SUFFIX_BY_LOWER[s.key:lower()] = s
end

-- Classify item into Cloth / Leather / Mail / Plate / Shield / Jewelry / WeaponCaster / WeaponMelee
function GF:ClassifySlotBucket(itemType, itemSubType, equipLoc)
  local eq = tostring(equipLoc or "")
  local sub = tostring(itemSubType or "")
  if eq == "INVTYPE_CLOAK" or eq == "INVTYPE_NECK" or eq == "INVTYPE_FINGER" or eq == "INVTYPE_TRINKET" or eq == "INVTYPE_HOLDABLE" then
    return "Jewelry"
  end
  if eq == "INVTYPE_SHIELD" or sub == "Shields" then
    return "Shield"
  end
  if sub == "Cloth" then return "Cloth" end
  if sub == "Leather" then return "Leather" end
  if sub == "Mail" then return "Mail" end
  if sub == "Plate" then return "Plate" end
  if itemType == "Weapon" or eq:find("^INVTYPE_WEAPON") or eq == "INVTYPE_2HWEAPON" or eq == "INVTYPE_RANGED" or eq == "INVTYPE_RANGEDRIGHT" then
    if sub:find("Wand") or sub:find("Staves") or sub:find("Staff") or sub:find("Dagger") or sub:find("Mace") or sub:find("Sword") then
      -- Caster/Melee hybrid weapons can roll either; return "WeaponBoth"
      return "WeaponBoth"
    end
    return "WeaponMelee"
  end
  return nil
end

function GF:MatchSuffixFromName(fullNameOrLink)
  if type(fullNameOrLink) ~= "string" or fullNameOrLink == "" then return nil end
  local name = fullNameOrLink:match("%[([^%]]+)%]") or fullNameOrLink
  local lower = name:lower()
  for _, s in ipairs(GF.SUFFIX_DB) do
    if lower:find(s.key:lower(), 1, true) then
      return s
    end
  end
  return nil
end

-- Calibrated Classic / WoW Forever target resale curve (in copper) by required level & twink peaks
local function BaseFlipCurveCopper(reqLv)
  local lv = math.max(1, tonumber(reqLv) or 1)
  if lv < 8 then return 0 end
  local base
  if lv <= 14 then
    base = 12000 + (lv - 8) * 2200        -- ~1.2g - 2.5g (early Bear/Monkey/Wrath)
  elseif lv <= 19 then
    base = 35000 + (lv - 15) * 6500       -- ~3.5g - 6.1g (19 Twink bracket!)
  elseif lv <= 25 then
    base = 28000 + (lv - 20) * 3500       -- ~2.8g - 4.5g
  elseif lv <= 29 then
    base = 52000 + (lv - 26) * 7500       -- ~5.2g - 7.5g (29 Twink bracket!)
  elseif lv <= 35 then
    base = 48000 + (lv - 30) * 4500       -- ~4.8g - 7.0g
  elseif lv <= 39 then
    base = 78000 + (lv - 36) * 9000       -- ~7.8g - 10.5g (39 Twink bracket!)
  elseif lv <= 49 then
    base = 75000 + (lv - 40) * 6500       -- ~7.5g - 13.4g (40+ Plate/Mount/49 Twink)
  else
    base = 135000 + (lv - 50) * 14500     -- ~13.5g - 28.0g (50-60 Pre-BiS Shadow/Frozen Wrath, Bandit, Champion!)
  end
  return base
end

-- Slot popularity multiplier (Helm/Chest/Legs/Shoulders/Weapons/Rings command higher flip prices than Bracers/Belts)
local SLOT_MULT = {
  INVTYPE_HEAD = 1.20,
  INVTYPE_SHOULDER = 1.18,
  INVTYPE_CHEST = 1.20,
  INVTYPE_ROBE = 1.22,
  INVTYPE_LEGS = 1.20,
  INVTYPE_2HWEAPON = 1.25,
  INVTYPE_WEAPON = 1.15,
  INVTYPE_WEAPONMAINHAND = 1.15,
  INVTYPE_SHIELD = 1.15,
  INVTYPE_FINGER = 1.25,
  INVTYPE_NECK = 1.20,
  INVTYPE_CLOAK = 1.10,
  INVTYPE_HAND = 1.00,
  INVTYPE_FEET = 1.00,
  INVTYPE_WAIST = 0.92,
  INVTYPE_WRIST = 0.85,
}

-- Evaluates an item with a known suffix (either extracted from itemLink or from an AH suffix query).
-- Returns nil if mismatched/junk (e.g. Cloth of the Bear), or { tier, suffixName, bucket, reqLv, targetPrice, floorPrice }
function GF:EvaluateSuffixItem(itemId, linkOrName, explicitSuffixKey, itemLevelHint)
  local suf = nil
  if type(explicitSuffixKey) == "string" and explicitSuffixKey ~= "" then
    suf = SUFFIX_BY_LOWER[explicitSuffixKey:lower()]
  end
  if not suf then
    suf = self:MatchSuffixFromName(linkOrName)
  end
  if not suf then return nil end

  local name, _, quality, ilvl, reqLv, itemType, itemSubType, _, equipLoc, _, vendorPrice = nil, nil, 2, nil, nil, nil, nil, nil, nil, nil, 0
  if GetItemInfo then
    local ok, n, _, q, il, rl, it, ist, _, eql, _, vp = pcall(GetItemInfo, linkOrName or itemId)
    if ok and n then
      name, quality, ilvl, reqLv, itemType, itemSubType, equipLoc, vendorPrice = n, q, il, rl, it, ist, eql, vp
    end
  end

  quality = tonumber(quality) or 2
  if quality < 2 or quality > 3 then return nil end

  local bucket = self:ClassifySlotBucket(itemType, itemSubType, equipLoc)
  if not bucket then return nil end

  -- Enforce strict armor-to-suffix synergy!
  local validSynergy = false
  if bucket == "WeaponBoth" then
    validSynergy = (suf.slots.WeaponCaster == true) or (suf.slots.WeaponMelee == true)
  else
    validSynergy = (suf.slots[bucket] == true)
  end
  if not validSynergy then return nil end

  local effIlvl = tonumber(itemLevelHint) or tonumber(ilvl) or 0
  local effReqLv = tonumber(reqLv) or 0
  if effReqLv <= 0 and effIlvl > 5 then
    effReqLv = math.max(1, effIlvl - 5)
  end
  if effReqLv < 8 then return nil end

  -- Special low-level Mail "of the Bear" / "of the Bandit" bonus (< Lv 20 twink tank/melee!)
  local extraMult = 1.0
  if quality == 3 then extraMult = 1.65 end
  if (bucket == "Mail" or bucket == "Leather") and effReqLv <= 19 and (suf.short == "Bear" or suf.short == "Bandit" or suf.short == "Monkey") then
    extraMult = extraMult * 1.20
  end

  local baseCopper = BaseFlipCurveCopper(effReqLv)
  local slotMult = SLOT_MULT[tostring(equipLoc or "")] or 1.0
  local targetPrice = math.floor((baseCopper * (suf.mult or 1.0) * slotMult * extraMult) / 100 + 0.5) * 100

  local vend = tonumber(vendorPrice) or 0
  local deVal = (NS.GetDEValue and NS:GetDEValue(itemId)) or 0
  local floorPrice = math.max(vend * 3, deVal)
  if targetPrice < floorPrice + 5000 then
    targetPrice = floorPrice + 5000
  end

  return {
    tier = suf.tier,
    suffixKey = suf.key,
    suffixShort = suf.short,
    bucket = (bucket == "WeaponBoth") and "Weapon" or bucket,
    reqLv = effReqLv,
    quality = quality,
    baseName = name or (NS.GetItemName and NS:GetItemName(itemId)) or ("Item #" .. tostring(itemId)),
    vendorPrice = vend,
    deVal = deVal,
    targetPrice = targetPrice,
  }
end

function GF:GetRowKey(itemKey, suffixKey)
  if type(itemKey) ~= "table" then return tostring(suffixKey or "") end
  return string.format("%d:%d:%d:%s",
    tonumber(itemKey.itemID) or 0,
    tonumber(itemKey.itemSuffix) or 0,
    tonumber(itemKey.itemLevel) or 0,
    tostring(suffixKey or "")
  )
end

-- ---------- Live Multi-Suffix AH Browse Sweep ----------
function GF:GetBracketBounds(bracketId)
  for _, b in ipairs(self.BRACKETS) do
    if b.id == bracketId then return b.minLv, b.maxLv end
  end
  return 8, 60
end

function GF:GetPresetSuffixes(presetId)
  for _, p in ipairs(self.PRESETS) do
    if p.id == presetId then return p.suffixes end
  end
  return self.PRESETS[1].suffixes
end

function GF:StopSweep()
  self.sweep.active = false
  self.sweep.currentSuffix = nil
  if NS.AH then NS.AH._gearFlipBrowseActive = false end
end

function GF:StartSweep(presetId, bracketId)
  if not (NS.AH and NS.AH.isOpen) then
    NS:Print("Open the Auction House first to scan Gear Flips.")
    return false
  end
  if NS.Scanner and NS.Scanner.scanning then
    NS.Scanner:StopScan()
  end
  local suffixes = self:GetPresetSuffixes(presetId or "ALL")
  local queue = {}
  for i, s in ipairs(suffixes) do queue[i] = s end

  self.sweep.active = true
  self.sweep.preset = presetId or "ALL"
  self.sweep.bracket = bracketId or "ALL"
  self.sweep.queue = queue
  self.sweep.idx = 0
  self.sweep.results = {}
  self.sweep.liveAuctions = {}
  self._seenKeys = {}
  self._nextPumpAt = 0
  self:_EnsureFrame()
  self:_PumpNext()
  return true
end

function GF:_PumpNext()
  local sw = self.sweep
  if not sw.active then return end
  if not (NS.AH and NS.AH.isOpen) then
    self:StopSweep()
    if self.onUpdate then self.onUpdate() end
    return
  end

  sw.idx = sw.idx + 1
  if sw.idx > #sw.queue then
    self:StopSweep()
    if self.onUpdate then self.onUpdate() end
    return
  end

  local sufKey = sw.queue[sw.idx]
  sw.currentSuffix = sufKey
  local minLv, maxLv = self:GetBracketBounds(sw.bracket)
  self._waitingResponse = true
  self._sentAt = (GetTime and GetTime()) or time()

  local ok = NS.AH:SearchGearSuffix(sufKey, minLv, maxLv)
  if not ok then
    self._waitingResponse = false
    self._nextPumpAt = ((GetTime and GetTime()) or time()) + 0.20
  end
  if self.onUpdate then self.onUpdate() end
end

function GF:OnBrowseResults()
  local sw = self.sweep
  if not sw.active or not self._waitingResponse then return end
  self._waitingResponse = false

  local sufKey = sw.currentSuffix
  local preset = sw.preset
  local minLv, maxLv = self:GetBracketBounds(sw.bracket)
  local maxSpend = (NS.db and NS.db.settings and tonumber(NS.db.settings.gearMaxBuy)) or 50000 -- 5g default
  local maxPct = (NS.db and NS.db.settings and tonumber(NS.db.settings.gearMaxPct)) or 45      -- <= 45% of target
  local ahCut = (NS.GetActiveFaction and NS:GetActiveFaction() == "Neutral") and (NS.NEUTRAL_AH_CUT or 0.85) or (NS.AH_CUT or 0.95)

  local rows = (NS.AH and NS.AH.GetBrowseResults and NS.AH:GetBrowseResults()) or {}
  for _, r in ipairs(rows) do
    local buyout = tonumber(r.unitPrice) or 0
    if buyout > 0 and (maxSpend <= 0 or buyout <= maxSpend) then
      local key = r.itemKey or { itemID = r.itemId, itemLevel = 0, itemSuffix = 0 }
      local rKey = self:GetRowKey(key, sufKey)
      if not self._seenKeys[rKey] then
        local ev = self:EvaluateSuffixItem(r.itemId, r.name, sufKey, key.itemLevel)
        if ev and ev.reqLv >= minLv and ev.reqLv <= maxLv then
          local presetOk = (preset == "ALL")
            or (preset == ev.bucket)
            or (preset == "Jewelry" and (ev.bucket == "Jewelry" or ev.bucket == "Weapon" or ev.bucket == "Shield"))
          if presetOk then
            local pctOfTarget = (ev.targetPrice > 0) and ((buyout / ev.targetPrice) * 100) or 999
            local estDeposit = ev.vendorPrice > 0 and math.floor(ev.vendorPrice * 0.30 + 0.5) or 0
            local netSale = math.floor(ev.targetPrice * ahCut + 0.5) - estDeposit
            local profit = netSale - buyout
            local roi = (buyout > 0) and ((profit / buyout) * 100) or 0

            if pctOfTarget <= maxPct and profit >= 3500 then -- at least +35s net profit
              self._seenKeys[rKey] = true
              local fullDisplay = ev.baseName
              if not fullDisplay:lower():find(ev.suffixKey:lower(), 1, true) then
                fullDisplay = fullDisplay .. " " .. ev.suffixKey
              end
              sw.results[#sw.results + 1] = {
                rowKey = rKey,
                itemKey = key,
                itemId = r.itemId,
                displayName = fullDisplay,
                tier = ev.tier,
                bucket = ev.bucket,
                reqLv = ev.reqLv,
                buyout = buyout,
                targetPrice = ev.targetPrice,
                profit = profit,
                roi = roi,
                pctOfTarget = pctOfTarget,
                qty = r.totalQuantity or 1,
                suffixKey = ev.suffixKey,
              }
            end
          end
        end
      end
    end
  end

  table.sort(sw.results, function(a, b)
    if a.profit ~= b.profit then return a.profit > b.profit end
    return (a.roi or 0) > (b.roi or 0)
  end)

  self._nextPumpAt = ((GetTime and GetTime()) or time()) + 0.22
  if self.onUpdate then self.onUpdate() end
end

-- Load exact auctionID + itemLink for a Gear Flipper row so user can 1-click Buy
function GF:LoadRowAuction(row)
  if not row or not (NS.AH and NS.AH.isOpen) then return end
  self._loadingRow = row
  self.sweep.liveAuctions[row.rowKey] = { loading = true }
  if self.onUpdate then self.onUpdate() end
  NS.AH:SearchExactItemKey(row.itemKey, row.itemId)
end

function GF:OnItemResults(itemKeyArg)
  local row = self._loadingRow
  if not row then return end
  if itemKeyArg and itemKeyArg.itemID and itemKeyArg.itemID ~= row.itemId then return end
  self._loadingRow = nil

  local items = NS.AH:GetItemResults(row.itemKey or { itemID = row.itemId })
  if #items == 0 and row.itemKey and (row.itemKey.itemSuffix or row.itemKey.itemLevel) then
    -- Fallback to base itemKey search results filtered by suffix name in itemLink
    items = NS.AH:GetItemResults({ itemID = row.itemId })
  end

  local best = nil
  local wantSuf = (row.suffixKey or ""):lower()
  for _, it in ipairs(items) do
    local lnk = tostring(it.itemLink or ""):lower()
    if wantSuf == "" or lnk == "" or lnk:find(wantSuf, 1, true) then
      if not best or (it.buyout or 0) < (best.buyout or 0) then
        best = it
      end
    end
  end

  if best and best.auctionId and best.buyout and best.buyout > 0 then
    self.sweep.liveAuctions[row.rowKey] = {
      loading = false,
      auctionId = best.auctionId,
      buyout = best.buyout,
      itemLink = best.itemLink,
      qty = best.quantity or 1,
    }
    row.buyout = best.buyout
  else
    self.sweep.liveAuctions[row.rowKey] = { loading = false, missing = true }
  end
  if self.onUpdate then self.onUpdate() end
end

function GF:_EnsureFrame()
  if self._frame then return end
  local f = CreateFrame("Frame")
  f:SetScript("OnUpdate", function()
    if not GF.sweep.active then return end
    local now = (GetTime and GetTime()) or time()
    if GF._waitingResponse then
      if (now - (GF._sentAt or now)) > 3.0 then
        GF._waitingResponse = false
        GF._nextPumpAt = now + 0.15
      end
      return
    end
    if GF._nextPumpAt and now >= GF._nextPumpAt then
      if not NS.AH or NS.AH:IsQueryReady() then
        GF._nextPumpAt = nil
        GF:_PumpNext()
      end
    end
  end)
  self._frame = f

  if NS.AH then
    NS.AH:On("GEAR_BROWSE_RESULTS", function() GF:OnBrowseResults() end)
    NS.AH:On("ITEM_RESULTS", function(itemKey) GF:OnItemResults(itemKey) end)
    NS.AH:On("AH_CLOSE", function() GF:StopSweep() end)
  end
end
