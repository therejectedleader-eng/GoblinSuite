local _, NS = ...

-- GoblinPi Mailbox: Dark-themed Inbox + Send Mail + Contacts + safe async Open All.
-- Zero-taint takeover mirrors AuctionHouse integration: Blizzard's MailFrame is NEVER
-- hidden or closed while active (closing ends the server mailbox session); it is scaled
-- to 0.001 and restored cleanly on Blizzard Mail, Close, or MAIL_CLOSED.
local Mail = {}
NS.Mailbox = Mail

local BG_DARK = { 0.05, 0.05, 0.06, 0.97 }
local BG_PANEL = { 0.08, 0.08, 0.10, 0.97 }
local BG_ROW = { 0.12, 0.12, 0.15, 0.92 }
local BG_ROW_ALT = { 0.10, 0.10, 0.13, 0.92 }
local BG_INPUT = { 0.04, 0.04, 0.05, 0.98 }
local BORDER = { 0.22, 0.23, 0.28, 1 }
local GOLD = { 0.96, 0.77, 0.26, 1 }
local GOLD_DIM = { 0.24, 0.19, 0.08, 1 }

local NATIVE_SCALE_EPSILON = 0.001
local STEP_INTERVAL = 0.35
local MAX_STALL = 4
local MAX_ATTACH_SEND = _G.ATTACHMENTS_MAX_SEND or 12
local MAX_ATTACH_RECV = _G.ATTACHMENTS_MAX_RECEIVE or 12

local FILTERS = {
  { key = "all", label = "All" },
  { key = "sold", label = "Sold" },
  { key = "bought", label = "Bought" },
  { key = "cancelled", label = "Cancelled" },
  { key = "expired", label = "Expired" },
  { key = "other", label = "Other" },
}

local KIND_LABEL = {
  sold = "Sold",
  bought = "Bought",
  cancelled = "Cancelled",
  expired = "Expired",
  other = "Other",
}

local KIND_COLOR = {
  sold = "|cff2ecc71",
  bought = "|cff5dade2",
  cancelled = "|cff95a5a6",
  expired = "|cfff39c12",
  other = "|cffb2b6c2",
}

Mail.isOpen = false
Mail.view = "inbox"       -- "inbox" | "send"
Mail.filter = "all"
Mail.query = ""
Mail.sendMode = "gold"    -- "gold" | "cod"
Mail._switchingMail = false
Mail._nativeHidden = false
Mail._nativeScale = 1
Mail._requestedInbox = false
Mail.sweep = {
  active = false,
  filter = "all",
  total = 0,
  done = 0,
  gold = 0,
  codSkipped = 0,
  skipped = {},
  stallKey = nil,
  stallCount = 0,
  nextStepAt = 0,
  wakePending = false,
}

local function MakeBackdrop(frame, bg, border)
  if not frame.SetBackdrop then
    Mixin(frame, BackdropTemplateMixin)
  end
  frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
  })
  frame:SetBackdropColor(unpack(bg or BG_PANEL))
  frame:SetBackdropBorderColor(unpack(border or BORDER))
end

local function MakeButton(parent, label, width, height, onClick, isGold)
  local btn = CreateFrame("Button", nil, parent)
  btn:SetSize(width, height or 24)
  MakeBackdrop(btn, isGold and GOLD or BG_ROW, isGold and GOLD or BORDER)
  local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  txt:SetPoint("CENTER")
  txt:SetText(label)
  if isGold then
    txt:SetTextColor(0.08, 0.08, 0.08)
  else
    txt:SetTextColor(0.92, 0.93, 0.96)
  end
  btn.text = txt
  btn:SetScript("OnClick", onClick)
  btn:SetScript("OnEnter", function(self) self:SetAlpha(0.86) end)
  btn:SetScript("OnLeave", function(self) self:SetAlpha(1.0) end)
  return btn
end

local function MakeLabel(parent, text, sizeObj)
  local fs = parent:CreateFontString(nil, "OVERLAY", sizeObj or "GameFontNormalSmall")
  fs:SetText(text)
  return fs
end

local function MakeEditBox(parent, width, height, onChanged, onEnter)
  local wrap = CreateFrame("Frame", nil, parent)
  wrap:SetSize(width, height or 26)
  MakeBackdrop(wrap, BG_INPUT, BORDER)
  local eb = CreateFrame("EditBox", nil, wrap)
  eb:SetPoint("LEFT", 10, 0)
  eb:SetPoint("RIGHT", -10, 0)
  eb:SetHeight((height or 26) - 4)
  eb:SetFontObject(ChatFontNormal)
  eb:SetAutoFocus(false)
  eb:SetTextColor(0.95, 0.96, 0.98)
  eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  eb:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    if onEnter then onEnter(self:GetText()) end
  end)
  if onChanged then
    eb:SetScript("OnTextChanged", function(self, userInput)
      if onChanged then onChanged(self:GetText(), userInput) end
    end)
  end
  wrap.eb = eb
  wrap:EnableMouse(true)
  wrap:SetScript("OnMouseDown", function() eb:SetFocus() end)
  return wrap
end

local function Trim(s)
  return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ShortText(s, maxLen)
  s = tostring(s or "")
  if #s > maxLen then
    return s:sub(1, maxLen - 2) .. ".."
  end
  return s
end

local function FormatExpiry(daysLeft)
  local d = tonumber(daysLeft) or 0
  if d >= 1 then
    return string.format("%d days", math.floor(d + 0.5))
  elseif d > 0 then
    return "< 1 day"
  end
  return "-"
end

local function FormatRelativeAge(ts)
  local t = tonumber(ts) or 0
  if t <= 0 then return "" end
  local diff = math.max(0, time() - t)
  if diff < 86400 then return "today" end
  local days = math.floor(diff / 86400)
  if days == 1 then return "1d ago" end
  return string.format("%dd ago", days)
end

local function ClassHexColor(classFile)
  local colors = _G.RAID_CLASS_COLORS
  local c = colors and classFile and colors[classFile]
  if c and c.r then
    return string.format("|cff%02x%02x%02x", math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255))
  end
  return "|cffe6e8ef"
end

local function GetCurrentPlayerKey()
  local name, realm = nil, nil
  if UnitFullName then
    name, realm = UnitFullName("player")
  end
  if not name and UnitName then
    name = UnitName("player")
  end
  if not name then return "" end
  if realm and realm ~= "" then
    return (name .. "-" .. realm):lower()
  end
  return name:lower()
end

local function NormalizeContactKey(name)
  return Trim(name):gsub("%s+", "-"):lower()
end

local function RecordRecentContact(recipient)
  local clean = Trim(recipient)
  if clean == "" or not NS.db then return end
  if type(NS.db.mailRecent) ~= "table" then NS.db.mailRecent = {} end
  local key = NormalizeContactKey(clean)
  local existing = NS.db.mailRecent[key]
  if type(existing) == "table" then
    existing.name = clean
    existing.count = (tonumber(existing.count) or 0) + 1
    existing.ts = time()
  else
    NS.db.mailRecent[key] = {
      name = clean,
      count = 1,
      ts = time(),
    }
  end
end

local function MailCommandPending()
  if C_Mail and type(C_Mail.IsCommandPending) == "function" then
    local ok, pending = pcall(C_Mail.IsCommandPending)
    if ok then return pending == true end
  end
  return false
end

local function SyncBlizzardTab(tabIndex)
  if type(_G.MailFrameTab_OnClick) ~= "function" then return end
  local btn = _G["MailFrameTab" .. tostring(tabIndex)]
  pcall(_G.MailFrameTab_OnClick, btn, tabIndex)
end

-- ---------- Native MailFrame Zero-Taint Takeover ----------
function Mail:_RestoreNativeFrame()
  local mf = _G.MailFrame
  if mf and self._nativeHidden and mf.SetScale then
    pcall(mf.SetScale, mf, self._nativeScale or 1)
  end
  self._nativeHidden = false
end

function Mail:_ShrinkNativeFrame()
  local mf = _G.MailFrame
  if not mf then return end
  if mf.GetScale then
    local s = mf:GetScale() or 1
    self._nativeScale = (s >= 0.5) and s or 1
  end
  if mf.Show then pcall(mf.Show, mf) end
  if mf.SetScale then pcall(mf.SetScale, mf, NATIVE_SCALE_EPSILON) end
  self._nativeHidden = true
end

function Mail:AttachBlizzardButton()
  if self.blizzSwitchBtn then return true end
  local mf = _G.MailFrame
  if not mf then return false end
  local btn = MakeButton(mf, "|cffffd100GoblinPi Mail|r", 104, 22, function()
    Mail:OpenMailboxView()
  end, false)
  btn:SetPoint("TOPRIGHT", mf, "TOPRIGHT", -32, -2)
  btn:SetFrameLevel((mf:GetFrameLevel() or 1) + 10)
  self.blizzSwitchBtn = btn
  return true
