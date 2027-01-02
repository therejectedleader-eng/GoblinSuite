local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

local UI = {}
NS.UI = UI

local BG_DARK = { 0.06, 0.07, 0.09, 0.96 }
local BG_PANEL = { 0.10, 0.11, 0.14, 0.96 }
local BG_ROW = { 0.13, 0.14, 0.18, 0.92 }
local BG_INPUT = { 0.08, 0.09, 0.12, 0.98 }
local BORDER = { 0.22, 0.24, 0.30, 1 }
local GOLD = { 0.96, 0.77, 0.26, 1 }
local GOLD_FILL = { 0.96, 0.77, 0.26, 0.38 }
local NATIVE_SCALE_EPSILON = 0.001

UI.ahModeActive = false
UI._switchingAH = false
UI._nativeHidden = false
UI._nativeScale = 1
UI._tabKind = nil
UI.ahTab = nil
UI.dropdowns = {}
UI.progressBars = {}

local function GetNativeAHFrame()
  return _G.AuctionHouseFrame or _G.AuctionFrame
end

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

local function MakeInput(parent, width, initialText, onEnterOrChanged)
  local eb = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  eb:SetSize(width, 22)
  eb:SetAutoFocus(false)
  eb:SetText(tostring(initialText or ""))
  eb:SetCursorPosition(0)
  eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  eb:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    if onEnterOrChanged then onEnterOrChanged(self:GetText()) end
  end)
  eb:SetScript("OnEditFocusLost", function(self)
    if onEnterOrChanged then onEnterOrChanged(self:GetText()) end
  end)
  return eb
end

local function MakeCheckbox(parent, label, checked, onToggle)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(22, 22)
  cb:SetChecked(checked)
  local txt = cb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  txt:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  txt:SetText(label)
  txt:SetTextColor(0.88, 0.89, 0.93)
  cb:SetScript("OnClick", function(self) onToggle(self:GetChecked()) end)
  return cb
end

local function MakeLabel(parent, text, sizeObj)
  local fs = parent:CreateFontString(nil, "OVERLAY", sizeObj or "GameFontNormalSmall")
  fs:SetText(text)
  return fs
end

local function MakeRowIcon(parent, size, xOffset)
  local sz = size or 20
  local box = CreateFrame("Frame", nil, parent)
  box:SetSize(sz + 2, sz + 2)
  box:SetPoint("LEFT", xOffset or 6, 0)
  MakeBackdrop(box, { 0.04, 0.05, 0.07, 1 }, BORDER)
  local tex = box:CreateTexture(nil, "ARTWORK")
  tex:SetPoint("TOPLEFT", 1, -1)
  tex:SetPoint("BOTTOMRIGHT", -1, 1)
  tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  return tex
end

local function AttachRowItemTooltip(rf)
  rf:EnableMouse(true)
  rf:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    local lnk = self._tipLink
    local iid = self._tipItemId
    if (type(lnk) == "string" and lnk:find("|Hitem:")) or (iid and iid > 0) then
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      if type(lnk) == "string" and lnk:find("|Hitem:") then
        pcall(GameTooltip.SetHyperlink, GameTooltip, lnk)
      elseif iid and iid > 0 and GameTooltip.SetItemByID then
        pcall(GameTooltip.SetItemByID, GameTooltip, iid)
      end
      GameTooltip:Show()
    end
  end)
  rf:SetScript("OnLeave", function()
    if GameTooltip then GameTooltip:Hide() end
  end)
end

-- Shared floating dropdown menu (no Blizzard UIDropDownMenu taint)
local dropdownCatcher = nil
local dropdownMenu = nil
local dropdownRows = {}

local function CloseDropdownMenu()
  if dropdownMenu then dropdownMenu:Hide() end
  if dropdownCatcher then dropdownCatcher:Hide() end
end

local function EnsureDropdownMenu()
  if dropdownMenu then return end
  dropdownCatcher = CreateFrame("Button", "GoblinPiDropdownCatcher", UIParent)
  dropdownCatcher:SetAllPoints(UIParent)
  dropdownCatcher:SetFrameStrata("FULLSCREEN_DIALOG")
  dropdownCatcher:SetFrameLevel(90)
  dropdownCatcher:SetScript("OnClick", CloseDropdownMenu)
  dropdownCatcher:Hide()

  dropdownMenu = CreateFrame("Frame", "GoblinPiDropdownMenu", UIParent)
  dropdownMenu:SetFrameStrata("TOOLTIP")
  dropdownMenu:SetFrameLevel(100)
  MakeBackdrop(dropdownMenu, BG_DARK, GOLD)
  dropdownMenu:Hide()
end

local function MakeDropdown(parent, width, getOptions, getValue, onSelect)
  local btn = CreateFrame("Button", nil, parent)
  btn:SetSize(width, 22)
  MakeBackdrop(btn, BG_INPUT, BORDER)

  local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  label:SetPoint("LEFT", 8, 0)
  label:SetPoint("RIGHT", -18, 0)
  label:SetJustifyH("LEFT")
  label:SetTextColor(0.95, 0.95, 0.98)

  local arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  arrow:SetPoint("RIGHT", -6, 0)
  arrow:SetText("v")
  arrow:SetTextColor(0.96, 0.77, 0.26)

  btn.Refresh = function(self)
    local cur = getValue()
    local opts = getOptions() or {}
    local text = tostring(cur or "Select...")
    for _, opt in ipairs(opts) do
      if opt.value == cur then
        text = opt.label
        break
      end
    end
    label:SetText(text)
  end

  btn:SetScript("OnClick", function(self)
    EnsureDropdownMenu()
    if dropdownMenu:IsShown() and dropdownMenu._owner == self then
      CloseDropdownMenu()
      return
    end
    local opts = getOptions() or {}
    local menuWidth = math.max(width, 180)
    local rowH = 22
    local height = math.max(rowH, #opts * rowH + 6)
    dropdownMenu._owner = self
    dropdownMenu:ClearAllPoints()
    dropdownMenu:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -2)
    dropdownMenu:SetSize(menuWidth, height)

    for _, rf in ipairs(dropdownRows) do rf:Hide() end
    local cur = getValue()
    for i, opt in ipairs(opts) do
      local rf = dropdownRows[i]
      if not rf then
        rf = CreateFrame("Button", nil, dropdownMenu)
        rf:SetHeight(rowH)
        local bg = rf:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.96, 0.77, 0.26, 0.16)
        bg:Hide()
        rf._hl = bg
        local txt = rf:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        txt:SetPoint("LEFT", 8, 0)
        txt:SetPoint("RIGHT", -8, 0)
        txt:SetJustifyH("LEFT")
        rf._txt = txt
        rf:SetScript("OnEnter", function(r) r._hl:Show() end)
        rf:SetScript("OnLeave", function(r) if not r._selected then r._hl:Hide() end end)
        dropdownRows[i] = rf
      end
      rf:SetSize(menuWidth - 4, rowH)
      rf:SetPoint("TOPLEFT", 2, -3 - (i - 1) * rowH)
      rf._txt:SetText(opt.label)
      rf._selected = (opt.value == cur)
      if rf._selected then
        rf._txt:SetTextColor(0.96, 0.77, 0.26)
        rf._hl:Show()
      else
        rf._txt:SetTextColor(0.90, 0.91, 0.95)
        rf._hl:Hide()
      end
      rf:SetScript("OnClick", function()
        CloseDropdownMenu()
        if onSelect then onSelect(opt.value) end
        btn:Refresh()
      end)
      rf:Show()
    end

    dropdownCatcher:Show()
    dropdownMenu:Show()
  end)

  btn:Refresh()
  table.insert(UI.dropdowns, btn)
  return btn
end

local function GetSniperGroupOptions()
  local opts = { { value = "ALL", label = "All Groups" } }
  for _, gn in ipairs(NS:GetGroupNames()) do
    local cnt = #NS:GetGroupItems(gn)
    table.insert(opts, { value = gn, label = string.format("%s (%d)", gn, cnt) })
  end
  return opts
end

local function MakeProgressBar(parent, height)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetHeight(height or 18)
  MakeBackdrop(bar, BG_INPUT, BORDER)

  local fill = bar:CreateTexture(nil, "ARTWORK")
  fill:SetPoint("TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMLEFT", 1, 1)
  fill:SetColorTexture(unpack(GOLD_FILL))
  fill:SetWidth(1)
  fill:Hide()

  local txt = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  txt:SetPoint("CENTER")
  txt:SetText("Ready.")
  txt:SetTextColor(0.92, 0.93, 0.96)

  bar.SetProgress = function(self, pct, label)
    local p = math.max(0, math.min(100, tonumber(pct) or 0))
    local fullW = math.max(10, (self:GetWidth() or 600) - 2)
    if p <= 0 then
      fill:Hide()
    else
      fill:SetWidth(math.max(2, fullW * (p / 100)))
      fill:Show()
    end
    txt:SetText(label or string.format("%d%%", math.floor(p + 0.5)))
  end

  table.insert(UI.progressBars, bar)
  return bar
end

function UI:RefreshDropdowns()
  for _, dd in ipairs(self.dropdowns) do
    if dd.Refresh then dd:Refresh() end
  end
end

function UI:UpdateProgressBars(modeFilter, idleText)
  local prog = NS.Scanner and NS.Scanner:GetProgress()
  for key, bar in pairs(self.progressBarsByKey or {}) do
    if prog and prog.active and (prog.mode == key or (prog.mode == "replicate" and (key == "vendor" or key == "de"))) then
      bar:SetProgress(prog.pct, prog.label)
    elseif prog and not prog.active and prog.pct == 100 and (prog.mode == key or (prog.mode == "replicate" and (key == "vendor" or key == "de"))) then
      bar:SetProgress(100, prog.label)
    elseif key == "post" then
      local hasLive = NS.Scanner and NS.Scanner.livePostPrices and next(NS.Scanner.livePostPrices) ~= nil
      if hasLive then
        bar:SetProgress(0, "Live AH prices active — click Post to list, or click any Post @ price to edit.")
      else
        bar:SetProgress(0, "Showing Pi 4 snapshot prices — click 'Scan Live AH' for real-time undercuts (or click any Post @ price to edit).")
      end
    elseif key == "auctions" then
      if prog and prog.mode == "post" then
        bar:SetProgress(prog.pct or 0, prog.label or "Checking undercuts...")
      else
        local hasLive = NS.Scanner and NS.Scanner.livePostPrices and next(NS.Scanner.livePostPrices) ~= nil
        if hasLive then
          bar:SetProgress(0, "Live undercut data ready — click Cancel on any undercut row or Cancel Undercut.")
        else
          bar:SetProgress(0, "Showing your active auctions — click 'Scan Undercuts' to check live AH competition.")
        end
      end
    else
      local cnt = #(NS.Scanner.results[key] or {})
      bar:SetProgress(0, string.format("Ready — %d deal(s). Click Buy to execute.", cnt))
    end
  end
end

function UI:CreateMainFrame()
  local f = CreateFrame("Frame", "GoblinPiMainFrame", UIParent)
  f:SetSize(920, 590)
  f:SetPoint(NS.db.ui.point or "CENTER", UIParent, NS.db.ui.point or "CENTER", NS.db.ui.x or 0, NS.db.ui.y or 0)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, _, x, y = self:GetPoint()
    NS.db.ui.point = p
    NS.db.ui.x = x
    NS.db.ui.y = y
  end)
  f:SetFrameStrata("HIGH")
  MakeBackdrop(f, BG_DARK, BORDER)
  f:Hide()
  self.frame = f

  -- Pressing X or ESC while integrated with the AH closes the auctioneer cleanly
  f:HookScript("OnHide", function()
    CloseDropdownMenu()
    if UI.ahModeActive and not UI._switchingAH and NS.AH and NS.AH.isOpen then
      UI.ahModeActive = false
      if NS.Scanner then NS.Scanner:StopScan() end
      if NS.AH then NS.AH:CancelReplicateRead() end
      if UI.wowUIBtn then UI.wowUIBtn:Hide() end
      UI:_RestoreNativeFrame()
      if C_AuctionHouse and C_AuctionHouse.CloseAuctionHouse then
        pcall(C_AuctionHouse.CloseAuctionHouse)
      elseif CloseAuctionHouse then
        pcall(CloseAuctionHouse)
      end
    end
  end)

  -- Top bar
  local top = CreateFrame("Frame", nil, f)
  top:SetPoint("TOPLEFT", 0, 0)
  top:SetPoint("TOPRIGHT", 0, 0)
  top:SetHeight(42)
  MakeBackdrop(top, BG_PANEL, BORDER)

  local title = MakeLabel(top, "|cffffd100GOBLINPI|r |cff8f96a8v" .. NS.version .. "|r", "GameFontNormalLarge")
  title:SetPoint("LEFT", 16, 0)

  local wowUIBtn = MakeButton(top, "WoW UI", 72, 24, function() UI:ShowBlizzardUI() end, false)
  wowUIBtn:SetPoint("LEFT", title, "RIGHT", 14, 0)
  wowUIBtn:Hide()
  self.wowUIBtn = wowUIBtn

  self.scanPill = MakeLabel(top, "", "GameFontNormalSmall")
  self.scanPill:SetPoint("LEFT", wowUIBtn, "RIGHT", 14, 0)

  local closeBtn = MakeButton(top, "X", 28, 24, function() f:Hide() end, false)
  closeBtn:SetPoint("RIGHT", -10, 0)

  self.goldText = MakeLabel(top, "", "GameFontNormalSmall")
  self.goldText:SetPoint("RIGHT", closeBtn, "LEFT", -14, 0)

  self.syncPill = MakeLabel(top, "", "GameFontNormalSmall")
  self.syncPill:SetPoint("RIGHT", self.goldText, "LEFT", -14, 0)

  -- Faction Switcher (Horde / Alliance / Neutral)
  self.facButtons = {}
  local facColors = {
    Horde = { 0.91, 0.30, 0.24, 0.30 },
    Alliance = { 0.23, 0.51, 0.96, 0.30 },
    Neutral = { 0.96, 0.77, 0.26, 0.30 },
  }
  local prevBtn = nil
  for _, fac in ipairs({ "Neutral", "Alliance", "Horde" }) do
    local fb = MakeButton(top, fac:sub(1, 1), 24, 22, function()
      NS:SetActiveFaction(fac)
      self:RefreshHeader()
      self:RefreshActiveTab()
    end, false)
    if not prevBtn then
      fb:SetPoint("RIGHT", self.syncPill, "LEFT", -14, 0)
    else
      fb:SetPoint("RIGHT", prevBtn, "LEFT", -4, 0)
    end
    fb._facColor = facColors[fac]
    self.facButtons[fac] = fb
    prevBtn = fb
  end

  -- Sidebar
  local nav = CreateFrame("Frame", nil, f)
  nav:SetPoint("TOPLEFT", 0, -42)
  nav:SetPoint("BOTTOMLEFT", 0, 0)
  nav:SetWidth(168)
  MakeBackdrop(nav, BG_PANEL, BORDER)

  local tabs = {
    { key = "dashboard", label = "Dashboard" },
    { key = "browse", label = "Browse" },
    { key = "post", label = "Post / Sell" },
    { key = "auctions", label = "My Auctions" },
    { key = "gearflip", label = "Gear Flipper" },
    { key = "opportunities", label = "Opportunities" },
    { key = "commodity", label = "Commodity Sniper" },
    { key = "arb", label = "Cross-Faction Arb" },
    { key = "watchlist", label = "Watchlist Sniper" },
    { key = "vendor", label = "Vendor Sniper" },
    { key = "de", label = "Disenchant Scan" },
    { key = "groups", label = "Groups / TSM" },
    { key = "crafting", label = "Crafting Profits" },
    { key = "alts", label = "Alts & Worth" },
    { key = "accounting", label = "Accounting" },
    { key = "settings", label = "Settings" },
  }

  self.navButtons = {}
  self.panels = {}
  self.progressBarsByKey = {}
  self.contentArea = CreateFrame("Frame", nil, f)
  self.contentArea:SetPoint("TOPLEFT", 178, -52)
  self.contentArea:SetPoint("BOTTOMRIGHT", -12, 12)

  for i, t in ipairs(tabs) do
    local b = MakeButton(nav, t.label, 148, 22, function() UI:ShowTab(t.key) end, false)
    b:SetPoint("TOP", nav, "TOP", 0, -8 - (i - 1) * 25)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", 10, 0)
    self.navButtons[t.key] = b

    local p = CreateFrame("Frame", nil, self.contentArea)
    p:SetAllPoints()
    p:Hide()
    self.panels[t.key] = p
  end

  self:BuildDashboard(self.panels.dashboard)
  self:BuildBrowseTab(self.panels.browse)
  self:BuildPostTab(self.panels.post)
  self:BuildAuctionsTab(self.panels.auctions)
  self:BuildGearFlipTab(self.panels.gearflip)
  self:BuildOpportunitiesTab(self.panels.opportunities)
  self:BuildScanTab(self.panels.commodity, "commodity")
  self:BuildArbTab(self.panels.arb)
  self:BuildScanTab(self.panels.watchlist, "watchlist")
  self:BuildScanTab(self.panels.vendor, "vendor")
  self:BuildScanTab(self.panels.de, "de")
  self:BuildGroupsTab(self.panels.groups)
  self:BuildCraftingTab(self.panels.crafting)
  self:BuildAltsTab(self.panels.alts)
  self:BuildAccountingTab(self.panels.accounting)
  self:BuildSettingsTab(self.panels.settings)

  -- Refresh header faster (0.15s) while a scan is active, else 1.0s
  f:SetScript("OnUpdate", function(_, elapsed)
    self._acc = (self._acc or 0) + elapsed
    local isScanning = NS.Scanner and NS.Scanner.progress and NS.Scanner.progress.active
    local interval = isScanning and 0.15 or 1.0
    if self._acc >= interval then
      self._acc = 0
      self:RefreshHeader()
      if isScanning then
        self:UpdateProgressBars()
      end
    end
  end)

  if NS.Scanner then
    NS.Scanner.onUpdate = function()
      self:RefreshHeader()
      self:UpdateProgressBars()
      self:RefreshActiveTab()
    end
  end
end

function UI:RefreshHeader()
  if not self.goldText then return end
  self.goldText:SetText(NS:FormatMoney(GetMoney()))
  local syncText = NS:GetSyncAgeText()
  local col = (syncText == "Not synced") and "|cfff39c12" or "|cff2ecc71"
  self.syncPill:SetText(col .. syncText .. "|r")

  if self.wowUIBtn then
    self.wowUIBtn:SetShown(self.ahModeActive and NS.AH and NS.AH.isOpen)
  end

  local activeFac = NS:GetActiveFaction()
  if self.facButtons then
    for fac, fb in pairs(self.facButtons) do
      if fac == activeFac then
        MakeBackdrop(fb, fb._facColor, GOLD)
        fb.text:SetTextColor(1, 1, 1)
      else
        MakeBackdrop(fb, BG_ROW, BORDER)
        fb.text:SetTextColor(0.65, 0.68, 0.75)
      end
    end
  end

  local prog = NS.Scanner and NS.Scanner:GetProgress()
  if prog and prog.active then
    self.scanPill:SetText(string.format("|cffffd100Scan: %d%%|r", prog.pct or 0))
  else
    local rem = NS.AH and NS.AH:GetScanCooldownRemaining() or 0
    if rem > 0 then
      self.scanPill:SetText(string.format("|cfff39c12Full scan CD: %dm %02ds|r", math.floor(rem / 60), rem % 60))
    else
      self.scanPill:SetText("|cff2ecc71Full scan ready|r")
    end
  end
end

function UI:ShowTab(key)
  self.activeTab = key
  NS.db.ui.activeTab = key
  CloseDropdownMenu()
  for k, p in pairs(self.panels) do
    p:SetShown(k == key)
    local b = self.navButtons[k]
    if b then
      if k == key then
        MakeBackdrop(b, { 0.24, 0.19, 0.08, 1 }, GOLD)
        b.text:SetTextColor(0.96, 0.77, 0.26)
      else
        MakeBackdrop(b, BG_ROW, BORDER)
        b.text:SetTextColor(0.88, 0.89, 0.93)
      end
    end
  end
  if key == "auctions" and NS.AH and NS.AH.isOpen then
    NS.AH:QueryOwnedAuctions()
  end
  self:RefreshDropdowns()
  self:RefreshHeader()
  self:UpdateProgressBars()
  self:RefreshActiveTab()
end

function UI:RefreshActiveTab()
  local k = self.activeTab
  self:RefreshDropdowns()
  self:UpdateProgressBars()
  if k == "dashboard" and self.refreshDashboard then self.refreshDashboard() end
  if k == "browse" and self.refreshBrowse then self.refreshBrowse() end
  if k == "post" and self.refreshPost then self.refreshPost() end
  if k == "auctions" and self.refreshAuctions then self.refreshAuctions() end
  if k == "gearflip" and self.refreshGearFlip then self.refreshGearFlip() end
  if k == "opportunities" and self.refreshOpportunities then self.refreshOpportunities() end
  if k == "arb" and self.refreshArb then self.refreshArb() end
  if (k == "commodity" or k == "watchlist" or k == "vendor" or k == "de") and self.rowRenderers and self.rowRenderers[k] then
    self.rowRenderers[k]()
  end
  if k == "groups" and self.refreshGroups then self.refreshGroups() end
  if k == "crafting" and self.refreshCrafting then self.refreshCrafting() end
  if k == "alts" and self.refreshAlts then self.refreshAlts() end
  if k == "accounting" and self.refreshAccounting then self.refreshAccounting() end
end

function UI:Toggle()
  if not self.frame then self:CreateMainFrame() end
  if self.frame:IsShown() then
    self.frame:Hide()
  else
    self.frame:Show()
    self:ShowTab(NS.db.ui.activeTab or "opportunities")
  end
end

-- ---------- Native AH Replacement-Window Integration ----------
local AH_TAB_ID = "GOBLINPI_AH_TAB"

local function GetLibAHTab()
  if not _G.LibStub then return nil end
  local ok, lib = pcall(function() return LibStub("LibAHTab-1-0", true) end)
  if ok then return lib end
  return nil
end

