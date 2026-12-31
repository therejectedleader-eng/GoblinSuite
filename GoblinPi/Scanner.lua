local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

local Scanner = {}
NS.Scanner = Scanner

Scanner.results = {
  vendor = {},
  de = {},
  commodity = {},
  watchlist = {},
  opportunities = {},
  browse = {},
  post = {},
  arb = {},
}
Scanner.livePostPrices = {}
Scanner.liveArbData = {}
Scanner.browseQuery = ""
Scanner.browseMode = "search"
Scanner._refreshingBrowseIdx = nil
Scanner._refreshingArbItemId = nil
Scanner.oppMeasuredBooks = {}
Scanner.oppMeasuredOrder = {}
Scanner.oppStats = {
  total = 0,
  done = 0,
  flagged = 0,
  skipped = 0,
  startedAt = 0,
  finishedAt = 0,
  etaSeconds = 0,
}
Scanner._lastOppEntries = {}
Scanner._resumeIdx = 0
Scanner.scanning = false
Scanner.scanMode = nil
Scanner.queue = {}
Scanner.queueEntries = {}
Scanner.queueIdx = 0
Scanner.pausedForDeal = false
Scanner.onUpdate = nil

Scanner.progress = {
  active = false,
  mode = nil,
  current = 0,
  total = 0,
  pct = 0,
  label = "Ready.",
}

-- Frame-driven queue pump tuning
local MIN_SEND_GAP = 0.12
local ITEM_KEY_WAIT_MAX = 1.0
local RESPONSE_TIMEOUT = 3.5

local function ExtractLinkName(link)
  return type(link) == "string" and link:match("|h%[(.-)%]|h") or nil
end

local function Now()
  if GetTime then return GetTime() end
  return time()
end

local function Notify()
  if Scanner.onUpdate then
    Scanner.onUpdate()
  end
end

function Scanner:GetProgress()
  return self.progress
end

function Scanner:GetOppStats()
  return self.oppStats
end

function Scanner:CanResumeOpportunities()
  return (not self.scanning)
    and self._lastOppEntries
    and #self._lastOppEntries > 0
    and self._resumeIdx > 0
    and self._resumeIdx < #self._lastOppEntries
end