end

function Mail:OpenMailboxView()
  if not self.isOpen then return false end
  if not self.frame then self:CreateFrame() end
  self:AttachBlizzardButton()
  self._switchingMail = true
  self:_ShrinkNativeFrame()
  self:SetView(self.view or "inbox")
  self.frame:Show()
  if not self._requestedInbox and GetInboxNumItems then
    local shown = GetInboxNumItems() or 0
    if shown == 0 and CheckInbox then
      self._requestedInbox = true
      pcall(CheckInbox)
    end
  end
  self._switchingMail = false
  self:Refresh()
  return true
end

function Mail:ShowBlizzardMail()
  self._switchingMail = true
  self:StopSweep()
  self:CloseContacts()
  if self.frame and self.frame:IsShown() then
    self.frame:Hide()
  end
  self:_RestoreNativeFrame()
  if _G.MailFrame and _G.MailFrame.Show then
    pcall(_G.MailFrame.Show, _G.MailFrame)
  end
  self._switchingMail = false
end

function Mail:Toggle()
  if not self.frame then self:CreateFrame() end
  if self.frame:IsShown() then
    self.frame:Hide()
  elseif self.isOpen then
    self:OpenMailboxView()
  else
    NS:Print("Open a mailbox first to use GoblinPi Mailbox.")
  end
end

-- ---------- Inbox Reader & Classifier ----------
function Mail:ReadInbox()
  local entries = {}
  local totals = {
    all = 0, sold = 0, bought = 0, cancelled = 0, expired = 0, other = 0,
    items = 0, gold = 0, cod = 0, collectable = 0,
  }
  if not GetInboxNumItems or not GetInboxHeaderInfo then
    return entries, totals, 0, 0
  end
  -- Do NOT clamp to 50: WoW Forever supports up to 100 mails per page.
  local okCnt, shown, totalOnServer = pcall(GetInboxNumItems)
  if not okCnt then return entries, totals, 0, 0 end
  shown = math.max(0, tonumber(shown) or 0)
  totalOnServer = math.max(shown, tonumber(totalOnServer) or shown)

  for i = 1, shown do
    local okHdr, packageIcon, stationeryIcon, sender, subject, money, codAmount, daysLeft, itemCount = pcall(GetInboxHeaderInfo, i)
    if okHdr then
      money = tonumber(money) or 0
      codAmount = tonumber(codAmount) or 0
      itemCount = tonumber(itemCount) or 0
      local subjL = tostring(subject or ""):lower()

      local invType, invItemName = nil, nil
      if GetInboxInvoiceInfo then
        local okInv, it, iname = pcall(GetInboxInvoiceInfo, i)
        if okInv then
          invType = it
          invItemName = iname
        end
      end

      local kind = "other"
      if invType == "seller" or invType == "seller_temp_invoice" or subjL:find("auction successful", 1, true) then
        kind = "sold"
      elseif invType == "buyer" or subjL:find("auction won", 1, true) then
        kind = "bought"
      elseif subjL:find("auction cancel", 1, true) then
        kind = "cancelled"
      elseif subjL:find("auction expired", 1, true) then
        kind = "expired"
      end

      local firstTex, firstName = nil, nil
      local attachNames = {}
      if itemCount > 0 and GetInboxItem then
        for a = 1, MAX_ATTACH_RECV do
          local okIt, aName, _, aTex, aCount = pcall(GetInboxItem, i, a)
          if okIt and aName then
            if not firstName then
              firstName = aName
              firstTex = aTex
            end
            local cnt = tonumber(aCount) or 1
            table.insert(attachNames, cnt > 1 and (aName .. " x" .. cnt) or aName)
          end
        end
      end

      local displayTitle = firstName or invItemName or (subject and subject ~= "" and subject) or "(No Subject)"
      if itemCount > 1 then
        displayTitle = displayTitle .. "  +" .. tostring(itemCount - 1)
      end
      local icon = firstTex or packageIcon or stationeryIcon or "Interface\\Icons\\INV_Letter_15"
      local isCOD = codAmount > 0
      local collectable = (not isCOD) and (money > 0 or itemCount > 0)
      local fp = string.format("%s|%s|%d|%d|%d|%.2f", tostring(sender or ""), tostring(subject or ""), money, codAmount, itemCount, tonumber(daysLeft) or 0)

      local e = {
        index = i,
        fp = fp,
        kind = kind,
        title = displayTitle,
        subject = tostring(subject or ""),
        sender = tostring(sender or "Unknown"),
        icon = icon,
        money = money,
        cod = codAmount,
        isCOD = isCOD,
        itemCount = itemCount,
        attachNames = attachNames,
        daysLeft = tonumber(daysLeft) or 0,
        collectable = collectable,
      }
      table.insert(entries, e)

      totals.all = totals.all + 1
      totals[kind] = (totals[kind] or 0) + 1
      totals.items = totals.items + itemCount
      if isCOD then
        totals.cod = totals.cod + 1
      else
        totals.gold = totals.gold + money
        if collectable then totals.collectable = totals.collectable + 1 end
      end
    end
  end
  return entries, totals, shown, totalOnServer
end

function Mail:MatchesFilter(entry, filterKey, query)
  if filterKey and filterKey ~= "all" and entry.kind ~= filterKey then
    return false
  end
  local q = Trim(query):lower()
  if q ~= "" then
    local hay = (entry.title .. " " .. entry.sender .. " " .. entry.subject):lower()
    if not hay:find(q, 1, true) then
      return false
    end
  end
  return true
end

-- ---------- Safe Async Sweep Engine ----------
function Mail:StopSweep(silent)
  local wasActive = self.sweep.active
  self.sweep.active = false
  self.sweep.wakePending = false
  self.sweep.skipped = {}
  self.sweep.stallKey = nil
  self.sweep.stallCount = 0
  if wasActive and not silent then
    NS:Print("Mailbox sweep stopped.")
  end
  if self.frame and self.frame:IsShown() then
    self:RefreshInbox()
  end
end

function Mail:StartSweep()
  if not self.isOpen then
    NS:Print("Open a mailbox first.")
    return
  end
  if self.sweep.active then
    self:StopSweep()
    return
  end
  local entries = self:ReadInbox()
  local count = 0
  local codCount = 0
  for _, e in ipairs(entries) do
    if self:MatchesFilter(e, self.filter, self.query) then
      if e.isCOD then
        codCount = codCount + 1
      elseif e.collectable then
        count = count + 1
      end
    end
  end
  if count == 0 then
    if codCount > 0 then
      NS:Print(string.format("Nothing auto-collectable (%d COD mail left untouched for safety).", codCount))
    else
      NS:Print("Nothing to collect for the current filter.")
    end
    return
  end

  self.sweep.active = true
  self.sweep.filter = self.filter
  self.sweep.query = self.query
  self.sweep.total = count
  self.sweep.done = 0
  self.sweep.gold = 0
  self.sweep.codSkipped = codCount
  self.sweep.skipped = {}
  self.sweep.stallKey = nil
  self.sweep.stallCount = 0
  self.sweep.nextStepAt = 0
  self.sweep.wakePending = false
  self:RefreshInbox()
end

function Mail:TakeOneMail(entry)
  if not entry then return false end
  if entry.isCOD then
    NS:Print("COD mail must be accepted in Blizzard Mail for safety.")
    return false
  end
  if NS.Accounting and NS.Accounting.CaptureMailSale then
    NS.Accounting:CaptureMailSale(entry.index)
  end
  if AutoLootMailItem then
    pcall(AutoLootMailItem, entry.index)
    return true
  elseif entry.money > 0 and TakeInboxMoney then
    pcall(TakeInboxMoney, entry.index)
    return true
  elseif entry.itemCount > 0 and TakeInboxItem then
    pcall(TakeInboxItem, entry.index, 1)
    return true
  end
  return false
end

