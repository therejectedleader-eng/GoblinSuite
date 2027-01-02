local ADDON_NAME, NS = ...
_G.GoblinPi = NS

NS.version = "1.4.1"
NS.AH_CUT = 0.95
NS.NEUTRAL_AH_CUT = 0.85
NS.RISK_NAMES = { [0] = "LOW", [1] = "MEDIUM", [2] = "HIGH" }

NS.GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
NS.GetItemIconByID = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon
local GetItemInfo = NS.GetItemInfo

local DEFAULTS = {
  settings = {
    tooltips = true,
    inventoryTooltips = true,
    showButtonOnAH = true,
    autoOpenWithAH = true,
    autoOpenMailbox = true,
    browseCompare = "realm",   -- "realm" or "sold"
    lastFullScan = 0,
    activeFaction = nil,       -- auto-detected from UnitFactionGroup("player"); toggle to Neutral in Booty Bay/Gadgetzan/Everlook
    -- Commodity Sniper defaults (anti-flood for 50-300g bankrolls)
    commGroup = "Raid_Consumes",
    commFastFirst = true,
    commSkipHighRisk = true,
    commBuyCeilingPct = 70,
    commMinGapPct = 20,
    commMinRoiPct = 25,
    commMinDailySales = 5,
    commMinProfit = 5000,      -- 50s
    commMaxSpend = 200000,     -- 20g
    commMaxQtyMode = "units",  -- "units" or "pct_sales"
    commMaxQty = 25,
    commPauseOnDeal = false,
    -- Opportunity List Scanner (Flipping Pal / GoblinPi Web / TSM / Custom paste)
    oppMaxBuyPct = 80,
    oppMaxSpend = 500000,      -- 50g
    oppMinRoiPct = 15,
    oppMinProfit = 5000,       -- 50s
    oppSkipHighRisk = true,
    oppDealsOnly = true,
    -- Vendor Sniper
    vendorMinProfit = 1000,    -- 10s
    vendorMinRoiPct = 0,
    vendorMaxSpend = 0,
    vendorKeepGold = 100000,   -- 10g
    -- Disenchant Scan
    deMinProfit = 2500,        -- 25s
    deMinReturnPct = 25,
    deMinChancePct = 75,
    deMaxPrice = 100000,       -- 10g
    -- Watchlist Sniper
    watchGroup = "BoEs_And_Recipes",
    watchBuyPct = 60,
    -- Gear Flipper (Classic + WoW Forever BoE Suffix Flipper)
    gearMaxBuy = 50000,        -- 5g max spend per item default
    gearMaxPct = 45,           -- <= 45% of estimated suffix resale target
    -- Post / Sell tab defaults
    postDuration = 2,          -- 1=12h, 2=24h, 3=48h
    postUndercutMode = "1c",   -- "1c", "1s", "5%"
    postFilter = "ALL",        -- "ALL", "POST AH", "DE", "VENDOR"
    postAutoGroup = true,
  },
  groups = {},
  watchlist = {},
  opportunityList = {},
  opportunityListSource = "",
  recentSearches = {},
  itemNames = {},
  accounting = {},
  localPrices = {},
  inventory = {},
  mailRules = {},
  mailAlts = {},
  mailRecent = {},
  mailPinned = {},
  mailUI = {
    point = "CENTER",
    x = 0,
    y = 0,
  },
  ui = {
    point = "CENTER",
    x = 0,
    y = 0,
    activeTab = "browse",
  },
}

local function CopyDefaults(src, dst)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then
        dst[k] = {}
      end
      CopyDefaults(v, dst[k])
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

function NS:InitDB()
  if type(GoblinPiDB) ~= "table" then
    GoblinPiDB = {}
  end
  CopyDefaults(DEFAULTS, GoblinPiDB)
  self.db = GoblinPiDB
  if not self.db.settings.activeFaction then
    local playerFac = UnitFactionGroup and UnitFactionGroup("player")
    if playerFac == "Alliance" then
      self.db.settings.activeFaction = "Alliance"
    else
      self.db.settings.activeFaction = "Horde"
    end
  end
  if self.SeedDefaultGroups then
    self:SeedDefaultGroups()
  end
  -- Record this character for Mailbox "Your Characters" contact list
  local pName, pRealm = nil, nil
  if UnitFullName then
    pName, pRealm = UnitFullName("player")
  end
  if not pName and UnitName then
    pName = UnitName("player")
  end
  if pName and pName ~= "" then
    local fullKey = pName
    local displayName = pName
    if pRealm and pRealm ~= "" then
      fullKey = pName .. "-" .. pRealm
      displayName = pName .. " " .. pRealm
    end
    local className, classFile = nil, nil
    if UnitClass then
      className, classFile = UnitClass("player")
    end
    self.db.mailAlts[fullKey] = {
      name = fullKey,
      displayName = displayName,
      shortName = pName,
      class = classFile or "WARRIOR",
      className = className or "Adventurer",
      level = (UnitLevel and UnitLevel("player")) or 1,
      faction = (UnitFactionGroup and UnitFactionGroup("player")) or "Horde",
      seenAt = time(),
    }
  end
