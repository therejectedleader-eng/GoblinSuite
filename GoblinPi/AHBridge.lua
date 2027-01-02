local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

-- Runtime compatibility bridge: WoW Forever modern C_AuctionHouse vs legacy QueryAuctionItems.
-- All purchases MUST originate from a real hardware click (Blizzard ToS compliant).
local Bridge = {}
NS.AH = Bridge

Bridge.isModern = (C_AuctionHouse ~= nil and C_AuctionHouse.SendSearchQuery ~= nil)
Bridge.isOpen = false
Bridge.replicateInProgress = false
Bridge.replicateReading = false
Bridge.lastReplicateItems = {}
Bridge.listeners = {}
Bridge.ownedAuctions = {}
Bridge.ownedPendingGold = 0
Bridge.ownedPendingCount = 0
Bridge.ownedCancelling = {}
Bridge.ownedCanceled = {}

-- Guard against Blizzard_AuctionHouseUI throwing RemoveDataProvider nil error
-- when an addon searches while the native Browse tab was never opened.
function Bridge:PrimeBrowseResultsList()
  local frame = _G.AuctionHouseFrame
  local results = frame and frame.BrowseResultsFrame
  local list = results and results.ItemList
  local box = list and list.ScrollBox
  if type(box) ~= "table" then return end
  if type(box.SetDataProvider) ~= "function" then return end
  if type(_G.CreateDataProvider) ~= "function" then return end

  local hasProvider = false
  if type(box.GetDataProvider) == "function" then
    local ok, provider = pcall(box.GetDataProvider, box)
    if not ok then return end
    hasProvider = (provider ~= nil)
  end
  if not hasProvider then
    local ok, empty = pcall(_G.CreateDataProvider)
    if ok and empty then
      pcall(box.SetDataProvider, box, empty)
    end
  end
end

function Bridge:IsQueryReady()
  if C_AuctionHouse and type(C_AuctionHouse.IsThrottledMessageSystemReady) == "function" then
    local ok, ready = pcall(C_AuctionHouse.IsThrottledMessageSystemReady)
    if ok then return ready == true end
  end
  return true
end

function Bridge:WarmItemKey(itemId)
  if not self.isModern or not C_AuctionHouse or not C_AuctionHouse.GetItemKeyInfo then
    return true
  end
  local itemKey = C_AuctionHouse.MakeItemKey(itemId)
  local ok, info = pcall(C_AuctionHouse.GetItemKeyInfo, itemKey)
  if ok and info and type(info.itemName) == "string" and info.itemName ~= "" and not info.itemName:match("^Item %d+$") then
    if NS.db then
      if type(NS.db.itemNames) ~= "table" then NS.db.itemNames = {} end
      NS.db.itemNames[itemId] = info.itemName
    end
  end
  return ok and info ~= nil
end

function Bridge:On(eventName, fn)
  if not self.listeners[eventName] then
    self.listeners[eventName] = {}
  end
  table.insert(self.listeners[eventName], fn)
end

function Bridge:Emit(eventName, ...)
  local list = self.listeners[eventName]
  if not list then return end
  for _, fn in ipairs(list) do
    fn(...)
  end
end

function Bridge:GetScanCooldownRemaining()
  local last = (NS.db and NS.db.settings and NS.db.settings.lastFullScan) or 0
  local rem = (last + 900) - time()
  return rem > 0 and rem or 0
end

function Bridge:RequestWholeHouseScan()
  if not self.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  local rem = self:GetScanCooldownRemaining()
  if rem > 0 then
    NS:Print(string.format("Whole-house scan on cooldown (%dm %02ds).", math.floor(rem / 60), rem % 60))
    return false
  end

  if self.isModern and C_AuctionHouse.ReplicateItems then
    self:PrimeBrowseResultsList()
    self:CancelReplicateRead()
    self.replicateInProgress = true
    self._replicateWaitStart = GetTime and GetTime() or time()
    self._replicateWaitEmit = 0
    self:_EnsureReplicateFrame()
    NS.db.settings.lastFullScan = time()
    C_AuctionHouse.ReplicateItems()
    self:Emit("REPLICATE_WAITING", 0)
    return true
  elseif QueryAuctionItems and CanSendAuctionQuery then
    local _, canGetAll = CanSendAuctionQuery()
    if canGetAll then
      self:CancelReplicateRead()
      self.replicateInProgress = true
      self._replicateWaitStart = GetTime and GetTime() or time()
      self._replicateWaitEmit = 0
      self:_EnsureReplicateFrame()
      NS.db.settings.lastFullScan = time()
      QueryAuctionItems("", nil, nil, 0, nil, nil, true, false, nil)
      self:Emit("REPLICATE_WAITING", 0)
      return true
    end
  end
  NS:Print("Full scan unavailable right now.")
  return false