function Mail:_StepSweep()
  local sw = self.sweep
  if not sw.active then return end
  if not self.isOpen then
    self:StopSweep(true)
    return
  end
  if MailCommandPending() then
    sw.nextStepAt = (GetTime and GetTime() or time()) + 0.18
    return
  end

  -- Re-read inbox every step and pick the HIGHEST matching collectable index (top-down)
  local entries = self:ReadInbox()
  local pick = nil
  local remainingCOD = 0
  for i = #entries, 1, -1 do
    local e = entries[i]
    if self:MatchesFilter(e, sw.filter, sw.query) then
      if e.isCOD then
        remainingCOD = remainingCOD + 1
      elseif e.collectable and not sw.skipped[e.fp] then
        pick = e
        break
      end
    end
  end

  if not pick then
    local done, gold = sw.done, sw.gold
    local codSkipped = math.max(sw.codSkipped or 0, remainingCOD)
    sw.active = false
    sw.skipped = {}
    sw.stallKey = nil
    sw.stallCount = 0
    local msg = string.format("Mailbox sweep done: %d letter(s) collected", done)
    if gold > 0 then
      msg = msg .. " · " .. NS:FormatMoney(gold)
    end
    if codSkipped > 0 then
      msg = msg .. string.format(" (%d COD skipped)", codSkipped)
    end
    NS:Print(msg .. ".")
    self:RefreshInbox()
    return
  end

  if sw.stallKey == pick.fp then
    sw.stallCount = sw.stallCount + 1
    if sw.stallCount >= MAX_STALL then
      sw.skipped[pick.fp] = true
      sw.stallKey = nil
      sw.stallCount = 0
      NS:Print("Skipped stuck mail: " .. tostring(pick.title) .. " (bags full or unique item?).")
      sw.nextStepAt = (GetTime and GetTime() or time()) + 0.05
      return
    end
  else
    sw.stallKey = pick.fp
    sw.stallCount = 0
  end

  local tookGold = pick.money or 0
  if self:TakeOneMail(pick) then
    sw.done = sw.done + 1
    sw.gold = sw.gold + tookGold
  end
  sw.nextStepAt = (GetTime and GetTime() or time()) + STEP_INTERVAL
  self:RefreshInbox()
end

-- ---------- Contacts Floating Popup ----------
function Mail:CloseContacts()
  if self.contactsPopup then self.contactsPopup:Hide() end
  if self.contactsCatcher then self.contactsCatcher:Hide() end
end

function Mail:_BuildContactsPopup()
  if self.contactsPopup then return end

  local catcher = CreateFrame("Button", "GoblinPiMailContactsCatcher", UIParent)
  catcher:SetAllPoints(UIParent)
  catcher:SetFrameStrata("DIALOG")
  catcher:SetFrameLevel(40)
  catcher:SetScript("OnClick", function() Mail:CloseContacts() end)
  catcher:Hide()
  self.contactsCatcher = catcher

  local pop = CreateFrame("Frame", "GoblinPiMailContactsPopup", self.frame)
  pop:SetSize(492, 336)
  pop:SetFrameStrata("FULLSCREEN_DIALOG")
  pop:SetFrameLevel(50)
  MakeBackdrop(pop, BG_DARK, GOLD)
  pop:Hide()
  self.contactsPopup = pop

  local sf = CreateFrame("ScrollFrame", nil, pop, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 8, -8)
  sf:SetPoint("BOTTOMRIGHT", -24, 28)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(454, 1)
  sf:SetScrollChild(content)
  self.contactsContent = content
  self.contactsRows = {}
  self.contactsHeaders = {}

  local hint = MakeLabel(pop, "Click a name to send to it. Right-click to pin it to the top.", "GameFontNormalSmall")
  hint:SetPoint("BOTTOMLEFT", 10, 8)
  hint:SetTextColor(0.62, 0.65, 0.72)

  local clearBtn = MakeButton(pop, "Clear Recent", 82, 18, function()
    if NS.db then NS.db.mailRecent = {} end
    Mail:RefreshContacts()
  end, false)
  clearBtn:SetPoint("BOTTOMRIGHT", -10, 5)
end

function Mail:ToggleContacts()
  self:_BuildContactsPopup()
  if self.contactsPopup:IsShown() then
    self:CloseContacts()
    return
  end
  self.contactsPopup:ClearAllPoints()
  self.contactsPopup:SetPoint("TOPLEFT", self.sendToWrap, "BOTTOMLEFT", 0, -4)
  if C_GuildInfo and C_GuildInfo.GuildRoster then
    pcall(C_GuildInfo.GuildRoster)
  elseif GuildRoster then
    pcall(GuildRoster)
  end
  self:RefreshContacts()
  self.contactsCatcher:Show()
  self.contactsPopup:Show()
end