end

function NS:FindItemIDByName(itemName)
  if type(itemName) ~= "string" then return 0 end
  local target = itemName:gsub("^%s+", ""):gsub("%s+$", "")
  if target == "" then return 0 end
  if GetItemInfo then
    local _, link = GetItemInfo(target)
    if link then
      local id = self:GetItemIDFromLink(link)
      if id and id > 0 then return id end
    end
  end
  local targetL = target:lower()
  if self.db and self.db.itemNames then
    for id, nm in pairs(self.db.itemNames) do
      if type(nm) == "string" and nm:lower() == targetL then
        return tonumber(id) or 0
      end
    end
  end
  local pd = GoblinPi_PriceData
  if pd then
    if pd.watchlist then
      for id, w in pairs(pd.watchlist) do
        if type(w.name) == "string" and w.name:lower() == targetL then
          return tonumber(id) or 0
        end
      end
    end
    if pd.crossFaction then
      for _, a in ipairs(pd.crossFaction) do
        if type(a.name) == "string" and a.name:lower() == targetL and a.id then
          return tonumber(a.id) or 0
        end
      end
    end
    if pd.opportunities then
      for _, o in ipairs(pd.opportunities) do
        if type(o.name) == "string" and o.name:lower() == targetL and o.id then
          return tonumber(o.id) or 0
        end
      end
    end
    if pd.factions then
      for _, ft in pairs(pd.factions) do
        if ft.opportunities then
          for _, o in ipairs(ft.opportunities) do
            if type(o.name) == "string" and o.name:lower() == targetL and o.id then
              return tonumber(o.id) or 0
            end
          end
        end
        if ft.recipes then
          for _, r in pairs(ft.recipes) do
            if type(r.name) == "string" and r.name:lower() == targetL and r.out then
              return tonumber(r.out) or 0
            end
          end
        end
      end
    end
  end
  return 0
end

function NS:GetActiveFaction()
  local f = self.db and self.db.settings and self.db.settings.activeFaction
  if f == "Alliance" or f == "Neutral" or f == "Horde" then
    return f
  end
  return "Horde"
end

function NS:SetActiveFaction(faction)
  if faction ~= "Horde" and faction ~= "Alliance" and faction ~= "Neutral" then return end
  if self.db and self.db.settings then
    self.db.settings.activeFaction = faction
  end
  self:Print("Switched AH view to |cffffd100" .. faction .. "|r.")
end

function NS:GetActiveAHCut(faction)
  local fac = faction or self:GetActiveFaction()
  if fac == "Neutral" then
    return self.NEUTRAL_AH_CUT or 0.85
  end
  return self.AH_CUT or 0.95
end

function NS:GetFactionTable(faction)
  local fac = faction or self:GetActiveFaction()
  if GoblinPi_PriceData and GoblinPi_PriceData.factions and GoblinPi_PriceData.factions[fac] then
    return GoblinPi_PriceData.factions[fac]
  end
  return nil
end

function NS:Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[GoblinPi]|r " .. tostring(msg))
end

function NS:FormatMoney(copper)
  if copper == nil then return "-" end
  local v = math.floor(math.abs(copper) + 0.5)
  local neg = copper < 0 and "-" or ""
  local g = math.floor(v / 10000)
  local s = math.floor((v % 10000) / 100)
  local c = v % 100
  if g > 0 then
    return string.format("%s|cffffd100%dg|r |cffc7c7cf%02ds|r |cffeda55f%02dc|r", neg, g, s, c)
  elseif s > 0 then
    return string.format("%s|cffc7c7cf%ds|r |cffeda55f%02dc|r", neg, s, c)
  end
  return string.format("%s|cffeda55f%dc|r", neg, c)
end

function NS:FormatMoneyPlain(copper)
  if copper == nil then return "-" end
  local v = math.floor(math.abs(copper) + 0.5)
  local neg = copper < 0 and "-" or ""
  local g = math.floor(v / 10000)
  local s = math.floor((v % 10000) / 100)
  local c = v % 100
  if g > 0 then
    return string.format("%s%dg %02ds %02dc", neg, g, s, c)
  elseif s > 0 then
    return string.format("%s%ds %02dc", neg, s, c)
  end
  return string.format("%s%dc", neg, c)
end

function NS:ParseMoney(str)
  if type(str) == "number" then return math.floor(str) end
  if type(str) ~= "string" then return 0 end
  local s = str:lower():gsub("%s+", "")
  if s == "" then return 0 end
  if s:match("^%d+%.?%d*$") then
    -- Plain number treated as gold
    return math.floor(tonumber(s) * 10000 + 0.5)
  end
  local g = tonumber(s:match("(%d+%.?%d*)g")) or 0
  local si = tonumber(s:match("(%d+)s")) or 0
  local c = tonumber(s:match("(%d+)c")) or 0
  return math.floor(g * 10000 + si * 100 + c + 0.5)
end

function NS:GetItemIDFromLink(itemLink)
  if not itemLink then return nil end
  local id = string.match(itemLink, "item:(%d+)")
  return id and tonumber(id) or nil
end