end

function Bridge:SearchItem(itemId)
  if not self.isOpen then return false end
  self:PrimeBrowseResultsList()
  if self.isModern then
    local itemKey = C_AuctionHouse.MakeItemKey(itemId)
    local sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    C_AuctionHouse.SendSearchQuery(itemKey, sorts, false)
    return true
  elseif QueryAuctionItems then
    local name = GetItemInfo(itemId)
    if name then
      QueryAuctionItems(name, nil, nil, 0, nil, nil, false, true, nil)
      return true
    end
  end
  return false
end

function Bridge:SearchItemByName(name)
  if not self.isOpen or not name or name == "" then return false end
  self:PrimeBrowseResultsList()
  self._browseSearchActive = true
  if self.isModern and C_AuctionHouse.SendBrowseQuery then
    local query = {
      searchString = name,
      minLevel = 0,
      maxLevel = 0,
      filters = {},
      sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } },
    }
    local ok = pcall(C_AuctionHouse.SendBrowseQuery, query)
    if not ok then self._browseSearchActive = false end
    return ok
  elseif QueryAuctionItems then
    QueryAuctionItems(name, nil, nil, 0, nil, nil, false, false, nil)
    return true
  end
  self._browseSearchActive = false
  return false
end

function Bridge:SearchGearSuffix(suffixName, minLv, maxLv)
  if not self.isOpen or not suffixName or suffixName == "" then return false end
  self:PrimeBrowseResultsList()
  self._gearFlipBrowseActive = true
  if self.isModern and C_AuctionHouse.SendBrowseQuery then
    local query = {
      searchString = suffixName,
      minLevel = tonumber(minLv) or 0,
      maxLevel = tonumber(maxLv) or 0,
      filters = {},
      sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } },
    }
    local ok = pcall(C_AuctionHouse.SendBrowseQuery, query)
    if not ok then self._gearFlipBrowseActive = false end
    return ok
  elseif QueryAuctionItems then
    QueryAuctionItems(suffixName, tonumber(minLv) or nil, tonumber(maxLv) or nil, 0, nil, 2, false, false, nil)
    return true
  end
  self._gearFlipBrowseActive = false
  return false
end

function Bridge:SearchExactItemKey(itemKey, fallbackItemId)
  if not self.isOpen then return false end
  self:PrimeBrowseResultsList()
  if self.isModern and C_AuctionHouse.SendSearchQuery then
    local key = (type(itemKey) == "table" and itemKey.itemID) and itemKey or C_AuctionHouse.MakeItemKey(fallbackItemId)
    local sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    local ok = pcall(C_AuctionHouse.SendSearchQuery, key, sorts, false)
    return ok
  end
  return self:SearchItem(fallbackItemId)
end

function Bridge:GetBrowseResults()
  local rows = {}
  if self.isModern and C_AuctionHouse.GetBrowseResults then
    local ok, list = pcall(C_AuctionHouse.GetBrowseResults)
    if ok and type(list) == "table" then
      for _, r in ipairs(list) do
        local key = r.itemKey
        local itemId = key and key.itemID or 0
        if itemId and itemId > 0 then
          local name = nil
          if C_AuctionHouse.GetItemKeyInfo then
            local iok, info = pcall(C_AuctionHouse.GetItemKeyInfo, key)
            if iok and info and info.itemName then
              name = info.itemName
            end
          end
          if (not name or name == "") and GetItemInfo then
            name = GetItemInfo(itemId)
          end
          table.insert(rows, {
            itemKey = key,
            itemId = itemId,
            name = (name and name ~= "") and name or ("Item " .. tostring(itemId)),
            unitPrice = r.minPrice or 0,
            totalQuantity = r.totalQuantity or 0,
          })
        end
      end
    end
  elseif GetNumAuctionItems and GetAuctionItemInfo then
    local _, total = GetNumAuctionItems("list")
    local byId = {}
    for i = 1, (total or 0) do
      local name, _, count, _, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = GetAuctionItemInfo("list", i)
      if itemId and buyoutPrice and buyoutPrice > 0 and count and count > 0 then
        local unit = math.floor(buyoutPrice / count)
        local cur = byId[itemId]
        if not cur then
          byId[itemId] = {
            itemId = itemId,
            name = name or ("Item " .. tostring(itemId)),
            unitPrice = unit,
            totalQuantity = count,
          }
          table.insert(rows, byId[itemId])
        else
          cur.totalQuantity = cur.totalQuantity + count
          if unit < cur.unitPrice then cur.unitPrice = unit end
        end
      end
    end
  end
  return rows