function UI:_PrioritizeLibAHTab(lib)
  local state = lib and lib.internalState
  local tabs = state and state.Tabs
  if type(tabs) ~= "table" or not state.rootFrame or not self.ahTab then return false end

  local curIdx = nil
  for i, tab in ipairs(tabs) do
    if tab == self.ahTab then
      curIdx = i
      break
    end
  end
  if not curIdx then return false end

  if curIdx > 1 then
    table.remove(tabs, curIdx)
    table.insert(tabs, 1, self.ahTab)
  end

  local prev = state.rootFrame
  for i, tab in ipairs(tabs) do
    if tab.ClearAllPoints then tab:ClearAllPoints() end
    tab:SetPoint("TOPLEFT", prev, i == 1 and "TOPLEFT" or "TOPRIGHT", 3, 0)
    prev = tab
  end
  return true
end

function UI:_InstallLibAHTabPriorityHook(lib)
  if self._libTabHooked or type(_G.hooksecurefunc) ~= "function" then return end
  local ok = pcall(_G.hooksecurefunc, lib, "CreateTab", function()
    if UI._tabKind == "modern-library" then
      UI:_PrioritizeLibAHTab(lib)
    end
  end)
  if ok then self._libTabHooked = true end
end

function UI:_RestoreNativeFrame()
  local frame = GetNativeAHFrame()
  if frame and self._nativeHidden and frame.SetScale then
    pcall(frame.SetScale, frame, self._nativeScale or 1)
  end
  self._nativeHidden = false
  if self._tabKind == "modern-fallback" and self.ahTab and type(PanelTemplates_DeselectTab) == "function" then
    pcall(PanelTemplates_DeselectTab, self.ahTab)
  end
  return frame
end

function UI:AttachAHTab()
  if self.ahTab then return true end
  local frame = GetNativeAHFrame()
  if not frame then return false end

  if _G.AuctionHouseFrame and frame == _G.AuctionHouseFrame then
    -- Prefer shared LibAHTab-1-0 bar (used by Gold Capped, Auctionator, TSM, OFA)
    local lib = GetLibAHTab()
    if lib then
      local exists = false
      if type(lib.DoesIDExist) == "function" then
        local ok, val = pcall(lib.DoesIDExist, lib, AH_TAB_ID)
        exists = ok and val or false
      end
      if not exists then
        self._tabContent = CreateFrame("Frame", nil, frame)
        local ok = pcall(lib.CreateTab, lib, AH_TAB_ID, self._tabContent, "|cffffd100GoblinPi|r", "GoblinPi")
        if not ok then
          self._tabContent = nil
        end
      end
      local ok, btn = pcall(lib.GetButton, lib, AH_TAB_ID)
      if ok and btn then
        self._tabLibrary = lib
        self.ahTab = btn
        self._tabKind = "modern-library"
        btn:SetScript("OnClick", function() UI:OpenAHView() end)
        self:_PrioritizeLibAHTab(lib)
        self:_InstallLibAHTabPriorityHook(lib)
        return true
      end
    end

    -- Standalone fallback when LibAHTab-1-0 is not present
    -- Capture reference tab BEFORE CreateFrame (Retail/Forever template appends self to frame.Tabs)
    local reference = frame.Tabs and frame.Tabs[#frame.Tabs]
    local button = nil
    local ok, val = pcall(CreateFrame, "Button", "GoblinPiAuctionHouseTab", frame, "AuctionHouseFrameDisplayModeTabTemplate")
    if ok then button = val end
    if not button then
      ok, val = pcall(CreateFrame, "Button", "GoblinPiAuctionHouseTab", frame, "UIPanelButtonTemplate")
      if ok then button = val end
    end
    if not button then return false end

    button:SetText("|cffffd100GoblinPi|r")
    if reference == button then reference = nil end
    local offsetX = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE or (frame.SetDisplayMode ~= nil)) and 3 or -14
    if reference then
      button:SetPoint("TOPLEFT", reference, "TOPRIGHT", offsetX, 0)
    else
      button:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 20, -24)
    end
    if type(PanelTemplates_TabResize) == "function" then
      pcall(PanelTemplates_TabResize, button, 20, nil, 80)
    else
      button:SetSize(96, 24)
    end
    if type(PanelTemplates_DeselectTab) == "function" then
      pcall(PanelTemplates_DeselectTab, button)
    end
    button:SetScript("OnClick", function() UI:OpenAHView() end)
    button:Show()
    self.ahTab = button
    self._tabKind = "modern-fallback"
    return true
  else
    -- Legacy AuctionFrame
    local tabId = (tonumber(frame.numTabs) or 0) + 1
    local name = "AuctionFrameTab" .. tabId
    local ok, button = pcall(CreateFrame, "Button", name, frame, "AuctionTabTemplate")
    if not ok or not button then
      ok, button = pcall(CreateFrame, "Button", name, frame, "UIPanelButtonTemplate")
      if not ok or not button then return false end
    end
    button:SetID(tabId)
    button:SetText("|cffffd100GoblinPi|r")
    local prev = _G["AuctionFrameTab" .. (tabId - 1)]
    if prev then
      button:SetPoint("LEFT", prev, "RIGHT", -8, 0)
    else
      button:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 20, -24)
    end
    if type(PanelTemplates_TabResize) == "function" then
      pcall(PanelTemplates_TabResize, button, 0, nil, 72)
    end
    if type(PanelTemplates_SetNumTabs) == "function" then
      pcall(PanelTemplates_SetNumTabs, frame, tabId)
    else
      frame.numTabs = tabId
    end
    if type(PanelTemplates_EnableTab) == "function" then
      pcall(PanelTemplates_EnableTab, frame, tabId)
    end
    button:SetScript("OnClick", function() UI:OpenAHView() end)
    button:Show()
    self.ahTab = button
    self._tabKind = "legacy"
    return true
  end
end

function UI:OpenAHView()
  if not (NS.AH and NS.AH.isOpen) then return false end
  if not self.frame then self:CreateMainFrame() end
  self:AttachAHTab()

  local frame = GetNativeAHFrame()
  if self._tabKind == "modern-library" and self._tabLibrary then
    pcall(self._tabLibrary.SetSelected, self._tabLibrary, AH_TAB_ID)
  end
  if frame and frame.GetScale then
    local scale = frame:GetScale() or 1
    self._nativeScale = (scale >= 0.5) and scale or 1
    if frame.Show then pcall(frame.Show, frame) end
    if frame.SetScale then pcall(frame.SetScale, frame, NATIVE_SCALE_EPSILON) end
    self._nativeHidden = true
  end

  self._switchingAH = true
  self.ahModeActive = true
  self.frame:Show()
  if self.wowUIBtn then self.wowUIBtn:Show() end
  self:ShowTab(NS.db.ui.activeTab or "browse")
  self._switchingAH = false
  return true
end

function UI:ShowBlizzardUI()
  self._switchingAH = true
  self.ahModeActive = false
  if NS.Scanner then NS.Scanner:StopScan() end
  if NS.AH then NS.AH:CancelReplicateRead() end
  if self.wowUIBtn then self.wowUIBtn:Hide() end
  if self.frame and self.frame:IsShown() then self.frame:Hide() end

  local frame = self:_RestoreNativeFrame()
  if frame then
    local mode = _G.AuctionHouseFrameDisplayMode and AuctionHouseFrameDisplayMode.Buy
    if mode and frame.SetDisplayMode then
      pcall(frame.SetDisplayMode, frame, mode)
    end
    if frame.Show then pcall(frame.Show, frame) end
  end
  self._switchingAH = false
  return true
end

function UI:OnAHClosed()
  self._switchingAH = true
  self.ahModeActive = false
  if NS.Scanner then NS.Scanner:StopScan() end
  if NS.AH then NS.AH:CancelReplicateRead() end
  if self.wowUIBtn then self.wowUIBtn:Hide() end
  self:_RestoreNativeFrame()
  if self.frame and self.frame:IsShown() then
    self.frame:Hide()
  end
  self._switchingAH = false
end