function Mail:RefreshContacts()
  if not self.contactsPopup then return end
  local content = self.contactsContent
  for _, r in ipairs(self.contactsRows) do r:Hide() end
  for _, h in ipairs(self.contactsHeaders) do h:Hide() end

  local filter = Trim(self.sendToWrap and self.sendToWrap.eb:GetText() or ""):lower()
  local curKey = GetCurrentPlayerKey()
  local pinned = (NS.db and NS.db.mailPinned) or {}
  local alts = (NS.db and NS.db.mailAlts) or {}
  local recent = (NS.db and NS.db.mailRecent) or {}

  local function matches(name, extra)
    if filter == "" then return true end
    local hay = (tostring(name or "") .. " " .. tostring(extra or "")):lower()
    return hay:find(filter, 1, true) ~= nil
  end

  local sections = {}

  -- 1. PINNED
  local pinList = {}
  for k, val in pairs(pinned) do
    local nm = type(val) == "string" and val or tostring(k)
    if matches(nm, "pinned") then
      table.insert(pinList, { name = nm, label = nm, meta = "Pinned", color = "|cffffd100" })
    end
  end
  table.sort(pinList, function(a, b) return a.name:lower() < b.name:lower() end)
  if #pinList > 0 then
    table.insert(sections, { title = "PINNED", rows = pinList })
  end

  -- 2. RECENT
  local recList = {}
  for _, info in pairs(recent) do
    if type(info) == "table" and info.name and matches(info.name, "recent") then
      local cnt = tonumber(info.count) or 1
      local age = FormatRelativeAge(info.ts)
      local meta = string.format("Sent %d time%s%s", cnt, cnt == 1 and "" or "s", age ~= "" and (" · " .. age) or "")
      table.insert(recList, {
        name = info.name,
        label = info.name,
        meta = meta,
        color = "|cfff5c542",
        ts = tonumber(info.ts) or 0,
      })
    end
  end
  table.sort(recList, function(a, b) return (a.ts or 0) > (b.ts or 0) end)
  if #recList > 0 then
    table.insert(sections, { title = "RECENT", rows = recList })
  end

  -- 3. YOUR CHARACTERS
  local altList = {}
  for key, info in pairs(alts) do
    if type(info) == "table" and key:lower() ~= curKey then
      local disp = info.displayName or info.name or key
      if matches(disp, info.className or "") or matches(info.name or "", "") then
        table.insert(altList, {
          name = info.name or key,
          label = disp,
          meta = string.format("Your character · %d %s", tonumber(info.level) or 1, tostring(info.className or "")),
          color = ClassHexColor(info.class),
        })
      end
    end
  end
  table.sort(altList, function(a, b) return a.label:lower() < b.label:lower() end)
  if #altList > 0 then
    table.insert(sections, { title = "YOUR CHARACTERS", rows = altList })
  end

  -- 4. GUILD
  local guildList = {}
  local guildTotal = 0
  if GetNumGuildMembers and GetGuildRosterInfo then
    local okN, numTotal = pcall(GetNumGuildMembers)
    if okN and numTotal and numTotal > 0 then
      guildTotal = numTotal
      for i = 1, numTotal do
        local okG, gName, rankName, _, level, classDisplay, _, _, _, _, _, classFile = pcall(GetGuildRosterInfo, i)
        if okG and gName and gName ~= "" and gName:lower() ~= curKey then
          local short = gName:match("^([^%-]+)") or gName
          local shownName = gName:gsub("%-", " ")
          if matches(shownName, (rankName or "") .. " " .. (classDisplay or "")) or matches(short, "") then
            table.insert(guildList, {
              name = gName,
              label = shownName,
              meta = string.format("%s · %d %s", tostring(rankName or "Member"), tonumber(level) or 1, tostring(classDisplay or "")),
              color = ClassHexColor(classFile),
            })
          end
        end
      end
    end
  end
  table.sort(guildList, function(a, b) return a.label:lower() < b.label:lower() end)
  if #guildList > 0 then
    local cap = (filter == "") and 25 or 60
    local shownRows = {}
    for i = 1, math.min(#guildList, cap) do
      shownRows[i] = guildList[i]
    end
    local hdrText = string.format("GUILD · showing %d of %d, type to narrow", #shownRows, guildTotal > 0 and guildTotal or #guildList)
    table.insert(sections, { title = hdrText, rows = shownRows })
  end

  local y = -2
  local hIdx, rIdx = 0, 0
  for _, sec in ipairs(sections) do
    hIdx = hIdx + 1
    local hf = self.contactsHeaders[hIdx]
    if not hf then
      hf = MakeLabel(content, "", "GameFontNormalSmall")
      hf:SetTextColor(0.60, 0.63, 0.70)
      self.contactsHeaders[hIdx] = hf
    end
    hf:ClearAllPoints()
    hf:SetPoint("TOPLEFT", 6, y)
    hf:SetText(sec.title)
    hf:Show()
    y = y - 18

    for _, item in ipairs(sec.rows) do
      rIdx = rIdx + 1
      local rf = self.contactsRows[rIdx]
      if not rf then
        rf = CreateFrame("Button", nil, content)
        rf:SetSize(450, 26)
        rf:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        MakeBackdrop(rf, BG_ROW, BORDER)
        local nLbl = MakeLabel(rf, "", "GameFontNormalSmall")
        nLbl:SetPoint("LEFT", 10, 0)
        nLbl:SetWidth(210)
        nLbl:SetJustifyH("LEFT")
        local mLbl = MakeLabel(rf, "", "GameFontNormalSmall")
        mLbl:SetPoint("RIGHT", -10, 0)
        mLbl:SetWidth(220)
        mLbl:SetJustifyH("RIGHT")
        mLbl:SetTextColor(0.66, 0.69, 0.76)
        rf._name = nLbl
        rf._meta = mLbl
        rf:SetScript("OnEnter", function(s) s:SetBackdropBorderColor(unpack(GOLD)) end)
        rf:SetScript("OnLeave", function(s) s:SetBackdropBorderColor(unpack(BORDER)) end)
        self.contactsRows[rIdx] = rf
      end
      rf:ClearAllPoints()
      rf:SetPoint("TOPLEFT", 2, y)
      rf._name:SetText((item.color or "|cffe6e8ef") .. ShortText(item.label, 30) .. "|r")
      rf._meta:SetText(item.meta or "")
      rf:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
          if not NS.db then return end
          if type(NS.db.mailPinned) ~= "table" then NS.db.mailPinned = {} end
          local pk = NormalizeContactKey(item.name)
          if NS.db.mailPinned[pk] then
            NS.db.mailPinned[pk] = nil
          else
            NS.db.mailPinned[pk] = item.name
          end
          Mail:RefreshContacts()
        else
          Mail.sendToWrap.eb:SetText(item.name)
          Mail:CloseContacts()
        end
      end)
      rf:Show()
      y = y - 28
    end
    y = y - 6
  end

  if rIdx == 0 then
    hIdx = hIdx + 1
    local hf = self.contactsHeaders[hIdx]
    if not hf then
      hf = MakeLabel(content, "", "GameFontNormalSmall")
      hf:SetTextColor(0.60, 0.63, 0.70)
      self.contactsHeaders[hIdx] = hf
    end
    hf:ClearAllPoints()
    hf:SetPoint("TOPLEFT", 8, -10)
    hf:SetText("No matching contacts. Type a character name directly.")
    hf:Show()
    y = -40
  end

  content:SetHeight(math.max(60, -y + 8))
end

-- ---------- Frame Construction ----------
function Mail:CreateFrame()
  if self.frame then return end
  local cfg = (NS.db and NS.db.mailUI) or {}

  local f = CreateFrame("Frame", "GoblinPiMailboxFrame", UIParent)
  f:SetSize(680, 560)
  f:SetPoint(cfg.point or "CENTER", UIParent, cfg.point or "CENTER", cfg.x or 0, cfg.y or 0)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, _, x, y = self:GetPoint()
    if NS.db and NS.db.mailUI then
      NS.db.mailUI.point = p
      NS.db.mailUI.x = x
      NS.db.mailUI.y = y
    end
  end)
  f:SetFrameStrata("HIGH")
  MakeBackdrop(f, BG_DARK, BORDER)
  f:Hide()
  self.frame = f

  f:HookScript("OnHide", function()
    Mail:CloseContacts()
    if Mail.isOpen and not Mail._switchingMail then
      Mail:StopSweep(true)
      Mail:_RestoreNativeFrame()
      if CloseMail then
        pcall(CloseMail)
      end
    end
  end)

  -- Top Header Bar (42px)
  local top = CreateFrame("Frame", nil, f)
  top:SetPoint("TOPLEFT", 0, 0)
  top:SetPoint("TOPRIGHT", 0, 0)
  top:SetHeight(42)
  MakeBackdrop(top, BG_PANEL, BORDER)

  local title = MakeLabel(top, "|cffffd100Mailbox|r", "GameFontNormalLarge")
  title:SetPoint("LEFT", 16, 0)

  local inboxTabBtn = MakeButton(top, "Inbox", 96, 26, function() Mail:SetView("inbox") end, false)
  inboxTabBtn:SetPoint("LEFT", title, "RIGHT", 20, 0)
  local inboxLine = inboxTabBtn:CreateTexture(nil, "OVERLAY")
  inboxLine:SetHeight(2)
  inboxLine:SetPoint("BOTTOMLEFT", 0, 0)
  inboxLine:SetPoint("BOTTOMRIGHT", 0, 0)
  inboxLine:SetColorTexture(unpack(GOLD))
  inboxTabBtn._line = inboxLine

  local sendTabBtn = MakeButton(top, "Send Mail", 104, 26, function() Mail:SetView("send") end, false)
  sendTabBtn:SetPoint("LEFT", inboxTabBtn, "RIGHT", 6, 0)
  local sendLine = sendTabBtn:CreateTexture(nil, "OVERLAY")
  sendLine:SetHeight(2)
  sendLine:SetPoint("BOTTOMLEFT", 0, 0)
  sendLine:SetPoint("BOTTOMRIGHT", 0, 0)
  sendLine:SetColorTexture(unpack(GOLD))
  sendTabBtn._line = sendLine

  self.topTabs = { inbox = inboxTabBtn, send = sendTabBtn }

  local closeBtn = MakeButton(top, "|cffff5555X|r", 28, 24, function() f:Hide() end, false)
  closeBtn:SetPoint("RIGHT", -10, 0)

  -- View Containers
  local inboxPanel = CreateFrame("Frame", nil, f)
  inboxPanel:SetPoint("TOPLEFT", 14, -50)
  inboxPanel:SetPoint("BOTTOMRIGHT", -14, 14)
  self.inboxPanel = inboxPanel

  local sendPanel = CreateFrame("Frame", nil, f)
  sendPanel:SetPoint("TOPLEFT", 14, -50)
  sendPanel:SetPoint("BOTTOMRIGHT", -14, 14)
  sendPanel:Hide()
  self.sendPanel = sendPanel

  self:_BuildInboxPanel(inboxPanel)
  self:_BuildSendPanel(sendPanel)

  -- Async sweep ticker
  f:SetScript("OnUpdate", function()
    if not Mail.sweep.active then return end
    local now = GetTime and GetTime() or time()
    if Mail.sweep.wakePending or now >= (Mail.sweep.nextStepAt or 0) then
      Mail.sweep.wakePending = false
      Mail:_StepSweep()
    end
  end)
end