end

function Bridge:GetCommodityResults(itemId)
  local rows = {}
  if not self.isModern or not C_AuctionHouse.GetNumCommoditySearchResults then
    return rows
  end
  local n = C_AuctionHouse.GetNumCommoditySearchResults(itemId) or 0
  for i = 1, n do
    local info = C_AuctionHouse.GetCommoditySearchResultInfo(itemId, i)
    if info and info.unitPrice and info.quantity and info.quantity > 0 then
      table.insert(rows, {
        itemId = itemId,
        unitPrice = info.unitPrice,
        quantity = info.quantity,
        isCommodity = true,
      })
    end
  end
  return rows
end

function Bridge:GetItemResults(itemKey)
  local rows = {}
  if not self.isModern or not C_AuctionHouse.GetNumItemSearchResults then
    return rows
  end
  local n = C_AuctionHouse.GetNumItemSearchResults(itemKey) or 0
  for i = 1, n do
    local info = C_AuctionHouse.GetItemSearchResultInfo(itemKey, i)
    if info and info.buyoutAmount and info.buyoutAmount > 0 then
      local qty = info.quantity or 1
      table.insert(rows, {
        auctionId = info.auctionID,
        itemId = itemKey.itemID,
        itemLink = info.itemLink,
        unitPrice = info.buyoutAmount,
        buyout = info.buyoutAmount,
        quantity = qty,
        isCommodity = false,
      })
    end
  end
  return rows
end

-- Must only be called directly from a user button OnClick handler!
function Bridge:BuyCommodity(itemId, qty, expectedUnitPrice, expectedTotal)
  if not self.isModern then
    NS:Print("Legacy commodity purchase not supported — click Buy in the AH window.")
    return false
  end
  if not self.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  qty = math.max(1, math.floor(tonumber(qty) or 1))
  local total = expectedTotal or (qty * expectedUnitPrice)
  if GetMoney() < total then
    NS:Print("Not enough gold for this purchase.")
    return false
  end
  C_AuctionHouse.StartCommoditiesPurchase(itemId, qty)
  self._pendingCommBuy = {
    itemId = itemId,
    qty = qty,
    unitPrice = expectedUnitPrice,
    expectedTotal = total,
  }
  return true
end

-- Must only be called directly from a user button OnClick handler!
function Bridge:BuyAuction(auctionId, buyoutAmount, itemId, itemLink, qty)
  if not self.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  if GetMoney() < buyoutAmount then
    NS:Print("Not enough gold for this purchase.")
    return false
  end
  if self.isModern and C_AuctionHouse.PlaceBid then
    C_AuctionHouse.PlaceBid(auctionId, buyoutAmount)
    if NS.Accounting then
      NS.Accounting:RecordBuy(itemId, itemLink, qty or 1, math.floor(buyoutAmount / math.max(1, qty or 1)), buyoutAmount)
    end
    return true
  end
  NS:Print("Use the default AH tab to finalize this legacy buyout.")
  return false
end