function NS:GetPriceRecord(itemId, faction)
  if not itemId then return nil end
  local fac = faction or self:GetActiveFaction()
  local ft = self:GetFactionTable(fac)
  if ft and ft.items and ft.items[itemId] then
    return ft.items[itemId]
  end
  if not faction then
    if GoblinPi_PriceData and GoblinPi_PriceData.items and GoblinPi_PriceData.items[itemId] then
      return GoblinPi_PriceData.items[itemId]
    end
    if self.db and self.db.localPrices and self.db.localPrices[itemId] then
      return self.db.localPrices[itemId]
    end
  end
  return nil
end

function NS:GetSafePrice(itemId, faction)
  local fac = faction or self:GetActiveFaction()
  local rec = self:GetPriceRecord(itemId, fac)
  local best = nil
  if rec then
    local candidates = { rec.mb, rec.sv, rec.rv }
    for _, v in ipairs(candidates) do
      if v and v > 0 and (best == nil or v < best) then
        best = v
      end
    end
  end
  if best == nil then
    local ft = self:GetFactionTable(fac)
    if ft and ft.deMats and ft.deMats[itemId] then
      best = ft.deMats[itemId]
    elseif GoblinPi_PriceData and GoblinPi_PriceData.deMats and GoblinPi_PriceData.deMats[itemId] then
      best = GoblinPi_PriceData.deMats[itemId]
    end
  end
  return best or 0
end

function NS:GetMarketPrice(itemId, faction)
  local id = tonumber(itemId)
  if not id or id <= 0 then return 0 end
  local fac = faction or self:GetActiveFaction()
  local rec = self:GetPriceRecord(id, fac)
  if rec then
    if rec.sv and rec.sv > 0 then return rec.sv end
    if rec.mb and rec.mb > 0 then return rec.mb end
    if rec.rv and rec.rv > 0 then return rec.rv end
  end
  return self:GetSafePrice(id, fac)
end

function NS:GetDEValue(itemIdOrLink)
  if not itemIdOrLink then return 0 end
  local info = self.GetDisenchantInfo and self:GetDisenchantInfo(itemIdOrLink, 0)
  return (info and info.expectedCopper) or 0
end