-- ---------- Dashboard ----------
function UI:BuildDashboard(panel)
  local h = MakeLabel(panel, "|cffffd100Welcome to GoblinPi|r  |cff8f96a8— Everyone wants a piece of the Pi.|r", "GameFontNormalLarge")
  h:SetPoint("TOPLEFT", 6, -4)
  local sub = MakeLabel(panel, "Raspberry Pi 4-synced Auction House suite. Strictly hardware-click buys (ToS compliant).")
  sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -6)
  sub:SetTextColor(0.65, 0.68, 0.75)

  local info = MakeLabel(panel, "", "GameFontNormal")
  info:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -24)
  info:SetJustifyH("LEFT")
  info:SetWidth(680)

  local browseBtn = MakeButton(panel, "Browse Auction House", 175, 30, function()
    UI:ShowTab("browse")
  end, true)
  browseBtn:SetPoint("TOPLEFT", info, "BOTTOMLEFT", 0, -24)

  local oppBtn = MakeButton(panel, "Opportunities List", 160, 30, function()
    UI:ShowTab("opportunities")
  end, false)
  oppBtn:SetPoint("LEFT", browseBtn, "RIGHT", 10, 0)

  local scanBtn = MakeButton(panel, "Whole-House Scan", 150, 30, function()
    NS.AH:RequestWholeHouseScan()
    UI:ShowTab("vendor")
  end, false)
  scanBtn:SetPoint("LEFT", oppBtn, "RIGHT", 10, 0)

  local commBtn = MakeButton(panel, "Commodity Sniper", 150, 30, function()
    UI:ShowTab("commodity")
  end, false)
  commBtn:SetPoint("LEFT", scanBtn, "RIGHT", 10, 0)

  self.refreshDashboard = function()
    local meta = GoblinPi_PriceData and GoblinPi_PriceData.meta or {}
    local acct = NS.Accounting:GetSummary()
    local ahMode = NS.AH.isModern and "Modern C_AuctionHouse (WoW Forever)" or "Legacy QueryAuctionItems"
    info:SetText(string.format(
      "|cffffd100Active AH View:|r %s   (Use H / A / N in top bar to switch)\n" ..
      "|cffffd100Data Sync:|r %s  (%s, %d items)\n" ..
      "|cffffd100AH API Mode:|r %s\n" ..
      "|cffffd100Loaded Opp List:|r %d item(s) (%s)\n" ..
      "|cffffd100Watchlist Targets:|r %d   |cffffd100Cross-Faction Deals:|r %d\n" ..
      "|cffffd100Accounting Profit:|r %s  (%d logged entries)\n" ..
      "|cffffd100Opp Hits:|r %d   |cffffd100Commodity Deals:|r %d   |cffffd100Vendor:|r %d   |cffffd100DE:|r %d",
      NS:GetActiveFaction(),
      NS:GetSyncAgeText(),
      meta.realm or "Unknown",
      meta.itemCount or 0,
      ahMode,
      #(NS.db.opportunityList or {}),
      NS.db.opportunityListSource ~= "" and NS.db.opportunityListSource or "None",
      self:CountWatchlist(),
      (GoblinPi_PriceData and GoblinPi_PriceData.crossFaction and #GoblinPi_PriceData.crossFaction) or 0,
      NS:FormatMoney(acct.profit),
      acct.count,
      #NS.Scanner.results.opportunities,
      #NS.Scanner.results.commodity,
      #NS.Scanner.results.vendor,
      #NS.Scanner.results.de
    ))
  end
end

function UI:CountWatchlist()
  local c, seen = 0, {}
  if GoblinPi_PriceData and GoblinPi_PriceData.watchlist then
    for id in pairs(GoblinPi_PriceData.watchlist) do seen[id] = true; c = c + 1 end
  end
  if NS.db.watchlist then
    for id in pairs(NS.db.watchlist) do if not seen[id] then c = c + 1 end end
  end
  return c
end

-- ---------- Browse Workspace (Gold Capped-style AH Landing Screen) ----------
function UI:BuildBrowseTab(panel)
  local cfg = NS.db.settings
  self.browseView = "selection" -- "selection" | "results"
  local selectedGroups = {}
  local groupFilter = ""

  local h = MakeLabel(panel, "|cffffd100Browse|r", "GameFontNormalLarge")
  h:SetPoint("TOPLEFT", 4, -2)
  local sub = MakeLabel(panel, "Search any item or scan your groups, compare live prices with Pi 4 values, and buy safely.")
  sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -4)
  sub:SetTextColor(0.65, 0.68, 0.75)

  -- 1. Top Search Card
  local searchCard = CreateFrame("Frame", nil, panel)
  searchCard:SetPoint("TOPLEFT", 0, -40)
  searchCard:SetPoint("TOPRIGHT", 0, -40)
  searchCard:SetHeight(86)
  MakeBackdrop(searchCard, BG_PANEL, BORDER)

  local sTitle = MakeLabel(searchCard, "|cffffd100Search the Auction House|r", "GameFontNormalSmall")
  sTitle:SetPoint("TOPLEFT", 12, -8)
  local sHint = MakeLabel(searchCard, "Any item, in a group or not. Shift-click an item to search for it.", "GameFontNormalSmall")
  sHint:SetPoint("TOPRIGHT", -12, -8)
  sHint:SetTextColor(0.60, 0.63, 0.70)

  local searchEB = MakeInput(searchCard, 598, "", function(val)
    if val and val ~= "" then
      self.browseView = "results"
      NS.Scanner:StartBrowseSearch(val)
      if self.refreshBrowse then self.refreshBrowse() end
    end
  end)
  searchEB:SetPoint("TOPLEFT", 12, -26)
  searchEB:SetHeight(24)

  local searchBtn = MakeButton(searchCard, "Search", 94, 24, function()
    local val = searchEB:GetText()
    if val and val ~= "" then
      self.browseView = "results"
      NS.Scanner:StartBrowseSearch(val)
      if self.refreshBrowse then self.refreshBrowse() end
    end
  end, true)
  searchBtn:SetPoint("LEFT", searchEB, "RIGHT", 10, 0)

  -- Recent search pills row
  local recLbl = MakeLabel(searchCard, "Recent", "GameFontNormalSmall")
  recLbl:SetPoint("TOPLEFT", 12, -59)
  recLbl:SetTextColor(0.60, 0.63, 0.70)

  local clearRecBtn = MakeButton(searchCard, "Clear", 52, 20, function()
    NS.db.recentSearches = {}
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  clearRecBtn:SetPoint("TOPRIGHT", -12, -56)

  local recentPills = {}
  local function RefreshRecentPills()
    for _, pb in ipairs(recentPills) do pb:Hide() end
    local recents = NS.db.recentSearches or {}
    local xOff = 58
    local maxRight = 640
    for i, term in ipairs(recents) do
      if i > 8 then break end
      local txt = tostring(term)
      local disp = #txt > 16 and (txt:sub(1, 15) .. "...") or txt
      local pillW = math.max(46, math.min(130, #disp * 6.5 + 16))
      if xOff + pillW > maxRight then break end
      local pb = recentPills[i]
      if not pb then
        pb = MakeButton(searchCard, disp, pillW, 20, nil, false)
        recentPills[i] = pb
      end
      pb:SetSize(pillW, 20)
      pb.text:SetText(disp)
      pb:ClearAllPoints()
      pb:SetPoint("TOPLEFT", xOff, -56)
      pb:SetScript("OnClick", function()
        searchEB:SetText(txt)
        self.browseView = "results"
        NS.Scanner:StartBrowseSearch(txt)
        if self.refreshBrowse then self.refreshBrowse() end
      end)
      pb:Show()
      xOff = xOff + pillW + 6
    end
  end

  -- Hook Shift-click on items when Browse tab is visible
  if not self._browseShiftHooked and hooksecurefunc and HandleModifiedItemClick then
    self._browseShiftHooked = true
    hooksecurefunc("HandleModifiedItemClick", function(itemLink)
      if not itemLink or not IsShiftKeyDown() then return end
      if self.frame and self.frame:IsShown() and self.activeTab == "browse" then
        local name = itemLink:match("|h%[(.-)%]|h")
        searchEB:SetText(name or itemLink)
        self.browseView = "results"
        NS.Scanner:StartBrowseSearch(itemLink)
        if self.refreshBrowse then self.refreshBrowse() end
      end
    end)
  end

  -- 2. Selection Sub-View (Left: Groups checklist | Right: Group shopping scan)
  local selView = CreateFrame("Frame", nil, panel)
  selView:SetPoint("TOPLEFT", searchCard, "BOTTOMLEFT", 0, -10)
  selView:SetPoint("BOTTOMRIGHT", 0, 0)

  local leftW = 356
  local groupsCard = CreateFrame("Frame", nil, selView)
  groupsCard:SetPoint("TOPLEFT", 0, 0)
  groupsCard:SetPoint("BOTTOMLEFT", 0, 0)
  groupsCard:SetWidth(leftW)
  MakeBackdrop(groupsCard, BG_PANEL, BORDER)

  local gTitle = MakeLabel(groupsCard, "|cffffd100Groups|r", "GameFontNormal")
  gTitle:SetPoint("TOPLEFT", 12, -10)

  local selAllBtn = MakeButton(groupsCard, "Select all", 72, 22, function()
    for _, gn in ipairs(NS:GetGroupNames()) do selectedGroups[gn] = true end
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  selAllBtn:SetPoint("TOPRIGHT", -12, -8)

  local gFilterEB = MakeInput(groupsCard, leftW - 24, "", function(val)
    groupFilter = tostring(val or ""):lower()
    if self.refreshBrowse then self.refreshBrowse() end
  end)
  gFilterEB:SetPoint("TOPLEFT", 12, -36)
  gFilterEB:SetScript("OnTextChanged", function(s)
    groupFilter = tostring(s:GetText() or ""):lower()
    if self.refreshBrowse then self.refreshBrowse() end
  end)

  local gScroll = CreateFrame("ScrollFrame", nil, groupsCard, "UIPanelScrollFrameTemplate")
  gScroll:SetPoint("TOPLEFT", 10, -66)
  gScroll:SetPoint("BOTTOMRIGHT", -28, 48)
  local gContent = CreateFrame("Frame", nil, gScroll)
  gContent:SetSize(leftW - 42, 1)
  gScroll:SetScrollChild(gContent)

  local selCountLbl = MakeLabel(groupsCard, "No groups selected", "GameFontNormalSmall")
  selCountLbl:SetPoint("BOTTOMLEFT", 12, 30)
  selCountLbl:SetTextColor(0.65, 0.68, 0.75)

  local clearGrpBtn = MakeButton(groupsCard, "Clear", 64, 22, function()
    selectedGroups = {}
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  clearGrpBtn:SetPoint("BOTTOMLEFT", 12, 6)

  local runGrpBtn = MakeButton(groupsCard, "Run shopping scan", 150, 22, function()
    local list = {}
    for _, gn in ipairs(NS:GetGroupNames()) do
      if selectedGroups[gn] then table.insert(list, gn) end
    end
    if #list == 0 then
      NS:Print("Tick at least one group first.")
      return
    end
    self.browseView = "results"
    NS.Scanner:StartGroupShoppingScan(list)
    if self.refreshBrowse then self.refreshBrowse() end
  end, true)
  runGrpBtn:SetPoint("BOTTOMRIGHT", -12, 6)

  local groupCheckRows = {}
  local function RefreshGroupList()
    for _, r in ipairs(groupCheckRows) do r:Hide() end
    local names = NS:GetGroupNames()
    local shownIdx = 0
    local selCount, selItems = 0, 0
    for _, gn in ipairs(names) do
      local cnt = #NS:GetGroupItems(gn)
      if selectedGroups[gn] then
        selCount = selCount + 1
        selItems = selItems + cnt
      end
      if groupFilter == "" or gn:lower():find(groupFilter, 1, true) then
        shownIdx = shownIdx + 1
        local row = groupCheckRows[shownIdx]
        if not row then
          row = CreateFrame("Frame", nil, gContent)
          row:SetSize(leftW - 42, 28)
          MakeBackdrop(row, BG_ROW, BORDER)
          local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
          cb:SetSize(22, 22)
          cb:SetPoint("LEFT", 4, 0)
          local lbl = MakeLabel(row, "", "GameFontNormalSmall")
          lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0)
          lbl:SetTextColor(0.92, 0.93, 0.96)
          local cntLbl = MakeLabel(row, "", "GameFontNormalSmall")
          cntLbl:SetPoint("RIGHT", -10, 0)
          cntLbl:SetTextColor(0.65, 0.68, 0.75)
          row._cb = cb
          row._lbl = lbl
          row._cnt = cntLbl
          groupCheckRows[shownIdx] = row
        end
        row:SetPoint("TOPLEFT", 0, -(shownIdx - 1) * 32)
        row._cb:SetChecked(selectedGroups[gn] and true or false)
        row._cb:SetScript("OnClick", function(s)
          selectedGroups[gn] = s:GetChecked() and true or nil
          if self.refreshBrowse then self.refreshBrowse() end
        end)
        row._lbl:SetText(gn)
        row._cnt:SetText(tostring(cnt))
        row:Show()
      end
    end
    gContent:SetHeight(math.max(60, shownIdx * 32))
    if selCount == 0 then
      selCountLbl:SetText("No groups selected")
    else
      selCountLbl:SetText(string.format("|cffffd100%d group(s)|r selected (%d items)", selCount, selItems))
    end
  end

  -- Right Card: Group shopping scan & % comparison toggle
  local rightCard = CreateFrame("Frame", nil, selView)
  rightCard:SetPoint("TOPLEFT", groupsCard, "TOPRIGHT", 10, 0)
  rightCard:SetPoint("BOTTOMRIGHT", 0, 0)
  MakeBackdrop(rightCard, BG_PANEL, BORDER)

  local rTitle = MakeLabel(rightCard, "|cffffd100Group shopping scan|r", "GameFontNormal")
  rTitle:SetPoint("TOPLEFT", 14, -12)
  local rDesc = MakeLabel(rightCard, "Tick groups on the left and run the scan. GoblinPi queries each item live against the WoW Forever Auction House and compares it with your Pi 4 prices.", "GameFontNormalSmall")
  rDesc:SetPoint("TOPLEFT", 14, -34)
  rDesc:SetPoint("TOPRIGHT", -14, -34)
  rDesc:SetJustifyH("LEFT")
  rDesc:SetWordWrap(true)
  rDesc:SetTextColor(0.68, 0.71, 0.78)

  local cmpLbl = MakeLabel(rightCard, "|cffffd100Percent comparison|r", "GameFontNormalSmall")
  cmpLbl:SetPoint("TOPLEFT", 14, -84)

  local cmpSub = MakeLabel(rightCard, "The % column divides the live unit buyout by the selected Pi 4 reference.", "GameFontNormalSmall")
  cmpSub:SetPoint("TOPLEFT", 14, -100)
  cmpSub:SetPoint("TOPRIGHT", -14, -100)
  cmpSub:SetJustifyH("LEFT")
  cmpSub:SetTextColor(0.60, 0.63, 0.70)

  local cmpRealmBtn = MakeButton(rightCard, "Realm Value", 120, 26, function()
    cfg.browseCompare = "realm"
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  cmpRealmBtn:SetPoint("TOPLEFT", 14, -122)

  local cmpSoldBtn = MakeButton(rightCard, "Sold Value", 120, 26, function()
    cfg.browseCompare = "sold"
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  cmpSoldBtn:SetPoint("LEFT", cmpRealmBtn, "RIGHT", 10, 0)

  local stepsLbl = MakeLabel(rightCard,
    "1. Search an item above, or tick groups and run the scan\n\n" ..
    "2. Review live % vs Pi 4 Realm / Sold Value\n\n" ..
    "3. Click Load to verify exact listing, then Buy safely",
    "GameFontNormalSmall"
  )
  stepsLbl:SetPoint("TOPLEFT", 14, -172)
  stepsLbl:SetPoint("TOPRIGHT", -14, -172)
  stepsLbl:SetJustifyH("LEFT")
  stepsLbl:SetTextColor(0.84, 0.86, 0.91)

  -- 3. Results Sub-View
  local resView = CreateFrame("Frame", nil, panel)
  resView:SetPoint("TOPLEFT", searchCard, "BOTTOMLEFT", 0, -8)
  resView:SetPoint("BOTTOMRIGHT", 0, 0)
  resView:Hide()

  local resBar = CreateFrame("Frame", nil, resView)
  resBar:SetPoint("TOPLEFT", 0, 0)
  resBar:SetPoint("TOPRIGHT", 0, 0)
  resBar:SetHeight(32)
  MakeBackdrop(resBar, BG_PANEL, BORDER)

  local backBtn = MakeButton(resBar, "< Back", 66, 22, function()
    self.browseView = "selection"
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  backBtn:SetPoint("LEFT", 8, 0)

  local resRealmBtn = MakeButton(resBar, "Realm %", 72, 22, function()
    cfg.browseCompare = "realm"
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  resRealmBtn:SetPoint("LEFT", backBtn, "RIGHT", 8, 0)

  local resSoldBtn = MakeButton(resBar, "Sold %", 68, 22, function()
    cfg.browseCompare = "sold"
    if self.refreshBrowse then self.refreshBrowse() end
  end, false)
  resSoldBtn:SetPoint("LEFT", resRealmBtn, "RIGHT", 6, 0)

  local resStopBtn = MakeButton(resBar, "Stop", 56, 22, function()
    NS.Scanner:StopScan()
  end, false)
  resStopBtn:SetPoint("RIGHT", -8, 0)

  local resRescanBtn = MakeButton(resBar, "Rescan", 66, 22, function()
    if NS.Scanner.browseMode == "groups" then
      local list = {}
      for _, gn in ipairs(NS:GetGroupNames()) do
        if selectedGroups[gn] then table.insert(list, gn) end
      end
      if #list > 0 then NS.Scanner:StartGroupShoppingScan(list) end
    else
      NS.Scanner:StartBrowseSearch(searchEB:GetText())
    end
  end, true)
  resRescanBtn:SetPoint("RIGHT", resStopBtn, "LEFT", -6, 0)

  local resCountLbl = MakeLabel(resBar, "", "GameFontNormalSmall")
  resCountLbl:SetPoint("RIGHT", resRescanBtn, "LEFT", -12, 0)
  resCountLbl:SetTextColor(0.65, 0.68, 0.75)

  local progBar = MakeProgressBar(resView, 18)
  progBar:SetPoint("TOPLEFT", resBar, "BOTTOMLEFT", 0, -5)
  progBar:SetPoint("TOPRIGHT", resBar, "BOTTOMRIGHT", 0, -5)
  self.progressBarsByKey["browse"] = progBar

  -- Column headers
  local hdrRow = CreateFrame("Frame", nil, resView)
  hdrRow:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", 0, -4)
  hdrRow:SetPoint("TOPRIGHT", progBar, "BOTTOMRIGHT", 0, -4)
  hdrRow:SetHeight(20)
  MakeBackdrop(hdrRow, BG_PANEL, BORDER)

  local cols = {
    { text = "Item", x = 8, justify = "LEFT" },
    { text = "Avail", x = 238, justify = "RIGHT", w = 42 },
    { text = "Buyout", x = 284, justify = "RIGHT", w = 82 },
    { text = "Realm Val", x = 370, justify = "RIGHT", w = 82 },
    { text = "Sold Val", x = 456, justify = "RIGHT", w = 82 },
    { text = "%", x = 542, justify = "RIGHT", w = 40 },
    { text = "Qty", x = 588, justify = "CENTER", w = 46 },
    { text = "Action", x = 640, justify = "CENTER", w = 56 },
  }
  for _, c in ipairs(cols) do
    local fs = MakeLabel(hdrRow, c.text, "GameFontNormalSmall")
    fs:SetPoint("LEFT", c.x, 0)
    if c.w then fs:SetWidth(c.w) end
    fs:SetJustifyH(c.justify)
    fs:SetTextColor(0.62, 0.65, 0.72)
  end

  local resSF = CreateFrame("ScrollFrame", nil, resView, "UIPanelScrollFrameTemplate")
  resSF:SetPoint("TOPLEFT", hdrRow, "BOTTOMLEFT", 0, -3)
  resSF:SetPoint("BOTTOMRIGHT", -22, 0)
  local resContent = CreateFrame("Frame", nil, resSF)
  resContent:SetSize(706, 1)
  resSF:SetScrollChild(resContent)

  local resRows = {}
  local function UpdateCompareButtons()
    local isSold = (cfg.browseCompare == "sold")
    for _, pair in ipairs({ { cmpRealmBtn, not isSold }, { cmpSoldBtn, isSold }, { resRealmBtn, not isSold }, { resSoldBtn, isSold } }) do
      local b, active = pair[1], pair[2]
      if active then
        MakeBackdrop(b, { 0.24, 0.19, 0.08, 1 }, GOLD)
        b.text:SetTextColor(0.96, 0.77, 0.26)
      else
        MakeBackdrop(b, BG_ROW, BORDER)
        b.text:SetTextColor(0.82, 0.84, 0.89)
      end
    end
  end

  self.refreshBrowse = function()
    RefreshRecentPills()
    UpdateCompareButtons()
    local showResults = (self.browseView == "results")
    selView:SetShown(not showResults)
    resView:SetShown(showResults)
    if not showResults then
      RefreshGroupList()
      return
    end

    local list = NS.Scanner.results.browse or {}
    local isSold = (cfg.browseCompare == "sold")
    -- Recompute % against active comparison mode
    for _, it in ipairs(list) do
      local ref = isSold and ((it.soldValue and it.soldValue > 0) and it.soldValue or it.realmValue)
        or ((it.realmValue and it.realmValue > 0) and it.realmValue or it.soldValue)
      if ref and ref > 0 and it.unitPrice and it.unitPrice > 0 then
        it.pct = (it.unitPrice / ref) * 100
      else
        it.pct = nil
      end
    end
    resCountLbl:SetText(string.format("%d result(s)", #list))

    for _, rf in ipairs(resRows) do rf:Hide() end
    for i, it in ipairs(list) do
      local rf = resRows[i]
      if not rf then
        rf = CreateFrame("Frame", nil, resContent)
        rf:SetSize(704, 28)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 20, 6)
        AttachRowItemTooltip(rf)
        rf.name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.name:SetPoint("LEFT", 30, 0)
        rf.name:SetWidth(204)
        rf.name:SetJustifyH("LEFT")
        rf.name:SetWordWrap(false)
        if rf.name.SetMaxLines then rf.name:SetMaxLines(1) end
        rf.qty = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.qty:SetPoint("LEFT", 238, 0)
        rf.qty:SetWidth(42)
        rf.qty:SetJustifyH("RIGHT")
        rf.buy = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.buy:SetPoint("LEFT", 284, 0)
        rf.buy:SetWidth(82)
        rf.buy:SetJustifyH("RIGHT")
        rf.rv = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.rv:SetPoint("LEFT", 370, 0)
        rf.rv:SetWidth(82)
        rf.rv:SetJustifyH("RIGHT")
        rf.sv = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.sv:SetPoint("LEFT", 456, 0)
        rf.sv:SetWidth(82)
        rf.sv:SetJustifyH("RIGHT")
        rf.pct = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.pct:SetPoint("LEFT", 542, 0)
        rf.pct:SetWidth(40)
        rf.pct:SetJustifyH("RIGHT")
        rf.buyQtyEB = MakeInput(rf, 44, "1", nil)
        rf.buyQtyEB:SetPoint("LEFT", 588, 0)
        rf.buyQtyEB:SetHeight(20)
        rf.buyQtyEB:SetNumeric(true)
        rf.buyQtyEB:SetMaxLetters(4)
        rf.buyQtyEB:SetJustifyH("CENTER")
        rf.buyQtyEB:Hide()
        rf.actBtn = MakeButton(rf, "Load", 56, 20, nil, false)
        rf.actBtn:SetPoint("RIGHT", -4, 0)
        resRows[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
      rf._tipItemId = it.itemId
      rf._tipLink = it.itemLink
      rf.icon:SetTexture(NS:GetItemIcon(it.itemId, it.icon))
      rf.name:SetText(NS:ResolveItemName(it.itemId, it.name))
      rf.qty:SetText(tostring(it.totalQty or it.qty or 0))
      rf.buy:SetText(NS:FormatMoneyPlain(it.unitPrice))
      rf.rv:SetText((it.realmValue and it.realmValue > 0) and NS:FormatMoneyPlain(it.realmValue) or "-")
      rf.sv:SetText((it.soldValue and it.soldValue > 0) and NS:FormatMoneyPlain(it.soldValue) or "-")
      if it.pct then
        local col = (it.pct <= 80 and "|cff2ecc71") or (it.pct <= 100 and "|cffffd100") or "|cffff5555"
        rf.pct:SetText(string.format("%s%.0f%%|r", col, it.pct))
      else
        rf.pct:SetText("-")
      end

      if it.needsExact then
        rf.buyQtyEB:Hide()
        rf.actBtn:SetScript("OnEnter", nil)
        rf.actBtn:SetScript("OnLeave", nil)
        MakeBackdrop(rf.actBtn, BG_PANEL, BORDER)
        rf.actBtn.text:SetText("Load")
        rf.actBtn.text:SetTextColor(0.92, 0.93, 0.96)
        rf.actBtn:SetScript("OnClick", function()
          NS.Scanner:RefreshBrowseRow(i)
        end)
      else
        local maxAvail = math.max(1, tonumber(it.totalQty or it.qty) or 1)
        local function GetClampedBuyQty()
          local raw = tonumber(rf.buyQtyEB:GetText()) or tonumber(it.buyQty) or 1
          local clamped = math.max(1, math.min(maxAvail, math.floor(raw)))
          it.buyQty = clamped
          return clamped
        end

        local function DoBrowseBuy()
          if it.isCommodity then
            local wantQty = GetClampedBuyQty()
            local filledQty, maxUnit, totalCost = NS.Scanner:EstimateCommodityOrder(it.tiers, wantQty, it.unitPrice)
            NS.AH:BuyCommodity(it.itemId, filledQty, maxUnit, totalCost)
          elseif it.auctionId then
            NS.AH:BuyAuction(it.auctionId, it.buyout, it.itemId, it.itemLink or it.name, it.qty or 1)
          end
        end

        if it.isCommodity then
          it.buyQty = math.max(1, math.min(maxAvail, math.floor(tonumber(it.buyQty) or 1)))
          if not rf.buyQtyEB:HasFocus() then
            rf.buyQtyEB:SetText(tostring(it.buyQty))
          end
          rf.buyQtyEB:SetScript("OnTextChanged", function(eb)
            local v = tonumber(eb:GetText())
            if v and v >= 1 then
              it.buyQty = math.min(maxAvail, math.floor(v))
            end
          end)
          rf.buyQtyEB:SetScript("OnEnterPressed", function(eb)
            eb:ClearFocus()
            eb:SetText(tostring(GetClampedBuyQty()))
          end)
          rf.buyQtyEB:Show()
        else
          rf.buyQtyEB:Hide()
        end

        MakeBackdrop(rf.actBtn, GOLD, GOLD)
        rf.actBtn.text:SetText("Buy")
        rf.actBtn.text:SetTextColor(0.08, 0.08, 0.08)
        rf.actBtn:SetScript("OnEnter", function(btn)
          if not GameTooltip then return end
          GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
          if it.isCommodity then
            local wantQty = GetClampedBuyQty()
            local filledQty, maxUnit, totalCost = NS.Scanner:EstimateCommodityOrder(it.tiers, wantQty, it.unitPrice)
            GameTooltip:AddLine(string.format("Buy %dx %s", filledQty, NS:ResolveItemName(it.itemId, it.name)), 1, 0.82, 0.16)
            GameTooltip:AddLine("Estimated Total: " .. NS:FormatMoneyPlain(totalCost), 0.92, 0.93, 0.96)
            GameTooltip:AddLine("Max Unit Price: " .. NS:FormatMoneyPlain(maxUnit), 0.70, 0.74, 0.82)
            if maxAvail > 1 then
              GameTooltip:AddLine(string.format("Available: %d (edit Qty box to change)", maxAvail), 0.55, 0.85, 0.65)
            end
          else
            GameTooltip:AddLine("Buy " .. NS:ResolveItemName(it.itemId, it.name), 1, 0.82, 0.16)
            GameTooltip:AddLine("Buyout: " .. NS:FormatMoneyPlain(it.buyout), 0.92, 0.93, 0.96)
          end
          GameTooltip:Show()
        end)
        rf.actBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        rf.actBtn:SetScript("OnClick", DoBrowseBuy)
      end
      rf:Show()
    end
    resContent:SetHeight(math.max(80, #list * 30))
  end

  self.refreshBrowse()
end

-- ---------- Post / Sell Tab (Bag Scanner: AH Profit vs DE vs Vendor) ----------
local function GetBagSlotCount(bag)
  if C_Container and C_Container.GetContainerNumSlots then
    return C_Container.GetContainerNumSlots(bag) or 0
  elseif GetContainerNumSlots then
    return GetContainerNumSlots(bag) or 0
  end
  return 0
end

local function GetBagSlotItem(bag, slot)
  if C_Container and C_Container.GetContainerItemInfo then
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if not info or not info.itemID then return nil end
    return info.itemID, info.hyperlink, info.stackCount or 1, info.isBound == true
  elseif GetContainerItemInfo then
    local _, count, _, _, _, _, link, _, _, itemID = GetContainerItemInfo(bag, slot)
    if not link then return nil end
    local id = itemID or NS:GetItemIDFromLink(link)
    return id, link, count or 1, false
  end
  return nil
end

local function IsBagSlotBound(bag, slot, fallbackBound)
  if fallbackBound then return true end
  if ItemLocation and ItemLocation.CreateFromBagAndSlot and C_Item and C_Item.IsBound then
    local okLoc, loc = pcall(ItemLocation.CreateFromBagAndSlot, ItemLocation, bag, slot)
    if okLoc and loc then
      local okB, bound = pcall(C_Item.IsBound, loc)
      if okB then return bound == true end
    end
  end
  return false
end

local function DetectIsCommodity(bag, slot, classID, maxStack)
  if ItemLocation and ItemLocation.CreateFromBagAndSlot and C_AuctionHouse and C_AuctionHouse.GetItemCommodityStatus then
    local okLoc, loc = pcall(ItemLocation.CreateFromBagAndSlot, ItemLocation, bag, slot)
    if okLoc and loc then
      local okSt, status = pcall(C_AuctionHouse.GetItemCommodityStatus, loc)
      if okSt and Enum and Enum.ItemCommodityStatus then
        return status == Enum.ItemCommodityStatus.Commodity
      end
    end
  end
  if classID == 0 or classID == 7 then return true end
  if maxStack and maxStack > 1 and classID ~= 1 and classID ~= 2 and classID ~= 4 and classID ~= 9 then
    return true
  end
  return false
end

function UI:BuildPostTab(panel)
  local cfg = NS.db.settings
  self.postPriceOverrides = self.postPriceOverrides or {}
  local lastScannedItems = {}

  local h = MakeLabel(panel, "|cffffd100Post / Sell|r", "GameFontNormalLarge")
  h:SetPoint("TOPLEFT", 4, -2)
  local sub = MakeLabel(panel, "Bags + Reagent Bag (non-soulbound). Click 'Scan Live AH' for undercuts, or any Post @ price to edit. Shift+Post overrides VENDOR.")
  sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -4)
  sub:SetTextColor(0.65, 0.68, 0.75)

  -- Toolbar Card (2 compact rows)
  local bar = CreateFrame("Frame", nil, panel)
  bar:SetPoint("TOPLEFT", 0, -38)
  bar:SetPoint("TOPRIGHT", 0, -38)
  bar:SetHeight(62)
  MakeBackdrop(bar, BG_PANEL, BORDER)

  local filterKeys = {
    { key = "ALL", label = "All" },
    { key = "POST AH", label = "POST AH" },
    { key = "DE", label = "DE" },
    { key = "VENDOR", label = "VENDOR" },
  }
  local filterBtns = {}
  local prevF = nil
  for _, fk in ipairs(filterKeys) do
    local fb = MakeButton(bar, fk.label, 78, 22, function()
      cfg.postFilter = fk.key
      if self.refreshPost then self.refreshPost() end
    end, false)
    if not prevF then
      fb:SetPoint("TOPLEFT", 8, -7)
    else
      fb:SetPoint("LEFT", prevF, "RIGHT", 5, 0)
    end
    filterBtns[fk.key] = fb
    prevF = fb
  end

  local scanLiveBtn = MakeButton(bar, "Scan Live AH", 92, 22, function()
    if NS.Scanner and NS.Scanner.scanning and NS.Scanner.scanMode == "post" then
      NS.Scanner:StopScan()
      return
    end
    if self.refreshPost then self.refreshPost() end
    if #lastScannedItems > 0 then
      NS.Scanner:StartPostBagScan(lastScannedItems)
    else
      NS:Print("No auctionable items found in bags 0-4.")
    end
  end, true)
  scanLiveBtn:SetPoint("TOPRIGHT", -8, -7)

  local refreshBtn = MakeButton(bar, "Refresh Bags", 86, 22, function()
    if IsShiftKeyDown and IsShiftKeyDown() then
      self.postPriceOverrides = {}
      NS:Print("Cleared custom Post @ price overrides.")
    end
    if self.refreshPost then self.refreshPost() end
  end, false)
  refreshBtn:SetPoint("RIGHT", scanLiveBtn, "LEFT", -6, 0)

  local cbAutoGrp = MakeCheckbox(bar, "Auto-Group", cfg.postAutoGroup ~= false, function(v)
    cfg.postAutoGroup = v
    if v and self.refreshPost then self.refreshPost() end
  end)
  cbAutoGrp:SetPoint("RIGHT", refreshBtn, "LEFT", -76, 0)

  -- Row 2: Duration & Undercut controls
  local durLbl = MakeLabel(bar, "Duration:", "GameFontNormalSmall")
  durLbl:SetPoint("TOPLEFT", 10, -36)
  durLbl:SetTextColor(0.68, 0.71, 0.78)
  local durBtns = {}
  local prevD = durLbl
  for _, d in ipairs({ { val = 1, label = "2h" }, { val = 2, label = "8h" }, { val = 3, label = "24h" } }) do
    local db = MakeButton(bar, d.label, 42, 20, function()
      cfg.postDuration = d.val
      if self.refreshPost then self.refreshPost() end
    end, false)
    db:SetPoint("LEFT", prevD, "RIGHT", 6, 0)
    durBtns[d.val] = db
    prevD = db
  end

  local ucLbl = MakeLabel(bar, "Undercut:", "GameFontNormalSmall")
  ucLbl:SetPoint("LEFT", prevD, "RIGHT", 16, 0)
  ucLbl:SetTextColor(0.68, 0.71, 0.78)
  local ucBtns = {}
  local prevU = ucLbl
  for _, u in ipairs({ "1c", "1s", "5%" }) do
    local ub = MakeButton(bar, u, 38, 20, function()
      cfg.postUndercutMode = u
      if self.refreshPost then self.refreshPost() end
    end, false)
    ub:SetPoint("LEFT", prevU, "RIGHT", 6, 0)
    ucBtns[u] = ub
    prevU = ub
  end

  local sumLbl = MakeLabel(bar, "", "GameFontNormalSmall")
  sumLbl:SetPoint("TOPRIGHT", -10, -37)
  sumLbl:SetTextColor(0.68, 0.71, 0.78)

  -- Progress bar (live bag AH check status)
  local postProgBar = MakeProgressBar(panel, 18)
  postProgBar:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -4)
  postProgBar:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -4)
  self.progressBarsByKey["post"] = postProgBar

  -- Column Headers
  local hdr = CreateFrame("Frame", nil, panel)
  hdr:SetPoint("TOPLEFT", postProgBar, "BOTTOMLEFT", 0, -4)
  hdr:SetPoint("TOPRIGHT", postProgBar, "BOTTOMRIGHT", 0, -4)
  hdr:SetHeight(20)
  MakeBackdrop(hdr, BG_PANEL, BORDER)

  local postCols = {
    { text = "Item / Group", x = 8, justify = "LEFT", w = 212 },
    { text = "Qty", x = 222, justify = "RIGHT", w = 28 },
    { text = "Vendor", x = 254, justify = "RIGHT", w = 64 },
    { text = "DE", x = 322, justify = "RIGHT", w = 64 },
    { text = "Post @ *", x = 390, justify = "RIGHT", w = 74 },
    { text = "Dep", x = 468, justify = "RIGHT", w = 52 },
    { text = "vs Vend", x = 524, justify = "RIGHT", w = 72 },
    { text = "Verdict", x = 600, justify = "CENTER", w = 54 },
    { text = "Action", x = 656, justify = "CENTER", w = 46 },
  }
  for _, c in ipairs(postCols) do
    local fs = MakeLabel(hdr, c.text, "GameFontNormalSmall")
    fs:SetPoint("LEFT", c.x, 0)
    fs:SetWidth(c.w)
    fs:SetJustifyH(c.justify)
    fs:SetTextColor(0.62, 0.65, 0.72)
  end

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 0, -3)
  sf:SetPoint("BOTTOMRIGHT", -22, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(704, 1)
  sf:SetScrollChild(content)

  -- Shared inline price editor positioned over whichever Post @ cell was clicked
  local inlineEB = CreateFrame("EditBox", nil, content, "InputBoxTemplate")
  inlineEB:SetSize(78, 22)
  inlineEB:SetAutoFocus(true)
  inlineEB:SetFrameLevel(30)
  inlineEB:Hide()
  inlineEB:SetScript("OnEscapePressed", function(eb)
    eb:ClearFocus()
    eb:Hide()
  end)
  inlineEB:SetScript("OnEnterPressed", function(eb)
    local itemId = eb._itemId
    local raw = tostring(eb:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    eb:ClearFocus()
    eb:Hide()
    if itemId then
      if raw == "" then
        UI.postPriceOverrides[itemId] = nil
      else
        local copper = NS:ParseMoney(raw)
        if copper and copper > 0 then
          UI.postPriceOverrides[itemId] = copper
        else
          UI.postPriceOverrides[itemId] = nil
        end
      end
      if UI.refreshPost then UI.refreshPost() end
    end
  end)
  inlineEB:SetScript("OnEditFocusLost", function(eb)
    eb:Hide()
  end)

  local rowFrames = {}
  local function StyleToggle(btn, active)
    if active then
      MakeBackdrop(btn, { 0.24, 0.19, 0.08, 1 }, GOLD)
      btn.text:SetTextColor(0.96, 0.77, 0.26)
    else
      MakeBackdrop(btn, BG_ROW, BORDER)
      btn.text:SetTextColor(0.84, 0.86, 0.90)
    end
  end

  self.refreshPost = function()
    local activeFac = NS:GetActiveFaction()
    local activeCut = NS:GetActiveAHCut(activeFac)
    local dur = (cfg.postDuration == 1 or cfg.postDuration == 3) and cfg.postDuration or 2
    local ucMode = cfg.postUndercutMode or "1c"
    local curFilter = cfg.postFilter or "ALL"

    durBtns[1].text:SetText("2h")
    durBtns[2].text:SetText("8h")
    durBtns[3].text:SetText("24h")
    StyleToggle(durBtns[1], dur == 1)
    StyleToggle(durBtns[2], dur == 2)
    StyleToggle(durBtns[3], dur == 3)
    StyleToggle(ucBtns["1c"], ucMode == "1c")
    StyleToggle(ucBtns["1s"], ucMode == "1s")
    StyleToggle(ucBtns["5%"], ucMode == "5%")

    if NS.Scanner and NS.Scanner.scanning and NS.Scanner.scanMode == "post" then
      scanLiveBtn.text:SetText("Stop Scan")
    else
      scanLiveBtn.text:SetText("Scan Live AH")
    end

    local allRows = {}
    lastScannedItems = {}
    local seenScan = {}
    local counts = { ALL = 0, ["POST AH"] = 0, DE = 0, VENDOR = 0 }
    local autoGrouped = 0
    local nowTs = time()

    local maxBag = (Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
    for bag = 0, maxBag do
      local numSlots = GetBagSlotCount(bag)
      for slot = 1, numSlots do
        local itemId, link, qty, rawBound = GetBagSlotItem(bag, slot)
        if itemId and link and not IsBagSlotBound(bag, slot, rawBound) then
          local name, _, quality, _, _, _, _, maxStack, _, _, vendorUnit, classID = GetItemInfo(link)
          local vendEach = vendorUnit or 0
          local vendTotal = vendEach * qty

          if not seenScan[itemId] then
            seenScan[itemId] = true
            table.insert(lastScannedItems, { itemId = itemId, name = name or NS:ResolveItemName(itemId, nil) })
          end

          local grp = nil
          if cfg.postAutoGroup ~= false and NS.AutoAssignItemGroup then
            local hadGrp = NS.FindItemGroup and NS:FindItemGroup(itemId)
            grp = NS:AutoAssignItemGroup(itemId, link)
            if grp and not hadGrp then autoGrouped = autoGrouped + 1 end
          elseif NS.FindItemGroup then
            grp = NS:FindItemGroup(itemId)
          end

          local isComm = DetectIsCommodity(bag, slot, classID, maxStack)
          local rec = NS:GetPriceRecord(itemId, activeFac)
          local override = self.postPriceOverrides[itemId]
          local live = NS.Scanner and NS.Scanner.livePostPrices and NS.Scanner.livePostPrices[itemId]
          local liveFresh = live and ((nowTs - (live.ts or 0)) <= 600)

          local postUnit = 0
          local priceSource = "PI4"
          if override and override > 0 then
            postUnit = override
            priceSource = "CUSTOM"
          elseif liveFresh then
            if live.minBuyout and live.minBuyout > 0 then
              local refUnit = live.minBuyout
              if ucMode == "1s" then
                postUnit = math.max(1, refUnit - 100)
              elseif ucMode == "5%" then
                postUnit = math.max(1, math.floor(refUnit * 0.95 + 0.5))
              else
                postUnit = math.max(1, refUnit - 1)
              end
              priceSource = "LIVE"
            else
              -- Solo listing (no live competition on AH): use highest Pi 4 value with NO undercut
              local soloRef = 0
              if rec then
                soloRef = math.max(rec.sv or 0, rec.rv or 0, rec.mb or 0)
              end
              postUnit = soloRef
              priceSource = "SOLO"
            end
          else
            local refUnit = 0
            if rec then
              if rec.mb and rec.mb > 0 then
                refUnit = rec.mb
              elseif rec.sv and rec.sv > 0 then
                refUnit = rec.sv
              elseif rec.rv and rec.rv > 0 then
                refUnit = rec.rv
              end
            end
            if refUnit > 0 then
              if ucMode == "1s" then
                postUnit = math.max(1, refUnit - 100)
              elseif ucMode == "5%" then
                postUnit = math.max(1, math.floor(refUnit * 0.95 + 0.5))
              else
                postUnit = math.max(1, refUnit - 1)
              end
            end
            priceSource = "PI4"
          end

          local deposit = NS.AH:EstimateDeposit(itemId, bag, slot, qty, dur, vendEach, isComm)
          local deInfo = NS.GetDisenchantInfo and NS:GetDisenchantInfo(link, 0) or nil
          local deTotal = (deInfo and deInfo.expectedCopper and deInfo.expectedCopper > 0) and (deInfo.expectedCopper * qty) or 0
          local ahNet = postUnit > 0 and (math.floor(postUnit * qty * activeCut + 0.5) - deposit) or 0
          local vsVendor = ahNet - vendTotal

          local verdict = "VENDOR"
          if deTotal > vendTotal and deTotal >= ahNet and deTotal > 0 then
            verdict = "DE"
          elseif postUnit > 0 and ahNet > vendTotal then
            verdict = "POST AH"
          end

          counts.ALL = counts.ALL + 1
          counts[verdict] = counts[verdict] + 1

          if curFilter == "ALL" or curFilter == verdict then
            table.insert(allRows, {
              bag = bag,
              slot = slot,
              itemId = itemId,
              link = link,
              name = name or NS:ResolveItemName(itemId, nil),
              quality = quality or 1,
              group = grp,
              qty = qty,
              isCommodity = isComm,
              vendorTotal = vendTotal,
              deTotal = deTotal,
              postUnit = postUnit,
              priceSource = priceSource,
              deposit = deposit,
              ahNet = ahNet,
              vsVendor = vsVendor,
              verdict = verdict,
            })
          end
        end
      end
    end

    if autoGrouped > 0 and self.refreshGroups then
      self:RefreshDropdowns()
    end

    local order = { ["POST AH"] = 1, DE = 2, VENDOR = 3 }
    table.sort(allRows, function(a, b)
      local oa, ob = order[a.verdict] or 9, order[b.verdict] or 9
      if oa ~= ob then return oa < ob end
      return (a.vsVendor or 0) > (b.vsVendor or 0)
    end)

    for _, fk in ipairs(filterKeys) do
      local fb = filterBtns[fk.key]
      fb.text:SetText(string.format("%s (%d)", fk.label, counts[fk.key] or 0))
      StyleToggle(fb, curFilter == fk.key)
    end
    sumLbl:SetText(string.format("%s AH · %d%% cut", activeFac, math.floor((1 - activeCut) * 100 + 0.5)))

    local sourceTag = {
      LIVE = "|cff2ecc71[LIVE]|r",
      SOLO = "|cffffd100[SOLO]|r",
      CUSTOM = "|cff5dade2[CUSTOM]|r",
      PI4 = "|cff8f96a8[Pi 4]|r",
    }

    local function FormatShortGroup(g)
      local clean = tostring(g or "Ungrouped"):gsub("^%d+_", ""):gsub("_", " ")
      if #clean > 18 then clean = clean:sub(1, 17) .. "…" end
      return clean
    end

    for _, rf in ipairs(rowFrames) do rf:Hide() end
    for i, r in ipairs(allRows) do
      local rf = rowFrames[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(704, 42)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 28, 6)
        AttachRowItemTooltip(rf)
        rf.name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.name:SetPoint("LEFT", 38, 8)
        rf.name:SetWidth(182)
        rf.name:SetJustifyH("LEFT")
        rf.name:SetWordWrap(false)
        if rf.name.SetMaxLines then rf.name:SetMaxLines(1) end
        rf.grp = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.grp:SetPoint("LEFT", 38, -8)
        rf.grp:SetWidth(182)
        rf.grp:SetJustifyH("LEFT")
        rf.grp:SetWordWrap(false)
        if rf.grp.SetMaxLines then rf.grp:SetMaxLines(1) end
        rf.grp:SetTextColor(0.45, 0.70, 0.92)
        rf.qty = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.qty:SetPoint("LEFT", 222, 0)
        rf.qty:SetWidth(28)
        rf.qty:SetJustifyH("RIGHT")
        rf.vend = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.vend:SetPoint("LEFT", 254, 0)
        rf.vend:SetWidth(64)
        rf.vend:SetJustifyH("RIGHT")
        rf.de = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.de:SetPoint("LEFT", 322, 0)
        rf.de:SetWidth(64)
        rf.de:SetJustifyH("RIGHT")
        rf.postBtn = CreateFrame("Button", nil, rf)
        rf.postBtn:SetPoint("LEFT", 390, 0)
        rf.postBtn:SetSize(74, 24)
        rf.post = MakeLabel(rf.postBtn, "", "GameFontNormalSmall")
        rf.post:SetAllPoints()
        rf.post:SetJustifyH("RIGHT")
        rf.postBtn:SetScript("OnEnter", function(b)
          if rf._itemId and GameTooltip then
            GameTooltip:SetOwner(b, "ANCHOR_TOP")
            GameTooltip:AddLine("Click to set a custom Post @ price", 1, 0.82, 0.16)
            GameTooltip:AddLine("Example: 49g 49s 99c  (blank clears override)", 0.75, 0.78, 0.84)
            GameTooltip:Show()
          end
        end)
        rf.postBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        rf.dep = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.dep:SetPoint("LEFT", 468, 0)
        rf.dep:SetWidth(52)
        rf.dep:SetJustifyH("RIGHT")
        rf.dep:SetTextColor(0.68, 0.71, 0.78)
        rf.delta = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.delta:SetPoint("LEFT", 524, 0)
        rf.delta:SetWidth(72)
        rf.delta:SetJustifyH("RIGHT")
        rf.verdict = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.verdict:SetPoint("LEFT", 600, 0)
        rf.verdict:SetWidth(54)
        rf.verdict:SetJustifyH("CENTER")
        rf.btn = MakeButton(rf, "Post", 44, 24, nil, false)
        rf.btn:SetPoint("RIGHT", -4, 0)
        rowFrames[i] = rf
      end
      rf._itemId = r.itemId
      rf._tipItemId = r.itemId
      rf._tipLink = r.link
      rf.icon:SetTexture(NS:GetItemIcon(r.itemId, r.icon))
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 45)
      rf.name:SetText(r.name or ("Item " .. tostring(r.itemId)))
      rf.grp:SetText(string.format("%s %s", FormatShortGroup(r.group), sourceTag[r.priceSource] or sourceTag.PI4))
      rf.qty:SetText(tostring(r.qty))
      rf.vend:SetText(r.vendorTotal > 0 and NS:FormatMoneyPlain(r.vendorTotal) or "-")
      rf.de:SetText(r.deTotal > 0 and NS:FormatMoneyPlain(r.deTotal) or "-")
      rf.post:SetText(r.postUnit > 0 and NS:FormatMoneyPlain(r.postUnit) or "No data")
      rf.postBtn:SetScript("OnClick", function(b)
        inlineEB._itemId = r.itemId
        inlineEB:ClearAllPoints()
        inlineEB:SetPoint("CENTER", b, "CENTER", 0, 0)
        inlineEB:SetText(r.postUnit > 0 and NS:FormatMoneyPlain(r.postUnit) or "")
        inlineEB:Show()
        inlineEB:SetFocus()
        inlineEB:HighlightText()
      end)
      rf.dep:SetText(r.deposit > 0 and NS:FormatMoneyPlain(r.deposit) or "-")

      if r.postUnit > 0 then
        local dCol = r.vsVendor > 0 and "|cff2ecc71+" or "|cffff8074"
        rf.delta:SetText(dCol .. NS:FormatMoneyPlain(r.vsVendor) .. "|r")
      else
        rf.delta:SetText("-")
      end

      if r.verdict == "POST AH" then
        rf.verdict:SetText("|cff2ecc71POST AH|r")
        MakeBackdrop(rf.btn, GOLD, GOLD)
        rf.btn.text:SetTextColor(0.08, 0.08, 0.08)
      elseif r.verdict == "DE" then
        rf.verdict:SetText("|cffa335eeDE|r")
        MakeBackdrop(rf.btn, BG_PANEL, BORDER)
        rf.btn.text:SetTextColor(0.84, 0.86, 0.90)
      else
        rf.verdict:SetText("|cffc7c7cfVENDOR|r")
        MakeBackdrop(rf.btn, BG_PANEL, BORDER)
        rf.btn.text:SetTextColor(0.55, 0.57, 0.62)
      end

      rf.btn:SetScript("OnClick", function()
        if r.verdict == "VENDOR" and not (IsShiftKeyDown and IsShiftKeyDown()) then
          NS:Print("Marked VENDOR (loss vs vendor or no AH price). Hold Shift + click Post to override.")
          return
        end
        if r.postUnit <= 0 then
          NS:Print("No price data for " .. tostring(r.name) .. " — switch to WoW UI to set a manual price.")
          return
        end
        local priceArg = r.postUnit
        if NS.AH:PostBagItem(r.bag, r.slot, r.qty, priceArg, dur, r.isCommodity) then
          NS:Print(string.format("Posted %sx %s @ %s/ea (%dh).", r.qty, r.name, NS:FormatMoneyPlain(r.postUnit), dur == 1 and 2 or (dur == 3 and 24 or 8)))
        end
      end)
      rf:Show()
    end
    content:SetHeight(math.max(80, #allRows * 45))
  end

  if not self._bagUpdateFrame then
    local bf = CreateFrame("Frame")
    bf:RegisterEvent("BAG_UPDATE_DELAYED")
    bf:SetScript("OnEvent", function()
      if UI.frame and UI.frame:IsShown() and UI.activeTab == "post" and UI.refreshPost then
        UI.refreshPost()
      end
    end)
    self._bagUpdateFrame = bf
  end
end

-- ---------- Opportunities List Scanner Tab (Flipping Pal 2-Step Loop) ----------
local function FmtShortTime(secs)
  secs = math.max(0, math.floor(tonumber(secs) or 0))
  if secs >= 3600 then
    return string.format("%dh %dm", math.floor(secs / 3600), math.floor((secs % 3600) / 60))
  elseif secs >= 60 then
    return string.format("%dm %02ds", math.floor(secs / 60), secs % 60)
  end
  return string.format("%ds", secs)
end

function UI:BuildOpportunitiesTab(panel)
  local cfg = NS.db.settings

  -- 1. Four live stat tiles across the top (height 44)
  local statsRow = CreateFrame("Frame", nil, panel)
  statsRow:SetPoint("TOPLEFT", 0, 0)
  statsRow:SetPoint("TOPRIGHT", 0, 0)
  statsRow:SetHeight(44)

  local tileDefs = {
    { key = "measured", label = "MEASURED", gold = false },
    { key = "flagged", label = "FLAGGED", gold = true },
    { key = "skipped", label = "SKIPPED", gold = false },
    { key = "eta", label = "TIME LEFT", gold = false },
  }
  local tiles = {}
  local tileGap = 8
  local tileW = math.floor((728 - tileGap * 3) / 4)
  for i, def in ipairs(tileDefs) do
    local t = CreateFrame("Frame", nil, statsRow)
    t:SetSize(tileW, 44)
    t:SetPoint("TOPLEFT", (i - 1) * (tileW + tileGap), 0)
    MakeBackdrop(t, BG_PANEL, def.gold and GOLD or BORDER)
    local lbl = MakeLabel(t, def.label, "GameFontNormalSmall")
    lbl:SetPoint("TOPLEFT", 10, -6)
    lbl:SetTextColor(0.60, 0.63, 0.70)
    local val = MakeLabel(t, "—", "GameFontNormal")
    val:SetPoint("BOTTOMLEFT", 10, 6)
    if def.gold then
      val:SetTextColor(0.96, 0.77, 0.26)
    else
      val:SetTextColor(0.95, 0.96, 0.98)
    end
    t._val = val
    tiles[def.key] = t
  end

  -- 2. Two-column split row (Left: 1 · Paste scan list | Right: 2 · Copy live prices back)
  local splitRow = CreateFrame("Frame", nil, panel)
  splitRow:SetPoint("TOPLEFT", statsRow, "BOTTOMLEFT", 0, -6)
  splitRow:SetPoint("TOPRIGHT", statsRow, "BOTTOMRIGHT", 0, -6)
  splitRow:SetHeight(132)

  local halfW = math.floor((728 - 8) / 2)

  -- Left Card: 1 · Paste scan list
  local leftCard = CreateFrame("Frame", nil, splitRow)
  leftCard:SetPoint("TOPLEFT", 0, 0)
  leftCard:SetPoint("BOTTOMLEFT", 0, 0)
  leftCard:SetWidth(halfW)
  MakeBackdrop(leftCard, BG_PANEL, BORDER)

  local leftTitle = MakeLabel(leftCard, "|cffffd1001 · Paste scan list|r", "GameFontNormalSmall")
  leftTitle:SetPoint("TOPLEFT", 8, -7)

  local pasteBg = CreateFrame("Frame", nil, leftCard)
  pasteBg:SetPoint("TOPLEFT", 8, -24)
  pasteBg:SetPoint("TOPRIGHT", -8, -24)
  pasteBg:SetHeight(50)
  MakeBackdrop(pasteBg, BG_INPUT, BORDER)

  local pasteSF = CreateFrame("ScrollFrame", nil, pasteBg, "UIPanelScrollFrameTemplate")
  pasteSF:SetPoint("TOPLEFT", 5, -3)
  pasteSF:SetPoint("BOTTOMRIGHT", -22, 3)

  local pasteEB = CreateFrame("EditBox", nil, pasteSF)
  pasteEB:SetMultiLine(true)
  pasteEB:SetAutoFocus(false)
  pasteEB:SetFontObject(ChatFontNormal)
  pasteEB:SetWidth(halfW - 44)
  pasteEB:SetHeight(46)
  pasteEB:SetMaxLetters(0)
  pasteEB:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  pasteSF:SetScrollChild(pasteEB)
  pasteBg:EnableMouse(true)
  pasteBg:SetScript("OnMouseDown", function() pasteEB:SetFocus() end)
  self.oppPasteEB = pasteEB

  local leftStatus = MakeLabel(leftCard, "", "GameFontNormalSmall")
  leftStatus:SetPoint("BOTTOMLEFT", 8, 6)
  leftStatus:SetPoint("BOTTOMRIGHT", -8, 6)
  leftStatus:SetJustifyH("LEFT")
  leftStatus:SetTextColor(0.65, 0.68, 0.75)

  local function UpdateSummary()
    local cnt = #(NS.db.opportunityList or {})
    local src = NS.db.opportunityListSource or ""
    if cnt > 0 then
      leftStatus:SetText(string.format("|cff2ecc71Loaded %d item(s)|r [%s]", cnt, src ~= "" and src or "Custom"))
    else
      leftStatus:SetText("Paste GPOPP1, FPSCAN1/2, TSM, CSV, or IDs.")
    end
  end

  local loadBtn = MakeButton(leftCard, "Load", 46, 22, function()
    local entries, fmt, meta, err = NS:ParseOpportunityList(pasteEB:GetText())
    if err then
      NS:Print("Opportunity list error: " .. err)
      return
    end
    NS.db.opportunityList = entries
    NS.db.opportunityListSource = fmt or "Custom"
    if meta and meta.maxBuyPct and meta.maxBuyPct > 0 then
      cfg.oppMaxBuyPct = meta.maxBuyPct
    end
    UpdateSummary()
    NS:Print(string.format("Loaded %d item(s) [%s].", #entries, NS.db.opportunityListSource))
    UI:RefreshActiveTab()
  end, false)
  loadBtn:SetPoint("TOPLEFT", 8, -80)

  local piBtn = MakeButton(leftCard, "Pi 4 Top", 60, 22, function()
    local fac = NS:GetActiveFaction()
    local entries = NS:LoadPiOpportunities(fac)
    if #entries == 0 then
      NS:Print("No Pi 4 opportunities synced for " .. fac .. " yet.")
      return
    end
    NS.db.opportunityList = entries
    NS.db.opportunityListSource = "Pi 4 " .. fac
    UpdateSummary()
    NS:Print(string.format("Loaded %d Pi 4 top deals for %s.", #entries, fac))
    UI:RefreshActiveTab()
  end, false)
  piBtn:SetPoint("LEFT", loadBtn, "RIGHT", 4, 0)

  local scanBtn = MakeButton(leftCard, "Start Scan", 72, 22, function()
    NS.Scanner:StartOpportunityScan(NS.db.opportunityList)
  end, true)
  scanBtn:SetPoint("LEFT", piBtn, "RIGHT", 4, 0)

  local resumeBtn = MakeButton(leftCard, "Resume", 56, 22, function()
    NS.Scanner:ResumeOpportunityScan()
  end, false)
  resumeBtn:SetPoint("LEFT", scanBtn, "RIGHT", 4, 0)

  local stopBtn = MakeButton(leftCard, "Stop", 42, 22, function()
    NS.Scanner:StopScan()
  end, false)
  stopBtn:SetPoint("LEFT", resumeBtn, "RIGHT", 4, 0)

  local clearBtn = MakeButton(leftCard, "Clear", 44, 22, function()
    pasteEB:SetText("")
    NS.db.opportunityList = {}
    NS.db.opportunityListSource = ""
    NS.Scanner:ClearOpportunityResults()
    UpdateSummary()
    UI:RefreshActiveTab()
  end, false)
  clearBtn:SetPoint("LEFT", stopBtn, "RIGHT", 4, 0)

  -- Right Card: 2 · Copy live prices back
  local rightCard = CreateFrame("Frame", nil, splitRow)
  rightCard:SetPoint("TOPRIGHT", 0, 0)
  rightCard:SetPoint("BOTTOMRIGHT", 0, 0)
  rightCard:SetPoint("LEFT", leftCard, "RIGHT", 8, 0)
  MakeBackdrop(rightCard, BG_PANEL, BORDER)

  local rightTitle = MakeLabel(rightCard, "|cffffd1002 · Copy live prices back|r", "GameFontNormalSmall")
  rightTitle:SetPoint("TOPLEFT", 8, -7)

  local exportBg = CreateFrame("Frame", nil, rightCard)
  exportBg:SetPoint("TOPLEFT", 8, -24)
  exportBg:SetPoint("TOPRIGHT", -8, -24)
  exportBg:SetHeight(50)
  MakeBackdrop(exportBg, BG_INPUT, BORDER)

  local exportSF = CreateFrame("ScrollFrame", nil, exportBg, "UIPanelScrollFrameTemplate")
  exportSF:SetPoint("TOPLEFT", 5, -3)
  exportSF:SetPoint("BOTTOMRIGHT", -22, 3)

  local exportEB = CreateFrame("EditBox", nil, exportSF)
  exportEB:SetMultiLine(true)
  exportEB:SetAutoFocus(false)
  exportEB:SetFontObject(ChatFontNormal)
  exportEB:SetWidth(halfW - 44)
  exportEB:SetHeight(46)
  exportEB:SetMaxLetters(0)
  exportEB:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  exportEB:SetScript("OnTextChanged", function(self, userInput)
    if userInput then
      local live = NS.Scanner:BuildLiveExport()
      if self:GetText() ~= live then
        self:SetText(live)
      end
    end
  end)
  exportSF:SetScrollChild(exportEB)
  exportBg:EnableMouse(true)
  exportBg:SetScript("OnMouseDown", function() exportEB:SetFocus(); exportEB:HighlightText() end)

  local copyBtn = MakeButton(rightCard, "Select & Copy", 96, 22, function()
    local live = NS.Scanner:BuildLiveExport()
    exportEB:SetText(live)
    exportEB:SetFocus()
    exportEB:HighlightText()
    if live ~= "" then
      NS:Print("Live export selected — press Ctrl+C and paste into Pi 4 web dashboard.")
    else
      NS:Print("Run a scan first to generate a GPLIVE1 export.")
    end
  end, true)
  copyBtn:SetPoint("TOPLEFT", 8, -80)

  local exportNote = MakeLabel(rightCard, "0 measured — paste into Pi 4 web dashboard.", "GameFontNormalSmall")
  exportNote:SetPoint("BOTTOMLEFT", 8, 6)
  exportNote:SetPoint("BOTTOMRIGHT", -8, 6)
  exportNote:SetJustifyH("LEFT")
  exportNote:SetTextColor(0.65, 0.68, 0.75)

  -- 3. Compact filter row
  local filterBar = CreateFrame("Frame", nil, panel)
  filterBar:SetPoint("TOPLEFT", splitRow, "BOTTOMLEFT", 0, -6)
  filterBar:SetPoint("TOPRIGHT", splitRow, "BOTTOMRIGHT", 0, -6)
  filterBar:SetHeight(30)
  MakeBackdrop(filterBar, BG_PANEL, BORDER)

  local lblBuy = MakeLabel(filterBar, "Max Buy %:")
  lblBuy:SetPoint("LEFT", 10, 0)
  local ebBuy = MakeInput(filterBar, 40, cfg.oppMaxBuyPct or 80, function(v) cfg.oppMaxBuyPct = tonumber(v) or 80 end)
  ebBuy:SetPoint("LEFT", lblBuy, "RIGHT", 6, 0)

  local lblSpend = MakeLabel(filterBar, "Max Spend (g):")
  lblSpend:SetPoint("LEFT", ebBuy, "RIGHT", 12, 0)
  local ebSpend = MakeInput(filterBar, 46, math.floor((cfg.oppMaxSpend or 0) / 10000), function(v) cfg.oppMaxSpend = (tonumber(v) or 0) * 10000 end)
  ebSpend:SetPoint("LEFT", lblSpend, "RIGHT", 6, 0)

  local lblRoi = MakeLabel(filterBar, "Min ROI %:")
  lblRoi:SetPoint("LEFT", ebSpend, "RIGHT", 12, 0)
  local ebRoi = MakeInput(filterBar, 40, cfg.oppMinRoiPct or 15, function(v) cfg.oppMinRoiPct = tonumber(v) or 0 end)
  ebRoi:SetPoint("LEFT", lblRoi, "RIGHT", 6, 0)

  local cbDeals = MakeCheckbox(filterBar, "Deals only", cfg.oppDealsOnly, function(v) cfg.oppDealsOnly = v end)
  cbDeals:SetPoint("LEFT", ebRoi, "RIGHT", 12, 0)

  local cbFlood = MakeCheckbox(filterBar, "Skip HIGH floods", cfg.oppSkipHighRisk, function(v) cfg.oppSkipHighRisk = v end)
  cbFlood:SetPoint("LEFT", cbDeals, "RIGHT", 74, 0)

  -- 4. Gold progress bar with live percentage
  local progBar = MakeProgressBar(panel, 20)
  progBar:SetPoint("TOPLEFT", filterBar, "BOTTOMLEFT", 0, -6)
  progBar:SetPoint("TOPRIGHT", filterBar, "BOTTOMRIGHT", 0, -6)
  self.progressBarsByKey["opportunities"] = progBar

  -- 5. Scrollable flagged deals table
  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", 0, -6)
  sf:SetPoint("BOTTOMRIGHT", -22, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(690, 1)
  sf:SetScrollChild(content)

  local rowFrames = {}
  self.refreshOpportunities = function()
    UpdateSummary()

    local st = NS.Scanner:GetOppStats()
    local total = st.total or 0
    local done = st.done or 0
    local pct = total > 0 and math.floor((done / total) * 100) or 0
    tiles.measured._val:SetText(string.format("%d / %d (%d%%)", done, total, pct))
    tiles.flagged._val:SetText(tostring(st.flagged or #(NS.Scanner.results.opportunities or {})))
    tiles.skipped._val:SetText(tostring(st.skipped or 0))
    if NS.Scanner.scanning and NS.Scanner.scanMode == "opportunities" then
      tiles.eta._val:SetText(FmtShortTime(st.etaSeconds or 0))
    elseif st.finishedAt and st.finishedAt > 0 and st.startedAt and st.startedAt > 0 then
      tiles.eta._val:SetText(FmtShortTime(st.finishedAt - st.startedAt))
    else
      tiles.eta._val:SetText("—")
    end

    if NS.Scanner:CanResumeOpportunities() then
      resumeBtn:SetAlpha(1.0)
      resumeBtn.text:SetTextColor(0.96, 0.77, 0.26)
    else
      resumeBtn:SetAlpha(0.55)
      resumeBtn.text:SetTextColor(0.65, 0.68, 0.75)
    end

    local measuredCount = #(NS.Scanner.oppMeasuredOrder or {})
    local liveText = NS.Scanner:BuildLiveExport()
    if exportEB:GetText() ~= liveText and not exportEB:HasFocus() then
      exportEB:SetText(liveText)
    end
    exportNote:SetText(string.format("%d measured — paste GPLIVE1 into Pi 4 web dashboard.", measuredCount))

    local list = NS.Scanner.results.opportunities or {}
    for _, rf in ipairs(rowFrames) do rf:Hide() end
    for i, item in ipairs(list) do
      local rf = rowFrames[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(690, 40)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 28, 8)
        AttachRowItemTooltip(rf)
        rf.name = MakeLabel(rf, "", "GameFontNormal")
        rf.name:SetPoint("LEFT", 42, 7)
        rf.name:SetWidth(420)
        rf.name:SetJustifyH("LEFT")
        rf.sub = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.sub:SetPoint("LEFT", 42, -8)
        rf.sub:SetTextColor(0.65, 0.68, 0.75)
        rf.profit = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.profit:SetPoint("RIGHT", -142, 0)
        rf.buyBtn = MakeButton(rf, "Buy", 58, 24, nil, true)
        rf.buyBtn:SetPoint("RIGHT", -72, 0)
        rf.skipBtn = MakeButton(rf, "Skip", 56, 24, nil, false)
        rf.skipBtn:SetPoint("RIGHT", -8, 0)
        rowFrames[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 44)
      rf._tipItemId = item.itemId
      rf._tipLink = item.itemLink
      rf.icon:SetTexture(NS:GetItemIcon(item.itemId, item.icon))
      local riskCol = (item.risk == "HIGH" and "|cffff5555") or (item.risk == "MEDIUM" and "|cfff39c12") or "|cff2ecc71"
      rf.name:SetText(string.format("%s  %s[%s]|r", NS:ResolveItemName(item.itemId, item.name), riskCol, item.risk or "LOW"))
      rf.sub:SetText(string.format(
        "x%d @ %s (wall %s)  ·  Target: %s",
        item.qty or 1,
        NS:FormatMoneyPlain(item.unitPrice),
        NS:FormatMoneyPlain(item.buyout),
        NS:FormatMoneyPlain(item.targetUnit or item.value)
      ))
      local pCol = (item.profit or 0) >= 0 and "|cff2ecc71+" or "|cffff5555"
      rf.profit:SetText(string.format("%s%s|r  (%.0f%%)", pCol, NS:FormatMoneyPlain(item.profit), item.roiPct or 0))
      rf.buyBtn:SetScript("OnClick", function()
        if item.isCommodity then
          NS.AH:BuyCommodity(item.itemId, item.qty, item.unitPrice)
        else
          NS.AH:BuyAuction(item.auctionId, item.buyout, item.itemId, item.itemLink or item.name, item.qty)
        end
        NS.Scanner:RemoveRow("opportunities", i)
      end)
      rf.skipBtn:SetScript("OnClick", function()
        NS.Scanner:RemoveRow("opportunities", i)
      end)
      rf:Show()
    end
    content:SetHeight(math.max(100, #list * 44))
  end

  UpdateSummary()
end

-- ---------- Scan Tabs (Commodity / Watchlist / Vendor / DE) ----------
function UI:BuildScanTab(panel, key)
  self.rowRenderers = self.rowRenderers or {}
  local cfg = NS.db.settings

  local header = CreateFrame("Frame", nil, panel)
  header:SetPoint("TOPLEFT", 0, 0)
  header:SetPoint("TOPRIGHT", 0, 0)
  header:SetHeight(76)
  MakeBackdrop(header, BG_PANEL, BORDER)

  local titleMap = {
    commodity = "Smart Commodity Gap Scanner (Anti-Flood)",
    watchlist = "Watchlist & Exact Target-Price Sniper",
    vendor = "Vendor Sniper (Guaranteed NPC Profit)",
    de = "Disenchant Scan (Classic/Forever EV)",
  }
  local t = MakeLabel(header, "|cffffd100" .. titleMap[key] .. "|r", "GameFontNormal")
  t:SetPoint("TOPLEFT", 10, -8)

  local actionLabel = (key == "vendor" or key == "de") and "Full Scan" or "Start Scan"
  local startBtn = MakeButton(header, actionLabel, 100, 24, function()
    if key == "commodity" then
      NS.Scanner:StartCommodityScan(cfg.commGroup)
    elseif key == "watchlist" then
      NS.Scanner:StartWatchlistScan(cfg.watchGroup)
    else
      NS.AH:RequestWholeHouseScan()
    end
  end, true)
  startBtn:SetPoint("TOPRIGHT", -10, -8)

  if key == "commodity" or key == "watchlist" then
    local stopBtn = MakeButton(header, "Stop", 64, 24, function() NS.Scanner:StopScan() end, false)
    stopBtn:SetPoint("RIGHT", startBtn, "LEFT", -8, 0)
  end

  if key == "commodity" then
    local cbFast = MakeCheckbox(header, "Fast first", cfg.commFastFirst, function(v) cfg.commFastFirst = v end)
    cbFast:SetPoint("TOPLEFT", 8, -36)
    local cbFlood = MakeCheckbox(header, "Skip HIGH floods", cfg.commSkipHighRisk, function(v) cfg.commSkipHighRisk = v end)
    cbFlood:SetPoint("LEFT", cbFast, "RIGHT", 76, 0)
    local lblG = MakeLabel(header, "List:")
    lblG:SetPoint("LEFT", cbFlood, "RIGHT", 118, 0)
    local ddG = MakeDropdown(
      header,
      175,
      GetSniperGroupOptions,
      function() return cfg.commGroup end,
      function(val) cfg.commGroup = val end
    )
    ddG:SetPoint("LEFT", lblG, "RIGHT", 6, 0)
    local lblS = MakeLabel(header, "Max g:")
    lblS:SetPoint("LEFT", ddG, "RIGHT", 12, 0)
    local ebS = MakeInput(header, 48, math.floor(cfg.commMaxSpend / 10000), function(v) cfg.commMaxSpend = (tonumber(v) or 0) * 10000 end)
    ebS:SetPoint("LEFT", lblS, "RIGHT", 6, 0)
  elseif key == "watchlist" then
    local lbl = MakeLabel(header, "Sniper List:")
    lbl:SetPoint("TOPLEFT", 10, -44)
    local ddW = MakeDropdown(
      header,
      190,
      GetSniperGroupOptions,
      function() return cfg.watchGroup end,
      function(val) cfg.watchGroup = val end
    )
    ddW:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
    local lblP = MakeLabel(header, "Buy % of Realm Value:")
    lblP:SetPoint("LEFT", ddW, "RIGHT", 16, 0)
    local ebP = MakeInput(header, 48, cfg.watchBuyPct, function(v) cfg.watchBuyPct = tonumber(v) or 60 end)
    ebP:SetPoint("LEFT", lblP, "RIGHT", 8, 0)
  elseif key == "vendor" then
    local lbl = MakeLabel(header, "Min Profit (s):")
    lbl:SetPoint("TOPLEFT", 10, -44)
    local eb = MakeInput(header, 55, math.floor(cfg.vendorMinProfit / 100), function(v) cfg.vendorMinProfit = (tonumber(v) or 0) * 100 end)
    eb:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
    local lblK = MakeLabel(header, "Keep Gold (g):")
    lblK:SetPoint("LEFT", eb, "RIGHT", 16, 0)
    local ebK = MakeInput(header, 55, math.floor(cfg.vendorKeepGold / 10000), function(v) cfg.vendorKeepGold = (tonumber(v) or 0) * 10000 end)
    ebK:SetPoint("LEFT", lblK, "RIGHT", 8, 0)
  elseif key == "de" then
    local lbl = MakeLabel(header, "Min ROI %:")
    lbl:SetPoint("TOPLEFT", 10, -44)
    local eb = MakeInput(header, 45, cfg.deMinReturnPct, function(v) cfg.deMinReturnPct = tonumber(v) or 25 end)
    eb:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
    local lblC = MakeLabel(header, "Min Chance %:")
    lblC:SetPoint("LEFT", eb, "RIGHT", 14, 0)
    local ebC = MakeInput(header, 45, cfg.deMinChancePct, function(v) cfg.deMinChancePct = tonumber(v) or 75 end)
    ebC:SetPoint("LEFT", lblC, "RIGHT", 8, 0)
    local lblM = MakeLabel(header, "Max Price (g):")
    lblM:SetPoint("LEFT", ebC, "RIGHT", 14, 0)
    local ebM = MakeInput(header, 50, math.floor(cfg.deMaxPrice / 10000), function(v) cfg.deMaxPrice = (tonumber(v) or 0) * 10000 end)
    ebM:SetPoint("LEFT", lblM, "RIGHT", 8, 0)
  end

  local progBar = MakeProgressBar(panel, 20)
  progBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  progBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -6)
  self.progressBarsByKey[key] = progBar

  -- Scrollable rows
  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", 0, -6)
  sf:SetPoint("BOTTOMRIGHT", -22, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(690, 1)
  sf:SetScrollChild(content)

  local rowFrames = {}
  self.rowRenderers[key] = function()
    local list = NS.Scanner.results[key] or {}
    for _, rf in ipairs(rowFrames) do rf:Hide() end
    for i, item in ipairs(list) do
      local rf = rowFrames[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(690, 38)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 26, 8)
        AttachRowItemTooltip(rf)
        rf.name = MakeLabel(rf, "", "GameFontNormal")
        rf.name:SetPoint("LEFT", 40, 6)
        rf.name:SetWidth(420)
        rf.name:SetJustifyH("LEFT")
        rf.sub = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.sub:SetPoint("LEFT", 40, -8)
        rf.sub:SetTextColor(0.65, 0.68, 0.75)
        rf.profit = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.profit:SetPoint("RIGHT", -142, 0)
        rf.buyBtn = MakeButton(rf, "Buy", 58, 24, nil, true)
        rf.buyBtn:SetPoint("RIGHT", -72, 0)
        rf.skipBtn = MakeButton(rf, "Skip", 56, 24, nil, false)
        rf.skipBtn:SetPoint("RIGHT", -8, 0)
        rowFrames[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 42)
      rf._tipItemId = item.itemId
      rf._tipLink = item.itemLink
      rf.icon:SetTexture(NS:GetItemIcon(item.itemId, item.icon))
      local riskCol = (item.risk == "HIGH" and "|cffff5555") or (item.risk == "MEDIUM" and "|cfff39c12") or "|cff2ecc71"
      rf.name:SetText(string.format("%s  %s[%s]|r", NS:ResolveItemName(item.itemId, item.name), riskCol, item.risk or "LOW"))
      rf.sub:SetText(string.format("x%d @ %s  (total %s)  ·  Value: %s", item.qty or 1, NS:FormatMoneyPlain(item.unitPrice), NS:FormatMoneyPlain(item.buyout), NS:FormatMoneyPlain(item.value)))
      rf.profit:SetText(string.format("|cff2ecc71+%s|r  (%.0f%%)", NS:FormatMoneyPlain(item.profit), item.roiPct or 0))
      rf.buyBtn:SetScript("OnClick", function()
        -- Strictly hardware-click purchase!
        if item.isCommodity then
          NS.AH:BuyCommodity(item.itemId, item.qty, item.unitPrice)
        else
          NS.AH:BuyAuction(item.auctionId, item.buyout, item.itemId, item.itemLink or item.name, item.qty)
        end
        NS.Scanner:RemoveRow(key, i)
      end)
      rf.skipBtn:SetScript("OnClick", function()
        NS.Scanner:RemoveRow(key, i)
      end)
      rf:Show()
    end
    content:SetHeight(math.max(100, #list * 42))
  end
end

-- ---------- My Auctions (View, Undercut Scan & Cancel) ----------
local function FormatAuctionTimeLeft(a)
  local secs = a.timeLeftSeconds
  if secs and secs > 0 then
    if secs >= 3600 then
      return string.format("%dh", math.floor(secs / 3600))
    elseif secs >= 60 then
      return string.format("%dm", math.floor(secs / 60))
    end
    return string.format("%ds", math.floor(secs))
  end
  local tl = a.timeLeft
  if tl == 1 then return "<30m" end
  if tl == 2 then return "2h" end
  if tl == 3 then return "12h" end
  if tl == 4 then return "48h" end
  return "-"
end

function UI:BuildAuctionsTab(panel)
  local filterMode = "all"
  local searchQuery = ""

  local title = MakeLabel(panel, "|cffffd100My Auctions|r", "GameFontNormal")
  title:SetPoint("TOPLEFT", 4, -2)

  local summaryLbl = MakeLabel(panel, "Open the Auction House to view your active listings.", "GameFontNormalSmall")
  summaryLbl:SetPoint("LEFT", title, "RIGHT", 14, 0)
  summaryLbl:SetTextColor(0.76, 0.80, 0.86)

  -- Controls Row
  local searchEB = MakeInput(panel, 152, "", function(val)
    searchQuery = tostring(val or ""):lower()
    if self.refreshAuctions then self.refreshAuctions() end
  end)
  searchEB:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
  searchEB:SetScript("OnTextChanged", function(s)
    searchQuery = tostring(s:GetText() or ""):lower()
    if self.refreshAuctions then self.refreshAuctions() end
  end)

  local fltBtns = {}
  local function MakeFilterBtn(key, label, w, anchor, xOff)
    local b = MakeButton(panel, label, w, 24, function()
      filterMode = key
      if self.refreshAuctions then self.refreshAuctions() end
    end, false)
    b:SetPoint("LEFT", anchor, "RIGHT", xOff, 0)
    fltBtns[key] = b
    return b
  end
  local fAll = MakeFilterBtn("all", "All", 46, searchEB, 8)
  local fUnd = MakeFilterBtn("undercut", "Undercut", 72, fAll, 4)
  local fBids = MakeFilterBtn("bids", "Bids", 48, fUnd, 4)

  local refreshBtn = MakeButton(panel, "Refresh", 64, 24, function()
    if NS.AH and NS.AH.isOpen then
      NS.AH:QueryOwnedAuctions()
    else
      NS:Print("Open the Auction House first.")
    end
  end, false)
  refreshBtn:SetPoint("LEFT", fBids, "RIGHT", 8, 0)

  local scanBtn = MakeButton(panel, "Scan Undercuts", 110, 24, function()
    if NS.Scanner then
      NS.Scanner:StartOwnedUndercutScan()
    end
  end, true)
  scanBtn:SetPoint("LEFT", refreshBtn, "RIGHT", 6, 0)

  local cancelNextBtn = MakeButton(panel, "Cancel Undercut", 112, 24, function()
    local rows = (NS.AH and NS.AH.ownedAuctions) or {}
    local liveMap = (NS.Scanner and NS.Scanner.livePostPrices) or {}
    for _, a in ipairs(rows) do
      if a.canCancel and not a.cancelling then
        local live = liveMap[a.itemId]
        if live and live.minBuyout and live.minBuyout > 0 and live.minBuyout < (a.unitPrice or 0) then
          NS.AH:CancelOwnedAuction(a.auctionId, a.index)
          return
        end
      end
    end
    NS:Print("No undercut auctions found (click Scan Undercuts first).")
  end, true)
  cancelNextBtn:SetPoint("LEFT", scanBtn, "RIGHT", 6, 0)

  local progBar = MakeProgressBar(panel, 18)
  progBar:SetPoint("TOPLEFT", searchEB, "BOTTOMLEFT", 0, -8)
  progBar:SetPoint("RIGHT", -22, 0)
  self.progressBarsByKey["auctions"] = progBar

  -- Column Headers (704px)
  local hdrRow = CreateFrame("Frame", nil, panel)
  hdrRow:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", 0, -6)
  hdrRow:SetPoint("TOPRIGHT", progBar, "BOTTOMRIGHT", 0, -6)
  hdrRow:SetHeight(20)
  MakeBackdrop(hdrRow, BG_PANEL, BORDER)

  local cols = {
    { text = "Item", x = 8, justify = "LEFT", w = 236 },
    { text = "Qty", x = 248, justify = "RIGHT", w = 36 },
    { text = "Your Price", x = 288, justify = "RIGHT", w = 86 },
    { text = "Lowest AH", x = 378, justify = "RIGHT", w = 86 },
    { text = "Time", x = 468, justify = "RIGHT", w = 46 },
    { text = "Status", x = 520, justify = "CENTER", w = 108 },
    { text = "Action", x = 634, justify = "CENTER", w = 62 },
  }
  for _, c in ipairs(cols) do
    local fs = MakeLabel(hdrRow, c.text, "GameFontNormalSmall")
    fs:SetPoint("LEFT", c.x, 0)
    fs:SetWidth(c.w)
    fs:SetJustifyH(c.justify)
    fs:SetTextColor(0.62, 0.65, 0.72)
  end

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", hdrRow, "BOTTOMLEFT", 0, -4)
  sf:SetPoint("BOTTOMRIGHT", -22, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(704, 1)
  sf:SetScrollChild(content)

  local rowFrames = {}
  local emptyLbl = MakeLabel(content, "No active auctions found. Open the Auction House or click Refresh.", "GameFontNormal")
  emptyLbl:SetPoint("TOPLEFT", 12, -16)
  emptyLbl:SetTextColor(0.65, 0.68, 0.75)

  self.refreshAuctions = function()
    for k, b in pairs(fltBtns) do
      local act = (k == filterMode)
      MakeBackdrop(b, act and { 0.24, 0.19, 0.08, 1 } or BG_ROW, act and GOLD or BORDER)
      b.text:SetTextColor(act and 0.96 or 0.85, act and 0.77 or 0.86, act and 0.26 or 0.90)
    end

    local rows = (NS.AH and NS.AH.ownedAuctions) or {}
    local totalOnSale, pendingGold, pendingCount = 0, (NS.AH and NS.AH.ownedPendingGold) or 0, (NS.AH and NS.AH.ownedPendingCount) or 0
    local liveMap = (NS.Scanner and NS.Scanner.livePostPrices) or {}
    local undercutCount = 0
    local filtered = {}

    for _, a in ipairs(rows) do
      totalOnSale = totalOnSale + ((a.unitPrice or 0) * (a.quantity or 1))
      local live = liveMap[a.itemId]
      local rec = NS:GetPriceRecord(a.itemId)
      local lowestVal = 0
      local isLive = false
      local isSolo = false
      if live then
        isLive = true
        lowestVal = live.minBuyout or 0
        isSolo = (live.solo == true)
      elseif rec and rec.mb and rec.mb > 0 then
        lowestVal = rec.mb
      end

      local isUndercut = (not a.cancelling) and (not a.hasBid) and isLive and (lowestVal > 0) and (lowestVal < (a.unitPrice or 0))
      if isUndercut then undercutCount = undercutCount + 1 end
      local isMaybeUndercut = (not a.cancelling) and (not a.hasBid) and (not isLive) and (lowestVal > 0) and (lowestVal < (a.unitPrice or 0))

      local show = true
      if filterMode == "undercut" then
        show = isUndercut or isMaybeUndercut
      elseif filterMode == "bids" then
        show = (a.hasBid == true)
      end
      local dispName = NS:ResolveItemName(a.itemId, a.name)
      if show and searchQuery ~= "" then
        show = dispName:lower():find(searchQuery, 1, true) ~= nil
      end
      if show then
        table.insert(filtered, {
          a = a,
          name = dispName,
          lowestVal = lowestVal,
          isLive = isLive,
          isSolo = isSolo,
          isUndercut = isUndercut,
          isMaybeUndercut = isMaybeUndercut,
        })
      end
    end

    summaryLbl:SetText(string.format(
      "Active: |cffffd100%d|r (%s)  ·  Sold Pending: |cff2ecc71%d|r (%s)  ·  Undercut: %s%d|r",
      #rows, NS:FormatMoneyPlain(totalOnSale),
      pendingCount, NS:FormatMoneyPlain(pendingGold),
      undercutCount > 0 and "|cffff5555" or "|cff2ecc71", undercutCount
    ))

    for _, rf in ipairs(rowFrames) do rf:Hide() end
    emptyLbl:SetShown(#filtered == 0)
    if #filtered == 0 then
      content:SetHeight(60)
      return
    end

    for i, entry in ipairs(filtered) do
      local a = entry.a
      local rf = rowFrames[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(704, 28)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 20, 6)
        rf.name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.name:SetPoint("LEFT", 30, 0)
        rf.name:SetWidth(214)
        rf.name:SetJustifyH("LEFT")
        rf.qty = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.qty:SetPoint("LEFT", 248, 0)
        rf.qty:SetWidth(36)
        rf.qty:SetJustifyH("RIGHT")
        rf.price = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.price:SetPoint("LEFT", 288, 0)
        rf.price:SetWidth(86)
        rf.price:SetJustifyH("RIGHT")
        rf.low = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.low:SetPoint("LEFT", 378, 0)
        rf.low:SetWidth(86)
        rf.low:SetJustifyH("RIGHT")
        rf.time = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.time:SetPoint("LEFT", 468, 0)
        rf.time:SetWidth(46)
        rf.time:SetJustifyH("RIGHT")
        rf.status = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.status:SetPoint("LEFT", 520, 0)
        rf.status:SetWidth(108)
        rf.status:SetJustifyH("CENTER")
        rf.cancelBtn = MakeButton(rf, "Cancel", 60, 20, nil, false)
        rf.cancelBtn:SetPoint("RIGHT", -4, 0)
        rf:EnableMouse(true)
        rf:SetScript("OnEnter", function(self)
          if self._entry and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local lnk = self._entry.a.itemLink
            if type(lnk) == "string" and lnk:find("|Hitem:") then
              pcall(GameTooltip.SetHyperlink, GameTooltip, lnk)
            elseif self._entry.a.itemId and self._entry.a.itemId > 0 and GameTooltip.SetItemByID then
              pcall(GameTooltip.SetItemByID, GameTooltip, self._entry.a.itemId)
            end
            GameTooltip:Show()
          end
        end)
        rf:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        rowFrames[i] = rf
      end

      rf._entry = entry
      rf.icon:SetTexture(NS:GetItemIcon(a.itemId, a.icon))
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
      rf.name:SetText(entry.name)
      rf.qty:SetText(tostring(a.quantity or 1))
      rf.price:SetText(NS:FormatMoneyPlain(a.unitPrice))

      if entry.lowestVal > 0 then
        local tag = entry.isLive and "|cff2ecc71*|r " or "|cff8f96a8~|r "
        rf.low:SetText(tag .. NS:FormatMoneyPlain(entry.lowestVal))
      elseif entry.isLive and entry.isSolo then
        rf.low:SetText("|cff2ecc71Solo|r")
      else
        rf.low:SetText("|cff666c78-|r")
      end

      rf.time:SetText(FormatAuctionTimeLeft(a))

      if a.cancelling then
        rf.status:SetText("|cff8f96a8Cancelling...|r")
      elseif a.hasBid then
        rf.status:SetText("|cff5dade2HAS BID|r")
      elseif entry.isUndercut then
        rf.status:SetText("|cffff5555UNDERCUT|r")
      elseif entry.isLive and (entry.isSolo or (a.unitPrice or 0) <= entry.lowestVal) then
        rf.status:SetText("|cff2ecc71LOWEST|r")
      elseif entry.isMaybeUndercut then
        rf.status:SetText("|cfff39c12UNDERCUT?|r")
      else
        rf.status:SetText("|cff8f96a8Listed|r")
      end

      local canClick = (a.canCancel ~= false) and (not a.cancelling)
      if canClick then
        local accent = entry.isUndercut
        MakeBackdrop(rf.cancelBtn, accent and GOLD or BG_PANEL, accent and GOLD or BORDER)
        rf.cancelBtn.text:SetText("Cancel")
        if accent then
          rf.cancelBtn.text:SetTextColor(0.08, 0.08, 0.08)
        else
          rf.cancelBtn.text:SetTextColor(0.92, 0.93, 0.96)
        end
        rf.cancelBtn:Enable()
        rf.cancelBtn:SetScript("OnClick", function()
          NS.AH:CancelOwnedAuction(a.auctionId, a.index)
        end)
      else
        MakeBackdrop(rf.cancelBtn, BG_DARK, BORDER)
        rf.cancelBtn.text:SetText(a.cancelling and "..." or "Lock")
        rf.cancelBtn.text:SetTextColor(0.50, 0.53, 0.60)
        rf.cancelBtn:Disable()
      end
      rf:Show()
    end
    content:SetHeight(math.max(60, #filtered * 30))
  end

  if C_Timer and C_Timer.After then
    C_Timer.After(0, function()
      if NS.AH then
        NS.AH:On("OWNED_UPDATED", function()
          if UI.refreshAuctions and UI.activeTab == "auctions" then
            UI.refreshAuctions()
          end
        end)
      end
    end)
  end
end

-- ---------- Groups / TSM Import ----------
function UI:BuildGroupsTab(panel)
  local lbl = MakeLabel(panel, "|cffffd100Import TSM Group String|r (e.g. group:Raid_Consumes,i:13452,i:9206)", "GameFontNormal")
  lbl:SetPoint("TOPLEFT", 4, -4)

  local eb = MakeInput(panel, 580, "", nil)
  eb:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -10)

  local btn = MakeButton(panel, "Import", 90, 24, function()
    local gn, added, err = NS:ImportTSMGroup(eb:GetText())
    if err then
      NS:Print("Import failed: " .. err)
    else
      NS:Print(string.format("Imported %d new item(s) into '%s'.", added, gn))
      eb:SetText("")
      UI:RefreshDropdowns()
      self.refreshGroups()
    end
  end, true)
  btn:SetPoint("LEFT", eb, "RIGHT", 10, 0)

  local gsf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  gsf:SetPoint("TOPLEFT", eb, "BOTTOMLEFT", 0, -16)
  gsf:SetPoint("BOTTOMRIGHT", -22, 0)
  local gcontent = CreateFrame("Frame", nil, gsf)
  gcontent:SetSize(690, 1)
  gsf:SetScrollChild(gcontent)

  local body = MakeLabel(gcontent, "", "GameFontNormal")
  body:SetPoint("TOPLEFT", 4, -2)
  body:SetJustifyH("LEFT")
  body:SetWidth(675)

  self.refreshGroups = function()
    local lines = {}
    for _, name in ipairs(NS:GetGroupNames()) do
      local ids = NS:GetGroupItems(name)
      table.insert(lines, string.format("|cffffd100%s|r — %d items", name, #ids))
    end
    body:SetText(table.concat(lines, "\n\n"))
    gcontent:SetHeight(math.max(100, #lines * 28))
  end
end

-- ---------- Cross-Faction Arbitrage (Live Shopping List) ----------
local ARB_ROUTE_OPTS = {
  { value = "", label = "All Routes" },
  { value = "Neutral -> Horde", label = "Neutral -> Horde" },
  { value = "Neutral -> Alliance", label = "Neutral -> Alliance" },
  { value = "Horde -> Neutral", label = "Horde -> Neutral" },
  { value = "Alliance -> Neutral", label = "Alliance -> Neutral" },
  { value = "Horde -> Alliance", label = "Horde -> Alliance" },
  { value = "Alliance -> Horde", label = "Alliance -> Horde" },
}

local ARB_ROUTE_SHORT = {
  ["Neutral -> Horde"] = "N->H",
  ["Neutral -> Alliance"] = "N->A",
  ["Horde -> Neutral"] = "H->N",
  ["Alliance -> Neutral"] = "A->N",
  ["Horde -> Alliance"] = "H->A",
  ["Alliance -> Horde"] = "A->H",
}

function UI:BuildArbTab(panel)
  local lbl = MakeLabel(panel, "|cffffd100Cross-Faction Arbitrage Shopping List|r", "GameFontNormal")
  lbl:SetPoint("TOPLEFT", 4, -4)
  local sub = MakeLabel(panel, "Load any deal or Scan Route to check live AH prices, recalculated ROI & sell rates, and buy directly.")
  sub:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -4)
  sub:SetTextColor(0.65, 0.68, 0.75)

  local ctrlRow = CreateFrame("Frame", nil, panel)
  ctrlRow:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -8)
  ctrlRow:SetPoint("RIGHT", panel, "RIGHT", -22, 0)
  ctrlRow:SetHeight(24)

  local routeLbl = MakeLabel(ctrlRow, "Route:", "GameFontNormalSmall")
  routeLbl:SetPoint("LEFT", ctrlRow, "LEFT", 0, 0)
  routeLbl:SetTextColor(0.82, 0.84, 0.89)

  local function getArbRoute()
    if NS.db and NS.db.settings and type(NS.db.settings.arbRoute) == "string" then
      return NS.db.settings.arbRoute
    end
    return ""
  end

  local function getArbRouteOptions()
    local arbs = (GoblinPi_PriceData and GoblinPi_PriceData.crossFaction) or {}
    local counts = {}
    for _, a in ipairs(arbs) do
      local r = a.route or ""
      counts[r] = (counts[r] or 0) + 1
    end
    local opts = {}
    for _, opt in ipairs(ARB_ROUTE_OPTS) do
      local n = (opt.value == "") and #arbs or (counts[opt.value] or 0)
      table.insert(opts, {
        value = opt.value,
        label = string.format("%s (%d)", opt.label, n),
      })
    end
    return opts
  end

  local routeDrop = MakeDropdown(ctrlRow, 194, getArbRouteOptions, getArbRoute, function(val)
    NS.db = NS.db or {}
    NS.db.settings = NS.db.settings or {}
    NS.db.settings.arbRoute = val or ""
    if self.refreshArb then self.refreshArb() end
  end)
  routeDrop:SetPoint("LEFT", routeLbl, "RIGHT", 6, 0)

  local searchLbl = MakeLabel(ctrlRow, "Search:", "GameFontNormalSmall")
  searchLbl:SetPoint("LEFT", routeDrop, "RIGHT", 10, 0)
  searchLbl:SetTextColor(0.82, 0.84, 0.89)

  local searchQuery = ""
  local searchBox = MakeInput(ctrlRow, 128, "", function(text)
    local q = string.lower((text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    if q ~= searchQuery then
      searchQuery = q
      if self.refreshArb then self.refreshArb() end
    end
  end)
  searchBox:SetPoint("LEFT", searchLbl, "RIGHT", 6, 0)
  searchBox:HookScript("OnTextChanged", function(eb)
    local q = string.lower((eb:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    if q ~= searchQuery then
      searchQuery = q
      if self.refreshArb then self.refreshArb() end
    end
  end)

  local filteredDeals = {}

  local stopBtn = MakeButton(ctrlRow, "Stop", 48, 22, function()
    NS.Scanner:StopScan()
  end, false)
  stopBtn:SetPoint("RIGHT", ctrlRow, "RIGHT", 0, 0)

  local scanBtn = MakeButton(ctrlRow, "Scan Route", 82, 22, function()
    local ids = {}
    for _, d in ipairs(filteredDeals) do
      if d.id then table.insert(ids, d.id) end
    end
    NS.Scanner:StartArbScan(ids)
  end, true)
  scanBtn:SetPoint("RIGHT", stopBtn, "LEFT", -6, 0)

  local countLbl = MakeLabel(ctrlRow, "0 deals", "GameFontNormalSmall")
  countLbl:SetPoint("RIGHT", scanBtn, "LEFT", -10, 0)
  countLbl:SetJustifyH("RIGHT")
  countLbl:SetTextColor(0.68, 0.72, 0.80)

  local progBar = MakeProgressBar(panel, 18)
  progBar:SetPoint("TOPLEFT", ctrlRow, "BOTTOMLEFT", 0, -6)
  progBar:SetPoint("RIGHT", panel, "RIGHT", -22, 0)
  self.progressBarsByKey["arb"] = progBar

  local hdrRow = CreateFrame("Frame", nil, panel)
  hdrRow:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", 0, -4)
  hdrRow:SetPoint("RIGHT", panel, "RIGHT", -22, 0)
  hdrRow:SetHeight(20)
  MakeBackdrop(hdrRow, BG_PANEL, BORDER)

  local arbCols = {
    { text = "Item / Route", x = 8, justify = "LEFT" },
    { text = "Buy", x = 236, justify = "RIGHT", w = 78 },
    { text = "Sell", x = 318, justify = "RIGHT", w = 78 },
    { text = "Profit (ROI)", x = 400, justify = "RIGHT", w = 120 },
    { text = "Rate", x = 524, justify = "RIGHT", w = 52 },
    { text = "Qty", x = 582, justify = "CENTER", w = 44 },
    { text = "Action", x = 632, justify = "CENTER", w = 62 },
  }
  for _, c in ipairs(arbCols) do
    local fs = MakeLabel(hdrRow, c.text, "GameFontNormalSmall")
    fs:SetPoint("LEFT", c.x, 0)
    if c.w then fs:SetWidth(c.w) end
    fs:SetJustifyH(c.justify)
    fs:SetTextColor(0.62, 0.65, 0.72)
  end

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", hdrRow, "BOTTOMLEFT", 0, -3)
  sf:SetPoint("BOTTOMRIGHT", -22, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(704, 1)
  sf:SetScrollChild(content)

  local emptyLbl = MakeLabel(content, "", "GameFontNormalSmall")
  emptyLbl:SetPoint("TOPLEFT", 8, -10)
  emptyLbl:SetWidth(675)
  emptyLbl:SetJustifyH("LEFT")
  emptyLbl:SetTextColor(0.70, 0.74, 0.82)
  emptyLbl:Hide()

  local rowFrames = {}

  self.refreshArb = function()
    if routeDrop and routeDrop.Refresh then
      routeDrop:Refresh()
    end
    for _, rf in ipairs(rowFrames) do rf:Hide() end
    filteredDeals = {}

    local arbs = GoblinPi_PriceData and GoblinPi_PriceData.crossFaction
    if not arbs or #arbs == 0 then
      countLbl:SetText("0 deals")
      emptyLbl:SetText("No cross-faction arbitrage deals synced yet. Configure HOUSE_ID_HORDE / ALLIANCE / NEUTRAL on your Pi 4, sync PriceData.lua, and /reload.")
      emptyLbl:Show()
      content:SetHeight(60)
      return
    end

    local selectedRoute = getArbRoute()
    for _, a in ipairs(arbs) do
      local itemName = NS:ResolveItemName(a.id, a.name)
      local routeMatch = (selectedRoute == "") or (a.route == selectedRoute)
      local searchMatch = (searchQuery == "") or (string.find(string.lower(itemName or ""), searchQuery, 1, true) ~= nil)
      if routeMatch and searchMatch then
        table.insert(filteredDeals, a)
      end
    end

    countLbl:SetText(string.format("%d deal(s)", #filteredDeals))
    if #filteredDeals == 0 then
      local routeLabel = (selectedRoute == "") and "All Routes" or selectedRoute
      if searchQuery ~= "" then
        emptyLbl:SetText(string.format("No deals match route '%s' and search '%s'.", routeLabel, searchQuery))
      else
        emptyLbl:SetText(string.format("No deals found for route '%s'.", routeLabel))
      end
      emptyLbl:Show()
      content:SetHeight(60)
      return
    end
    emptyLbl:Hide()

    for i, a in ipairs(filteredDeals) do
      local rf = rowFrames[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(704, 38)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf.icon = MakeRowIcon(rf, 24, 6)
        AttachRowItemTooltip(rf)
        rf.name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.name:SetPoint("LEFT", 34, 7)
        rf.name:SetWidth(198)
        rf.name:SetJustifyH("LEFT")
        rf.name:SetWordWrap(false)
        if rf.name.SetMaxLines then rf.name:SetMaxLines(1) end
        rf.routeLbl = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.routeLbl:SetPoint("LEFT", 34, -7)
        rf.routeLbl:SetWidth(198)
        rf.routeLbl:SetJustifyH("LEFT")
        rf.routeLbl:SetWordWrap(false)
        if rf.routeLbl.SetMaxLines then rf.routeLbl:SetMaxLines(1) end
        rf.buy = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.buy:SetPoint("LEFT", 236, 0)
        rf.buy:SetWidth(78)
        rf.buy:SetJustifyH("RIGHT")
        rf.sell = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.sell:SetPoint("LEFT", 318, 0)
        rf.sell:SetWidth(78)
        rf.sell:SetJustifyH("RIGHT")
        rf.profit = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.profit:SetPoint("LEFT", 400, 0)
        rf.profit:SetWidth(120)
        rf.profit:SetJustifyH("RIGHT")
        rf.rate = MakeLabel(rf, "", "GameFontNormalSmall")
        rf.rate:SetPoint("LEFT", 524, 0)
        rf.rate:SetWidth(52)
        rf.rate:SetJustifyH("RIGHT")
        rf.qtyEB = MakeInput(rf, 42, "1", nil)
        rf.qtyEB:SetPoint("LEFT", 582, 0)
        rf.qtyEB:SetHeight(20)
        rf.qtyEB:SetNumeric(true)
        rf.qtyEB:SetMaxLetters(4)
        rf.qtyEB:SetJustifyH("CENTER")
        rf.qtyEB:Hide()
        rf.actBtn = MakeButton(rf, "Load", 60, 20, nil, false)
        rf.actBtn:SetPoint("RIGHT", -4, 0)
        rowFrames[i] = rf
      end

      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 41)
      local itemName = NS:ResolveItemName(a.id, a.name)
      local live = NS.Scanner.liveArbData and NS.Scanner.liveArbData[a.id]
      local buyPrice, netProfit, roiPct, isLive, hasStock = NS.Scanner:ComputeArbMetrics(a, live)

      rf._tipItemId = a.id
      rf._tipLink = (live and live.itemLink) or nil
      rf.icon:SetTexture(NS:GetItemIcon(a.id))
      rf.name:SetText(itemName)

      local rShort = ARB_ROUTE_SHORT[a.route] or (a.route or "?")
      local availTag = (isLive and hasStock and live.totalQty and live.totalQty > 0) and string.format(" · %d avail", live.totalQty) or ""
      rf.routeLbl:SetText(string.format("|cff5dade2[%s]|r |cff7f8596(%d%% cut%s)|r", rShort, a.cut or 5, availTag))

      if isLive and not hasStock then
        rf.buy:SetText("|cffff5555None|r")
      elseif isLive then
        rf.buy:SetText("|cff2ecc71*|r " .. NS:FormatMoneyPlain(buyPrice))
      else
        rf.buy:SetText("|cff8f96a8~|r " .. NS:FormatMoneyPlain(buyPrice))
      end

      rf.sell:SetText(NS:FormatMoneyPlain(a.sell or 0))

      if isLive and not hasStock then
        rf.profit:SetText("|cff8f96a8Sold out|r")
      else
        local pCol = (netProfit > 0 and "|cff2ecc71+") or "|cffff5555"
        rf.profit:SetText(string.format("%s%s|r (%.0f%%)", pCol, NS:FormatMoneyPlain(netProfit), roiPct))
      end

      rf.rate:SetText(string.format("%.1f/d", a.ds or 0))

      if not isLive then
        rf.qtyEB:Hide()
        rf.actBtn:Enable()
        MakeBackdrop(rf.actBtn, BG_PANEL, BORDER)
        rf.actBtn.text:SetText("Load")
        rf.actBtn.text:SetTextColor(0.92, 0.93, 0.96)
        rf.actBtn:SetScript("OnEnter", nil)
        rf.actBtn:SetScript("OnLeave", nil)
        rf.actBtn:SetScript("OnClick", function()
          NS.Scanner:RefreshArbItem(a.id, itemName)
        end)
      elseif not hasStock then
        rf.qtyEB:Hide()
        rf.actBtn:Enable()
        MakeBackdrop(rf.actBtn, BG_DARK, BORDER)
        rf.actBtn.text:SetText("Reload")
        rf.actBtn.text:SetTextColor(0.60, 0.63, 0.70)
        rf.actBtn:SetScript("OnEnter", nil)
        rf.actBtn:SetScript("OnLeave", nil)
        rf.actBtn:SetScript("OnClick", function()
          NS.Scanner:RefreshArbItem(a.id, itemName)
        end)
      else
        local maxAvail = math.max(1, tonumber(live.totalQty or live.qty) or 1)
        local function GetClampedQty()
          local raw = tonumber(rf.qtyEB:GetText()) or tonumber(live.buyQty) or 1
          local clamped = math.max(1, math.min(maxAvail, math.floor(raw)))
          live.buyQty = clamped
          return clamped
        end

        if live.isCommodity then
          live.buyQty = math.max(1, math.min(maxAvail, math.floor(tonumber(live.buyQty) or 1)))
          if not rf.qtyEB:HasFocus() then
            rf.qtyEB:SetText(tostring(live.buyQty))
          end
          rf.qtyEB:SetScript("OnTextChanged", function(eb)
            local v = tonumber(eb:GetText())
            if v and v >= 1 then
              live.buyQty = math.min(maxAvail, math.floor(v))
            end
          end)
          rf.qtyEB:SetScript("OnEnterPressed", function(eb)
            eb:ClearFocus()
            eb:SetText(tostring(GetClampedQty()))
          end)
          rf.qtyEB:Show()
        else
          rf.qtyEB:Hide()
        end

        local profitable = (netProfit > 0)
        rf.actBtn:Enable()
        MakeBackdrop(rf.actBtn, profitable and GOLD or BG_ROW, profitable and GOLD or BORDER)
        rf.actBtn.text:SetText("Buy")
        if profitable then
          rf.actBtn.text:SetTextColor(0.08, 0.08, 0.08)
        else
          rf.actBtn.text:SetTextColor(0.95, 0.45, 0.45)
        end

        rf.actBtn:SetScript("OnEnter", function(btn)
          if not GameTooltip then return end
          GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
          local sellUnit = tonumber(a.sell) or 0
          local cutMult = 1 - ((tonumber(a.cut) or 5) / 100)
          if live.isCommodity then
            local wantQty = GetClampedQty()
            local filledQty, maxUnit, totalCost = NS.Scanner:EstimateCommodityOrder(live.tiers, wantQty, live.unitPrice)
            local estTotalProfit = math.floor((sellUnit * cutMult * filledQty) - totalCost + 0.5)
            local estRoi = totalCost > 0 and ((estTotalProfit / totalCost) * 100) or 0
            GameTooltip:AddLine(string.format("Buy %dx %s (%s)", filledQty, itemName, a.route or ""), 1, 0.82, 0.16)
            GameTooltip:AddLine("Est. Total Cost: " .. NS:FormatMoneyPlain(totalCost) .. " (max " .. NS:FormatMoneyPlain(maxUnit) .. "/ea)", 0.92, 0.93, 0.96)
            local pr, pg, pb = estTotalProfit > 0 and 0.18 or 1, estTotalProfit > 0 and 0.80 or 0.35, estTotalProfit > 0 and 0.44 or 0.35
            GameTooltip:AddLine(string.format("Est. Net Profit: %s%s (%.0f%% ROI)", estTotalProfit >= 0 and "+" or "", NS:FormatMoneyPlain(estTotalProfit), estRoi), pr, pg, pb)
            GameTooltip:AddLine(string.format("Dest Sell: %s (%d%% cut) · Rate: %.1f/day", NS:FormatMoneyPlain(sellUnit), a.cut or 5, a.ds or 0), 0.70, 0.74, 0.82)
          else
            GameTooltip:AddLine(string.format("Buy %s (%s)", itemName, a.route or ""), 1, 0.82, 0.16)
            GameTooltip:AddLine("Live Buyout: " .. NS:FormatMoneyPlain(live.buyout), 0.92, 0.93, 0.96)
            local pr, pg, pb = netProfit > 0 and 0.18 or 1, netProfit > 0 and 0.80 or 0.35, netProfit > 0 and 0.44 or 0.35
            GameTooltip:AddLine(string.format("Est. Net Profit: %s%s (%.0f%% ROI)", netProfit >= 0 and "+" or "", NS:FormatMoneyPlain(netProfit), roiPct), pr, pg, pb)
            GameTooltip:AddLine(string.format("Dest Sell: %s (%d%% cut) · Rate: %.1f/day", NS:FormatMoneyPlain(sellUnit), a.cut or 5, a.ds or 0), 0.70, 0.74, 0.82)
          end
          GameTooltip:Show()
        end)
        rf.actBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

        rf.actBtn:SetScript("OnClick", function()
          if live.isCommodity then
            local wantQty = GetClampedQty()
            local filledQty, maxUnit, totalCost = NS.Scanner:EstimateCommodityOrder(live.tiers, wantQty, live.unitPrice)
            NS.AH:BuyCommodity(a.id, filledQty, maxUnit, totalCost)
          elseif live.auctionId then
            NS.AH:BuyAuction(live.auctionId, live.buyout, a.id, live.itemLink or itemName, live.qty or 1)
          end
        end)
      end

      rf:Show()
    end
    content:SetHeight(math.max(60, #filteredDeals * 41))
  end
end

-- ---------- Gear Flipper (BoE Green/Blue Suffix Scanner) ----------
function UI:BuildGearFlipTab(panel)
  self._gfPreset = "ALL"
  self._gfBracket = "ALL"

  local title = MakeLabel(panel, "|cffffd100BoE Suffix Gear Flipper|r |cff8f96a8(Classic + WoW Forever S-Tier Suffixes: Wrath, Bandit, Champion, Bear, Monkey)|r", "GameFontNormal")
  title:SetPoint("TOPLEFT", 4, -2)

  -- Row 1: Armor Preset Pills
  local presets = (NS.GearFlipper and NS.GearFlipper.PRESETS) or {}
  local presetBtns = {}
  local prevP = nil
  for _, pr in ipairs(presets) do
    local w = pr.id == "ALL" and 106 or (pr.id == "Jewelry" and 138 or 64)
    local b = MakeButton(panel, pr.label, w, 21, function()
      UI._gfPreset = pr.id
      if UI.refreshGearFlip then UI.refreshGearFlip() end
    end, false)
    if not prevP then b:SetPoint("TOPLEFT", 4, -24) else b:SetPoint("LEFT", prevP, "RIGHT", 4, 0) end
    presetBtns[pr.id] = b
    prevP = b
  end

  -- Row 2: Level Bracket Pills + Max Buy + Scan Button
  local brackets = (NS.GearFlipper and NS.GearFlipper.BRACKETS) or {}
  local bracketBtns = {}
  local prevB = nil
  for _, br in ipairs(brackets) do
    local w = br.id == "ALL" and 82 or 76
    local b = MakeButton(panel, br.label, w, 20, function()
      UI._gfBracket = br.id
      if UI.refreshGearFlip then UI.refreshGearFlip() end
    end, false)
    if not prevB then b:SetPoint("TOPLEFT", 4, -49) else b:SetPoint("LEFT", prevB, "RIGHT", 4, 0) end
    bracketBtns[br.id] = b
    prevB = b
  end

  local maxLbl = MakeLabel(panel, "Max Buy(g):", "GameFontNormalSmall")
  maxLbl:SetPoint("TOPLEFT", 4, -76)
  local initGold = math.floor(((NS.db.settings.gearMaxBuy or 50000) / 10000) + 0.5)
  local maxEB = MakeInput(panel, 44, tostring(initGold), function(v)
    local g = tonumber(v) or 5
    NS.db.settings.gearMaxBuy = math.max(1000, math.floor(g * 10000))
  end)
  maxEB:SetPoint("LEFT", maxLbl, "RIGHT", 6, 0)

  local pctLbl = MakeLabel(panel, "Max % Target:", "GameFontNormalSmall")
  pctLbl:SetPoint("LEFT", maxEB, "RIGHT", 12, 0)
  local pctEB = MakeInput(panel, 40, tostring(NS.db.settings.gearMaxPct or 45), function(v)
    NS.db.settings.gearMaxPct = math.max(10, math.min(90, tonumber(v) or 45))
  end)
  pctEB:SetPoint("LEFT", pctLbl, "RIGHT", 6, 0)

  local statusLbl = MakeLabel(panel, "Open the AH and click Scan Suffixes.", "GameFontNormalSmall")
  statusLbl:SetPoint("LEFT", pctEB, "RIGHT", 12, 0)
  statusLbl:SetTextColor(0.75, 0.78, 0.85)

  local scanBtn = MakeButton(panel, "Scan Suffixes", 112, 23, function()
    if not NS.GearFlipper then return end
    if NS.GearFlipper.sweep.active then
      NS.GearFlipper:StopSweep()
      if UI.refreshGearFlip then UI.refreshGearFlip() end
    else
      NS.GearFlipper:StartSweep(UI._gfPreset, UI._gfBracket)
    end
  end, true)
  scanBtn:SetPoint("TOPRIGHT", -6, -73)

  -- Table Header
  local hdr = CreateFrame("Frame", nil, panel)
  hdr:SetPoint("TOPLEFT", 4, -102)
  hdr:SetPoint("TOPRIGHT", -4, -102)
  hdr:SetHeight(20)
  MakeBackdrop(hdr, BG_PANEL, BORDER)
  local h1 = MakeLabel(hdr, "Item & Suffix (Armor / Req Lv)", "GameFontNormalSmall"); h1:SetPoint("LEFT", 8, 0)
  local h2 = MakeLabel(hdr, "AH Buyout", "GameFontNormalSmall"); h2:SetPoint("LEFT", 286, 0)
  local h3 = MakeLabel(hdr, "Flip Target", "GameFontNormalSmall"); h3:SetPoint("LEFT", 380, 0)
  local h4 = MakeLabel(hdr, "Est. Profit (ROI)", "GameFontNormalSmall"); h4:SetPoint("LEFT", 476, 0)
  local h5 = MakeLabel(hdr, "Action", "GameFontNormalSmall"); h5:SetPoint("RIGHT", -24, 0)

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 4, -126)
  sf:SetPoint("BOTTOMRIGHT", -24, 6)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(688, 1)
  sf:SetScrollChild(content)
  local rows = {}

  if NS.GearFlipper then
    NS.GearFlipper.onUpdate = function()
      if UI.activeTab == "gearflip" and UI.refreshGearFlip then
        UI.refreshGearFlip()
      end
    end
  end

  self.refreshGearFlip = function()
    for id, b in pairs(presetBtns) do
      local act = (UI._gfPreset == id)
      MakeBackdrop(b, act and { 0.24, 0.19, 0.08, 1 } or BG_ROW, act and GOLD or BORDER)
      b.text:SetTextColor(act and 0.96 or 0.88, act and 0.77 or 0.89, act and 0.26 or 0.93)
    end
    for id, b in pairs(bracketBtns) do
      local act = (UI._gfBracket == id)
      MakeBackdrop(b, act and { 0.24, 0.19, 0.08, 1 } or BG_ROW, act and GOLD or BORDER)
      b.text:SetTextColor(act and 0.96 or 0.88, act and 0.77 or 0.89, act and 0.26 or 0.93)
    end

    local sw = (NS.GearFlipper and NS.GearFlipper.sweep) or { active = false, results = {}, liveAuctions = {} }
    scanBtn.text:SetText(sw.active and "Stop Scan" or "Scan Suffixes")
    if sw.active then
      statusLbl:SetText(string.format("|cffffd100Scanning %d/%d:|r %s  (|cff2ecc71%d flip(s)|r)",
        sw.idx or 0, #(sw.queue or {}), tostring(sw.currentSuffix or "..."), #(sw.results or {})))
    else
      statusLbl:SetText(string.format("Ready — |cff2ecc71%d flip deal(s)|r found.", #(sw.results or {})))
    end

    local list = sw.results or {}
    for _, rf in ipairs(rows) do rf:Hide() end

    for i, r in ipairs(list) do
      local rf = rows[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(684, 34)
        MakeBackdrop(rf, BG_ROW, BORDER)
        AttachRowItemTooltip(rf)
        rf._icon = MakeRowIcon(rf, 20, 6)
        rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._name:SetPoint("LEFT", 32, 0)
        rf._name:SetWidth(248)
        rf._name:SetJustifyH("LEFT")
        rf._name:SetWordWrap(false)
        if rf._name.SetMaxLines then rf._name:SetMaxLines(1) end

        rf._buy = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._buy:SetPoint("LEFT", 284, 0)
        rf._buy:SetWidth(90)
        rf._buy:SetJustifyH("LEFT")

        rf._tgt = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._tgt:SetPoint("LEFT", 378, 0)
        rf._tgt:SetWidth(92)
        rf._tgt:SetJustifyH("LEFT")

        rf._prof = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._prof:SetPoint("LEFT", 474, 0)
        rf._prof:SetWidth(134)
        rf._prof:SetJustifyH("LEFT")

        rf._btn = MakeButton(rf, "Load", 62, 22, nil, false)
        rf._btn:SetPoint("RIGHT", -6, 0)
        rows[i] = rf
      end

      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
      local live = sw.liveAuctions and sw.liveAuctions[r.rowKey]
      rf._tipItemId = r.itemId
      rf._tipLink = (live and live.itemLink) or nil

      local iconTex = (NS.GetItemIconByID and NS.GetItemIconByID(r.itemId)) or "Interface\\Icons\\INV_Misc_QuestionMark"
      rf._icon:SetTexture(iconTex)

      local tBadge = r.tier == "S" and "|cff2ecc71[S]|r" or "|cfff5a623[A]|r"
      rf._name:SetText(string.format("%s %s |cff8f96a8(Lv%d %s)|r", tBadge, r.displayName, r.reqLv, r.bucket))
      rf._buy:SetText("|cffffffff" .. NS:FormatMoneyPlain(r.buyout) .. "|r")
      rf._tgt:SetText("|cffffd100~" .. NS:FormatMoneyPlain(r.targetPrice) .. "|r")
      rf._prof:SetText(string.format("|cff2ecc71+%s|r (%.0f%%)", NS:FormatMoneyPlain(r.profit), r.roi or 0))

      if live and live.loading then
        MakeBackdrop(rf._btn, BG_ROW, BORDER)
        rf._btn.text:SetText("...")
        rf._btn.text:SetTextColor(0.70, 0.74, 0.82)
        rf._btn:SetScript("OnClick", nil)
      elseif live and live.auctionId then
        MakeBackdrop(rf._btn, { 0.12, 0.45, 0.24, 1 }, { 0.22, 0.85, 0.45, 1 })
        rf._btn.text:SetText("Buy")
        rf._btn.text:SetTextColor(1, 1, 1)
        rf._btn:SetScript("OnClick", function()
          if NS.AH:BuyAuction(live.auctionId, live.buyout, r.itemId, live.itemLink or r.displayName, live.qty or 1) then
            sw.liveAuctions[r.rowKey] = { bought = true }
            UI.refreshGearFlip()
          end
        end)
      elseif live and live.bought then
        MakeBackdrop(rf._btn, BG_ROW, BORDER)
        rf._btn.text:SetText("Bought")
        rf._btn.text:SetTextColor(0.45, 0.85, 0.55)
        rf._btn:SetScript("OnClick", nil)
      elseif live and live.missing then
        MakeBackdrop(rf._btn, BG_ROW, BORDER)
        rf._btn.text:SetText("Gone")
        rf._btn.text:SetTextColor(0.65, 0.68, 0.75)
        rf._btn:SetScript("OnClick", nil)
      else
        MakeBackdrop(rf._btn, GOLD, GOLD)
        rf._btn.text:SetText("Load")
        rf._btn.text:SetTextColor(0.08, 0.08, 0.08)
        rf._btn:SetScript("OnClick", function()
          NS.GearFlipper:LoadRowAuction(r)
        end)
      end

      rf:Show()
    end
    content:SetHeight(math.max(60, #list * 36))
  end
end

-- ---------- Crafting Profits (Live AH + Cross-Alt Stock) ----------
function UI:BuildCraftingTab(panel)
  self._craftProf = "All"
  self._craftOnlyProfit = false

  local lbl = MakeLabel(panel, "|cffffd100Crafting Profit Calculator|r |cff8f96a8(Live Pi AH + Account-Wide Mats)|r", "GameFontNormal")
  lbl:SetPoint("TOPLEFT", 4, -4)

  local profs = { "All", "Tailoring", "Alchemy", "Blacksmithing", "Engineering", "Leatherworking" }
  local profBtns = {}
  local prev = nil
  for _, pName in ipairs(profs) do
    local w = pName == "All" and 44 or (pName == "Blacksmithing" and 94 or (pName == "Leatherworking" and 100 or 76))
    local b = MakeButton(panel, pName, w, 22, function()
      UI._craftProf = pName
      if UI.refreshCrafting then UI.refreshCrafting() end
    end, false)
    if not prev then
      b:SetPoint("TOPLEFT", 4, -28)
    else
      b:SetPoint("LEFT", prev, "RIGHT", 4, 0)
    end
    profBtns[pName] = b
    prev = b
  end

  local cbProf = MakeCheckbox(panel, "Only Profitable", false, function(v)
    UI._craftOnlyProfit = v and true or false
    if UI.refreshCrafting then UI.refreshCrafting() end
  end)
  cbProf:SetPoint("LEFT", prev, "RIGHT", 10, 0)

  local hdr = CreateFrame("Frame", nil, panel)
  hdr:SetPoint("TOPLEFT", 4, -56)
  hdr:SetPoint("TOPRIGHT", -4, -56)
  hdr:SetHeight(20)
  MakeBackdrop(hdr, BG_PANEL, BORDER)
  local h1 = MakeLabel(hdr, "Recipe", "GameFontNormalSmall"); h1:SetPoint("LEFT", 8, 0)
  local h2 = MakeLabel(hdr, "Craft Cost", "GameFontNormalSmall"); h2:SetPoint("LEFT", 250, 0)
  local h3 = MakeLabel(hdr, "AH Sale", "GameFontNormalSmall"); h3:SetPoint("LEFT", 355, 0)
  local h4 = MakeLabel(hdr, "Net Profit (ROI)", "GameFontNormalSmall"); h4:SetPoint("LEFT", 455, 0)
  local h5 = MakeLabel(hdr, "Can Craft (Alts)", "GameFontNormalSmall"); h5:SetPoint("RIGHT", -10, 0)

  local sf = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 4, -80)
  sf:SetPoint("BOTTOMRIGHT", -24, 6)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(690, 1)
  sf:SetScrollChild(content)
  local rows = {}

  self.refreshCrafting = function()
    local fac = NS:GetActiveFaction()
    lbl:SetText(string.format("|cffffd100Crafting Profit Calculator [%s]|r |cff8f96a8(Hover any row for reagent breakdown)|r", fac))
    for pName, btn in pairs(profBtns) do
      local act = (UI._craftProf == pName)
      MakeBackdrop(btn, act and { 0.24, 0.19, 0.08, 1 } or BG_ROW, act and GOLD or BORDER)
      btn.text:SetTextColor(act and 0.96 or 0.88, act and 0.77 or 0.89, act and 0.26 or 0.93)
    end

    local list = (NS.Crafting and NS.Crafting.EvaluateAll) and NS.Crafting:EvaluateAll(UI._craftProf, UI._craftOnlyProfit) or {}
    for _, rf in ipairs(rows) do rf:Hide() end

    for i, r in ipairs(list) do
      local rf = rows[i]
      if not rf then
        rf = CreateFrame("Frame", nil, content)
        rf:SetSize(686, 32)
        MakeBackdrop(rf, BG_ROW, BORDER)
        rf:EnableMouse(true)
        rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._name:SetPoint("LEFT", 8, 0)
        rf._name:SetWidth(236)
        rf._name:SetJustifyH("LEFT")
        rf._name:SetWordWrap(false)
        rf._cost = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._cost:SetPoint("LEFT", 248, 0)
        rf._cost:SetWidth(100)
        rf._cost:SetJustifyH("LEFT")
        rf._sale = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._sale:SetPoint("LEFT", 353, 0)
        rf._sale:SetWidth(96)
        rf._sale:SetJustifyH("LEFT")
        rf._prof = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._prof:SetPoint("LEFT", 453, 0)
        rf._prof:SetWidth(140)
        rf._prof:SetJustifyH("LEFT")
        rf._can = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._can:SetPoint("RIGHT", -10, 0)
        rf._can:SetJustifyH("RIGHT")
        rows[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 34)
      local iconTag = NS.FormatItemIconTag and NS:FormatItemIconTag(r.id, 14) or ""
      rf._name:SetText(string.format("%s %s |cff8f96a8(%s)|r", iconTag, r.name or "?", (r.prof or ""):sub(1, 4)))
      rf._cost:SetText(r.cost > 0 and NS:FormatMoneyPlain(r.cost) or "|cff707685no price|r")
      rf._sale:SetText(r.sale > 0 and NS:FormatMoneyPlain(r.sale) or "|cff707685no price|r")
      if r.missingPrice then
        rf._prof:SetText("|cff707685Needs AH scan|r")
      else
        local pCol = r.profit > 0 and "|cff2ecc71+" or "|cffff5555"
        rf._prof:SetText(string.format("%s%s|r (%.0f%%)", pCol, NS:FormatMoneyPlain(r.profit), r.roi or 0))
      end
      rf._can:SetText(r.craftable > 0 and ("|cff2ecc71" .. r.craftable .. " ready|r") or "|cff7076850|r")

      rf:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(r.name .. " (" .. r.prof .. ")", 1, 0.82, 0)
        if r.mats and #r.mats > 0 then
          GameTooltip:AddLine("Reagents (Account-Wide Stock):", 0.75, 0.78, 0.85)
          for _, m in ipairs(r.mats) do
            local okCol = m.owned >= m.req and "|cff2ecc71" or "|cffff7777"
            GameTooltip:AddDoubleLine(
              string.format("  %dx %s (%s%d owned|r)", m.req, m.name, okCol, m.owned),
              m.totalPrice > 0 and NS:FormatMoneyPlain(m.totalPrice) or "no price",
              0.92, 0.93, 0.96, 1, 0.82, 0
            )
          end
        end
        GameTooltip:Show()
      end)
      rf:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
      rf:Show()
    end
    content:SetHeight(math.max(60, #list * 34))
  end
end

-- ---------- Alts & Worth (Account Net Worth, Global Alt Search, Post-Farm Bag Breakdown, Mail Rules) ----------
function UI:BuildAltsTab(panel)
  self._altsSub = "worth" -- "worth" | "bags" | "rules"
  self._altSearchQuery = ""
  self._altShowEquipped = false

  local summary = MakeLabel(panel, "|cffffd100Account Net Worth|r", "GameFontNormal")
  summary:SetPoint("TOPLEFT", 4, -4)
  summary:SetJustifyH("LEFT")

  local subBtns = {}
  local subs = {
    { key = "worth", label = "Characters & Alt Search", w = 156 },
    { key = "bags",  label = "Post-Farm Bag Breakdown", w = 166 },
    { key = "rules", label = "One-Click Mail Rules", w = 148 },
  }
  local prev = nil
  for _, s in ipairs(subs) do
    local b = MakeButton(panel, s.label, s.w, 24, function()
      UI._altsSub = s.key
      if UI.refreshAlts then UI.refreshAlts() end
    end, false)
    if not prev then b:SetPoint("TOPLEFT", 4, -28) else b:SetPoint("LEFT", prev, "RIGHT", 6, 0) end
    subBtns[s.key] = b
    prev = b
  end

  local body = CreateFrame("Frame", nil, panel)
  body:SetPoint("TOPLEFT", 4, -60)
  body:SetPoint("BOTTOMRIGHT", -4, 6)

  -- Sub-panel 1: Characters & Global Alt Item Search
  local worthP = CreateFrame("Frame", nil, body)
  worthP:SetAllPoints()

  local charListLbl = MakeLabel(worthP, "", "GameFontNormalSmall")
  charListLbl:SetPoint("TOPLEFT", 4, -2)
  charListLbl:SetWidth(695)
  charListLbl:SetJustifyH("LEFT")
  charListLbl:SetWordWrap(true)

  local searchLbl = MakeLabel(worthP, "|cffffd100Search All Alts:|r", "GameFontNormalSmall")
  searchLbl:SetPoint("TOPLEFT", 4, -126)

  local searchEB = MakeInput(worthP, 260, "", function(txt)
    UI._altSearchQuery = txt or ""
    if UI.refreshAlts then UI.refreshAlts() end
  end)
  searchEB:SetPoint("LEFT", searchLbl, "RIGHT", 10, 0)
  searchEB:SetScript("OnTextChanged", function(self, userInput)
    if userInput then
      UI._altSearchQuery = self:GetText() or ""
      if UI.refreshAlts then UI.refreshAlts() end
    end
  end)

  local eqCB = MakeCheckbox(worthP, "Show Equipped Gear", false, function(v)
    UI._altShowEquipped = v and true or false
    if UI.refreshAlts then UI.refreshAlts() end
  end)
  eqCB:SetPoint("LEFT", searchEB, "RIGHT", 12, 0)

  -- Auto-refresh item names as WoW streams uncached offline alt items
  local itemStreamFrame = CreateFrame("Frame")
  pcall(itemStreamFrame.RegisterEvent, itemStreamFrame, "GET_ITEM_INFO_RECEIVED")
  local streamQueued = false
  itemStreamFrame:SetScript("OnEvent", function()
    if streamQueued or UI.activeTab ~= "alts" or not (UI.frame and UI.frame:IsShown()) then return end
    streamQueued = true
    if C_Timer and C_Timer.After then
      C_Timer.After(0.35, function()
        streamQueued = false
        if UI.activeTab == "alts" and UI.refreshAlts then UI.refreshAlts() end
      end)
    else
      streamQueued = false
    end
  end)

  local wSF = CreateFrame("ScrollFrame", nil, worthP, "UIPanelScrollFrameTemplate")
  wSF:SetPoint("TOPLEFT", 0, -156)
  wSF:SetPoint("BOTTOMRIGHT", -22, 4)
  local wContent = CreateFrame("Frame", nil, wSF)
  wContent:SetSize(680, 1)
  wSF:SetScrollChild(wContent)
  local wRows = {}

  -- Sub-panel 2: Post-Farm Bag Breakdown
  local bagsP = CreateFrame("Frame", nil, body)
  bagsP:SetAllPoints()
  bagsP:Hide()

  local bagSumLbl = MakeLabel(bagsP, "", "GameFontNormal")
  bagSumLbl:SetPoint("TOPLEFT", 4, -2)
  bagSumLbl:SetJustifyH("LEFT")

  local goPostBtn = MakeButton(bagsP, "Open Post / Sell", 120, 22, function() UI:ShowTab("post") end, true)
  goPostBtn:SetPoint("TOPRIGHT", -4, -2)

  local bSF = CreateFrame("ScrollFrame", nil, bagsP, "UIPanelScrollFrameTemplate")
  bSF:SetPoint("TOPLEFT", 0, -32)
  bSF:SetPoint("BOTTOMRIGHT", -22, 4)
  local bContent = CreateFrame("Frame", nil, bSF)
  bContent:SetSize(680, 1)
  bSF:SetScrollChild(bContent)
  local bRows = {}

  -- Sub-panel 3: One-Click Mail Rules
  local rulesP = CreateFrame("Frame", nil, body)
  rulesP:SetAllPoints()
  rulesP:Hide()

  local rHint = MakeLabel(rulesP, "Match item name (e.g. |cffffd100Runecloth|r), ItemID, or special keywords: |cff5dade2BOE_GREENS|r, |cff5dade2BOE_BLUES|r, |cff5dade2CLOTH|r", "GameFontNormalSmall")
  rHint:SetPoint("TOPLEFT", 4, -2)

  local patLbl = MakeLabel(rulesP, "Item / Keyword:", "GameFontNormalSmall")
  patLbl:SetPoint("TOPLEFT", 4, -28)
  local patEB = MakeInput(rulesP, 180, "", nil)
  patEB:SetPoint("LEFT", patLbl, "RIGHT", 8, 0)

  local toLbl = MakeLabel(rulesP, "Send To Alt:", "GameFontNormalSmall")
  toLbl:SetPoint("LEFT", patEB, "RIGHT", 14, 0)
  local toEB = MakeInput(rulesP, 140, "", nil)
  toEB:SetPoint("LEFT", toLbl, "RIGHT", 8, 0)

  local addRuleBtn = MakeButton(rulesP, "Add Rule", 84, 22, function()
    if NS.Inventory and NS.Inventory:AddMailRule(patEB:GetText(), toEB:GetText()) then
      patEB:SetText("")
      toEB:SetText("")
      if UI.refreshAlts then UI.refreshAlts() end
    end
  end, true)
  addRuleBtn:SetPoint("LEFT", toEB, "RIGHT", 10, 0)

  local rSF = CreateFrame("ScrollFrame", nil, rulesP, "UIPanelScrollFrameTemplate")
  rSF:SetPoint("TOPLEFT", 0, -60)
  rSF:SetPoint("BOTTOMRIGHT", -22, 4)
  local rContent = CreateFrame("Frame", nil, rSF)
  rContent:SetSize(680, 1)
  rSF:SetScrollChild(rContent)
  local rRows = {}

  self.refreshAlts = function()
    for k, b in pairs(subBtns) do
      local act = (UI._altsSub == k)
      MakeBackdrop(b, act and { 0.24, 0.19, 0.08, 1 } or BG_ROW, act and GOLD or BORDER)
      b.text:SetTextColor(act and 0.96 or 0.88, act and 0.77 or 0.89, act and 0.26 or 0.93)
    end
    worthP:SetShown(UI._altsSub == "worth")
    bagsP:SetShown(UI._altsSub == "bags")
    rulesP:SetShown(UI._altsSub == "rules")

    local nw = (NS.Inventory and NS.Inventory.GetAccountNetWorth) and NS.Inventory:GetAccountNetWorth() or { chars = {}, totalGold = 0, totalInvValue = 0, grandTotal = 0 }
    summary:SetText(string.format(
      "|cffffd100Account Gold:|r %s   |cffffd100Bags/Bank AH Value:|r %s   |cffffd100Total Net Worth:|r |cff2ecc71%s|r",
      NS:FormatMoneyPlain(nw.totalGold), NS:FormatMoneyPlain(nw.totalInvValue), NS:FormatMoneyPlain(nw.grandTotal)
    ))

    if UI._altsSub == "worth" then
      local cLines = {}
      for i = 1, math.min(6, #nw.chars) do
        local c = nw.chars[i]
        local hex = NS.Inventory:GetClassColorHex(c.class)
        cLines[#cLines + 1] = string.format(
          "|cff%s%s|r  —  Gold: |cffffd100%s|r  |  Items: |cff5dade2%s|r  |  Total: |cff2ecc71%s|r",
          hex, c.name, NS:FormatMoneyPlain(c.gold), NS:FormatMoneyPlain(c.invValue), NS:FormatMoneyPlain(c.total)
        )
      end
      charListLbl:SetText(#cLines > 0 and table.concat(cLines, "\n") or "Log into your alts once to populate Account Net Worth.")

      local results = NS.Inventory:SearchAllAlts(UI._altSearchQuery, UI._altShowEquipped)
      for _, rf in ipairs(wRows) do rf:Hide() end
      local showMax = math.min(40, #results)
      for i = 1, showMax do
        local item = results[i]
        local rf = wRows[i]
        if not rf then
          rf = CreateFrame("Frame", nil, wContent)
          rf:SetSize(674, 28)
          MakeBackdrop(rf, BG_ROW, BORDER)
          AttachRowItemTooltip(rf)
          rf._icon = MakeRowIcon(rf, 18, 6)
          rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._name:SetPoint("LEFT", 30, 0)
          rf._name:SetWidth(212)
          rf._name:SetJustifyH("LEFT")
          rf._name:SetWordWrap(false)
          rf._who = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._who:SetPoint("LEFT", 246, 0)
          rf._who:SetWidth(308)
          rf._who:SetJustifyH("LEFT")
          rf._who:SetWordWrap(false)
          rf._val = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._val:SetPoint("RIGHT", -8, 0)
          rf._val:SetJustifyH("RIGHT")
          wRows[i] = rf
        end
        rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
        rf._tipItemId = item.itemId
        local iconTex = (NS.GetItemIconByID and NS.GetItemIconByID(item.itemId)) or "Interface\\Icons\\INV_Misc_QuestionMark"
        rf._icon:SetTexture(iconTex)
        rf._name:SetText(string.format("%s x%d", item.name, item.total))
        local whoParts = {}
        for _, ch in ipairs(item.chars) do
          local hex = NS.Inventory:GetClassColorHex(ch.class)
          whoParts[#whoParts + 1] = string.format("|cff%s%s|r:%d", hex, ch.name, ch.total)
        end
        rf._who:SetText(table.concat(whoParts, " · "))
        rf._val:SetText(item.totalVal > 0 and NS:FormatMoneyPlain(item.totalVal) or "")
        rf:Show()
      end
      wContent:SetHeight(math.max(40, showMax * 30))

    elseif UI._altsSub == "bags" then
      local br = NS.Inventory:GetBagBreakdown()
      bagSumLbl:SetText(string.format(
        "|cff2ecc71Auction:|r %s   |cff5dade2Disenchant:|r %s   |cfff39c12Vendor:|r %s   |cffffd100Total:|r %s",
        NS:FormatMoneyPlain(br.auctionVal), NS:FormatMoneyPlain(br.deVal), NS:FormatMoneyPlain(br.vendorVal), NS:FormatMoneyPlain(br.totalVal)
      ))
      for _, rf in ipairs(bRows) do rf:Hide() end
      local showMax = math.min(50, #br.items)
      for i = 1, showMax do
        local it = br.items[i]
        local rf = bRows[i]
        if not rf then
          rf = CreateFrame("Frame", nil, bContent)
          rf:SetSize(674, 28)
          MakeBackdrop(rf, BG_ROW, BORDER)
          rf._act = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._act:SetPoint("LEFT", 8, 0)
          rf._act:SetWidth(74)
          rf._act:SetJustifyH("LEFT")
          rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._name:SetPoint("LEFT", 86, 0)
          rf._name:SetWidth(420)
          rf._name:SetJustifyH("LEFT")
          rf._name:SetWordWrap(false)
          rf._val = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._val:SetPoint("RIGHT", -8, 0)
          rf._val:SetJustifyH("RIGHT")
          bRows[i] = rf
        end
        rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
        local aCol = it.action == "AUCTION" and "|cff2ecc71" or (it.action == "DE" and "|cff5dade2" or "|cfff39c12")
        rf._act:SetText(aCol .. "[" .. it.action .. "]|r")
        rf._name:SetText(string.format("%s x%d", it.name, it.qty))
        rf._val:SetText(NS:FormatMoneyPlain(it.value))
        rf:Show()
      end
      bContent:SetHeight(math.max(40, showMax * 30))

    elseif UI._altsSub == "rules" then
      local rules = NS.Inventory:GetMailRules()
      for _, rf in ipairs(rRows) do rf:Hide() end
      for i, rule in ipairs(rules) do
        local rf = rRows[i]
        if not rf then
          rf = CreateFrame("Frame", nil, rContent)
          rf:SetSize(674, 30)
          MakeBackdrop(rf, BG_ROW, BORDER)
          rf._txt = MakeLabel(rf, "", "GameFontNormalSmall")
          rf._txt:SetPoint("LEFT", 8, 0)
          rf._txt:SetWidth(480)
          rf._txt:SetJustifyH("LEFT")
          rf._del = MakeButton(rf, "Remove", 68, 22, nil, false)
          rf._del:SetPoint("RIGHT", -8, 0)
          rRows[i] = rf
        end
        rf:SetPoint("TOPLEFT", 0, -(i - 1) * 32)
        local matches = NS.Inventory:GetMatchingBagSlotsForRule(rule)
        rf._txt:SetText(string.format("|cffffd100%s|r  ->  |cff5dade2%s|r   |cff8f96a8(%d stack(s) in bags right now)|r", rule.pattern, rule.to, #matches))
        rf._del:SetScript("OnClick", function()
          NS.Inventory:RemoveMailRule(i)
          UI.refreshAlts()
        end)
        rf:Show()
      end
      rContent:SetHeight(math.max(40, #rules * 32))
    end
  end
end

-- ---------- Accounting ----------
function UI:BuildAccountingTab(panel)
  local summary = MakeLabel(panel, "", "GameFontNormal")
  summary:SetPoint("TOPLEFT", 4, -4)
  summary:SetJustifyH("LEFT")

  local body = MakeLabel(panel, "", "GameFontNormalSmall")
  body:SetPoint("TOPLEFT", summary, "BOTTOMLEFT", 0, -18)
  body:SetJustifyH("LEFT")
  body:SetWidth(690)

  self.refreshAccounting = function()
    local s = NS.Accounting:GetSummary()
    summary:SetText(string.format(
      "|cffffd100Spent:|r %s   |cffffd100Revenue:|r %s   |cffffd100Net Profit:|r %s",
      NS:FormatMoney(s.spent), NS:FormatMoney(s.revenue), NS:FormatMoney(s.profit)
    ))
    local entries = NS.db.accounting or {}
    local lines = {}
    local startIdx = math.max(1, #entries - 14)
    for i = #entries, startIdx, -1 do
      local e = entries[i]
      local col = e.action == "SELL" and "|cff2ecc71" or "|cfff39c12"
      local eItemId = tonumber(e.itemId or e.id)
      local iconPrefix = (eItemId and eItemId > 0) and (NS:FormatItemIconTag(eItemId, 14) .. " ") or ""
      table.insert(lines, string.format(
        "%s[%s]|r %s%s x%d — %s (Profit: %s)",
        col, e.action, iconPrefix, e.name, e.qty, NS:FormatMoneyPlain(e.total), NS:FormatMoneyPlain(e.profit)
      ))
    end
    if #lines == 0 then
      body:SetText("No flips logged yet. Buys from GoblinPi and AH mailbox sales are recorded automatically.")
    else
      body:SetText(table.concat(lines, "\n"))
    end
  end
end

-- ---------- Settings ----------
function UI:BuildSettingsTab(panel)
  local cfg = NS.db.settings
  local lbl = MakeLabel(panel, "|cffffd100GoblinPi Settings|r", "GameFontNormalLarge")
  lbl:SetPoint("TOPLEFT", 4, -4)

  local cbAuto = MakeCheckbox(panel, "Auto-open GoblinPi when talking to an Auctioneer", cfg.autoOpenWithAH, function(v) cfg.autoOpenWithAH = v end)
  cbAuto:SetPoint("TOPLEFT", 4, -38)

  local cbMail = MakeCheckbox(panel, "Replace Blizzard Mailbox with GoblinPi Mailbox", cfg.autoOpenMailbox ~= false, function(v) cfg.autoOpenMailbox = v end)
  cbMail:SetPoint("TOPLEFT", 4, -68)

  local cbTT = MakeCheckbox(panel, "Show GoblinPi prices in item tooltips", cfg.tooltips, function(v) cfg.tooltips = v end)
  cbTT:SetPoint("TOPLEFT", 4, -98)

  local cbInv = MakeCheckbox(panel, "Show character & alt inventory counts (Bags / Bank / Mail) in tooltips", cfg.inventoryTooltips ~= false, function(v) cfg.inventoryTooltips = v end)
  cbInv:SetPoint("TOPLEFT", 4, -128)

  local cbBtn = MakeCheckbox(panel, "Show 'GoblinPi' tab on Auction House window", cfg.showButtonOnAH, function(v) cfg.showButtonOnAH = v end)
  cbBtn:SetPoint("TOPLEFT", 4, -158)

  local cbPause = MakeCheckbox(panel, "Pause Commodity Scanner when a deal appears", cfg.commPauseOnDeal, function(v) cfg.commPauseOnDeal = v end)
  cbPause:SetPoint("TOPLEFT", 4, -188)

  local lblQ = MakeLabel(panel, "Commodity Max Quantity (units):")
  lblQ:SetPoint("TOPLEFT", 6, -228)
  local ebQ = MakeInput(panel, 60, cfg.commMaxQty, function(v) cfg.commMaxQty = tonumber(v) or 25 end)
  ebQ:SetPoint("LEFT", lblQ, "RIGHT", 10, 0)

  local lblGap = MakeLabel(panel, "Commodity Min Gap %:")
  lblGap:SetPoint("TOPLEFT", 6, -262)
  local ebGap = MakeInput(panel, 60, cfg.commMinGapPct, function(v) cfg.commMinGapPct = tonumber(v) or 20 end)
  ebGap:SetPoint("LEFT", lblGap, "RIGHT", 10, 0)

  local lblRoi = MakeLabel(panel, "Commodity Min ROI %:")
  lblRoi:SetPoint("TOPLEFT", 6, -296)
  local ebRoi = MakeInput(panel, 60, cfg.commMinRoiPct, function(v) cfg.commMinRoiPct = tonumber(v) or 25 end)
  ebRoi:SetPoint("LEFT", lblRoi, "RIGHT", 10, 0)

  local lblDs = MakeLabel(panel, "Commodity Min Daily Sales:")
  lblDs:SetPoint("TOPLEFT", 6, -330)
  local ebDs = MakeInput(panel, 60, cfg.commMinDailySales, function(v) cfg.commMinDailySales = tonumber(v) or 5 end)
  ebDs:SetPoint("LEFT", lblDs, "RIGHT", 10, 0)
end

function NS:InitUI()
  UI._openGen = 0
  if NS.AH then
    NS.AH:On("AH_OPEN", function()
      UI._openGen = (UI._openGen or 0) + 1
      local gen = UI._openGen
      local function activate(retries)
        if not (NS.AH and NS.AH.isOpen) or UI._openGen ~= gen then return end
        local native = GetNativeAHFrame()
        if not native then
          if (retries or 0) < 5 and C_Timer and C_Timer.After then
            C_Timer.After(0.1, function() activate((retries or 0) + 1) end)
          end
          return
        end
        if NS.db.settings.showButtonOnAH then
          UI:AttachAHTab()
        end
        local nativeScale = (native.GetScale and native:GetScale()) or 1
        if NS.db.settings.autoOpenWithAH and not UI.ahModeActive and nativeScale >= 0.5 then
          UI:OpenAHView()
        end
      end
      if C_Timer and C_Timer.After then
        C_Timer.After(0, function() activate(0) end)
      else
        activate(0)
      end
    end)
    NS.AH:On("AH_CLOSE", function()
      UI._openGen = (UI._openGen or 0) + 1
      UI:OnAHClosed()
    end)
  end
  local ok, err = pcall(function() UI:CreateMainFrame() end)
  if not ok then
    NS:Print("UI init error: " .. tostring(err))
  end
end