-- Estimate Classic/Forever AH deposit fee (duration: 1=12h, 2=24h, 3=48h).
function Bridge:EstimateDeposit(itemId, bag, slot, qty, duration, vendorPrice, isCommodity)
  local dur = (duration == 1 or duration == 3) and duration or 2
  local q = math.max(1, tonumber(qty) or 1)
  local itemLoc = nil
  if ItemLocation and ItemLocation.CreateFromBagAndSlot and bag ~= nil and slot ~= nil then
    local ok, loc = pcall(ItemLocation.CreateFromBagAndSlot, ItemLocation, bag, slot)
    if ok then itemLoc = loc end
  end
  if self.isModern and C_AuctionHouse and itemLoc then
    if isCommodity and C_AuctionHouse.CalculateCommodityDeposit then
      local ok, dep = pcall(C_AuctionHouse.CalculateCommodityDeposit, itemId, dur, q)
      if ok and type(dep) == "number" and dep > 0 then
        return math.floor(dep)
      end
    elseif (not isCommodity) and C_AuctionHouse.CalculateItemDeposit then
      local ok, dep = pcall(C_AuctionHouse.CalculateItemDeposit, itemLoc, dur, q)
      if ok and type(dep) == "number" and dep > 0 then
        return math.floor(dep)
      end
    end
  end
  -- Classic/Forever fallback deposit formula (2h / 8h / 24h: Faction 5%/15%/30%, Neutral 5x = 25%/75%/150%)
  local isNeutral = (NS.GetActiveFaction and NS:GetActiveFaction() == "Neutral")
  local mult
  if isNeutral then
    mult = (dur == 1 and 0.25) or (dur == 3 and 1.50) or 0.75
  else
    mult = (dur == 1 and 0.05) or (dur == 3 and 0.30) or 0.15
  end
  local vend = math.max(0, tonumber(vendorPrice) or 0)
  return math.floor(vend * q * mult + 0.5)
end

-- Strictly hardware-click posting (must only be called directly from a button OnClick handler!).
function Bridge:PostBagItem(bag, slot, qty, unitOrBuyoutPrice, duration, isCommodity)
  if not self.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  if not self.isModern then
    NS:Print("Legacy posting not supported — switch to WoW UI to post.")
    return false
  end
  local dur = (duration == 1 or duration == 3) and duration or 2
  local q = math.max(1, math.floor(tonumber(qty) or 1))
  local price = math.max(1, math.floor(tonumber(unitOrBuyoutPrice) or 0))
  if not ItemLocation or not ItemLocation.CreateFromBagAndSlot then
    NS:Print("ItemLocation API unavailable.")
    return false
  end
  local okLoc, itemLoc = pcall(ItemLocation.CreateFromBagAndSlot, ItemLocation, bag, slot)
  if not okLoc or not itemLoc then
    NS:Print("Could not locate that bag slot.")
    return false
  end
  if isCommodity and C_AuctionHouse.PostCommodity then
    local ok, err = pcall(C_AuctionHouse.PostCommodity, itemLoc, dur, q, price)
    if not ok then
      NS:Print("Post failed: " .. tostring(err))
      return false
    end
    return true
  elseif (not isCommodity) and C_AuctionHouse.PostItem then
    local ok, err = pcall(C_AuctionHouse.PostItem, itemLoc, dur, q, nil, price)
    if not ok then
      NS:Print("Post failed: " .. tostring(err))
      return false
    end
    return true
  end
  NS:Print("Auction House posting API unavailable.")
  return false
end

local REPLICATE_CHUNK_SIZE = 1500

function Bridge:_EnsureReplicateFrame()
  if not self._repFrame then
    self._repFrame = CreateFrame("Frame")
  end
  self._repFrame:SetScript("OnUpdate", function(_, elapsed)
    local now = GetTime and GetTime() or time()
    if Bridge.replicateInProgress and not Bridge.replicateReading then
      Bridge._replicateWaitEmit = (Bridge._replicateWaitEmit or 0) + elapsed
      if Bridge._replicateWaitEmit >= 0.25 then
        Bridge._replicateWaitEmit = 0
        local waited = math.max(0, now - (Bridge._replicateWaitStart or now))
        Bridge:Emit("REPLICATE_WAITING", waited)
      end
      return
    end
    if not Bridge.replicateReading then
      Bridge._repFrame:SetScript("OnUpdate", nil)
      return
    end
    Bridge:_StepChunkedReplicateRead()
  end)
end

function Bridge:CancelReplicateRead()
  self.replicateInProgress = false
  self.replicateReading = false
  self._repState = nil
  if self._repFrame then
    self._repFrame:SetScript("OnUpdate", nil)
  end
end

function Bridge:StartChunkedReplicateRead()
  local modern = self.isModern and C_AuctionHouse and C_AuctionHouse.GetNumReplicateItems ~= nil
  local total = 0
  if modern then
    total = C_AuctionHouse.GetNumReplicateItems() or 0
  elseif GetNumAuctionItems then
    local _, t = GetNumAuctionItems("list")
    total = t or 0
  end

  self.replicateReading = true
  self.replicateInProgress = false
  self._repState = {
    modern = modern,
    total = total,
    idx = modern and 0 or 1,
    endIdx = modern and (total - 1) or total,
    done = 0,
    results = {},
  }
  self:_EnsureReplicateFrame()
  if total <= 0 then
    self:_FinishChunkedReplicateRead()
  else
    self:Emit("REPLICATE_PROGRESS", 0, total, 0)
  end
