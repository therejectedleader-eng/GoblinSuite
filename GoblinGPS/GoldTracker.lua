local _, NS = ...

-- GoblinGPS Gold Farm Session Tracker, Spot Comparison History & 5-Instances/Hour Lockout Timer
local GT = {}
NS.GoldTracker = GT

local Z_ORANGE = { 0.96, 0.65, 0.14, 1 }
local Z_ORANGE_DIM = { 0.25, 0.17, 0.05, 0.95 }
local Z_BORDER = { 0.18, 0.19, 0.24, 0.95 }
local Z_PANEL = { 0.09, 0.095, 0.12, 0.96 }
local Z_ROW = { 0.12, 0.13, 0.16, 0.92 }
local Z_DARK = { 0.06, 0.065, 0.08, 0.98 }

local LOCKOUT_WINDOW = 3600
local LOCKOUT_MAX = 5

GT.session = {
  active = false,
  paused = false,
  spot = "",
  startedAt = 0,
  pausedAt = 0,
  pausedTotal = 0,
  rawGold = 0,
  lootValue = 0,
  kills = 0,
  drops = {}, -- { { itemId, link, name, qty, unitVal, totalVal, quality, isAH, time } }
}

GT._lastMoney = 0
GT._suppressMoney = false
GT._lastInstanceName = nil
GT._lastInstanceAt = 0
GT._resetPending = false

local function MakeBackdrop(frame, bg, border)
  if not frame.SetBackdrop then
    Mixin(frame, BackdropTemplateMixin)
  end
  frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
  })
  frame:SetBackdropColor(unpack(bg or Z_PANEL))
  frame:SetBackdropBorderColor(unpack(border or Z_BORDER))
end

local function MakeButton(parent, label, width, height, onClick, isAccent)
  local btn = CreateFrame("Button", nil, parent)
  btn:SetSize(width, height or 22)
  MakeBackdrop(btn, isAccent and Z_ORANGE or Z_ROW, isAccent and Z_ORANGE or Z_BORDER)
  local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  txt:SetPoint("CENTER")
  txt:SetText(label)
  if isAccent then
    txt:SetTextColor(0.06, 0.06, 0.07)
  else
    txt:SetTextColor(0.92, 0.93, 0.96)
  end
  btn.text = txt
  if onClick then btn:SetScript("OnClick", onClick) end
  btn:SetScript("OnEnter", function(self) self:SetAlpha(0.84) end)
  btn:SetScript("OnLeave", function(self) self:SetAlpha(1.0) end)
  return btn
end

local function MakeLabel(parent, text, fontObj)
  local fs = parent:CreateFontString(nil, "OVERLAY", fontObj or "GameFontNormalSmall")
  fs:SetText(text or "")
  return fs
end

local function FormatDuration(sec)
  sec = math.max(0, math.floor(tonumber(sec) or 0))
  local h = math.floor(sec / 3600)
  local m = math.floor((sec % 3600) / 60)
  local s = sec % 60
  if h > 0 then
    return string.format("%dh %02dm", h, m)
  end
  return string.format("%02d:%02d", m, s)
end

function GT:DetectCurrentSpot()
  if NS.Engine and NS.Engine.GetActiveGuide then
    local g = NS.Engine:GetActiveGuide()
    if g and g.category == "Gold Farming" and type(g.title) == "string" and g.title ~= "" then
      local cleaned = g.title:gsub("^%[.-%]%s*", "")
      if cleaned ~= "" then return cleaned end
    end
  end
  local sub = _G.GetSubZoneText and _G.GetSubZoneText() or ""
  local zone = _G.GetRealZoneText and _G.GetRealZoneText() or (_G.GetZoneText and _G.GetZoneText() or "")
  if sub ~= "" and zone ~= "" and sub ~= zone then
    return sub .. " (" .. zone .. ")"
  elseif zone ~= "" then
    return zone
  end
  return "Open World"
end