function Mail:_BuildInboxPanel(panel)
  local sub = MakeLabel(panel, "Click a mail to collect it, or collect a whole kind at once — sales, buys, cancellations or expiries.")
  sub:SetPoint("TOPLEFT", 2, -2)
  sub:SetTextColor(0.68, 0.71, 0.78)

  -- Search & Filter Card
  local filterCard = CreateFrame("Frame", nil, panel)
  filterCard:SetPoint("TOPLEFT", 0, -24)
  filterCard:SetPoint("TOPRIGHT", 0, -24)
  filterCard:SetHeight(78)
  MakeBackdrop(filterCard, BG_PANEL, BORDER)

  local searchWrap = MakeEditBox(filterCard, 632, 28, function(val)
    Mail.query = tostring(val or "")
    Mail:RefreshInbox()
  end)
  searchWrap:SetPoint("TOPLEFT", 10, -10)
  local searchPH = MakeLabel(searchWrap, "Search items, senders, subjects...", "GameFontNormalSmall")
  searchPH:SetPoint("LEFT", 12, 0)
  searchPH:SetTextColor(0.45, 0.48, 0.54)
  searchWrap.eb:HookScript("OnTextChanged", function(self)
    searchPH:SetShown((self:GetText() or "") == "")
  end)

  self.filterBtns = {}
  local prev = nil
  for _, fk in ipairs(FILTERS) do
    local fb = MakeButton(filterCard, fk.label, 96, 26, function()
      Mail.filter = fk.key
      Mail:RefreshInbox()
    end, false)
    if not prev then
      fb:SetPoint("TOPLEFT", 10, -44)
    else
      fb:SetPoint("LEFT", prev, "RIGHT", 6, 0)
    end
    self.filterBtns[fk.key] = fb
    prev = fb
  end

  -- Inbox Table Card
  local tableCard = CreateFrame("Frame", nil, panel)
  tableCard:SetPoint("TOPLEFT", filterCard, "BOTTOMLEFT", 0, -10)
  tableCard:SetPoint("TOPRIGHT", filterCard, "BOTTOMRIGHT", 0, -10)
  tableCard:SetPoint("BOTTOMLEFT", 0, 82)
  tableCard:SetPoint("BOTTOMRIGHT", 0, 82)
  MakeBackdrop(tableCard, BG_PANEL, BORDER)

  local tblTitle = MakeLabel(tableCard, "Inbox", "GameFontNormal")
  tblTitle:SetPoint("TOPLEFT", 12, -10)
  tblTitle:SetTextColor(0.95, 0.96, 0.98)

  local hdr = CreateFrame("Frame", nil, tableCard)
  hdr:SetPoint("TOPLEFT", 10, -30)
  hdr:SetPoint("TOPRIGHT", -10, -30)
  hdr:SetHeight(20)
  MakeBackdrop(hdr, BG_DARK, BORDER)

  local cols = {
    { text = "Mail", x = 36, w = 230, j = "LEFT" },
    { text = "Type", x = 272, w = 78, j = "LEFT" },
    { text = "From", x = 356, w = 104, j = "LEFT" },
    { text = "Expires", x = 466, w = 62, j = "LEFT" },
    { text = "Gold", x = 532, w = 90, j = "RIGHT" },
  }
  for _, c in ipairs(cols) do
    local fs = MakeLabel(hdr, c.text, "GameFontNormalSmall")
    fs:SetPoint("LEFT", c.x, 0)
    fs:SetWidth(c.w)
    fs:SetJustifyH(c.j)
    fs:SetTextColor(0.60, 0.63, 0.70)
  end

  local sf = CreateFrame("ScrollFrame", nil, tableCard, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 10, -54)
  sf:SetPoint("BOTTOMRIGHT", -24, 8)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(614, 1)
  sf:SetScrollChild(content)
  self.inboxContent = content
  self.inboxRows = {}

  local emptyLbl = MakeLabel(content, "Your inbox is empty.", "GameFontNormalSmall")
  emptyLbl:SetPoint("TOPLEFT", 12, -12)
  emptyLbl:SetTextColor(0.60, 0.63, 0.70)
  self.inboxEmptyLbl = emptyLbl

  -- Summary Bar
  local sumBar = CreateFrame("Frame", nil, panel)
  sumBar:SetPoint("BOTTOMLEFT", 0, 44)
  sumBar:SetPoint("BOTTOMRIGHT", 0, 44)
  sumBar:SetHeight(30)
  MakeBackdrop(sumBar, BG_PANEL, BORDER)

  self.sumLeft = MakeLabel(sumBar, "Showing 0 of 0 mail", "GameFontNormalSmall")
  self.sumLeft:SetPoint("LEFT", 12, 0)
  self.sumMid = MakeLabel(sumBar, "0 items", "GameFontNormalSmall")
  self.sumMid:SetPoint("CENTER", 0, 0)
  self.sumMid:SetTextColor(0.75, 0.78, 0.84)
  self.sumRight = MakeLabel(sumBar, "Gold to collect: 0c", "GameFontNormalSmall")
  self.sumRight:SetPoint("RIGHT", -12, 0)

  -- Footer Action Buttons
  self.openAllBtn = MakeButton(panel, "Open all mail (0)", 220, 32, function()
    Mail:StartSweep()
  end, true)
  self.openAllBtn:SetPoint("BOTTOMLEFT", 0, 4)

  local blizzBtn = MakeButton(panel, "Blizzard Mail", 126, 32, function()
    Mail:ShowBlizzardMail()
  end, false)
  blizzBtn:SetPoint("BOTTOMRIGHT", 0, 4)
end

function Mail:_BuildSendPanel(panel)
  local sub = MakeLabel(panel, "Write a letter and send it from here. Add gold, or charge for what you attach with C.O.D.")
  sub:SetPoint("TOPLEFT", 2, -2)
  sub:SetTextColor(0.68, 0.71, 0.78)

  -- Compose Card
  local comp = CreateFrame("Frame", nil, panel)
  comp:SetPoint("TOPLEFT", 0, -24)
  comp:SetPoint("TOPRIGHT", 0, -24)
  comp:SetHeight(274)
  MakeBackdrop(comp, BG_PANEL, BORDER)

  local lblTo = MakeLabel(comp, "To", "GameFontNormalSmall")
  lblTo:SetPoint("TOPLEFT", 14, -18)
  lblTo:SetTextColor(0.72, 0.75, 0.82)

  local toWrap = MakeEditBox(comp, 474, 28, function(_, userInput)
    if userInput and Mail.contactsPopup and Mail.contactsPopup:IsShown() then
      Mail:RefreshContacts()
    end
  end)
  toWrap:SetPoint("TOPLEFT", 74, -10)
  self.sendToWrap = toWrap

  local contactsBtn = MakeButton(comp, "Contacts", 84, 28, function()
    Mail:ToggleContacts()
  end, false)
  contactsBtn:SetPoint("LEFT", toWrap, "RIGHT", 8, 0)

  local lblSubj = MakeLabel(comp, "Subject", "GameFontNormalSmall")
  lblSubj:SetPoint("TOPLEFT", 14, -54)
  lblSubj:SetTextColor(0.72, 0.75, 0.82)

  local subjWrap = MakeEditBox(comp, 566, 28)
  subjWrap:SetPoint("TOPLEFT", 74, -46)
  local subjPH = MakeLabel(subjWrap, "Filled in for you when something is attached", "GameFontNormalSmall")
  subjPH:SetPoint("LEFT", 12, 0)
  subjPH:SetTextColor(0.45, 0.48, 0.54)
  subjWrap.eb:HookScript("OnTextChanged", function(self)
    subjPH:SetShown((self:GetText() or "") == "")
  end)
  self.sendSubjWrap = subjWrap

  local lblMsg = MakeLabel(comp, "Message", "GameFontNormalSmall")
  lblMsg:SetPoint("TOPLEFT", 14, -90)
  lblMsg:SetTextColor(0.72, 0.75, 0.82)

  local msgWrap = CreateFrame("Frame", nil, comp)
  msgWrap:SetPoint("TOPLEFT", 74, -84)
  msgWrap:SetPoint("BOTTOMRIGHT", -12, 12)
  MakeBackdrop(msgWrap, BG_INPUT, BORDER)

  local msgSF = CreateFrame("ScrollFrame", nil, msgWrap, "UIPanelScrollFrameTemplate")
  msgSF:SetPoint("TOPLEFT", 8, -6)
  msgSF:SetPoint("BOTTOMRIGHT", -24, 6)

  local msgEB = CreateFrame("EditBox", nil, msgSF)
  msgEB:SetMultiLine(true)
  msgEB:SetAutoFocus(false)
  msgEB:SetFontObject(ChatFontNormal)
  msgEB:SetWidth(526)
  msgEB:SetHeight(160)
  msgEB:SetMaxLetters(500)
  msgEB:SetTextColor(0.95, 0.96, 0.98)
  msgEB:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  local msgPH = MakeLabel(msgWrap, "Optional", "GameFontNormalSmall")
  msgPH:SetPoint("TOPLEFT", 10, -8)
  msgPH:SetTextColor(0.45, 0.48, 0.54)
  msgEB:HookScript("OnTextChanged", function(self)
    msgPH:SetShown((self:GetText() or "") == "")
  end)
  msgSF:SetScrollChild(msgEB)
  msgWrap:EnableMouse(true)
  msgWrap:SetScript("OnMouseDown", function() msgEB:SetFocus() end)
  self.sendMsgEB = msgEB

  -- 12 Attachment Slots Card
  local attCard = CreateFrame("Frame", nil, panel)
  attCard:SetPoint("TOPLEFT", comp, "BOTTOMLEFT", 0, -10)
  attCard:SetPoint("TOPRIGHT", comp, "BOTTOMRIGHT", 0, -10)
  attCard:SetHeight(82)
  MakeBackdrop(attCard, BG_PANEL, BORDER)

  self.attachSlots = {}
  for idx = 1, MAX_ATTACH_SEND do
    local slot = CreateFrame("Button", nil, attCard)
    slot:SetSize(42, 42)
    slot:SetPoint("TOPLEFT", 14 + (idx - 1) * 52, -12)
    slot:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    MakeBackdrop(slot, BG_INPUT, BORDER)

    local icon = slot:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 3, -3)
    icon:SetPoint("BOTTOMRIGHT", -3, 3)
    icon:Hide()
    slot._icon = icon

    local cnt = slot:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    cnt:SetPoint("BOTTOMRIGHT", -3, 3)
    cnt:SetText("")
    slot._cnt = cnt

    slot:SetScript("OnClick", function(_, button)
      if not ClickSendMailItemButton then return end
      if button == "RightButton" then
        pcall(ClickSendMailItemButton, idx, true)
      else
        pcall(ClickSendMailItemButton, idx)
      end
      Mail:RefreshSend()
    end)
    slot:SetScript("OnReceiveDrag", function()
      if ClickSendMailItemButton then
        pcall(ClickSendMailItemButton, idx)
        Mail:RefreshSend()
      end
    end)
    slot:SetScript("OnEnter", function(self)
      self:SetBackdropBorderColor(unpack(GOLD))
      if GameTooltip and GetSendMailItem and GetSendMailItem(idx) then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSendMailItem(idx)
        GameTooltip:Show()
      end
    end)
    slot:SetScript("OnLeave", function(self)
      self:SetBackdropBorderColor(unpack(BORDER))
      if GameTooltip then GameTooltip:Hide() end
    end)
    self.attachSlots[idx] = slot
  end

  local attHint = MakeLabel(attCard, "Right-click an item in your bags to attach it, or drop it on a slot. Right-click a slot to take it back.", "GameFontNormalSmall")
  attHint:SetPoint("BOTTOMLEFT", 14, 8)
  attHint:SetTextColor(0.62, 0.65, 0.72)

  -- Gold / C.O.D. Bar
  local moneyBar = CreateFrame("Frame", nil, panel)
  moneyBar:SetPoint("TOPLEFT", attCard, "BOTTOMLEFT", 0, -10)
  moneyBar:SetPoint("TOPRIGHT", attCard, "BOTTOMRIGHT", 0, -10)
  moneyBar:SetHeight(42)
  MakeBackdrop(moneyBar, BG_PANEL, BORDER)

  local sendGoldBtn = MakeButton(moneyBar, "Send gold", 94, 26, function()
    Mail.sendMode = "gold"
    Mail:RefreshSend()
  end, false)
  sendGoldBtn:SetPoint("LEFT", 10, 0)
  local sgLine = sendGoldBtn:CreateTexture(nil, "OVERLAY")
  sgLine:SetHeight(2)
  sgLine:SetPoint("BOTTOMLEFT", 0, 0)
  sgLine:SetPoint("BOTTOMRIGHT", 0, 0)
  sgLine:SetColorTexture(unpack(GOLD))
  sendGoldBtn._line = sgLine

  local codBtn = MakeButton(moneyBar, "C.O.D.", 78, 26, function()
    Mail.sendMode = "cod"
    Mail:RefreshSend()
  end, false)
  codBtn:SetPoint("LEFT", sendGoldBtn, "RIGHT", 4, 0)
  local codLine = codBtn:CreateTexture(nil, "OVERLAY")
  codLine:SetHeight(2)
  codLine:SetPoint("BOTTOMLEFT", 0, 0)
  codLine:SetPoint("BOTTOMRIGHT", 0, 0)
  codLine:SetColorTexture(unpack(GOLD))
  codBtn._line = codLine

  self.sendGoldBtn = sendGoldBtn
  self.sendCodBtn = codBtn

  local moneyWrap = MakeEditBox(moneyBar, 148, 26)
  moneyWrap:SetPoint("LEFT", codBtn, "RIGHT", 14, 0)
  local moneyPH = MakeLabel(moneyWrap, "12g 50s", "GameFontNormalSmall")
  moneyPH:SetPoint("LEFT", 12, 0)
  moneyPH:SetTextColor(0.45, 0.48, 0.54)
  moneyWrap.eb:HookScript("OnTextChanged", function(self)
    moneyPH:SetShown((self:GetText() or "") == "")
  end)
  self.sendMoneyWrap = moneyWrap

  self.postageLbl = MakeLabel(moneyBar, "Postage: 30c", "GameFontNormalSmall")
  self.postageLbl:SetPoint("RIGHT", -14, 0)

  -- Footer Bar
  local clearBtn = MakeButton(panel, "Clear", 88, 32, function()
    Mail:ClearSendForm()
  end, false)
  clearBtn:SetPoint("BOTTOMLEFT", 0, 4)

  local rulesBtn = MakeButton(panel, "Quick Alt Mailer", 136, 32, function()
    Mail:ToggleQuickRules()
  end, false)
  rulesBtn:SetPoint("LEFT", clearBtn, "RIGHT", 8, 0)
  self.quickRulesBtn = rulesBtn

  local sendBtn = MakeButton(panel, "Send mail", 220, 32, function()
    Mail:SendComposedMail()
  end, true)
  sendBtn:SetPoint("BOTTOMRIGHT", 0, 4)
  self.sendBtn = sendBtn