end

function Bridge:_StepChunkedReplicateRead()
  local st = self._repState
  if not st then
    self:CancelReplicateRead()
    return
  end

  local countThisFrame = 0
  local results = st.results
  if st.modern then
    while st.idx <= st.endIdx and countThisFrame < REPLICATE_CHUNK_SIZE do
      local i = st.idx
      local name, _, count, quality, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = C_AuctionHouse.GetReplicateItemInfo(i)
      local link = C_AuctionHouse.GetReplicateItemLink and C_AuctionHouse.GetReplicateItemLink(i) or nil
      if itemId and buyoutPrice and buyoutPrice > 0 and count and count > 0 then
        results[#results + 1] = {
          index = i,
          itemId = itemId,
          name = name or ("Item " .. itemId),
          itemLink = link,
          quality = quality or 1,
          quantity = count,
          buyout = buyoutPrice,
          unitPrice = math.floor(buyoutPrice / count),
        }
      end
      st.idx = i + 1
      st.done = st.done + 1
      countThisFrame = countThisFrame + 1
    end
  else
    while st.idx <= st.endIdx and countThisFrame < REPLICATE_CHUNK_SIZE do
      local i = st.idx
      local name, _, count, quality, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = GetAuctionItemInfo("list", i)
      local link = GetAuctionItemLink and GetAuctionItemLink("list", i) or nil
      if itemId and buyoutPrice and buyoutPrice > 0 and count and count > 0 then
        results[#results + 1] = {
          index = i,
          itemId = itemId,
          name = name or ("Item " .. itemId),
          itemLink = link,
          quality = quality or 1,
          quantity = count,
          buyout = buyoutPrice,
          unitPrice = math.floor(buyoutPrice / count),
        }
      end
      st.idx = i + 1
      st.done = st.done + 1
      countThisFrame = countThisFrame + 1
    end
  end

  local pct = math.floor((st.done / math.max(1, st.total)) * 100)
  self:Emit("REPLICATE_PROGRESS", st.done, st.total, pct)

  if st.idx > st.endIdx then
    self:_FinishChunkedReplicateRead()
  end
end