function Scanner:_RecordOppBook(itemId, rows, wasSkipped)
  if not itemId or itemId <= 0 then return end
  if not self.oppMeasuredBooks[itemId] then
    table.insert(self.oppMeasuredOrder, itemId)
  end

  if not rows or #rows == 0 then
    self.oppMeasuredBooks[itemId] = {}
  else
    -- Group by unitPrice summing quantity, sort ascending, cap top 12 tiers
    local byPrice = {}
    local prices = {}
    for _, r in ipairs(rows) do
      local p = math.floor(tonumber(r.unitPrice) or 0)
      local q = math.floor(tonumber(r.quantity) or 0)
      if p > 0 and q > 0 then
        if not byPrice[p] then
          byPrice[p] = 0
          prices[#prices + 1] = p
        end
        byPrice[p] = byPrice[p] + q
      end
    end
    table.sort(prices)
    local tiers = {}
    local maxTiers = math.min(12, #prices)
    for i = 1, maxTiers do
      local p = prices[i]
      tiers[#tiers + 1] = { unitPrice = p, quantity = byPrice[p] }
    end
    self.oppMeasuredBooks[itemId] = tiers
  end

  local st = self.oppStats
  st.done = st.done + 1
  if wasSkipped then
    st.skipped = st.skipped + 1
  end
  st.flagged = #(self.results.opportunities or {})
  local elapsed = math.max(0.01, time() - (st.startedAt > 0 and st.startedAt or time()))
  local rem = math.max(0, (st.total or 0) - st.done)
  if st.done > 0 and rem > 0 then
    st.etaSeconds = math.floor((elapsed / st.done) * rem + 0.5)
  else
    st.etaSeconds = 0
  end
  self._resumeIdx = self.queueIdx
end

function Scanner:BuildLiveExport()
  local order = self.oppMeasuredOrder or {}
  if #order == 0 then return "" end
  local fac = NS:GetActiveFaction()
  local started = (self.oppStats and self.oppStats.startedAt and self.oppStats.startedAt > 0) and self.oppStats.startedAt or time()
  local parts = { "GPLIVE1", fac, tostring(math.floor(started)) }
  for _, itemId in ipairs(order) do
    local tiers = self.oppMeasuredBooks[itemId]
    if not tiers or #tiers == 0 then
      parts[#parts + 1] = tostring(itemId) .. ":"
    else
      local tp = {}
      for _, t in ipairs(tiers) do
        tp[#tp + 1] = tostring(t.unitPrice) .. "," .. tostring(t.quantity)
      end
      parts[#parts + 1] = tostring(itemId) .. ":" .. table.concat(tp, "|")
    end
  end
  return table.concat(parts, ";")
end

function Scanner:_SetProgress(active, mode, current, total, pct, label)
  self.progress.active = active and true or false
  self.progress.mode = mode
  self.progress.current = current or 0
  self.progress.total = total or 0
  self.progress.pct = math.max(0, math.min(100, math.floor((pct or 0) + 0.5)))
  self.progress.label = label or "Ready."
  Notify()
end

local function ClassifyFloodRisk(t1Qty, totalQty, dailySales, t1Price, realmValue)
  local t1Share = t1Qty / math.max(1, totalQty)
  if t1Qty >= 400 then
    return "HIGH", 2
  end
  if t1Qty >= 100 and t1Share >= 0.85 then
    return "HIGH", 2
  end
  if t1Qty >= 200 and (dailySales <= 0 or t1Qty > dailySales * 1.5) then
    return "HIGH", 2
  end
  if t1Qty >= 100 and realmValue > 0 and t1Price < realmValue * 0.65 and t1Share > 0.45 then
    return "HIGH", 2
  end
  if dailySales < 2 and t1Qty > 50 then
    return "HIGH", 2
  end
  if t1Qty >= 150 or t1Qty > math.max(40, dailySales * 0.75) or dailySales < 5 then
    return "MEDIUM", 1
  end
  return "LOW", 0
end

local function AnalyzeListings(rows, cutMult, marketCap)
  if not rows or #rows == 0 then return nil end
  table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
  local minBuy = rows[1].unitPrice
  local t1Cap = math.max(minBuy + 1, math.ceil(minBuy * 1.03))
  local t1Qty, t1Cost, t2Price, totalQty = 0, 0, 0, 0
  for _, r in ipairs(rows) do
    totalQty = totalQty + r.quantity
    if r.unitPrice <= t1Cap then
      t1Qty = t1Qty + r.quantity
      t1Cost = t1Cost + r.unitPrice * r.quantity
    elseif t2Price == 0 then
      t2Price = r.unitPrice
    end
  end
  local t1Avg = math.floor(t1Cost / math.max(1, t1Qty) + 0.5)
  if t2Price == 0 then t2Price = t1Avg end

  -- Cap troll Tier-2 outliers against known market value
  local effectiveResale = t2Price
  if marketCap and marketCap > 0 then
    effectiveResale = math.min(t2Price, math.floor(marketCap * 1.05 + 0.5))
  end

  local cut = cutMult or NS:GetActiveAHCut()
  local gapPct = t1Avg > 0 and ((effectiveResale - t1Avg) / t1Avg) * 100 or 0
  local netResale = effectiveResale * cut
  local roiPct = t1Avg > 0 and ((netResale - t1Avg) / t1Avg) * 100 or 0
  return {
    minBuyout = minBuy,
    tier1Price = t1Avg,
    tier1Qty = t1Qty,
    tier2Price = effectiveResale,
    rawTier2Price = t2Price,
    totalQty = totalQty,
    gapPct = gapPct,
    roiPct = roiPct,
    netUnitProfit = netResale - t1Avg,
  }
end

local function MarketCapFromRec(rec)
  if not rec then return 0 end
  local sv = rec.sv or 0
  local rv = rec.rv or 0
  if sv > 0 and rv > 0 then return math.min(sv, rv) end
  return sv > 0 and sv or rv
end

local function CollectGroupIds(groupName)
  local seen = {}
  local ids = {}
  local function push(id)
    if id and id > 0 and not seen[id] then
      seen[id] = true
      table.insert(ids, id)
    end
  end
  if groupName == "ALL" then
    for _, gn in ipairs(NS:GetGroupNames()) do
      for _, id in ipairs(NS:GetGroupItems(gn)) do push(id) end
    end
  else
    for _, id in ipairs(NS:GetGroupItems(groupName)) do push(id) end
  end
  return ids
end

function Scanner:RunVendorScan(replicateItems)
  local cfg = NS.db.settings
  local out = {}
  local money = GetMoney()
  local usable = math.max(0, money - (cfg.vendorKeepGold or 0))

  for _, it in ipairs(replicateItems or NS.AH.lastReplicateItems or {}) do
    local _, _, _, _, _, _, _, _, _, _, sellPrice = GetItemInfo(it.itemLink or it.itemId)
    if sellPrice and sellPrice > 0 then
      local totalVendor = sellPrice * it.quantity
      local profit = totalVendor - it.buyout
      if profit > 0 and profit >= (cfg.vendorMinProfit or 0) then
        local roi = (profit / math.max(1, it.buyout)) * 100
        if roi >= (cfg.vendorMinRoiPct or 0)
          and (cfg.vendorMaxSpend == 0 or it.buyout <= cfg.vendorMaxSpend)
          and it.buyout <= usable
        then
          table.insert(out, {
            kind = "VENDOR",
            itemId = it.itemId,
            auctionId = it.index,
            name = it.name,
            itemLink = it.itemLink,
            qty = it.quantity,
            unitPrice = it.unitPrice,
            buyout = it.buyout,
            value = totalVendor,
            profit = profit,
            roiPct = roi,
            risk = "LOW",
            isCommodity = false,
          })
        end
      end
    end
  end

  table.sort(out, function(a, b) return a.profit > b.profit end)
  self.results.vendor = out
  Notify()
  NS:Print(string.format("Vendor Sniper found %d guaranteed deal(s).", #out))
  return out
end

function Scanner:RunDEScan(replicateItems)
  local cfg = NS.db.settings
  local out = {}
  for _, it in ipairs(replicateItems or NS.AH.lastReplicateItems or {}) do
    if it.quality >= 2 and it.quality <= 4 and it.quantity == 1 then
      if cfg.deMaxPrice == 0 or it.buyout <= cfg.deMaxPrice then
        local de = NS:GetDisenchantInfo(it.itemLink or it.itemId, it.buyout)
        if de and de.expectedCopper > it.buyout then
          local profit = de.expectedCopper - it.buyout
          local roi = (profit / math.max(1, it.buyout)) * 100
          if profit >= (cfg.deMinProfit or 0)
            and roi >= (cfg.deMinReturnPct or 0)
            and de.profitChancePct >= (cfg.deMinChancePct or 0)
          then
            table.insert(out, {
              kind = "DE",
              itemId = it.itemId,
              auctionId = it.index,
              name = it.name,
              itemLink = it.itemLink,
              qty = 1,
              unitPrice = it.buyout,
              buyout = it.buyout,
              value = de.expectedCopper,
              profit = profit,
              roiPct = roi,
              chancePct = de.profitChancePct,
              risk = de.profitChancePct >= 75 and "LOW" or "MEDIUM",
              isCommodity = false,
            })
          end
        end
      end
    end
  end
  table.sort(out, function(a, b) return a.profit > b.profit end)
  self.results.de = out
  Notify()
  NS:Print(string.format("Disenchant Scan found %d deal(s).", #out))
  return out
end

-- ---------- Frame-driven queue pump ----------
function Scanner:_EnsurePumpFrame()
  if not self._pumpFrame then
    self._pumpFrame = CreateFrame("Frame")
  end
  self._pumpFrame:SetScript("OnUpdate", function()
    Scanner:_PumpTick()
  end)
end

function Scanner:_StopPump()
  if self._pumpFrame then
    self._pumpFrame:SetScript("OnUpdate", nil)
  end
  self._awaitingResponse = false
  self._warmingItemId = nil
end

function Scanner:_BeginQueue(mode, ids, entries)
  self.results[mode] = {}
  self.scanMode = mode
  self.queue = ids
  self.queueEntries = entries or {}
  self.queueIdx = 0
  self.scanning = true
  self.pausedForDeal = false
  self._awaitingResponse = false
  self._warmingItemId = nil
  self._lastSendAt = 0
  self:_EnsurePumpFrame()
  self:NextInQueue()
end

function Scanner:StartCommodityScan(groupName)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return
  end
  local cfg = NS.db.settings
  local grp = groupName or cfg.commGroup or "Raid_Consumes"
  local ids = CollectGroupIds(grp)
  if #ids == 0 then
    NS:Print("Group '" .. grp .. "' is empty.")
    return
  end
  if cfg.commFastFirst then
    table.sort(ids, function(a, b)
      local ra = NS:GetPriceRecord(a)
      local rb = NS:GetPriceRecord(b)
      local da = ra and ra.ds or 0
      local db = rb and rb.ds or 0
      return da > db
    end)
  end
  self:_BeginQueue("commodity", ids, nil)
end

function Scanner:StartWatchlistScan(groupName)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return
  end
  local seen = {}
  local ids = {}
  local function push(id)
    if id and id > 0 and not seen[id] then
      seen[id] = true
      table.insert(ids, id)
    end
  end
  if GoblinPi_PriceData and GoblinPi_PriceData.watchlist then
    for id in pairs(GoblinPi_PriceData.watchlist) do push(id) end
  end
  if NS.db.watchlist then
    for id in pairs(NS.db.watchlist) do push(id) end
  end
  local grp = groupName or NS.db.settings.watchGroup or "BoEs_And_Recipes"
  for _, id in ipairs(CollectGroupIds(grp)) do push(id) end
  if #ids == 0 then
    NS:Print("Watchlist and selected group are empty.")
    return
  end
  self:_BeginQueue("watchlist", ids, nil)
end

function Scanner:StartOpportunityScan(entries)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return
  end
  local src = entries or (NS.db and NS.db.opportunityList) or {}
  local ids = {}
  local validEntries = {}
  local skipped = 0
  for _, e in ipairs(src) do
    if e.itemId and e.itemId > 0 then
      table.insert(ids, e.itemId)
      table.insert(validEntries, e)
    else
      skipped = skipped + 1
    end
  end
  if skipped > 0 then
    NS:Print(string.format("Skipped %d unresolved item name(s) without an item ID.", skipped))
  end
  if #ids == 0 then
    NS:Print("Load an opportunities list first.")
    return
  end
  self.oppMeasuredBooks = {}
  self.oppMeasuredOrder = {}
  self.oppStats = {
    total = #ids,
    done = 0,
    flagged = 0,
    skipped = 0,
    startedAt = time(),
    finishedAt = 0,
    etaSeconds = 0,
  }
  self._lastOppEntries = validEntries
  self._resumeIdx = 0
  self:_BeginQueue("opportunities", ids, validEntries)
end

function Scanner:ResumeOpportunityScan()
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return
  end
  if not self:CanResumeOpportunities() then
    NS:Print("Nothing to resume — start a scan first.")
    return
  end
  local entries = self._lastOppEntries
  local ids = {}
  for _, e in ipairs(entries) do
    table.insert(ids, e.itemId)
  end
  self.scanMode = "opportunities"
  self.queue = ids
  self.queueEntries = entries
  self.queueIdx = self._resumeIdx
  self.scanning = true
  self.pausedForDeal = false
  self._awaitingResponse = false
  self._warmingItemId = nil
  self._lastSendAt = 0
  self:_EnsurePumpFrame()
  self:NextInQueue()
end

function Scanner:ClearOpportunityResults()
  self.results.opportunities = {}
  self.oppMeasuredBooks = {}
  self.oppMeasuredOrder = {}
  self.oppStats = {
    total = 0,
    done = 0,
    flagged = 0,
    skipped = 0,
    startedAt = 0,
    finishedAt = 0,
    etaSeconds = 0,
  }
  self._lastOppEntries = {}
  self._resumeIdx = 0
  Notify()
end

function Scanner:StartPostBagScan(itemList)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  if type(itemList) ~= "table" or #itemList == 0 then
    NS:Print("No auctionable bag items to scan.")
    return false
  end
  local seen = {}
  local ids = {}
  local entries = {}
  for _, it in ipairs(itemList) do
    local id = it and tonumber(it.itemId)
    if id and id > 0 and not seen[id] then
      seen[id] = true
      table.insert(ids, id)
      table.insert(entries, {
        itemId = id,
        name = it.name or (GetItemInfo and GetItemInfo(id)) or ("Item " .. tostring(id)),
      })
    end
  end
  if #ids == 0 then
    NS:Print("No auctionable bag items to scan.")
    return false
  end
  self.scanMode = "post"
  self.queue = ids
  self.queueEntries = entries
  self.queueIdx = 0
  self.scanning = true
  self.pausedForDeal = false
  self._awaitingResponse = false
  self._warmingItemId = nil
  self._lastSendAt = 0
  self:_EnsurePumpFrame()
  self:NextInQueue()
  return true
end

function Scanner:StopScan()
  local wasMode = self.scanMode
  self.scanning = false
  self.scanMode = nil
  self.pausedForDeal = false
  self.queue = {}
  self.queueEntries = {}
  self.queueIdx = 0
  self:_StopPump()
  if self.progress.active then
    self:_SetProgress(false, wasMode, self.progress.current, self.progress.total, self.progress.pct, "Stopped.")
  else
    Notify()
  end
end

function Scanner:NextInQueue()
  if not self.scanning then return end
  self.pausedForDeal = false
  self._awaitingResponse = false
  self._warmingItemId = nil
  self.queueIdx = self.queueIdx + 1
  if self.queueIdx > #self.queue then
    local mode = self.scanMode
    local total = #self.queue
    local dealCnt = #(self.results[mode] or {})
    if mode == "opportunities" then
      self.oppStats.finishedAt = time()
      self.oppStats.etaSeconds = 0
      self.oppStats.flagged = dealCnt
      self._resumeIdx = total
    end
    self.scanning = false
    self.scanMode = nil
    self:_StopPump()
    if mode == "post" then
      self:_SetProgress(false, mode, total, total, 100, string.format("100%% — Live prices checked for %d item(s)", total))
      NS:Print(string.format("Live bag price check finished (%d item(s)).", total))
    else
      self:_SetProgress(false, mode, total, total, 100, string.format("100%% — Complete (%d deal(s))", dealCnt))
      NS:Print(string.format("Scan finished! Found %d item(s).", dealCnt))
    end
    return
  end

  local itemId = self.queue[self.queueIdx]
  local entry = self.queueEntries[self.queueIdx]
  local total = #self.queue
  local pct = math.floor(((self.queueIdx - 1) / math.max(1, total)) * 100)
  local itemName = NS:ResolveItemName(itemId, entry and entry.name)
  local dealCnt = #(self.results[self.scanMode] or {})
  self:_SetProgress(
    true,
    self.scanMode,
    self.queueIdx,
    total,
    pct,
    string.format("%d%% (%d / %d) — %s  [%d hit]", pct, self.queueIdx, total, itemName, dealCnt)
  )

  self._warmingItemId = itemId
  self._warmStartAt = Now()
  self._ensureReady = true
  self:_EnsurePumpFrame()
end

function Scanner:_PumpTick()
  if not self.scanning or self.pausedForDeal then return end
  local now = Now()

  if self._awaitingResponse then
    if (now - (self._sentAt or now)) >= RESPONSE_TIMEOUT then
      -- Timeout: record empty book in opportunities/post modes
      if self.scanMode == "opportunities" then
        self:_RecordOppBook(self.queue[self.queueIdx], {}, true)
      elseif self.scanMode == "post" then
        local tid = self.queue[self.queueIdx]
        if tid then
          self.livePostPrices[tid] = { minBuyout = 0, totalQty = 0, solo = true, ts = time() }
        end
      elseif self.scanMode == "arb" then
        local tid = self.queue[self.queueIdx]
        if tid then
          self.liveArbData[tid] = { loaded = true, available = false, totalQty = 0, ts = time() }
        end
      end
      self:NextInQueue()
    end
    return
  end

  local itemId = self._warmingItemId
  if not itemId then return end

  -- Warm item key cache (up to ITEM_KEY_WAIT_MAX seconds)
  local keyReady = NS.AH:WarmItemKey(itemId)
  if not keyReady and (now - (self._warmStartAt or now)) < ITEM_KEY_WAIT_MAX then
    return
  end

  -- Respect Blizzard AH throttle + minimum gap
  if (now - (self._lastSendAt or 0)) < MIN_SEND_GAP then return end
  if not NS.AH:IsQueryReady() then return end

  self._warmingItemId = nil
  self._lastSendAt = now
  self._sentAt = now
  self._awaitingResponse = true

  local ok = NS.AH:SearchItem(itemId)
  if not ok then
    self._awaitingResponse = false
    self:NextInQueue()
  end
end

function Scanner:StartBrowseSearch(rawQuery)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local q = tostring(rawQuery or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if q == "" then
    NS:Print("Enter an item name, item ID, or Shift-click an item.")
    return false
  end

  local linkId = NS:GetItemIDFromLink(q)
  local linkName = q:match("|h%[(.-)%]|h")
  if linkName and linkName ~= "" then
    NS:AddRecentSearch(linkName)
  elseif not q:match("^%d+$") then
    NS:AddRecentSearch(q)
  end

  self.browseQuery = linkName or q
  self.browseMode = "search"
  self._refreshingBrowseIdx = nil
  self.results.browse = {}

  local numericId = linkId or tonumber(q:match("^(%d+)$"))
  if numericId and numericId > 0 then
    self:_BeginQueue("browse", { math.floor(numericId) }, nil)
    return true
  end

  self:_SetProgress(true, "browse", 0, 1, 35, string.format("Searching AH for '%s'...", q))
  local ok = NS.AH:SearchItemByName(q)
  if not ok then
    self:_SetProgress(false, "browse", 0, 0, 0, "Browse search unavailable.")
    return false
  end
  return true
end

function Scanner:StartGroupShoppingScan(groupNames)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local seen = {}
  local ids = {}
  for _, gn in ipairs(groupNames or {}) do
    for _, id in ipairs(CollectGroupIds(gn)) do
      if id and id > 0 and not seen[id] then
        seen[id] = true
        table.insert(ids, id)
      end
    end
  end
  if #ids == 0 then
    NS:Print("Select at least one non-empty group.")
    return false
  end
  table.sort(ids, function(a, b)
    local ra = NS:GetPriceRecord(a)
    local rb = NS:GetPriceRecord(b)
    return (ra and ra.ds or 0) > (rb and rb.ds or 0)
  end)
  if C_Item and C_Item.RequestLoadItemDataByID then
    local preMax = math.min(40, #ids)
    for i = 1, preMax do
      pcall(C_Item.RequestLoadItemDataByID, ids[i])
    end
  end
  self.browseQuery = string.format("%d group(s)", #(groupNames or {}))
  self.browseMode = "groups"
  self._refreshingBrowseIdx = nil
  self:_BeginQueue("browse", ids, nil)
  return true
end

local function ComputeBrowsePct(unitPrice, rec)
  local mode = (NS.db and NS.db.settings and NS.db.settings.browseCompare) or "realm"
  local ref = 0
  if rec then
    if mode == "sold" then
      ref = (rec.sv and rec.sv > 0) and rec.sv or (rec.rv or 0)
    else
      ref = (rec.rv and rec.rv > 0) and rec.rv or (rec.sv or 0)
    end
  end
  if ref <= 0 or not unitPrice or unitPrice <= 0 then return nil end
  return (unitPrice / ref) * 100
end

function Scanner:HandleBrowseResults()
  local raw = NS.AH:GetBrowseResults()
  local out = {}
  for _, r in ipairs(raw) do
    local rec = NS:GetPriceRecord(r.itemId)
    local row = {
      itemId = r.itemId,
      itemKey = r.itemKey,
      name = r.name,
      qty = r.totalQuantity or 0,
      unitPrice = r.unitPrice or 0,
      buyout = r.unitPrice or 0,
      realmValue = rec and rec.rv or 0,
      soldValue = rec and rec.sv or 0,
      dailySales = rec and rec.ds or 0,
      needsExact = true,
      isCommodity = false,
      auctionId = nil,
      itemLink = nil,
    }
    row.pct = ComputeBrowsePct(row.unitPrice, rec)
    table.insert(out, row)
  end
  table.sort(out, function(a, b)
    local pa = a.pct or 999999
    local pb = b.pct or 999999
    if pa == pb then
      return (a.unitPrice or 0) < (b.unitPrice or 0)
    end
    return pa < pb
  end)
  self.results.browse = out
  self:_SetProgress(false, "browse", #out, #out, 100, string.format("100%% — %d result(s) for '%s'", #out, self.browseQuery or ""))
end

function Scanner:RefreshBrowseRow(idx)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local row = self.results.browse and self.results.browse[idx]
  if not row or not row.itemId then return false end
  self._refreshingBrowseIdx = idx
  self:_SetProgress(true, "browse", idx, #self.results.browse, 50, string.format("Loading live price for %s...", row.name or ("Item " .. row.itemId)))
  local ok = NS.AH:SearchItem(row.itemId)
  if not ok then
    self._refreshingBrowseIdx = nil
    Notify()
  end
  return ok
end

local function BuildSortedTiers(rows)
  local tiers = {}
  for _, r in ipairs(rows or {}) do
    local p = math.floor(tonumber(r.unitPrice) or 0)
    local q = math.floor(tonumber(r.quantity) or 0)
    if p > 0 and q > 0 then
      tiers[#tiers + 1] = { unitPrice = p, quantity = q }
    end
  end
  table.sort(tiers, function(a, b) return a.unitPrice < b.unitPrice end)
  return tiers
end

function Scanner:EstimateCommodityOrder(tiers, wantedQty, fallbackUnit)
  local q = math.max(1, math.floor(tonumber(wantedQty) or 1))
  if not tiers or #tiers == 0 then
    local u = math.floor(tonumber(fallbackUnit) or 0)
    return q, u, u * q
  end
  local rem = q
  local filled = 0
  local totalCost = 0
  local maxUnit = tiers[1].unitPrice
  for _, t in ipairs(tiers) do
    if rem <= 0 then break end
    local take = math.min(rem, t.quantity)
    if take > 0 then
      filled = filled + take
      totalCost = totalCost + (take * t.unitPrice)
      maxUnit = t.unitPrice
      rem = rem - take
    end
  end
  if filled <= 0 then
    local u = math.floor(tonumber(fallbackUnit) or tiers[1].unitPrice or 0)
    return 1, u, u
  end
  return filled, maxUnit, totalCost
end

function Scanner:ComputeArbMetrics(deal, live)
  local isLive = (live ~= nil and live.loaded == true)
  local hasStock = isLive and (live.available == true) and (tonumber(live.unitPrice) or 0) > 0
  local buyPrice = hasStock and live.unitPrice or (tonumber(deal.buy) or 0)
  local sellPrice = tonumber(deal.sell) or 0
  local cutPct = tonumber(deal.cut) or 5
  local cutMult = 1 - (cutPct / 100)
  local netProfit = math.floor((sellPrice * cutMult) - buyPrice + 0.5)
  local roiPct = buyPrice > 0 and ((netProfit / buyPrice) * 100) or 0
  return buyPrice, netProfit, roiPct, isLive, hasStock
end

function Scanner:RefreshArbItem(itemId, name)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  itemId = tonumber(itemId)
  if not itemId or itemId <= 0 then return false end
  self._refreshingArbItemId = itemId
  self:_SetProgress(true, "arb", 0, 1, 50, string.format("Loading live price for %s...", name or ("Item " .. itemId)))
  local ok = NS.AH:SearchItem(itemId)
  if not ok then
    self._refreshingArbItemId = nil
    self:_SetProgress(false, "arb", 0, 1, 0, "Could not query AH for " .. tostring(name or itemId))
  end
  return ok
end

function Scanner:StartArbScan(itemIds)
  if not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local seen = {}
  local ids = {}
  for _, id in ipairs(itemIds or {}) do
    local nid = tonumber(id)
    if nid and nid > 0 and not seen[nid] then
      seen[nid] = true
      table.insert(ids, nid)
    end
  end
  if #ids == 0 then
    NS:Print("No cross-faction deals to scan.")
    return false
  end
  if C_Item and C_Item.RequestLoadItemDataByID then
    local preMax = math.min(40, #ids)
    for i = 1, preMax do
      pcall(C_Item.RequestLoadItemDataByID, ids[i])
    end
  end
  self._refreshingArbItemId = nil
  self:_BeginQueue("arb", ids, nil)
  return true
end

function Scanner:HandleCommodityResults(itemId)
  -- Check single-row Cross-Faction Arb refresh first
  if self._refreshingArbItemId and self._refreshingArbItemId == itemId then
    self._refreshingArbItemId = nil
    local rows = NS.AH:GetCommodityResults(itemId)
    local rec = NS:GetPriceRecord(itemId)
    local stats = AnalyzeListings(rows, NS:GetActiveAHCut(), MarketCapFromRec(rec))
    local tiers = BuildSortedTiers(rows)
    local prev = self.liveArbData[itemId]
    if stats and stats.minBuyout and stats.minBuyout > 0 then
      self.liveArbData[itemId] = {
        loaded = true,
        available = true,
        isCommodity = true,
        unitPrice = stats.minBuyout,
        buyout = stats.minBuyout,
        totalQty = stats.totalQty,
        tier1Qty = stats.tier1Qty,
        tiers = tiers,
        buyQty = math.min(math.max(1, (prev and prev.buyQty) or 1), math.max(1, stats.totalQty)),
        ts = time(),
      }
      self:_SetProgress(false, "arb", 1, 1, 100, string.format("Live ready: %s @ %s (%d avail)", NS:ResolveItemName(itemId), NS:FormatMoneyPlain(stats.minBuyout), stats.totalQty or 0))
    else
      self.liveArbData[itemId] = { loaded = true, available = false, isCommodity = true, totalQty = 0, ts = time() }
      self:_SetProgress(false, "arb", 1, 1, 100, string.format("No active listings for %s.", NS:ResolveItemName(itemId)))
    end
    return
  end

  -- Check single-row Browse refresh first (not part of a running queue)
  if self._refreshingBrowseIdx then
    local row = self.results.browse and self.results.browse[self._refreshingBrowseIdx]
    if row and row.itemId == itemId then
      self._refreshingBrowseIdx = nil
      local rows = NS.AH:GetCommodityResults(itemId)
      local rec = NS:GetPriceRecord(itemId)
      local stats = AnalyzeListings(rows, NS:GetActiveAHCut(), MarketCapFromRec(rec))
      self.livePostPrices[itemId] = {
        minBuyout = (stats and stats.minBuyout) or 0,
        totalQty = (stats and stats.totalQty) or 0,
        solo = (stats == nil),
        ts = time(),
      }
      if stats then
        row.unitPrice = stats.minBuyout
        row.qty = stats.totalQty
        row.tier1Qty = stats.tier1Qty
        row.totalQty = stats.totalQty
        row.tiers = BuildSortedTiers(rows)
        row.buyQty = math.min(math.max(1, tonumber(row.buyQty) or 1), math.max(1, stats.totalQty))
        row.buyout = stats.minBuyout
        row.isCommodity = true
        row.needsExact = false
        row.pct = ComputeBrowsePct(row.unitPrice, rec)
      end
      self:_SetProgress(false, "browse", #self.results.browse, #self.results.browse, 100, string.format("Live price ready: %s @ %s (%d avail)", row.name, NS:FormatMoneyPlain(row.unitPrice), row.totalQty or 0))
      return
    end
  end

  if not self.scanning or itemId ~= self.queue[self.queueIdx] then return end
  self._awaitingResponse = false
  local rows = NS.AH:GetCommodityResults(itemId)
  local rec = NS:GetPriceRecord(itemId)
  local entry = self.queueEntries[self.queueIdx]
  local cut = NS:GetActiveAHCut()
  local marketCap = MarketCapFromRec(rec)
  local stats = AnalyzeListings(rows, cut, marketCap)
  self.livePostPrices[itemId] = {
    minBuyout = (stats and stats.minBuyout) or 0,
    totalQty = (stats and stats.totalQty) or 0,
    solo = (stats == nil),
    ts = time(),
  }
  local name = NS:ResolveItemName(itemId, entry and entry.name)

  if stats then
    NS.db.localPrices[itemId] = {
      mb = stats.minBuyout,
      rv = (rec and rec.rv) or stats.tier2Price,
      sv = (rec and rec.sv) or stats.tier2Price,
      ds = (rec and rec.ds) or 0,
      sc = (rec and rec.sc) or 0,
      t1q = stats.tier1Qty,
      t2 = stats.tier2Price,
      tq = stats.totalQty,
    }

    if self.scanMode == "commodity" then
      local cfg = NS.db.settings
      local dailySales = (rec and rec.ds) or 0
      local realmVal = (rec and rec.rv) or stats.tier2Price
      local risk = ClassifyFloodRisk(stats.tier1Qty, stats.totalQty, dailySales, stats.tier1Price, realmVal)

      local buyQty = stats.tier1Qty
      if cfg.commMaxQtyMode == "pct_sales" and dailySales > 0 then
        buyQty = math.min(buyQty, math.max(1, math.floor(dailySales * (cfg.commMaxQty / 100))))
      elseif cfg.commMaxQty > 0 then
        buyQty = math.min(buyQty, cfg.commMaxQty)
      end
      if cfg.commMaxSpend > 0 and stats.tier1Price > 0 then
        buyQty = math.min(buyQty, math.floor(cfg.commMaxSpend / stats.tier1Price))
      end

      local totalCost = buyQty * stats.tier1Price
      local estProfit = math.floor(buyQty * stats.netUnitProfit + 0.5)
      local ceilingOk = (realmVal <= 0) or (stats.tier1Price <= realmVal * (cfg.commBuyCeilingPct / 100))
      local riskOk = (not cfg.commSkipHighRisk) or (risk ~= "HIGH")
      local salesOk = (dailySales == 0 and not rec) or (dailySales >= cfg.commMinDailySales)

      if buyQty >= 1
        and riskOk
        and ceilingOk
        and salesOk
        and stats.gapPct >= cfg.commMinGapPct
        and stats.roiPct >= cfg.commMinRoiPct
        and estProfit >= cfg.commMinProfit
      then
        table.insert(self.results.commodity, {
          kind = "COMMODITY",
          itemId = itemId,
          name = name,
          qty = buyQty,
          unitPrice = stats.tier1Price,
          buyout = totalCost,
          tier2 = stats.tier2Price,
          value = stats.tier2Price * buyQty,
          profit = estProfit,
          roiPct = stats.roiPct,
          gapPct = stats.gapPct,
          dailySales = dailySales,
          risk = risk,
          isCommodity = true,
        })
        Notify()
        if cfg.commPauseOnDeal then
          self.pausedForDeal = true
          return
        end
      end
    elseif self.scanMode == "watchlist" then
      local wl = NS:GetWatchlistEntry(itemId)
      if wl and stats.minBuyout <= wl.max then
        local qty = math.min(stats.tier1Qty, 5)
        table.insert(self.results.watchlist, {
          kind = "WATCHLIST",
          itemId = itemId,
          name = (wl.name and wl.name ~= "") and wl.name or name,
          qty = qty,
          unitPrice = stats.minBuyout,
          buyout = stats.minBuyout * qty,
          value = wl.max * qty,
          profit = (wl.max - stats.minBuyout) * qty,
          roiPct = ((wl.max - stats.minBuyout) / math.max(1, stats.minBuyout)) * 100,
          note = wl.note or "",
          risk = "LOW",
          isCommodity = true,
        })
        Notify()
      end
    elseif self.scanMode == "browse" then
      table.insert(self.results.browse, {
        itemId = itemId,
        name = name,
        qty = stats.totalQty,
        tier1Qty = stats.tier1Qty,
        totalQty = stats.totalQty,
        tiers = BuildSortedTiers(rows),
        buyQty = 1,
        unitPrice = stats.minBuyout,
        buyout = stats.minBuyout,
        realmValue = rec and rec.rv or 0,
        soldValue = rec and rec.sv or 0,
        dailySales = rec and rec.ds or 0,
        pct = ComputeBrowsePct(stats.minBuyout, rec),
        isCommodity = true,
        needsExact = false,
      })
      Notify()
    elseif self.scanMode == "opportunities" then
      self:_EvaluateOpportunityRow(itemId, name, entry, stats, rec, true, nil, nil)
      self:_RecordOppBook(itemId, rows, false)
    end
  elseif self.scanMode == "opportunities" then
    self:_RecordOppBook(itemId, {}, true)
  elseif self.scanMode == "arb" then
    local prev = self.liveArbData[itemId]
    if stats and stats.minBuyout and stats.minBuyout > 0 then
      self.liveArbData[itemId] = {
        loaded = true,
        available = true,
        isCommodity = true,
        unitPrice = stats.minBuyout,
        buyout = stats.minBuyout,
        totalQty = stats.totalQty,
        tier1Qty = stats.tier1Qty,
        tiers = BuildSortedTiers(rows),
        buyQty = math.min(math.max(1, (prev and prev.buyQty) or 1), math.max(1, stats.totalQty)),
        ts = time(),
      }
    else
      self.liveArbData[itemId] = { loaded = true, available = false, isCommodity = true, totalQty = 0, ts = time() }
    end
    Notify()
  elseif self.scanMode == "post" then
    Notify()
  end

  self:NextInQueue()
end

function Scanner:HandleItemResults(itemKey)
  -- Check single-row Cross-Faction Arb refresh first
  if self._refreshingArbItemId and itemKey and self._refreshingArbItemId == itemKey.itemID then
    local itemId = itemKey.itemID
    self._refreshingArbItemId = nil
    local rows = NS.AH:GetItemResults(itemKey)
    local sumQty = 0
    for _, r in ipairs(rows) do sumQty = sumQty + (r.quantity or 1) end
    if #rows > 0 then
      table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
      local best = rows[1]
      self.liveArbData[itemId] = {
        loaded = true,
        available = true,
        isCommodity = false,
        unitPrice = best.unitPrice,
        buyout = best.buyout,
        qty = best.quantity or 1,
        totalQty = sumQty,
        auctionId = best.auctionId,
        itemLink = best.itemLink,
        ts = time(),
      }
      self:_SetProgress(false, "arb", 1, 1, 100, string.format("Live ready: %s @ %s", NS:ResolveItemName(itemId), NS:FormatMoneyPlain(best.buyout)))
    else
      self.liveArbData[itemId] = { loaded = true, available = false, isCommodity = false, totalQty = 0, ts = time() }
      self:_SetProgress(false, "arb", 1, 1, 100, string.format("No active listings for %s.", NS:ResolveItemName(itemId)))
    end
    return
  end

  -- Check single-row Browse refresh first (not part of a running queue)
  if self._refreshingBrowseIdx and itemKey then
    local row = self.results.browse and self.results.browse[self._refreshingBrowseIdx]
    if row and row.itemId == itemKey.itemID then
      self._refreshingBrowseIdx = nil
      local rows = NS.AH:GetItemResults(itemKey)
      local rec = NS:GetPriceRecord(itemKey.itemID)
      local sumQty = 0
      for _, r in ipairs(rows) do sumQty = sumQty + (r.quantity or 1) end
      if #rows > 0 then
        table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
        local best = rows[1]
        self.livePostPrices[itemKey.itemID] = {
          minBuyout = best.unitPrice or 0,
          totalQty = sumQty,
          solo = false,
          ts = time(),
        }
        row.unitPrice = best.unitPrice
        row.buyout = best.buyout
        row.qty = best.quantity or 1
        row.auctionId = best.auctionId
        row.itemLink = best.itemLink or row.name
        row.isCommodity = false
        row.needsExact = false
        row.pct = ComputeBrowsePct(row.unitPrice, rec)
        self:_SetProgress(false, "browse", #self.results.browse, #self.results.browse, 100, string.format("Live price ready: %s @ %s", row.name, NS:FormatMoneyPlain(row.buyout)))
      else
        self.livePostPrices[itemKey.itemID] = {
          minBuyout = 0,
          totalQty = 0,
          solo = true,
          ts = time(),
        }
        self:_SetProgress(false, "browse", #self.results.browse, #self.results.browse, 100, string.format("No active listings found for %s.", row.name))
      end
      return
    end
  end

  if not self.scanning or not itemKey or itemKey.itemID ~= self.queue[self.queueIdx] then return end
  self._awaitingResponse = false
  local itemId = itemKey.itemID
  local rows = NS.AH:GetItemResults(itemKey)
  local rec = NS:GetPriceRecord(itemId)
  local sumQty = 0
  local lowestBuyout = 0
  for _, r in ipairs(rows) do
    sumQty = sumQty + (r.quantity or 1)
    if r.unitPrice and r.unitPrice > 0 and (lowestBuyout == 0 or r.unitPrice < lowestBuyout) then
      lowestBuyout = r.unitPrice
    end
  end
  self.livePostPrices[itemId] = {
    minBuyout = lowestBuyout,
    totalQty = sumQty,
    solo = (#rows == 0),
    ts = time(),
  }
  local entry = self.queueEntries[self.queueIdx]
  local cut = NS:GetActiveAHCut()
  local marketCap = MarketCapFromRec(rec)
  local linkName = (#rows > 0 and ExtractLinkName(rows[1].itemLink)) or nil
  local name = NS:ResolveItemName(itemId, linkName or (entry and entry.name))

  if self.scanMode == "watchlist" and #rows > 0 then
    table.sort(rows, function(a, b) return a.buyout < b.buyout end)
    local best = rows[1]
    local bestName = NS:ResolveItemName(itemId, ExtractLinkName(best.itemLink) or name)
    local wl = NS:GetWatchlistEntry(itemId)
    local target = 0
    local note = ""
    if wl and wl.max > 0 then
      target = wl.max
      note = wl.note or "Target ceiling"
    elseif rec and rec.rv and rec.rv > 0 then
      target = math.floor(rec.rv * (NS.db.settings.watchBuyPct / 100))
      note = string.format("<= %d%% Realm Value", NS.db.settings.watchBuyPct)
    end
    if target > 0 and best.buyout <= target then
      table.insert(self.results.watchlist, {
        kind = "WATCHLIST",
        itemId = itemId,
        auctionId = best.auctionId,
        itemLink = best.itemLink,
        name = bestName,
        qty = 1,
        unitPrice = best.unitPrice,
        buyout = best.buyout,
        value = target,
        profit = target - best.buyout,
        roiPct = ((target - best.buyout) / math.max(1, best.buyout)) * 100,
        note = note,
        risk = "LOW",
        isCommodity = false,
      })
      Notify()
    end
  elseif self.scanMode == "browse" then
    if #rows > 0 then
      table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
      local best = rows[1]
      local bestName = NS:ResolveItemName(itemId, ExtractLinkName(best.itemLink) or name)
      table.insert(self.results.browse, {
        itemId = itemId,
        auctionId = best.auctionId,
        itemLink = best.itemLink or bestName,
        name = bestName,
        qty = best.quantity or 1,
        unitPrice = best.unitPrice,
        buyout = best.buyout,
        realmValue = rec and rec.rv or 0,
        soldValue = rec and rec.sv or 0,
        dailySales = rec and rec.ds or 0,
        pct = ComputeBrowsePct(best.unitPrice, rec),
        isCommodity = false,
        needsExact = false,
      })
      Notify()
    end
  elseif self.scanMode == "opportunities" then
    if #rows > 0 then
      local stats = AnalyzeListings(rows, cut, marketCap)
      table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
      local best = rows[1]
      if stats and best then
        local bestName = NS:ResolveItemName(itemId, ExtractLinkName(best.itemLink) or name)
        self:_EvaluateOpportunityRow(itemId, bestName, entry, stats, rec, false, best.auctionId, best.itemLink or bestName, best)
      end
      self:_RecordOppBook(itemId, rows, false)
    else
      self:_RecordOppBook(itemId, {}, true)
    end
  elseif self.scanMode == "arb" then
    if #rows > 0 then
      table.sort(rows, function(a, b) return a.unitPrice < b.unitPrice end)
      local best = rows[1]
      self.liveArbData[itemId] = {
        loaded = true,
        available = true,
        isCommodity = false,
        unitPrice = best.unitPrice,
        buyout = best.buyout,
        qty = best.quantity or 1,
        totalQty = sumQty,
        auctionId = best.auctionId,
        itemLink = best.itemLink,
        ts = time(),
      }
    else
      self.liveArbData[itemId] = { loaded = true, available = false, isCommodity = false, totalQty = 0, ts = time() }
    end
    Notify()
  elseif self.scanMode == "post" then
    Notify()
  end

  self:NextInQueue()
end

function Scanner:_EvaluateOpportunityRow(itemId, name, entry, stats, rec, isCommodity, auctionId, itemLink, bestAuction)
  local cfg = NS.db.settings
  local cut = NS:GetActiveAHCut()
  local dailySales = (entry and entry.dailySales and entry.dailySales > 0 and entry.dailySales)
    or (rec and rec.ds) or 0
  local realmVal = (rec and rec.rv) or stats.tier2Price
  local risk = ClassifyFloodRisk(stats.tier1Qty, stats.totalQty, dailySales, stats.tier1Price, realmVal)

  -- Determine resale target: pasted target > Pi 4 target > capped live Tier-2
  local targetUnit = 0
  if entry and entry.targetPrice and entry.targetPrice > 0 then
    targetUnit = entry.targetPrice
  elseif rec and rec.t2 and rec.t2 > 0 then
    targetUnit = rec.t2
  elseif MarketCapFromRec(rec) > 0 then
    targetUnit = MarketCapFromRec(rec)
  else
    targetUnit = stats.tier2Price
  end

  local unitPrice = isCommodity and stats.tier1Price or ((bestAuction and bestAuction.unitPrice) or stats.tier1Price)
  local buyQty = isCommodity and stats.tier1Qty or 1
  local wallCost = isCommodity and (unitPrice * buyQty) or ((bestAuction and bestAuction.buyout) or unitPrice)
  if cfg.oppMaxSpend and cfg.oppMaxSpend > 0 and wallCost > cfg.oppMaxSpend then
    if cfg.oppDealsOnly then
      return
    end
  end

  local netUnitProfit = (targetUnit * cut) - unitPrice
  local estProfit = math.floor(netUnitProfit * buyQty + 0.5)
  local roiPct = unitPrice > 0 and ((netUnitProfit / unitPrice) * 100) or 0

  if cfg.oppDealsOnly then
    local ceilingOk = true
    if entry and entry.maxBuy and entry.maxBuy > 0 then
      ceilingOk = unitPrice <= entry.maxBuy
    elseif targetUnit > 0 and cfg.oppMaxBuyPct and cfg.oppMaxBuyPct > 0 then
      ceilingOk = unitPrice <= math.floor(targetUnit * (cfg.oppMaxBuyPct / 100) + 0.5)
    end
    local riskOk = (not cfg.oppSkipHighRisk) or (risk ~= "HIGH")
    local roiOk = roiPct >= (cfg.oppMinRoiPct or 0)
    local profitOk = estProfit >= (cfg.oppMinProfit or 0)
    if not (ceilingOk and riskOk and roiOk and profitOk and buyQty >= 1) then
      return
    end
  end

  table.insert(self.results.opportunities, {
    kind = "OPPORTUNITY",
    itemId = itemId,
    auctionId = auctionId,
    itemLink = itemLink,
    name = name,
    qty = buyQty,
    unitPrice = unitPrice,
    buyout = wallCost,
    value = targetUnit * buyQty,
    targetUnit = targetUnit,
    profit = estProfit,
    roiPct = roiPct,
    dailySales = dailySales,
    risk = risk,
    isCommodity = isCommodity,
  })
  Notify()
end

function Scanner:RemoveRow(tabKey, idx)
  local list = self.results[tabKey]
  if list and list[idx] then
    table.remove(list, idx)
    Notify()
  end
  if self.scanning and self.scanMode == tabKey and self.pausedForDeal then
    self:NextInQueue()
  end
end

function Scanner:StartOwnedUndercutScan()
  if not NS.AH or not NS.AH.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local rows = NS.AH:GetOwnedAuctions()
  local seen = {}
  local ids = {}
  for _, a in ipairs(rows or {}) do
    local id = a.itemId
    if id and id > 0 and not seen[id] then
      seen[id] = true
      table.insert(ids, id)
    end
  end
  if #ids == 0 then
    NS:Print("No active auctions to scan for undercuts.")
    return false
  end
  self:_BeginQueue("post", ids, nil)
  return true
end

-- Hook AHBridge events
C_Timer.After(0, function()
  if not NS.AH then return end
  NS.AH:On("REPLICATE_WAITING", function(waited)
    Scanner:_SetProgress(true, "replicate", 0, 0, 0, string.format("Waiting for Blizzard AH dump (%.0fs)...", waited or 0))
  end)
  NS.AH:On("REPLICATE_PROGRESS", function(done, total, pct)
    Scanner:_SetProgress(true, "replicate", done, total, pct, string.format("Scanning AH: %d%% (%d / %d listings)", pct or 0, done or 0, total or 0))
  end)
  NS.AH:On("REPLICATE_READY", function(items)
    Scanner:RunVendorScan(items)
    Scanner:RunDEScan(items)
    Scanner:_SetProgress(
      false,
      "replicate",
      #items,
      #items,
      100,
      string.format("100%% — Complete (%d vendor / %d DE)", #Scanner.results.vendor, #Scanner.results.de)
    )
  end)
  NS.AH:On("BROWSE_RESULTS", function()
    Scanner:HandleBrowseResults()
  end)
  NS.AH:On("COMMODITY_RESULTS", function(itemId)
    Scanner:HandleCommodityResults(itemId)
  end)
  NS.AH:On("ITEM_RESULTS", function(itemKey)
    Scanner:HandleItemResults(itemKey)
  end)
  NS.AH:On("AH_CLOSE", function()
    Scanner:StopScan()
  end)
end)