function GT:GetItemValue(itemId, link)
  local vendorVal = 0
  local quality = 1
  local itemName = nil
  local getInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
  if getInfo then
    local ok, n, _, q, _, _, _, _, _, _, _, sellPrice = pcall(getInfo, link or itemId)
    if ok then
      itemName = n
      quality = tonumber(q) or 1
      vendorVal = tonumber(sellPrice) or 0
    end
  end

  -- Live bridge to GoblinPi if installed
  local ahVal = 0
  local gp = _G.GoblinPi
  if gp and type(gp.GetMarketPrice) == "function" and itemId and itemId > 0 then
    local ok, mp = pcall(gp.GetMarketPrice, gp, itemId)
    if ok and type(mp) == "number" and mp > 0 then
      ahVal = mp
    end
  end

  -- Poor quality (gray) items are always vendored
  if quality == 0 then
    return vendorVal, false, quality, itemName
  end
  if ahVal > vendorVal then
    return ahVal, true, quality, itemName
  end
  return vendorVal, false, quality, itemName
end

function GT:GetElapsed()
  local s = self.session
  if not s.active or s.startedAt <= 0 then return 0 end
  local now = time()
  local ref = s.paused and s.pausedAt or now
  return math.max(0, (ref - s.startedAt) - (s.pausedTotal or 0))
end

function GT:GetSessionStats()
  local s = self.session
  local elapsed = self:GetElapsed()
  local total = (s.rawGold or 0) + (s.lootValue or 0)
  local gph = 0
  if elapsed >= 5 then
    gph = math.floor(total * (3600 / elapsed))
  end
  return {
    active = s.active,
    paused = s.paused,
    spot = (s.spot ~= "" and s.spot) or self:DetectCurrentSpot(),
    elapsed = elapsed,
    elapsedText = FormatDuration(elapsed),
    rawGold = s.rawGold or 0,
    lootValue = s.lootValue or 0,
    totalValue = total,
    gph = gph,
    kills = s.kills or 0,
    drops = s.drops or {},
  }
end

function GT:Start(spotName)
  local s = self.session
  s.active = true
  s.paused = false
  s.spot = (type(spotName) == "string" and spotName ~= "") and spotName or self:DetectCurrentSpot()
  s.startedAt = time()
  s.pausedAt = 0
  s.pausedTotal = 0
  s.rawGold = 0
  s.lootValue = 0
  s.kills = 0
  s.drops = {}
  self._lastMoney = (_G.GetMoney and _G.GetMoney()) or 0
  NS:Print("Farm session started: |cfff5a623" .. s.spot .. "|r")
  self:RefreshUI()
  if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
end

function GT:TogglePause()
  local s = self.session
  if not s.active then
    self:Start()
    return
  end
  if s.paused then
    s.pausedTotal = (s.pausedTotal or 0) + math.max(0, time() - (s.pausedAt or time()))
    s.pausedAt = 0
    s.paused = false
    self._lastMoney = (_G.GetMoney and _G.GetMoney()) or 0
    NS:Print("Farm session resumed.")
  else
    s.paused = true
    s.pausedAt = time()
    NS:Print("Farm session paused.")
  end
  self:RefreshUI()
  if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
end

function GT:SaveAndReset()
  local st = self:GetSessionStats()
  if st.active and (st.elapsed >= 30 or st.totalValue > 0 or st.kills > 0) then
    if NS.db then
      if type(NS.db.farmSessions) ~= "table" then NS.db.farmSessions = {} end
      local topDrop = ""
      local bestVal = 0
      for _, d in ipairs(st.drops) do
        if (d.totalVal or 0) > bestVal then
          bestVal = d.totalVal or 0
          topDrop = (d.name or "Item") .. (d.qty and d.qty > 1 and (" x" .. d.qty) or "")
        end
      end
      table.insert(NS.db.farmSessions, {
        spot = st.spot,
        elapsed = st.elapsed,
        rawGold = st.rawGold,
        lootValue = st.lootValue,
        totalValue = st.totalValue,
        gph = st.gph,
        kills = st.kills,
        topDrop = topDrop,
        savedAt = time(),
      })
      while #NS.db.farmSessions > 40 do
        table.remove(NS.db.farmSessions, 1)
      end
      NS:Print(string.format(
        "Saved farm session: |cfff5a623%s|r — %s in %s (|cff38d972%s/hr|r)",
        st.spot, NS:FormatMoneyPlain(st.totalValue), st.elapsedText, NS:FormatMoneyPlain(st.gph)
      ))
    end
  end
  self.session = {
    active = false,
    paused = false,
    spot = "",
    startedAt = 0,
    pausedAt = 0,
    pausedTotal = 0,
    rawGold = 0,
    lootValue = 0,
    kills = 0,
    drops = {},
  }
  self:RefreshUI()
  if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
end