function Bridge:_FinishChunkedReplicateRead()
  local st = self._repState
  local results = (st and st.results) or {}
  self.replicateReading = false
  self.replicateInProgress = false
  self._repState = nil
  if self._repFrame then
    self._repFrame:SetScript("OnUpdate", nil)
  end
  self.lastReplicateItems = results
  self:Emit("REPLICATE_PROGRESS", st and st.total or #results, st and st.total or #results, 100)
  self:Emit("REPLICATE_READY", results)
end

function Bridge:CollectReplicateResults()
  local results = {}
  if self.isModern and C_AuctionHouse.GetNumReplicateItems then
    local n = C_AuctionHouse.GetNumReplicateItems() or 0
    for i = 0, n - 1 do
      local name, _, count, quality, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = C_AuctionHouse.GetReplicateItemInfo(i)
      local link = C_AuctionHouse.GetReplicateItemLink and C_AuctionHouse.GetReplicateItemLink(i) or nil
      if itemId and buyoutPrice and buyoutPrice > 0 and count and count > 0 then
        table.insert(results, {
          index = i,
          itemId = itemId,
          name = name or ("Item " .. itemId),
          itemLink = link,
          quality = quality or 1,
          quantity = count,
          buyout = buyoutPrice,
          unitPrice = math.floor(buyoutPrice / count),
        })
      end
    end
  elseif GetNumAuctionItems then
    local _, total = GetNumAuctionItems("list")
    for i = 1, (total or 0) do
      local name, _, count, quality, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = GetAuctionItemInfo("list", i)
      local link = GetAuctionItemLink and GetAuctionItemLink("list", i) or nil
      if itemId and buyoutPrice and buyoutPrice > 0 and count and count > 0 then
        table.insert(results, {
          index = i,
          itemId = itemId,
          name = name or ("Item " .. itemId),
          itemLink = link,
          quality = quality or 1,
          quantity = count,
          buyout = buyoutPrice,
          unitPrice = math.floor(buyoutPrice / count),
        })
      end
    end
  end
  self.lastReplicateItems = results
  return results
end

-- ---------- Owned Auctions (View & Cancel) ----------
function Bridge:QueryOwnedAuctions()
  if not self.isOpen then return false end
  if self.isModern and C_AuctionHouse and C_AuctionHouse.QueryOwnedAuctions then
    local ok = pcall(C_AuctionHouse.QueryOwnedAuctions, { { sortOrder = 1, reverseSort = false } })
    if not ok then
      ok = pcall(C_AuctionHouse.QueryOwnedAuctions, {})
    end
    return ok
  elseif _G.GetOwnerAuctionItems then
    local ok = pcall(_G.GetOwnerAuctionItems)
    return ok
  end
  return false
end

function Bridge:GetOwnedAuctions()
  local rows = {}
  local totalOnSale = 0
  local pendingGold = 0
  local pendingCount = 0

  if self.isModern and C_AuctionHouse and C_AuctionHouse.GetNumOwnedAuctions and C_AuctionHouse.GetOwnedAuctionInfo then
    local okN, n = pcall(C_AuctionHouse.GetNumOwnedAuctions)
    n = (okN and type(n) == "number") and n or 0
    for i = 1, n do
      local okI, info = pcall(C_AuctionHouse.GetOwnedAuctionInfo, i)
      if okI and info then
        local aId = info.auctionID
        local itemId = (info.itemKey and info.itemKey.itemID) or 0
        -- Skip WoW Token (122284) and auctions confirmed canceled
        if itemId ~= 122284 and not (aId and self.ownedCanceled[aId]) then
          local status = tonumber(info.status) or 0
          local qty = math.max(1, tonumber(info.quantity) or 1)
          local buyout = tonumber(info.buyoutAmount) or 0
          local bid = tonumber(info.bidAmount) or 0
          local unitPrice = buyout > 0 and buyout or bid
          if status == 1 then
            pendingCount = pendingCount + 1
            pendingGold = pendingGold + (unitPrice * qty)
          elseif status == 0 then
            totalOnSale = totalOnSale + (unitPrice * qty)
            local name = nil
            if info.itemKey and C_AuctionHouse.GetItemKeyInfo then
              local kOk, kInfo = pcall(C_AuctionHouse.GetItemKeyInfo, info.itemKey)
              if kOk and kInfo and type(kInfo.itemName) == "string" and kInfo.itemName ~= "" then
                name = kInfo.itemName
              end
            end
            if (not name or name == "") and type(info.itemLink) == "string" then
              name = info.itemLink:match("|h%[(.-)%]|h")
            end
            if NS.ResolveItemName then
              name = NS:ResolveItemName(itemId, name)
            else
              name = (name and name ~= "") and name or ("Item " .. tostring(itemId))
            end

            local canCancel = true
            if C_AuctionHouse.CanCancelAuction and aId then
              local cOk, cVal = pcall(C_AuctionHouse.CanCancelAuction, aId)
              if cOk then canCancel = (cVal ~= false) end
            end
            if info.bidder ~= nil then
              -- Allow Blizzard API to report if cancelable (fee applies if bids)
            end

            table.insert(rows, {
              auctionId = aId,
              index = i,
              itemId = itemId,
              itemKey = info.itemKey,
              itemLink = info.itemLink or name,
              name = name,
              quantity = qty,
              buyout = buyout,
              bid = bid,
              unitPrice = unitPrice,
              hasBid = (info.bidder ~= nil),
              bidder = info.bidder,
              timeLeftSeconds = tonumber(info.timeLeftSeconds),
              timeLeft = tonumber(info.timeLeft),
              canCancel = canCancel,
              cancelling = (aId ~= nil and self.ownedCancelling[aId] == true),
            })
          end
        end
      end
    end
  elseif _G.GetNumAuctionItems and _G.GetAuctionItemInfo then
    local okN, count = pcall(_G.GetNumAuctionItems, "owner")
    count = (okN and type(count) == "number") and count or 0
    for i = 1, count do
      local okI, name, _, qty, _, _, _, _, _, minBid, _, buyoutPrice, bidAmount, _, _, bidder, saleStatus, itemId = pcall(_G.GetAuctionItemInfo, "owner", i)
      if okI and name then
        qty = math.max(1, tonumber(qty) or 1)
        buyoutPrice = tonumber(buyoutPrice) or 0
        minBid = tonumber(minBid) or 0
        local price = buyoutPrice > 0 and buyoutPrice or minBid
        if saleStatus == 1 then
          pendingCount = pendingCount + 1
          pendingGold = pendingGold + price
        else
          totalOnSale = totalOnSale + price
          local link = _G.GetAuctionItemLink and _G.GetAuctionItemLink("owner", i) or name
          local unit = math.floor(price / qty)
          table.insert(rows, {
            auctionId = i,
            index = i,
            itemId = tonumber(itemId) or 0,
            itemLink = link,
            name = (NS.ResolveItemName and NS:ResolveItemName(itemId, name)) or name,
            quantity = qty,
            buyout = buyoutPrice,
            bid = tonumber(bidAmount) or minBid,
            unitPrice = unit,
            hasBid = (bidder ~= nil and bidder ~= ""),
            bidder = bidder,
            timeLeft = _G.GetAuctionItemTimeLeft and _G.GetAuctionItemTimeLeft("owner", i) or nil,
            canCancel = true,
            cancelling = (self.ownedCancelling[i] == true),
          })
        end
      end
    end
  end

  self.ownedAuctions = rows
  self.ownedPendingGold = pendingGold
  self.ownedPendingCount = pendingCount
  return rows, totalOnSale, pendingGold, pendingCount
end

-- Must only be called directly from a user button OnClick handler!
function Bridge:CancelOwnedAuction(auctionId, legacyIndex)
  if not self.isOpen then
    NS:Print("Open the Auction House first.")
    return false
  end
  if self.isModern and C_AuctionHouse and C_AuctionHouse.CancelAuction then
    if not auctionId then return false end
    if C_AuctionHouse.CanCancelAuction then
      local cOk, can = pcall(C_AuctionHouse.CanCancelAuction, auctionId)
      if cOk and can == false then
        NS:Print("Cannot cancel this auction (already sold or uncancelable).")
        return false
      end
    end
    self.ownedCancelling[auctionId] = true
    local ok, err = pcall(C_AuctionHouse.CancelAuction, auctionId)
    if not ok then
      self.ownedCancelling[auctionId] = nil
      NS:Print("Cancel failed: " .. tostring(err))
      return false
    end
    self:Emit("OWNED_UPDATED")
    return true
  elseif _G.CancelAuction and legacyIndex then
    self.ownedCancelling[legacyIndex] = true
    local ok, err = pcall(_G.CancelAuction, legacyIndex)
    if not ok then
      self.ownedCancelling[legacyIndex] = nil
      NS:Print("Cancel failed: " .. tostring(err))
      return false
    end
    self:Emit("OWNED_UPDATED")
    return true
  end
  NS:Print("Auction cancellation API unavailable.")
  return false
end

function NS:InitAHBridge()
  local f = CreateFrame("Frame")
  pcall(f.RegisterEvent, f, "AUCTION_HOUSE_SHOW")
  pcall(f.RegisterEvent, f, "AUCTION_HOUSE_CLOSED")
  local hasInteraction = (_G.Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.Auctioneer ~= nil)
  if hasInteraction then
    pcall(f.RegisterEvent, f, "PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
    pcall(f.RegisterEvent, f, "PLAYER_INTERACTION_MANAGER_FRAME_HIDE")
  end
  if Bridge.isModern then
    pcall(f.RegisterEvent, f, "REPLICATE_ITEM_LIST_UPDATE")
    pcall(f.RegisterEvent, f, "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
    pcall(f.RegisterEvent, f, "COMMODITY_SEARCH_RESULTS_UPDATED")
    pcall(f.RegisterEvent, f, "ITEM_SEARCH_RESULTS_UPDATED")
    pcall(f.RegisterEvent, f, "COMMODITY_PRICE_UPDATED")
    pcall(f.RegisterEvent, f, "COMMODITY_PURCHASE_SUCCEEDED")
    pcall(f.RegisterEvent, f, "OWNED_AUCTIONS_UPDATED")
    pcall(f.RegisterEvent, f, "AUCTION_CANCELED")
  else
    pcall(f.RegisterEvent, f, "AUCTION_ITEM_LIST_UPDATE")
    pcall(f.RegisterEvent, f, "AUCTION_OWNED_LIST_UPDATE")
  end

  local function OnAHOpened()
    Bridge.isOpen = true
    Bridge.ownedCancelling = {}
    Bridge.ownedCanceled = {}
    if C_Timer and C_Timer.After then
      C_Timer.After(0.25, function()
        if Bridge.isOpen then Bridge:QueryOwnedAuctions() end
      end)
    end
    Bridge:Emit("AH_OPEN")
  end

  local function OnAHClosed()
    Bridge.isOpen = false
    Bridge:CancelReplicateRead()
    Bridge:Emit("AH_CLOSE")
  end

  f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "AUCTION_HOUSE_SHOW" then
      OnAHOpened()
    elseif event == "AUCTION_HOUSE_CLOSED" then
      OnAHClosed()
    elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" then
      if hasInteraction and arg1 == Enum.PlayerInteractionType.Auctioneer then
        OnAHOpened()
      end
    elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
      if hasInteraction and arg1 == Enum.PlayerInteractionType.Auctioneer then
        OnAHClosed()
      end
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" or event == "AUCTION_ITEM_LIST_UPDATE" then
      if Bridge.replicateInProgress then
        Bridge:StartChunkedReplicateRead()
      elseif Bridge._gearFlipBrowseActive and event == "AUCTION_ITEM_LIST_UPDATE" then
        Bridge._gearFlipBrowseActive = false
        Bridge:Emit("GEAR_BROWSE_RESULTS")
      elseif Bridge._browseSearchActive and event == "AUCTION_ITEM_LIST_UPDATE" then
        Bridge._browseSearchActive = false
        Bridge:Emit("BROWSE_RESULTS")
      end
    elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
      if Bridge._gearFlipBrowseActive then
        Bridge._gearFlipBrowseActive = false
        Bridge:Emit("GEAR_BROWSE_RESULTS")
      else
        Bridge._browseSearchActive = false
        Bridge:Emit("BROWSE_RESULTS")
      end
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
      Bridge:Emit("COMMODITY_RESULTS", arg1)
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
      Bridge:Emit("ITEM_RESULTS", arg1)
    elseif event == "COMMODITY_PRICE_UPDATED" then
      -- Only confirm purchase when the live unit price matches or beats expected max price
      local pending = Bridge._pendingCommBuy
      if pending and arg1 and arg1 <= pending.unitPrice then
        pending.actualUnitPrice = arg1
        pending.actualTotal = (type(arg2) == "number" and arg2 > 0) and arg2 or (pending.expectedTotal or (pending.qty * arg1))
        C_AuctionHouse.ConfirmCommoditiesPurchase(pending.itemId, pending.qty)
      elseif pending then
        NS:Print("Price moved up — purchase cancelled for safety.")
        C_AuctionHouse.CancelCommoditiesPurchase()
        Bridge._pendingCommBuy = nil
      end
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
      local pending = Bridge._pendingCommBuy
      if pending and NS.Accounting then
        local name = GetItemInfo(pending.itemId) or ("Item " .. pending.itemId)
        local paidTotal = pending.actualTotal or (pending.qty * pending.unitPrice)
        local paidUnit = math.floor(paidTotal / math.max(1, pending.qty) + 0.5)
        NS.Accounting:RecordBuy(pending.itemId, name, pending.qty, paidUnit, paidTotal)
      end
      Bridge._pendingCommBuy = nil
      Bridge:Emit("PURCHASE_OK")
    elseif event == "OWNED_AUCTIONS_UPDATED" or event == "AUCTION_OWNED_LIST_UPDATE" then
      Bridge:GetOwnedAuctions()
      Bridge:Emit("OWNED_UPDATED")
    elseif event == "AUCTION_CANCELED" then
      if arg1 then
        Bridge.ownedCancelling[arg1] = nil
        Bridge.ownedCanceled[arg1] = true
      end
      Bridge:GetOwnedAuctions()
      Bridge:Emit("OWNED_UPDATED")
    end
  end)

  -- Handle /reload while already standing at the auctioneer
  if C_Timer and C_Timer.After then
    C_Timer.After(1.0, function()
      local ah = (_G.AuctionHouseFrame and _G.AuctionHouseFrame.IsShown and _G.AuctionHouseFrame:IsShown())
        or (_G.AuctionFrame and _G.AuctionFrame.IsShown and _G.AuctionFrame:IsShown())
      if ah then
        OnAHOpened()
      end
    end)
  end
end