function NS:GetItemName(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 then return nil end
  if GetItemInfo then
    local ok, n = pcall(GetItemInfo, id)
    if ok and type(n) == "string" and n ~= "" then
      if self.db and type(self.db.itemNames) == "table" then
        self.db.itemNames[id] = n
      end
      return n
    end
  end
  if self.db and type(self.db.itemNames) == "table" then
    local cached = self.db.itemNames[id]
    if type(cached) == "string" and cached ~= "" then
      return cached
    end
  end
  local pd = GoblinPi_PriceData
  if pd then
    if pd.watchlist and pd.watchlist[id] and type(pd.watchlist[id].name) == "string" then
      return pd.watchlist[id].name
    end
    if pd.factions then
      for _, ft in pairs(pd.factions) do
        if ft.opportunities then
          for _, o in ipairs(ft.opportunities) do
            if tonumber(o.id) == id and type(o.name) == "string" then return o.name end
          end
        end
        if ft.recipes then
          for _, r in pairs(ft.recipes) do
            if tonumber(r.out) == id and type(r.name) == "string" then return r.name end
          end
        end
      end
    end
  end
  if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
    pcall(C_Item.RequestLoadItemDataByID, id)
  end
  return nil
end

function NS:GetSyncAgeText()
  local meta = GoblinPi_PriceData and GoblinPi_PriceData.meta
  if not meta or not meta.exportedAt or meta.exportedAt == 0 then
    return "Not synced"
  end
  local age = math.max(0, time() - meta.exportedAt)
  if age < 60 then
    return "Synced just now"
  elseif age < 3600 then
    return string.format("Synced %dm ago", math.floor(age / 60))
  elseif age < 86400 then
    return string.format("Synced %dh ago", math.floor(age / 3600))
  end
  return string.format("Synced %dd ago", math.floor(age / 86400))
end

function NS:GetWatchlistEntry(itemId, faction)
  local fac = faction or self:GetActiveFaction()
  local entry = nil
  if self.db and self.db.watchlist and self.db.watchlist[itemId] then
    entry = self.db.watchlist[itemId]
  elseif GoblinPi_PriceData and GoblinPi_PriceData.watchlist and GoblinPi_PriceData.watchlist[itemId] then
    entry = GoblinPi_PriceData.watchlist[itemId]
  end
  if not entry then return nil end
  local wf = entry.faction or "ALL"
  if wf ~= "ALL" and wf ~= fac then
    return nil
  end
  return entry
end

function NS:ImportTSMGroup(text)
  if not text or text == "" then
    return nil, 0, "Empty import string"
  end
  local groupName = "Imported"
  local ids = {}
  local seen = {}
  for token in string.gmatch(text, "[^,]+") do
    local t = token:gsub("^%s+", ""):gsub("%s+$", "")
    local gmatchName = t:match("^[Gg][Rr][Oo][Uu][Pp]:(.+)$")
    if gmatchName then
      groupName = gmatchName:gsub("^%s+", ""):gsub("%s+$", "")
    else
      local idStr = t:match("^[Ii]:(%d+)") or t:match("^(%d+)$")
      if idStr then
        local id = tonumber(idStr)
        if id and id > 0 and not seen[id] then
          seen[id] = true
          table.insert(ids, id)
        end
      end
    end
  end
  if #ids == 0 then
    return nil, 0, "No item IDs found"
  end
  if not self.db.groups[groupName] then
    self.db.groups[groupName] = {}
  end
  local existing = {}
  for _, v in ipairs(self.db.groups[groupName]) do
    existing[v] = true
  end
  local added = 0
  for _, id in ipairs(ids) do
    if not existing[id] then
      table.insert(self.db.groups[groupName], id)
      existing[id] = true
      added = added + 1
    end
  end
  return groupName, added, nil
end

local function TrimStr(s)
  return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function SplitDelimitedLine(line, delim)
  local fields = {}
  local i = 1
  local len = #line
  while i <= len do
    local c = line:sub(i, i)
    if c == '"' and delim ~= "\t" then
      local j = i + 1
      local buf = {}
      while j <= len do
        local ch = line:sub(j, j)
        if ch == '"' then
          if line:sub(j + 1, j + 1) == '"' then
            buf[#buf + 1] = '"'
            j = j + 2
          else
            j = j + 1
            break
          end
        else
          buf[#buf + 1] = ch
          j = j + 1
        end
      end
      fields[#fields + 1] = TrimStr(table.concat(buf))
      if line:sub(j, j) == delim then
        i = j + 1
      else
        i = j
      end
      if i > len and line:sub(len, len) == delim then
        fields[#fields + 1] = ""
      end
    else
      local nextPos = line:find(delim, i, true)
      if nextPos then
        fields[#fields + 1] = TrimStr(line:sub(i, nextPos - 1))
        i = nextPos + 1
        if i > len then
          fields[#fields + 1] = ""
        end
      else
        fields[#fields + 1] = TrimStr(line:sub(i))
        break
      end
    end
  end
  return fields
end

local function ParseDisplayMoney(str)
  local s = TrimStr(str):lower():gsub(",", "")
  if s == "" or s == "-" or s == "0" or s == "0g" then return 0 end
  if s:match("^<%s*1g$") then return 5000 end
  return NS:ParseMoney(s)
end

local function BuildKnownNameIndex()
  local map = {}
  local function add(id, name)
    if id and id > 0 and type(name) == "string" and name ~= "" and not name:match("^Item %d+$") then
      local key = name:lower()
      if not map[key] then map[key] = id end
    end
  end
  local pd = GoblinPi_PriceData
  if pd then
    if pd.factions then
      for _, ft in pairs(pd.factions) do
        if ft.opportunities then
          for _, o in ipairs(ft.opportunities) do add(o.id, o.name) end
        end
        if ft.recipes then
          for _, r in pairs(ft.recipes) do add(r.out, r.name) end
        end
      end
    end
    if pd.opportunities then
      for _, o in ipairs(pd.opportunities) do add(o.id, o.name) end
    end
    if pd.watchlist then
      for id, w in pairs(pd.watchlist) do add(id, w.name) end
    end
    if pd.crossFaction then
      for _, a in ipairs(pd.crossFaction) do add(a.id, a.name) end
    end
  end
  if NS.db and NS.db.watchlist then
    for id, w in pairs(NS.db.watchlist) do add(id, w.name) end
  end
  return map
end

local function LookupItemIdByName(rawName, nameIndex)
  if not rawName or rawName == "" then return nil end
  if GetItemInfo then
    local _, link = GetItemInfo(rawName)
    if link then
      local id = NS:GetItemIDFromLink(link)
      if id and id > 0 then return id end
    end
  end
  return nameIndex and nameIndex[rawName:lower()] or nil
end

function NS:ParseOpportunityList(text)
  local raw = TrimStr(text)
  if raw == "" then
    return {}, nil, nil, "Paste a list first (FPSCAN1/2, GPOPP1, TSM group, CSV/TSV, or item IDs/names)."
  end

  local entries = {}
  local seenIds = {}
  local seenNames = {}
  local meta = {}

  local function pushEntry(itemId, name, targetPrice, maxBuy, dailySales)
    local idNum = itemId and tonumber(itemId) or nil
    if idNum and idNum > 0 then
      idNum = math.floor(idNum)
      if seenIds[idNum] then return end
      seenIds[idNum] = true
      local resolvedName = name
      if (not resolvedName or resolvedName == "") and GetItemInfo then
        resolvedName = GetItemInfo(idNum)
      end
      table.insert(entries, {
        itemId = idNum,
        name = (resolvedName and resolvedName ~= "") and resolvedName or ("Item " .. tostring(idNum)),
        targetPrice = math.max(0, math.floor(tonumber(targetPrice) or 0)),
        maxBuy = math.max(0, math.floor(tonumber(maxBuy) or 0)),
        dailySales = tonumber(dailySales) or 0,
      })
    elseif name and name ~= "" then
      local lk = name:lower()
      if seenNames[lk] then return end
      seenNames[lk] = true
      table.insert(entries, {
        itemId = nil,
        name = name,
        targetPrice = math.max(0, math.floor(tonumber(targetPrice) or 0)),
        maxBuy = math.max(0, math.floor(tonumber(maxBuy) or 0)),
        dailySales = tonumber(dailySales) or 0,
      })
    end
  end

  -- 1. Flipping Pal FPSCAN1 / FPSCAN2 or GoblinPi Dashboard GPOPP1
  local singleLine = raw:gsub("[\r\n]+", " ")
  if singleLine:match("^FPSCAN1;") or singleLine:match("^FPSCAN2;") then
    local fields = SplitDelimitedLine(singleLine, ";")
    local isMarket = singleLine:match("^FPSCAN2;") ~= nil
    local fmt = isMarket and "FPSCAN2" or "FPSCAN1"
    local maxBuyPct = tonumber(fields[isMarket and 5 or 4]) or 0
    local dealCount = tonumber(fields[isMarket and 6 or 5]) or 0
    meta.maxBuyPct = maxBuyPct
    meta.dealCount = dealCount
    meta.market = isMarket and fields[2] or fields[2]
    local startIdx = isMarket and 7 or 6
    for idx = startIdx, #fields do
      local tok = TrimStr(fields[idx])
      if tok ~= "" then
        local idPart, valPart, dsPart = tok:match("^([^:]+):([^:]*):?(.*)$")
        if idPart then
          local baseId = tonumber(idPart:match("^(%d+)"))
          local valCopper = tonumber(valPart) or 0
          local ds = tonumber(dsPart) or 0
          local maxBuy = (maxBuyPct > 0 and valCopper > 0) and math.floor(valCopper * (maxBuyPct / 100) + 0.5) or 0
          pushEntry(baseId, nil, valCopper, maxBuy, ds)
        end
      end
    end
    if #entries == 0 then
      return {}, fmt, meta, "No valid item entries found in " .. fmt .. " string."
    end
    return entries, fmt, meta, nil
  end

  if singleLine:match("^GPOPP1;") then
    local fields = SplitDelimitedLine(singleLine, ";")
    meta.faction = fields[2]
    meta.exportedAt = tonumber(fields[3]) or 0
    for idx = 4, #fields do
      local tok = TrimStr(fields[idx])
      if tok ~= "" then
        local idStr, resaleStr, dsStr, maxBuyStr = tok:match("^(%d+):(%d*):([%d%.]*):?(%d*)$")
        if idStr then
          local resale = tonumber(resaleStr) or 0
          local ds = tonumber(dsStr) or 0
          local mb = tonumber(maxBuyStr) or 0
          pushEntry(tonumber(idStr), nil, resale, mb, ds)
        end
      end
    end
    if #entries == 0 then
      return {}, "GPOPP1", meta, "No valid item entries found in GPOPP1 string."
    end
    return entries, "GPOPP1", meta, nil
  end

  -- 2. TSM Group String (group:Name,i:13452,i:1973,...)
  if raw:lower():match("^group:") then
    local gName, ids = nil, {}
    for token in string.gmatch(singleLine, "[^,]+") do
      local t = TrimStr(token)
      local gn = t:match("^[Gg][Rr][Oo][Uu][Pp]:(.+)$")
      if gn then
        gName = TrimStr(gn)
      else
        local idStr = t:match("^[Ii]:(%d+)") or t:match("^(%d+)$")
        if idStr then
          table.insert(ids, tonumber(idStr))
        end
      end
    end
    meta.groupName = gName or "TSM"
    for _, id in ipairs(ids) do
      local rec = self:GetPriceRecord(id)
      local target = (rec and rec.t2 and rec.t2 > 0) and rec.t2 or (rec and rec.rv or 0)
      pushEntry(id, nil, target, 0, rec and rec.ds or 0)
    end
    if #entries == 0 then
      return {}, "TSM", meta, "No item IDs found in TSM string."
    end
    return entries, "TSM", meta, nil
  end

  -- Split into non-empty lines
  local lines = {}
  for line in (raw .. "\n"):gmatch("([^\r\n]*)\r?\n") do
    local t = TrimStr(line)
    if t ~= "" then
      lines[#lines + 1] = t
    end
  end

  -- 3. CSV / TSV / Semicolon table with header containing item id / itemid
  if #lines >= 2 then
    local hdr = lines[1]
    local hdrLow = hdr:lower()
    if hdrLow:find("item id", 1, true) or hdrLow:find("itemid", 1, true) then
      local delim = ","
      if hdr:find("\t", 1, true) then
        delim = "\t"
      elseif hdr:find(";", 1, true) then
        delim = ";"
      end
      local cols = SplitDelimitedLine(hdr, delim)
      local colId, colName, colSell, colSaleAvg, colBuy = nil, nil, nil, nil, nil
      for ci, col in ipairs(cols) do
        local cl = col:lower():gsub("%s+", " ")
        if not colId and (cl == "item id" or cl == "itemid" or cl == "id") then colId = ci end
        if not colName and (cl == "item name" or cl == "itemname" or cl == "name") then colName = ci end
        if not colSell and cl == "sell price" then colSell = ci end
        if not colSaleAvg and cl == "sale avg" then colSaleAvg = ci end
        if not colBuy and cl == "buy price" then colBuy = ci end
      end
      if colId then
        local nameIndex = BuildKnownNameIndex()
        for li = 2, #lines do
          local row = SplitDelimitedLine(lines[li], delim)
          local rawId = row[colId] or ""
          local baseId = tonumber(rawId:match("^(%d+)"))
          local rName = colName and row[colName] or nil
          if not baseId and rName then
            baseId = LookupItemIdByName(rName, nameIndex)
          end
          local target = 0
          if colSell and row[colSell] then target = ParseDisplayMoney(row[colSell]) end
          if target == 0 and colSaleAvg and row[colSaleAvg] then target = ParseDisplayMoney(row[colSaleAvg]) end
          local maxBuy = (colBuy and row[colBuy]) and ParseDisplayMoney(row[colBuy]) or 0
          if baseId or (rName and rName ~= "") then
            pushEntry(baseId, rName, target, maxBuy, 0)
          end
        end
        if #entries > 0 then
          return entries, delim == "\t" and "TSV" or (delim == ";" and "Semi-CSV" or "CSV"), meta, nil
        end
      end
    end
  end

  -- 4. Plain lines / comma / space list (supports itemLinks, itemId:targetCopper, i:ID, bare IDs, or names)
  local nameIndex = BuildKnownNameIndex()
  for _, line in ipairs(lines) do
    -- If line contains item links, extract them directly
    if line:find("|Hitem:", 1, true) then
      for link in line:gmatch("(|c%x+|Hitem:.-|h%[.-%]|h|r)") do
        local id = self:GetItemIDFromLink(link)
        local lName = link:match("|h%[(.-)%]|h")
        if id then pushEntry(id, lName, 0, 0, 0) end
      end
    else
      -- Split on commas if line looks like comma-separated IDs/i:IDs
      local parts = { line }
      if line:find(",", 1, true) and not line:match("[A-Za-z][A-Za-z ]+,") then
        parts = SplitDelimitedLine(line, ",")
      end
      for _, p in ipairs(parts) do
        local tok = TrimStr(p)
        if tok ~= "" then
          local idTarget, tgt = tok:match("^[Ii]?:?(%d+):(%d+)$")
          if idTarget then
            pushEntry(tonumber(idTarget), nil, tonumber(tgt), 0, 0)
          elseif tok:match("^[Ii]:(%d+)$") then
            pushEntry(tonumber(tok:match("^[Ii]:(%d+)$")), nil, 0, 0, 0)
          elseif tok:match("^%d+$") then
            pushEntry(tonumber(tok), nil, 0, 0, 0)
          elseif tok:find("%s") and tok:match("^[%d%s]+$") then
            for num in tok:gmatch("(%d+)") do
              pushEntry(tonumber(num), nil, 0, 0, 0)
            end
          else
            local foundId = LookupItemIdByName(tok, nameIndex)
            pushEntry(foundId, tok, 0, 0, 0)
          end
        end
      end
    end
  end

  if #entries == 0 then
    return {}, nil, meta, "Could not parse any items from that list."
  end
  return entries, "Custom", meta, nil
end

function NS:AddRecentSearch(term)
  local s = TrimStr(term)
  if s == "" then return end
  if not self.db then return end
  if type(self.db.recentSearches) ~= "table" then
    self.db.recentSearches = {}
  end
  local list = self.db.recentSearches
  local lk = s:lower()
  for i = #list, 1, -1 do
    if tostring(list[i] or ""):lower() == lk then
      table.remove(list, i)
    end
  end
  table.insert(list, 1, s)
  while #list > 8 do
    table.remove(list, #list)
  end
end

function NS:ResolveItemName(itemId, fallback)
  local id = itemId and tonumber(itemId) or nil
  if not id or id <= 0 then
    return fallback or "Unknown"
  end
  id = math.floor(id)
  local function isReal(n)
    return type(n) == "string" and n ~= "" and not n:match("^Item %d+$")
  end
  local name = nil
  if C_Item and C_Item.GetItemNameByID then
    local ok, n = pcall(C_Item.GetItemNameByID, id)
    if ok and isReal(n) then name = n end
  end
  if not name and GetItemInfo then
    local n = GetItemInfo(id)
    if isReal(n) then name = n end
  end
  if name then
    if self.db then
      if type(self.db.itemNames) ~= "table" then self.db.itemNames = {} end
      self.db.itemNames[id] = name
    end
    return name
  end
  if self.db and self.db.itemNames and isReal(self.db.itemNames[id]) then
    return self.db.itemNames[id]
  end
  if GoblinPi_PriceData and type(GoblinPi_PriceData.itemNames) == "table" and isReal(GoblinPi_PriceData.itemNames[id]) then
    local pdName = GoblinPi_PriceData.itemNames[id]
    if self.db then
      if type(self.db.itemNames) ~= "table" then self.db.itemNames = {} end
      self.db.itemNames[id] = pdName
    end
    return pdName
  end
  if isReal(fallback) then
    if self.db then
      if type(self.db.itemNames) ~= "table" then self.db.itemNames = {} end
      self.db.itemNames[id] = fallback
    end
    return fallback
  end
  if C_Item and C_Item.RequestLoadItemDataByID then
    pcall(C_Item.RequestLoadItemDataByID, id)
  end
  return fallback or ("Item " .. tostring(id))
end

function NS:GetItemIcon(itemId, fallbackIcon)
  if (type(fallbackIcon) == "number" and fallbackIcon > 0) or (type(fallbackIcon) == "string" and fallbackIcon ~= "") then
    return fallbackIcon
  end
  local id = itemId and tonumber(itemId) or nil
  if id and id > 0 then
    id = math.floor(id)
    if self.GetItemIconByID then
      local ok, tex = pcall(self.GetItemIconByID, id)
      if ok and ((type(tex) == "number" and tex > 0) or (type(tex) == "string" and tex ~= "")) then
        return tex
      end
    end
    if GetItemInfo then
      local ok, _, _, _, _, _, _, _, _, _, tex = pcall(GetItemInfo, id)
      if ok and ((type(tex) == "number" and tex > 0) or (type(tex) == "string" and tex ~= "")) then
        return tex
      end
    end
  end
  return "Interface\\Icons\\INV_Misc_QuestionMark"
end

function NS:FormatItemIconTag(itemId, size, fallbackIcon)
  local tex = self:GetItemIcon(itemId, fallbackIcon)
  local sz = tonumber(size) or 16
  return string.format("|T%s:%d:%d:0:0:64:64:4:60:4:60|t", tostring(tex), sz, sz)
end

function NS:HarvestMissingItemNames()
  local pd = GoblinPi_PriceData
  if not pd or not self.db then return end
  if type(self.db.itemNames) ~= "table" then self.db.itemNames = {} end

  local seen = {}
  local queue = {}
  local function push(id, existingName)
    id = id and tonumber(id) or nil
    if not id or id <= 0 then return end
    id = math.floor(id)
    if seen[id] then return end
    local need = (not self.db.itemNames[id])
      or (type(existingName) == "string" and existingName:match("^Item %d+$") ~= nil)
    if need then
      seen[id] = true
      table.insert(queue, id)
    end
  end

  -- Prioritize cross-faction arb and opportunities first
  if pd.crossFaction then
    for _, a in ipairs(pd.crossFaction) do push(a.id, a.name) end
  end
  if pd.factions then
    for _, ft in pairs(pd.factions) do
      if ft.opportunities then
        for _, o in ipairs(ft.opportunities) do push(o.id, o.name) end
      end
    end
    for _, ft in pairs(pd.factions) do
      if ft.items then
        for id in pairs(ft.items) do
          if id >= 100000 then push(id, nil) end
        end
      end
    end
  end
  if pd.opportunities then
    for _, o in ipairs(pd.opportunities) do push(o.id, o.name) end
  end

  if #queue == 0 then return end

  local driver = CreateFrame("Frame")
  local idx = 1
  local phase = "request"
  local waitUntil = 0
  driver:SetScript("OnUpdate", function(self)
    local now = GetTime and GetTime() or time()
    if phase == "request" then
      local stopAt = math.min(#queue, idx + 24)
      for i = idx, stopAt do
        local id = queue[i]
        if C_Item and C_Item.RequestLoadItemDataByID then
          pcall(C_Item.RequestLoadItemDataByID, id)
        end
        NS:ResolveItemName(id, nil)
      end
      idx = stopAt + 1
      if idx > #queue then
        phase = "wait"
        waitUntil = now + 1.5
      end
    elseif phase == "wait" then
      if now >= waitUntil then
        phase = "read"
        idx = 1
      end
    elseif phase == "read" then
      local stopAt = math.min(#queue, idx + 49)
      for i = idx, stopAt do
        NS:ResolveItemName(queue[i], nil)
      end
      idx = stopAt + 1
      if idx > #queue then
        self:SetScript("OnUpdate", nil)
        if NS.UI and NS.UI.frame and NS.UI.frame:IsShown() then
          NS.UI:RefreshActiveTab()
        end
      end
    end
  end)
end

function NS:LoadPiOpportunities(faction)
  local fac = faction or self:GetActiveFaction()
  local ft = self:GetFactionTable(fac)
  local out = {}
  local opps = (ft and ft.opportunities) or (not faction and GoblinPi_PriceData and GoblinPi_PriceData.opportunities)
  if opps and #opps > 0 then
    for _, o in ipairs(opps) do
      if o.id and o.id > 0 then
        table.insert(out, {
          itemId = o.id,
          name = self:ResolveItemName(o.id, o.name),
          targetPrice = o.t2 or 0,
          maxBuy = o.t1 or 0,
          dailySales = o.ds or 0,
        })
      end
    end
    return out
  end

  -- Fallback: derive top LOW-risk deals from ft.items
  local items = (ft and ft.items) or (GoblinPi_PriceData and GoblinPi_PriceData.items)
  if not items then return out end
  local candidates = {}
  for id, rec in pairs(items) do
    local t1 = rec.t1 or 0
    local t2 = rec.t2 or 0
    local roi = rec.roi or 0
    local fr = rec.fr or 0
    if fr == 0 and roi >= 15 and t1 >= 500 and t2 > t1 then
      local prof = (t2 * self:GetActiveAHCut(fac) - t1) * math.min(rec.t1q or 1, 25)
      table.insert(candidates, {
        itemId = id,
        name = self:ResolveItemName(id, nil),
        targetPrice = t2,
        maxBuy = t1,
        dailySales = rec.ds or 0,
        _profit = prof,
      })
    end
  end
  table.sort(candidates, function(a, b) return (a._profit or 0) > (b._profit or 0) end)
  for i = 1, math.min(60, #candidates) do
    local c = candidates[i]
    c._profit = nil
    table.insert(out, c)
  end
  return out
end

local function SafeInit(label, fn)
  local ok, err = pcall(fn)
  if not ok then
    NS:Print("|cffff5555Init error (" .. tostring(label) .. "): " .. tostring(err) .. "|r")
  end
end

local itemLoadPending = false
local itemLoadFrame = CreateFrame("Frame")
pcall(itemLoadFrame.RegisterEvent, itemLoadFrame, "ITEM_DATA_LOAD_RESULT")
pcall(itemLoadFrame.RegisterEvent, itemLoadFrame, "GET_ITEM_INFO_RECEIVED")
itemLoadFrame:SetScript("OnEvent", function(_, _, itemId, success)
  if success and itemId and tonumber(itemId) and tonumber(itemId) > 0 then
    NS:ResolveItemName(itemId, nil)
    if not itemLoadPending then
      itemLoadPending = true
      if C_Timer and C_Timer.After then
        C_Timer.After(0.25, function()
          itemLoadPending = false
          if NS.UI and NS.UI.frame and NS.UI.frame:IsShown() and NS.UI.RefreshActiveTab then
            NS.UI:RefreshActiveTab()
          end
        end)
      else
        itemLoadPending = false
        if NS.UI and NS.UI.frame and NS.UI.frame:IsShown() and NS.UI.RefreshActiveTab then
          NS.UI:RefreshActiveTab()
        end
      end
    end
  end
end)

local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("ADDON_LOADED")
bootFrame:SetScript("OnEvent", function(_, _, loadedName)
  if loadedName == ADDON_NAME then
    SafeInit("InitDB", function() NS:InitDB() end)
    SafeInit("InitAHBridge", function() if NS.InitAHBridge then NS:InitAHBridge() end end)
    SafeInit("InitInventory", function() if NS.InitInventory then NS:InitInventory() end end)
    SafeInit("InitTooltips", function() if NS.InitTooltips then NS:InitTooltips() end end)
    SafeInit("InitAccounting", function() if NS.InitAccounting then NS:InitAccounting() end end)
    SafeInit("InitMailbox", function() if NS.InitMailbox then NS:InitMailbox() end end)
    SafeInit("InitUI", function() if NS.InitUI then NS:InitUI() end end)
    if C_Timer and C_Timer.After then
      C_Timer.After(2.0, function() SafeInit("HarvestNames", function() NS:HarvestMissingItemNames() end) end)
    end
    NS:Print("Loaded v" .. NS.version .. " (" .. NS:GetSyncAgeText() .. "). Type /gp to open.")
  end
end)

SLASH_GOBLINPI1 = "/gp"
SLASH_GOBLINPI2 = "/goblinpi"
SlashCmdList["GOBLINPI"] = function(msg)
  local cmd = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if cmd == "browse" then
    if NS.UI then NS.UI:ShowTab("browse") end
  elseif cmd == "post" or cmd == "sell" then
    if NS.UI then
      if not NS.UI.frame then NS.UI:CreateMainFrame() end
      NS.UI.frame:Show()
      NS.UI:ShowTab("post")
    end
  elseif cmd == "auctions" or cmd == "myauctions" or cmd == "cancel" then
    if NS.UI then
      if not NS.UI.frame then NS.UI:CreateMainFrame() end
      NS.UI.frame:Show()
      NS.UI:ShowTab("auctions")
    end
  elseif cmd == "opp" or cmd == "opportunities" then
    if NS.UI then NS.UI:ShowTab("opportunities") end
  elseif cmd == "scan" then
    if NS.UI then NS.UI:ShowTab("commodity") end
  elseif cmd == "vendor" then
    if NS.UI then NS.UI:ShowTab("vendor") end
  elseif cmd == "de" then
    if NS.UI then NS.UI:ShowTab("de") end
  elseif cmd == "mail" or cmd == "mailbox" then
    if NS.Mailbox then NS.Mailbox:Toggle() end
  elseif cmd == "reset" then
    GoblinPiDB.ui.x = 0
    GoblinPiDB.ui.y = 0
    if NS.UI and NS.UI.frame then
      NS.UI.frame:ClearAllPoints()
      NS.UI.frame:SetPoint("CENTER")
    end
  else
    if NS.UI then NS.UI:Toggle() end
  end
end