end

function Mail:LoadRuleIntoSend(rule)
  if not rule or not NS.Inventory or not NS.Inventory.GetMatchingBagSlotsForRule then return end
  if not self.isOpen then
    NS:Print("Open a mailbox first.")
    return
  end
  SyncBlizzardTab(2)
  if ClearSendMail then pcall(ClearSendMail) end
  if self.sendToWrap then self.sendToWrap.eb:SetText(rule.to or "") end
  if self.sendSubjWrap then self.sendSubjWrap.eb:SetText(rule.pattern or "Alt Mail") end

  local matches = NS.Inventory:GetMatchingBagSlotsForRule(rule)
  local useItem = (C_Container and C_Container.UseContainerItem) or _G.UseContainerItem
  local attached = 0
  if useItem then
    for i = 1, math.min(MAX_ATTACH_SEND, #matches) do
      local m = matches[i]
      local ok = pcall(useItem, m.bag, m.slot)
      if ok then attached = attached + 1 end
    end
  end
  if attached == 0 then
    NS:Print(string.format("No matching bag items found for rule '%s' -> %s.", tostring(rule.pattern), tostring(rule.to)))
  else
    NS:Print(string.format("Loaded %d stack(s) for |cffffd100%s|r (%s). Click 'Send mail' to send.", attached, tostring(rule.to), tostring(rule.pattern)))
  end
  if self.quickRulesPopup then self.quickRulesPopup:Hide() end
  if C_Timer and C_Timer.After then
    C_Timer.After(0.1, function() Mail:RefreshSend() end)
  else
    self:RefreshSend()
  end
end

function Mail:ToggleQuickRules()
  if not self.quickRulesPopup then
    local pop = CreateFrame("Frame", "GoblinPiQuickRulesPopup", self.frame or UIParent)
    pop:SetSize(340, 260)
    pop:SetPoint("BOTTOMLEFT", self.quickRulesBtn, "TOPLEFT", 0, 6)
    pop:SetFrameStrata("FULLSCREEN_DIALOG")
    pop:SetFrameLevel(80)
    MakeBackdrop(pop, BG_DARK, GOLD)
    pop:Hide()

    local hdr = MakeLabel(pop, "|cffffd100One-Click Alt Mailer Rules|r", "GameFontNormalSmall")
    hdr:SetPoint("TOPLEFT", 10, -8)

    local closeBtn = MakeButton(pop, "X", 20, 18, function() pop:Hide() end, false)
    closeBtn:SetPoint("TOPRIGHT", -6, -6)

    local sf = CreateFrame("ScrollFrame", nil, pop, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 8, -28)
    sf:SetPoint("BOTTOMRIGHT", -24, 24)
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(300, 1)
    sf:SetScrollChild(content)
    pop._content = content
    pop._rows = {}

    local hint = MakeLabel(pop, "Manage rules in /gpi -> Alts & Worth -> Mail Rules", "GameFontNormalSmall")
    hint:SetPoint("BOTTOMLEFT", 10, 6)
    hint:SetTextColor(0.58, 0.62, 0.70)
    self.quickRulesPopup = pop
  end

  local pop = self.quickRulesPopup
  if pop:IsShown() then
    pop:Hide()
    return
  end

  local rules = (NS.Inventory and NS.Inventory.GetMailRules and NS.Inventory:GetMailRules()) or {}
  for _, r in ipairs(pop._rows) do r:Hide() end

  if #rules == 0 then
    local rf = pop._rows[1]
    if not rf then
      rf = CreateFrame("Button", nil, pop._content)
      rf:SetSize(296, 30)
      MakeBackdrop(rf, BG_ROW, BORDER)
      rf._lbl = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._lbl:SetPoint("LEFT", 8, 0)
      rf._lbl:SetWidth(280)
      rf._lbl:SetJustifyH("LEFT")
      pop._rows[1] = rf
    end
    rf:SetPoint("TOPLEFT", 0, 0)
    rf._lbl:SetText("|cff8f96a8No rules yet. Add rules in /gpi -> Alts & Worth.|r")
    rf:SetScript("OnClick", nil)
    rf:Show()
    pop._content:SetHeight(40)
  else
    for i, rule in ipairs(rules) do
      local rf = pop._rows[i]
      if not rf then
        rf = CreateFrame("Button", nil, pop._content)
        rf:SetSize(296, 30)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf._lbl = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._lbl:SetPoint("LEFT", 8, 0)
        rf._lbl:SetWidth(220)
        rf._lbl:SetJustifyH("LEFT")
        rf._cnt = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._cnt:SetPoint("RIGHT", -8, 0)
        rf._cnt:SetJustifyH("RIGHT")
        pop._rows[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 32)
      local matches = NS.Inventory:GetMatchingBagSlotsForRule(rule)
      local cnt = #matches
      rf._lbl:SetText(string.format("|cffffd100%s|r -> |cff5dade2%s|r", tostring(rule.pattern), tostring(rule.to)))
      rf._cnt:SetText(cnt > 0 and ("|cff2ecc71" .. cnt .. " stack(s)|r") or "|cff7076850|r")
      rf:SetScript("OnClick", function() Mail:LoadRuleIntoSend(rule) end)
      rf:Show()
    end
    pop._content:SetHeight(math.max(40, #rules * 32))
  end
  pop:Show()
end

-- ---------- View Switching & Refresh ----------
function Mail:SetView(view)
  if view ~= "inbox" and view ~= "send" then view = "inbox" end
  self.view = view
  self:CloseContacts()
  if self.inboxPanel then self.inboxPanel:SetShown(view == "inbox") end
  if self.sendPanel then self.sendPanel:SetShown(view == "send") end
  if self.topTabs then
    for k, btn in pairs(self.topTabs) do
      local active = (k == view)
      if active then
        MakeBackdrop(btn, GOLD_DIM, GOLD)
        btn.text:SetTextColor(0.96, 0.77, 0.26)
        btn._line:Show()
      else
        MakeBackdrop(btn, BG_ROW, BORDER)
        btn.text:SetTextColor(0.75, 0.78, 0.84)
        btn._line:Hide()
      end
    end
  end
  -- Sync Blizzard tab so native bag right-click attaches items automatically on Send Mail.
  if self.isOpen then
    SyncBlizzardTab(view == "send" and 2 or 1)
  end
  self:Refresh()
end

function Mail:Refresh()
  if not self.frame or not self.frame:IsShown() then return end
  if self.view == "send" then
    self:RefreshSend()
  else
    self:RefreshInbox()
  end
end

function Mail:RefreshInbox()
  if not self.inboxContent then return end
  local entries, totals, shown, totalOnServer = self:ReadInbox()

  -- Filter chips
  for _, fk in ipairs(FILTERS) do
    local fb = self.filterBtns[fk.key]
    if fb then
      local c = totals[fk.key] or 0
      fb.text:SetText(c > 0 and string.format("%s  %d", fk.label, c) or fk.label)
      if self.filter == fk.key then
        MakeBackdrop(fb, GOLD_DIM, GOLD)
        fb.text:SetTextColor(0.96, 0.77, 0.26)
      else
        MakeBackdrop(fb, BG_ROW, BORDER)
        fb.text:SetTextColor(0.84, 0.86, 0.90)
      end
    end
  end

  local visible = {}
  local visCollectable = 0
  local visGold = 0
  local visItems = 0
  for _, e in ipairs(entries) do
    if self:MatchesFilter(e, self.filter, self.query) then
      table.insert(visible, e)
      visItems = visItems + (e.itemCount or 0)
      if e.collectable then
        visCollectable = visCollectable + 1
        visGold = visGold + (e.money or 0)
      end
    end
  end

  for _, rf in ipairs(self.inboxRows) do rf:Hide() end
  self.inboxEmptyLbl:SetShown(#visible == 0)

  for i, e in ipairs(visible) do
    local rf = self.inboxRows[i]
    if not rf then
      rf = CreateFrame("Button", nil, self.inboxContent)
      rf:SetSize(610, 34)
      MakeBackdrop(rf, BG_ROW, BORDER)

      local icon = rf:CreateTexture(nil, "ARTWORK")
      icon:SetSize(24, 24)
      icon:SetPoint("LEFT", 6, 0)
      rf._icon = icon

      local tLbl = MakeLabel(rf, "", "GameFontNormalSmall")
      tLbl:SetPoint("LEFT", 36, 0)
      tLbl:SetWidth(226)
      tLbl:SetJustifyH("LEFT")
      rf._title = tLbl

      local kLbl = MakeLabel(rf, "", "GameFontNormalSmall")
      kLbl:SetPoint("LEFT", 268, 0)
      kLbl:SetWidth(76)
      kLbl:SetJustifyH("LEFT")
      rf._kind = kLbl

      local sLbl = MakeLabel(rf, "", "GameFontNormalSmall")
      sLbl:SetPoint("LEFT", 352, 0)
      sLbl:SetWidth(104)
      sLbl:SetJustifyH("LEFT")
      sLbl:SetTextColor(0.84, 0.86, 0.90)
      rf._sender = sLbl

      local dLbl = MakeLabel(rf, "", "GameFontNormalSmall")
      dLbl:SetPoint("LEFT", 462, 0)
      dLbl:SetWidth(60)
      dLbl:SetJustifyH("LEFT")
      dLbl:SetTextColor(0.68, 0.71, 0.78)
      rf._days = dLbl

      local gLbl = MakeLabel(rf, "", "GameFontNormalSmall")
      gLbl:SetPoint("RIGHT", -8, 0)
      gLbl:SetWidth(86)
      gLbl:SetJustifyH("RIGHT")
      rf._gold = gLbl

      rf:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(unpack(GOLD))
        local item = self._entry
        if item and GameTooltip then
          GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
          GameTooltip:AddLine(item.title, 1, 0.82, 0.16)
          if item.subject ~= "" and item.subject ~= item.title then
            GameTooltip:AddLine(item.subject, 0.85, 0.86, 0.90, true)
          end
          GameTooltip:AddDoubleLine("From:", item.sender, 0.65, 0.68, 0.75, 1, 1, 1)
          GameTooltip:AddDoubleLine("Type:", KIND_LABEL[item.kind] or "Other", 0.65, 0.68, 0.75, 1, 1, 1)
          if item.isCOD then
            GameTooltip:AddDoubleLine("C.O.D.:", NS:FormatMoneyPlain(item.cod), 1, 0.65, 0.15, 1, 0.65, 0.15)
          elseif item.money > 0 then
            GameTooltip:AddDoubleLine("Gold:", NS:FormatMoneyPlain(item.money), 0.65, 0.68, 0.75, 0.2, 0.85, 0.45)
          end
          if item.attachNames and #item.attachNames > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Attachments:", 1, 0.82, 0.16)
            for _, an in ipairs(item.attachNames) do
              GameTooltip:AddLine("  " .. an, 0.9, 0.92, 0.96)
            end
          end
          GameTooltip:AddLine(" ")
          GameTooltip:AddLine(item.isCOD and "COD mail — open Blizzard Mail to pay & accept." or "Click to collect this mail.", 0.65, 0.68, 0.75)
          GameTooltip:Show()
        end
      end)
      rf:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(unpack(BORDER))
        if GameTooltip then GameTooltip:Hide() end
      end)
      self.inboxRows[i] = rf
    end

    rf._entry = e
    rf:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
    rf:SetBackdropColor(unpack((i % 2 == 0) and BG_ROW_ALT or BG_ROW))
    rf._icon:SetTexture(e.icon)
    rf._title:SetText(ShortText(e.title, 34))
    rf._kind:SetText((KIND_COLOR[e.kind] or "|cffb2b6c2") .. (KIND_LABEL[e.kind] or "Other") .. "|r")
    rf._sender:SetText(ShortText(e.sender, 15))
    rf._days:SetText(FormatExpiry(e.daysLeft))
    if e.isCOD then
      rf._gold:SetText("|cfff39c12COD: " .. NS:FormatMoneyPlain(e.cod) .. "|r")
    elseif e.money > 0 then
      rf._gold:SetText(NS:FormatMoney(e.money))
    else
      rf._gold:SetText("")
    end
    rf:SetScript("OnClick", function()
      Mail:TakeOneMail(e)
    end)
    rf:Show()
  end
  self.inboxContent:SetHeight(math.max(60, #visible * 36))

  local moreStr = (totalOnServer > shown) and string.format(" (+%d more)", totalOnServer - shown) or ""
  self.sumLeft:SetText(string.format("Showing %d of %d mail%s", #visible, shown, moreStr))
  self.sumMid:SetText(string.format("%d item%s", visItems, visItems == 1 and "" or "s"))
  self.sumRight:SetText("Gold to collect: " .. NS:FormatMoney(visGold))

  if self.sweep.active then
    self.openAllBtn.text:SetText(string.format("Stop (%d/%d)", self.sweep.done, self.sweep.total))
    MakeBackdrop(self.openAllBtn, { 0.45, 0.14, 0.12, 1 }, { 0.91, 0.30, 0.24, 1 })
    self.openAllBtn.text:SetTextColor(1, 0.9, 0.9)
  else
    local label = (self.filter == "all")
      and string.format("Open all mail (%d)", visCollectable)
      or string.format("Open all %s (%d)", self.filter, visCollectable)
    self.openAllBtn.text:SetText(label)
    MakeBackdrop(self.openAllBtn, GOLD, GOLD)
    self.openAllBtn.text:SetTextColor(0.08, 0.08, 0.08)
  end
end

function Mail:RefreshSend()
  if not self.attachSlots then return end
  local isCod = (self.sendMode == "cod")
  if isCod then
    MakeBackdrop(self.sendGoldBtn, BG_ROW, BORDER)
    self.sendGoldBtn.text:SetTextColor(0.75, 0.78, 0.84)
    self.sendGoldBtn._line:Hide()
    MakeBackdrop(self.sendCodBtn, GOLD_DIM, GOLD)
    self.sendCodBtn.text:SetTextColor(0.96, 0.77, 0.26)
    self.sendCodBtn._line:Show()
  else
    MakeBackdrop(self.sendGoldBtn, GOLD_DIM, GOLD)
    self.sendGoldBtn.text:SetTextColor(0.96, 0.77, 0.26)
    self.sendGoldBtn._line:Show()
    MakeBackdrop(self.sendCodBtn, BG_ROW, BORDER)
    self.sendCodBtn.text:SetTextColor(0.75, 0.78, 0.84)
    self.sendCodBtn._line:Hide()
  end

  local firstName = nil
  local attachCount = 0
  for idx = 1, MAX_ATTACH_SEND do
    local slot = self.attachSlots[idx]
    local itemName, _, itemTex, count = nil, nil, nil, nil
    if GetSendMailItem then
      local ok, a, b, c, d = pcall(GetSendMailItem, idx)
      if ok then
        -- Handle both (name, itemID, texture, count) and legacy (name, texture, count)
        if type(b) == "string" and (b:find("\\") or b:find("/")) then
          itemName, itemTex, count = a, b, c
        else
          itemName, itemTex, count = a, c, d
        end
      end
    end
    if itemName and itemTex then
      attachCount = attachCount + 1
      if not firstName then firstName = itemName end
      slot._icon:SetTexture(itemTex)
      slot._icon:Show()
      local c = tonumber(count) or 1
      slot._cnt:SetText(c > 1 and tostring(c) or "")
    else
      slot._icon:Hide()
      slot._cnt:SetText("")
    end
  end

  if firstName and Trim(self.sendSubjWrap.eb:GetText()) == "" then
    self.sendSubjWrap.eb:SetText(firstName)
  end

  local postage = 30
  if GetSendMailPrice then
    local okP, p = pcall(GetSendMailPrice)
    if okP and type(p) == "number" and p >= 0 then
      postage = p
    end
  end
  self.postageLbl:SetText("Postage: " .. NS:FormatMoney(postage))
end

function Mail:ClearSendForm()
  if ClearSendMail then pcall(ClearSendMail) end
  if self.sendToWrap then self.sendToWrap.eb:SetText("") end
  if self.sendSubjWrap then self.sendSubjWrap.eb:SetText("") end
  if self.sendMsgEB then self.sendMsgEB:SetText("") end
  if self.sendMoneyWrap then self.sendMoneyWrap.eb:SetText("") end
  self.sendMode = "gold"
  self:RefreshSend()
end

-- Strictly hardware-click send!
function Mail:SendComposedMail()
  if not self.isOpen then
    NS:Print("Open a mailbox first.")
    return
  end
  local to = Trim(self.sendToWrap and self.sendToWrap.eb:GetText() or "")
  if to == "" then
    NS:Print("Enter a recipient name first.")
    return
  end
  local subject = Trim(self.sendSubjWrap and self.sendSubjWrap.eb:GetText() or "")
  local body = self.sendMsgEB and self.sendMsgEB:GetText() or ""
  local copper = NS:ParseMoney(self.sendMoneyWrap and self.sendMoneyWrap.eb:GetText() or "")

  local attachCount = 0
  local firstName = nil
  if GetSendMailItem then
    for idx = 1, MAX_ATTACH_SEND do
      local ok, nm = pcall(GetSendMailItem, idx)
      if ok and nm then
        attachCount = attachCount + 1
        if not firstName then firstName = nm end
      end
    end
  end

  if self.sendMode == "cod" then
    if attachCount == 0 then
      NS:Print("Attach at least one item to send C.O.D. mail.")
      return
    end
    if copper <= 0 then
      NS:Print("Enter a C.O.D. amount greater than 0.")
      return
    end
    if SetSendMailCOD then pcall(SetSendMailCOD, copper) end
    if SetSendMailMoney then pcall(SetSendMailMoney, 0) end
  else
    if SetSendMailCOD then pcall(SetSendMailCOD, 0) end
    if SetSendMailMoney then pcall(SetSendMailMoney, copper) end
  end

  if subject == "" then
    subject = firstName or "Mail"
  end

  if SendMail then
    local ok, err = pcall(SendMail, to, subject, body)
    if ok then
      RecordRecentContact(to)
      self._lastSentTo = to
    else
      NS:Print("SendMail failed: " .. tostring(err))
    end
  else
    NS:Print("SendMail API unavailable.")
  end
end

-- ---------- Event Wiring ----------
function NS:InitMailbox()
  Mail._openGen = 0
  local f = CreateFrame("Frame")
  pcall(f.RegisterEvent, f, "MAIL_SHOW")
  pcall(f.RegisterEvent, f, "MAIL_CLOSED")
  local hasMailInteraction = (_G.Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.MailInfo ~= nil)
  if hasMailInteraction then
    pcall(f.RegisterEvent, f, "PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
    pcall(f.RegisterEvent, f, "PLAYER_INTERACTION_MANAGER_FRAME_HIDE")
  end
  pcall(f.RegisterEvent, f, "MAIL_INBOX_UPDATE")
  pcall(f.RegisterEvent, f, "MAIL_SEND_INFO_UPDATE")
  pcall(f.RegisterEvent, f, "MAIL_SEND_SUCCESS")
  pcall(f.RegisterEvent, f, "MAIL_SUCCESS")
  pcall(f.RegisterEvent, f, "MAIL_FAILED")
  pcall(f.RegisterEvent, f, "GUILD_ROSTER_UPDATE")

  local function OnMailOpened()
    Mail.isOpen = true
    Mail._requestedInbox = false
    Mail._openGen = (Mail._openGen or 0) + 1
    local gen = Mail._openGen
    local function activate(retries)
      if not Mail.isOpen or Mail._openGen ~= gen then return end
      local mf = _G.MailFrame
      if not mf then
        if (retries or 0) < 3 and C_Timer and C_Timer.After then
          C_Timer.After(0.1, function() activate((retries or 0) + 1) end)
        end
        return
      end
      Mail:AttachBlizzardButton()
      local mfScale = (mf.GetScale and mf:GetScale()) or 1
      if NS.db and NS.db.settings and NS.db.settings.autoOpenMailbox ~= false and mfScale >= 0.5 then
        Mail:OpenMailboxView()
      end
    end
    if C_Timer and C_Timer.After then
      C_Timer.After(0, function() activate(0) end)
    else
      activate(0)
    end
  end

  local function OnMailClosed()
    Mail._openGen = (Mail._openGen or 0) + 1
    Mail.isOpen = false
    Mail._requestedInbox = false
    Mail._switchingMail = true
    Mail:StopSweep(true)
    Mail:CloseContacts()
    Mail:_RestoreNativeFrame()
    if Mail.frame and Mail.frame:IsShown() then
      Mail.frame:Hide()
    end
    Mail._switchingMail = false
  end

  f:SetScript("OnEvent", function(_, event, arg1)
    if event == "MAIL_SHOW" then
      OnMailOpened()
    elseif event == "MAIL_CLOSED" then
      OnMailClosed()
    elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" then
      if hasMailInteraction and arg1 == Enum.PlayerInteractionType.MailInfo then
        OnMailOpened()
      end
    elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
      if hasMailInteraction and arg1 == Enum.PlayerInteractionType.MailInfo then
        OnMailClosed()
      end
    elseif event == "MAIL_INBOX_UPDATE" or event == "MAIL_SUCCESS" then
      if Mail.sweep.active then
        Mail.sweep.wakePending = true
      end
      if Mail.frame and Mail.frame:IsShown() and Mail.view == "inbox" then
        Mail:RefreshInbox()
      end
    elseif event == "MAIL_FAILED" then
      if Mail.sweep.active then
        Mail.sweep.nextStepAt = (GetTime and GetTime() or time()) + STEP_INTERVAL
      end
    elseif event == "MAIL_SEND_INFO_UPDATE" then
      if Mail.frame and Mail.frame:IsShown() and Mail.view == "send" then
        Mail:RefreshSend()
      end
    elseif event == "MAIL_SEND_SUCCESS" then
      if Mail._lastSentTo then
        NS:Print("Mail sent to |cffffd100" .. Mail._lastSentTo .. "|r.")
        Mail._lastSentTo = nil
      end
      Mail:ClearSendForm()
    elseif event == "GUILD_ROSTER_UPDATE" then
      if Mail.contactsPopup and Mail.contactsPopup:IsShown() then
        Mail:RefreshContacts()
      end
    end
  end)

  -- Handle /reload while already standing at a mailbox
  if C_Timer and C_Timer.After then
    C_Timer.After(1.0, function()
      if _G.MailFrame and _G.MailFrame.IsShown and _G.MailFrame:IsShown() then
        OnMailOpened()
      end
    end)
  end
end