function GT:OnMoneyChanged()
  local nowMoney = (_G.GetMoney and _G.GetMoney()) or 0
  local delta = nowMoney - (self._lastMoney or nowMoney)
  self._lastMoney = nowMoney
  local s = self.session
  if not s.active or s.paused or self._suppressMoney then return end
  if delta > 0 then
    s.rawGold = (s.rawGold or 0) + delta
    self:RefreshUI()
    if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
  end
end

function GT:OnLootMessage(msg)
  local s = self.session
  if not s.active or s.paused or type(msg) ~= "string" then return end
  -- Only track player's own loot ("You receive loot:" / "You loot")
  if not (msg:find("^You receive loot") or msg:find("^You loot")) then return end
  local link = msg:match("(|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r)") or msg:match("(|Hitem:[^|]+|h%[[^%]]+%]|h)")
  if not link then return end
  local itemId = tonumber(link:match("item:(%d+)"))
  if not itemId or itemId <= 0 then return end
  local qty = tonumber(msg:match("|r%s*x(%d+)")) or tonumber(msg:match("|h%s*x(%d+)")) or 1
  local unitVal, isAH, quality, itemName = self:GetItemValue(itemId, link)
  local totalVal = (unitVal or 0) * qty
  s.lootValue = (s.lootValue or 0) + totalVal

  local name = itemName or link:match("%[([^%]]+)%]") or ("Item #" .. itemId)
  -- Merge into drops list if notable (Uncommon+ or >= 50s total or stacks of cloth/trade goods)
  if (quality or 1) >= 2 or totalVal >= 5000 then
    local merged = false
    for _, d in ipairs(s.drops) do
      if d.itemId == itemId then
        d.qty = (d.qty or 1) + qty
        d.totalVal = (d.totalVal or 0) + totalVal
        d.time = time()
        merged = true
        break
      end
    end
    if not merged then
      table.insert(s.drops, 1, {
        itemId = itemId,
        link = link,
        name = name,
        qty = qty,
        unitVal = unitVal,
        totalVal = totalVal,
        quality = quality or 1,
        isAH = isAH,
        time = time(),
      })
      while #s.drops > 25 do
        table.remove(s.drops)
      end
    end
    if (quality or 1) >= 3 or totalVal >= 50000 then
      NS:Print(string.format("|cff38d972Notable Drop!|r %s x%d (~%s%s)", link, qty, NS:FormatMoneyPlain(totalVal), isAH and " AH" or " Vendor"))
    end
  end
  self:RefreshUI()
end

function GT:OnKill()
  local s = self.session
  if not s.active or s.paused then return end
  s.kills = (s.kills or 0) + 1
  if self.frame and self.frame:IsShown() then
    self:RefreshUI()
  end
end

-- ---------- 5-Instances/Hour Lockout Timer ----------
function GT:PruneLockouts()
  if not NS.db then return {} end
  if type(NS.db.instanceLockouts) ~= "table" then NS.db.instanceLockouts = {} end
  local now = time()
  local kept = {}
  for _, entry in ipairs(NS.db.instanceLockouts) do
    if type(entry) == "table" and (now - (entry.time or 0)) < LOCKOUT_WINDOW then
      kept[#kept + 1] = entry
    end
  end
  table.sort(kept, function(a, b) return (a.time or 0) < (b.time or 0) end)
  NS.db.instanceLockouts = kept
  return kept
end

function GT:RecordInstanceEntry(instanceName, forceRecord)
  local list = self:PruneLockouts()
  local now = time()
  local name = (type(instanceName) == "string" and instanceName ~= "") and instanceName or "Dungeon"
  -- Avoid double-counting reload/re-enter of same instance unless ResetInstances was called
  if not forceRecord and not self._resetPending then
    if self._lastInstanceName == name and (now - (self._lastInstanceAt or 0)) < 180 then
      return
    end
  end
  self._resetPending = false
  self._lastInstanceName = name
  self._lastInstanceAt = now
  table.insert(list, { name = name, time = now })
  while #list > 10 do
    table.remove(list, 1)
  end
  NS.db.instanceLockouts = list
  self:RefreshUI()
  if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
end

function GT:GetLockoutStatus()
  local list = self:PruneLockouts()
  local count = #list
  local nextExpire = 0
  if count > 0 then
    nextExpire = math.max(0, LOCKOUT_WINDOW - (time() - (list[1].time or time())))
  end
  return count, LOCKOUT_MAX, nextExpire, list
end

function GT:FormatLockoutPill()
  local count, maxC, nextExp = self:GetLockoutStatus()
  local col = (count >= maxC) and "|cffff5555" or ((count >= maxC - 1) and "|cfff5a623" or "|cff38d972")
  if count == 0 then
    return col .. "Inst: 0/5|r"
  end
  return string.format("%sInst: %d/%d (%s)|r", col, count, maxC, FormatDuration(nextExp))
end

-- ---------- Spot Comparison Aggregation ----------
function GT:GetSavedSessions()
  local raw = (NS.db and NS.db.farmSessions) or {}
  local copy = {}
  for i = 1, #raw do
    copy[i] = raw[i]
  end
  table.sort(copy, function(a, b)
    if (a.gph or 0) ~= (b.gph or 0) then
      return (a.gph or 0) > (b.gph or 0)
    end
    return (a.savedAt or 0) > (b.savedAt or 0)
  end)
  return copy
end

-- ---------- UI Modal (560x450) ----------
function GT:CreateUI()
  if self.frame then return end
  local f = CreateFrame("Frame", "GoblinGPSGoldTrackerFrame", UIParent)
  f:SetSize(560, 450)
  f:SetPoint("CENTER")
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetFrameLevel(52)
  MakeBackdrop(f, Z_DARK, Z_ORANGE)
  f:Hide()
  self.frame = f

  local hdr = CreateFrame("Frame", nil, f)
  hdr:SetPoint("TOPLEFT", 0, 0)
  hdr:SetPoint("TOPRIGHT", 0, 0)
  hdr:SetHeight(32)
  MakeBackdrop(hdr, Z_PANEL, Z_BORDER)
  local title = MakeLabel(hdr, "|cfff5a623GOBLINGPS|r  |cff8f96a8Gold Farm Tracker & 5/hr Lockouts|r", "GameFontNormal")
  title:SetPoint("LEFT", 12, 0)
  local closeBtn = MakeButton(hdr, "X", 22, 20, function() f:Hide() end, false)
  closeBtn:SetPoint("RIGHT", -6, 0)

  -- Live Session Card
  local live = CreateFrame("Frame", nil, f)
  live:SetPoint("TOPLEFT", 10, -40)
  live:SetPoint("TOPRIGHT", -10, -40)
  live:SetHeight(114)
  MakeBackdrop(live, Z_PANEL, Z_BORDER)

  self.spotLbl = MakeLabel(live, "Spot: —", "GameFontNormal")
  self.spotLbl:SetPoint("TOPLEFT", 10, -10)
  self.spotLbl:SetTextColor(0.96, 0.65, 0.14)

  self.lockoutLbl = MakeLabel(live, "Inst: 0/5", "GameFontNormalSmall")
  self.lockoutLbl:SetPoint("TOPRIGHT", -10, -12)

  self.statsLbl = MakeLabel(live, "", "GameFontNormalSmall")
  self.statsLbl:SetPoint("TOPLEFT", 10, -34)
  self.statsLbl:SetPoint("TOPRIGHT", -10, -34)
  self.statsLbl:SetJustifyH("LEFT")
  self.statsLbl:SetTextColor(0.92, 0.93, 0.96)

  self.gphBigLbl = MakeLabel(live, "0g / hr", "GameFontNormalLarge")
  self.gphBigLbl:SetPoint("TOPLEFT", 10, -56)
  self.gphBigLbl:SetTextColor(0.22, 0.85, 0.45)

  self.startBtn = MakeButton(live, "Start Farm", 92, 24, function() GT:TogglePause() end, true)
  self.startBtn:SetPoint("BOTTOMLEFT", 10, 8)

  self.saveBtn = MakeButton(live, "Save & Reset", 98, 24, function() GT:SaveAndReset() end, false)
  self.saveBtn:SetPoint("LEFT", self.startBtn, "RIGHT", 6, 0)

  local logInstBtn = MakeButton(live, "+1 Instance", 86, 24, function()
    GT:RecordInstanceEntry(GT:DetectCurrentSpot(), true)
    NS:Print("Logged instance entry for 5/hr lockout timer.")
  end, false)
  logInstBtn:SetPoint("LEFT", self.saveBtn, "RIGHT", 6, 0)

  local clrInstBtn = MakeButton(live, "Clear Lockouts", 96, 24, function()
    if NS.db then NS.db.instanceLockouts = {} end
    GT:RefreshUI()
    if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
  end, false)
  clrInstBtn:SetPoint("BOTTOMRIGHT", -10, 8)

  -- Notable Drops Strip
  local dropBox = CreateFrame("Frame", nil, f)
  dropBox:SetPoint("TOPLEFT", live, "BOTTOMLEFT", 0, -8)
  dropBox:SetPoint("TOPRIGHT", live, "BOTTOMRIGHT", 0, -8)
  dropBox:SetHeight(76)
  MakeBackdrop(dropBox, Z_PANEL, Z_BORDER)
  local dHdr = MakeLabel(dropBox, "|cfff5a623Current Session Notable Drops|r  |cff8f96a8(GoblinPi AH prices when loaded)|r", "GameFontNormalSmall")
  dHdr:SetPoint("TOPLEFT", 8, -6)
  self.dropsLbl = MakeLabel(dropBox, "No notable drops yet.", "GameFontNormalSmall")
  self.dropsLbl:SetPoint("TOPLEFT", 8, -24)
  self.dropsLbl:SetPoint("BOTTOMRIGHT", -8, 6)
  self.dropsLbl:SetJustifyH("LEFT")
  self.dropsLbl:SetJustifyV("TOP")
  self.dropsLbl:SetWordWrap(true)
  self.dropsLbl:SetTextColor(0.88, 0.90, 0.94)

  -- Saved Sessions & Spot Comparison
  local histBox = CreateFrame("Frame", nil, f)
  histBox:SetPoint("TOPLEFT", dropBox, "BOTTOMLEFT", 0, -8)
  histBox:SetPoint("BOTTOMRIGHT", -10, 10)
  MakeBackdrop(histBox, Z_PANEL, Z_BORDER)

  local hHdr = MakeLabel(histBox, "|cfff5a623Saved Farm Sessions — Spot Comparison (Sorted by GPH)|r", "GameFontNormalSmall")
  hHdr:SetPoint("TOPLEFT", 8, -7)

  local clrHistBtn = MakeButton(histBox, "Clear History", 84, 18, function()
    if NS.db then NS.db.farmSessions = {} end
    GT:RefreshUI()
  end, false)
  clrHistBtn:SetPoint("TOPRIGHT", -8, -5)

  local sf = CreateFrame("ScrollFrame", nil, histBox, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 6, -28)
  sf:SetPoint("BOTTOMRIGHT", -24, 6)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(500, 1)
  sf:SetScrollChild(content)
  self.histContent = content
  self.histRows = {}
end

function GT:RefreshUI()
  if not self.frame or not self.frame:IsShown() then return end
  local st = self:GetSessionStats()
  self.spotLbl:SetText("Spot: " .. st.spot .. (st.paused and " |cffff5555(PAUSED)|r" or (st.active and " |cff38d972(LIVE)|r" or " |cff8f96a8(IDLE)|r")))
  self.lockoutLbl:SetText(self:FormatLockoutPill())
  self.statsLbl:SetText(string.format(
    "Time: |cffffffff%s|r  ·  Raw Gold: |cffffd100%s|r  ·  Loot Value: |cff5dade2%s|r  ·  Kills: |cffffffff%d|r",
    st.elapsedText, NS:FormatMoneyPlain(st.rawGold), NS:FormatMoneyPlain(st.lootValue), st.kills
  ))
  self.gphBigLbl:SetText(string.format("%s / hr   |cff8f96a8(Total: %s)|r", NS:FormatMoneyPlain(st.gph), NS:FormatMoneyPlain(st.totalValue)))
  self.startBtn.text:SetText(not st.active and "Start Farm" or (st.paused and "Resume" or "Pause"))

  -- Drops text
  if #st.drops == 0 then
    self.dropsLbl:SetText("|cff8f96a8No notable drops yet. Start a session and loot mobs to track AH + vendor value.|r")
  else
    local parts = {}
    for i = 1, math.min(6, #st.drops) do
      local d = st.drops[i]
      parts[#parts + 1] = string.format("%s x%d (%s)", d.name or "Item", d.qty or 1, NS:FormatMoneyPlain(d.totalVal or 0))
    end
    self.dropsLbl:SetText(table.concat(parts, "   ·   "))
  end

  -- Saved sessions table
  local sessions = self:GetSavedSessions()
  for _, r in ipairs(self.histRows) do r:Hide() end
  for i, s in ipairs(sessions) do
    local rf = self.histRows[i]
    if not rf then
      rf = CreateFrame("Frame", nil, self.histContent)
      rf:SetSize(496, 26)
      MakeBackdrop(rf, Z_ROW, Z_BORDER)
      rf._spot = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._spot:SetPoint("LEFT", 8, 0)
      rf._spot:SetWidth(210)
      rf._spot:SetJustifyH("LEFT")
      rf._spot:SetWordWrap(false)
      rf._meta = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._meta:SetPoint("LEFT", 224, 0)
      rf._meta:SetWidth(155)
      rf._meta:SetJustifyH("LEFT")
      rf._gph = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._gph:SetPoint("RIGHT", -8, 0)
      rf._gph:SetJustifyH("RIGHT")
      self.histRows[i] = rf
    end
    rf:SetPoint("TOPLEFT", 0, -(i - 1) * 28)
    rf._spot:SetText(string.format("|cfff5a623#%d|r %s", i, s.spot or "Unknown"))
    rf._meta:SetText(string.format("%s · %d kills · %s", FormatDuration(s.elapsed or 0), s.kills or 0, NS:FormatMoneyPlain(s.totalValue or 0)))
    rf._gph:SetText("|cff38d972" .. NS:FormatMoneyPlain(s.gph or 0) .. "/hr|r")
    rf:Show()
  end
  self.histContent:SetHeight(math.max(40, #sessions * 28))
end

function GT:Toggle()
  if not self.frame then self:CreateUI() end
  if self.frame:IsShown() then
    self.frame:Hide()
  else
    self.frame:Show()
    self:RefreshUI()
  end
end

function GT:Init()
  if self._inited then return end
  self._inited = true
  self._lastMoney = (_G.GetMoney and _G.GetMoney()) or 0

  if type(_G.hooksecurefunc) == "function" and type(_G.ResetInstances) == "function" then
    pcall(_G.hooksecurefunc, "ResetInstances", function()
      GT._resetPending = true
    end)
  end

  local f = CreateFrame("Frame")
  local evs = {
    "PLAYER_MONEY",
    "CHAT_MSG_LOOT",
    "COMBAT_LOG_EVENT_UNFILTERED",
    "MERCHANT_SHOW", "MERCHANT_CLOSED",
    "MAIL_SHOW", "MAIL_CLOSED",
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
    "PLAYER_ENTERING_WORLD",
  }
  for _, e in ipairs(evs) do
    pcall(f.RegisterEvent, f, e)
  end

  local tickAcc = 0
  f:SetScript("OnUpdate", function(_, dt)
    tickAcc = tickAcc + (dt or 0)
    if tickAcc < 1.0 then return end
    tickAcc = 0
    if GT.frame and GT.frame:IsShown() then
      GT:RefreshUI()
    end
    if GT.session.active and not GT.session.paused and NS.UI and NS.UI.RefreshXPBar then
      NS.UI:RefreshXPBar()
    end
  end)

  f:SetScript("OnEvent", function(_, event, arg1)
    if event == "MERCHANT_SHOW" or event == "MAIL_SHOW" or event == "AUCTION_HOUSE_SHOW" then
      GT._suppressMoney = true
    elseif event == "MERCHANT_CLOSED" or event == "MAIL_CLOSED" or event == "AUCTION_HOUSE_CLOSED" then
      GT._suppressMoney = false
      GT._lastMoney = (_G.GetMoney and _G.GetMoney()) or 0
    elseif event == "PLAYER_MONEY" then
      GT:OnMoneyChanged()
    elseif event == "CHAT_MSG_LOOT" then
      GT:OnLootMessage(arg1)
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
      if GT.session.active and not GT.session.paused and _G.CombatLogGetCurrentEventInfo then
        local ok, _, subEvent = pcall(_G.CombatLogGetCurrentEventInfo)
        if ok and subEvent == "PARTY_KILL" then
          GT:OnKill()
        end
      end
    elseif event == "PLAYER_ENTERING_WORLD" then
      GT._lastMoney = (_G.GetMoney and _G.GetMoney()) or 0
      if _G.IsInInstance then
        local ok, inInst, instType = pcall(_G.IsInInstance)
        if ok and inInst and instType == "party" then
          local name = (_G.GetInstanceInfo and select(1, _G.GetInstanceInfo())) or (_G.GetRealZoneText and _G.GetRealZoneText()) or "Dungeon"
          GT:RecordInstanceEntry(name, false)
        end
      end
    end
  end)
end
