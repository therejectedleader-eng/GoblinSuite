local _, NS = ...

local UI = {}
NS.UI = UI

-- Zygor-inspired Charcoal + Orange-Gold Palette
local Z_ORANGE = { 0.96, 0.65, 0.14, 1 }
local Z_ORANGE_DIM = { 0.25, 0.17, 0.05, 0.95 }
local Z_BORDER = { 0.18, 0.19, 0.24, 0.95 }
local Z_PANEL = { 0.09, 0.095, 0.12, 0.94 }
local Z_ROW = { 0.12, 0.13, 0.16, 0.92 }
local Z_GREEN = { 0.22, 0.85, 0.45, 1 }

local TAG_COLOR = {
  QUEST = "|cfff5a623",
  DUNGEON = "|cff5dade2",
  RAID = "|cffa335ee",
  COLLECT = "|cff38d972",
  CRAFT = "|cffffa500",
  GOTO = "|cffb5bcc8",
  ["TIER 1"] = "|cffff8000",
  FOREVER = "|cff00e5ff",
  GOLD = "|cffffd100",
  EVENT = "|cffff66cc",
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
  frame:SetBackdropColor(unpack(bg or Z_PANEL))
  frame:SetBackdropBorderColor(unpack(border or Z_BORDER))
end

local function MakeButton(parent, label, width, height, onClick, isAccent)
  local btn = CreateFrame("Button", nil, parent)
  btn:SetSize(width, height or 20)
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
  fs:SetText(text)
  return fs
end

local function ActionIconForStep(step, ev)
  if ev and ev.done then
    return "Interface\\RaidFrame\\ReadyCheck-Ready"
  end
  local act = (step and step.action) or ""
  local tag = (step and step.tag) or "QUEST"
  if act == "accept" then return "Interface\\GossipFrame\\AvailableQuestIcon" end
  if act == "turnin" then return "Interface\\GossipFrame\\ActiveQuestIcon" end
  if act == "objective" then return "Interface\\Icons\\Ability_DualWield" end
  if act == "goto" or act == "fly" or tag == "GOTO" then return "Interface\\Icons\\Ability_Tracking" end
  if tag == "CRAFT" then return "Interface\\Icons\\Trade_BlackSmithing" end
  if tag == "DUNGEON" or tag == "RAID" or act == "dungeon" then return "Interface\\Icons\\INV_Misc_Head_Dragon_01" end
  if tag == "FOREVER" then return "Interface\\Icons\\INV_Misc_Gem_Amethyst_02" end
  if tag == "GOLD" then return "Interface\\Icons\\INV_Misc_Coin_02" end
  if tag == "EVENT" then return "Interface\\Icons\\INV_Misc_Gift_01" end
  if tag == "COLLECT" then return "Interface\\Icons\\INV_Misc_Bag_10" end
  return "Interface\\GossipFrame\\AvailableQuestIcon"
end

function UI:ApplyAppearance()
  if not self.frame then return end
  local cfg = NS.db or {}
  local op = math.max(0.45, math.min(1.0, tonumber(cfg.opacity) or 0.92))
  local sc = math.max(0.75, math.min(1.35, tonumber(cfg.scale) or 1.0))
  self.frame:SetScale(sc)
  self.frame:SetBackdropColor(0.08, 0.085, 0.10, op)
  self.frame:SetBackdropBorderColor(0.18, 0.19, 0.24, math.min(1.0, op + 0.05))
  if self.card then
    self.card:SetBackdropColor(0.10, 0.105, 0.13, math.min(1.0, op + 0.02))
  end
  if self.lockBtn then
    local locked = (cfg.locked == true)
    MakeBackdrop(self.lockBtn, locked and Z_ORANGE_DIM or Z_ROW, locked and Z_ORANGE or Z_BORDER)
    self.lockBtn.text:SetTextColor(locked and 0.96 or 0.78, locked and 0.65 or 0.80, locked and 0.14 or 0.86)
  end
end

-- ---------- Zygor-Style Tabbed Guide Browser Modal (560x430) ----------
local BROWSER_TABS = {
  { id = "Leveling (1-60)", label = "Leveling" },
  { id = "WoW Forever", label = "WoW Forever" },
  { id = "Gold Farming", label = "Gold Farming" },
  { id = "Holidays & Events", label = "Events" },
  { id = "Dungeons & Entrances", label = "Dungeons" },
  { id = "Professions (1-300)", label = "Professions" },
  { id = "Tier Armor", label = "Tier Armor" },
  { id = "Class Quests", label = "Class" },
  { id = "Attunements & Raids", label = "Raids" },
}

local function TruncateClean(str, maxChars)
  local s = tostring(str or "")
  if #s <= maxChars then return s end
  local cut = s:sub(1, maxChars)
  local lastSpace = cut:match("^.*()%s")
  if lastSpace and lastSpace > math.floor(maxChars * 0.65) then
    cut = cut:sub(1, lastSpace - 1)
  end
  cut = cut:gsub("[%s|,;:%-]+$", "")
  return cut .. "..."
end

function UI:ClosePicker()
  if self.picker then self.picker:Hide() end
  if self.pickerCatcher then self.pickerCatcher:Hide() end
end

function UI:TogglePicker()
  if not self.picker then
    local catcher = CreateFrame("Button", "ForeverGuidePickerCatcher", UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("DIALOG")
    catcher:SetFrameLevel(40)
    catcher:SetScript("OnClick", function() UI:ClosePicker() end)
    catcher:Hide()
    self.pickerCatcher = catcher

    local pop = CreateFrame("Frame", "ForeverGuidePickerPopup", UIParent)
    pop:SetSize(640, 465)
    pop:SetPoint("CENTER")
    pop:SetMovable(true)
    pop:EnableMouse(true)
    pop:RegisterForDrag("LeftButton")
    pop:SetScript("OnDragStart", pop.StartMoving)
    pop:SetScript("OnDragStop", pop.StopMovingOrSizing)
    pop:SetFrameStrata("FULLSCREEN_DIALOG")
    pop:SetFrameLevel(50)
    MakeBackdrop(pop, { 0.06, 0.065, 0.08, 0.98 }, Z_ORANGE)
    pop:Hide()

    -- Top Bar
    local hdr = CreateFrame("Frame", nil, pop)
    hdr:SetPoint("TOPLEFT", 0, 0)
    hdr:SetPoint("TOPRIGHT", 0, 0)
    hdr:SetHeight(32)
    MakeBackdrop(hdr, { 0.09, 0.095, 0.12, 1 }, Z_BORDER)
    local title = MakeLabel(hdr, "|cfff5a623GOBLINGPS|r  |cff8f96a8Guide Browser|r", "GameFontNormal")
    title:SetPoint("LEFT", 12, 0)
    local closeBtn = MakeButton(hdr, "X", 22, 20, function() UI:ClosePicker() end, false)
    closeBtn:SetPoint("RIGHT", -6, 0)

    -- Left Sidebar (148px)
    local side = CreateFrame("Frame", nil, pop)
    side:SetPoint("TOPLEFT", 8, -40)
    side:SetPoint("BOTTOMLEFT", 8, 8)
    side:SetWidth(140)
    MakeBackdrop(side, Z_PANEL, Z_BORDER)

    self._browserCat = "Leveling (1-60)"
    self._browserSearch = ""
    self.browserTabBtns = {}
    for i, t in ipairs(BROWSER_TABS) do
      local btn = MakeButton(side, t.label, 128, 28, function()
        UI._browserCat = t.id
        UI:RefreshPicker()
      end, false)
      btn:SetPoint("TOPLEFT", 6, -8 - (i - 1) * 33)
      btn.text:SetPoint("LEFT", 10, 0)
      btn.text:ClearAllPoints()
      btn.text:SetPoint("LEFT", 10, 0)
      self.browserTabBtns[t.id] = btn
    end

    local sideInfo = MakeLabel(side, "", "GameFontNormalSmall")
    sideInfo:SetPoint("BOTTOMLEFT", 8, 10)
    sideInfo:SetWidth(124)
    sideInfo:SetJustifyH("LEFT")
    sideInfo:SetTextColor(0.55, 0.59, 0.68)
    self.browserSideInfo = sideInfo

    -- Right Top Search + Buttons
    local searchWrap = CreateFrame("Frame", nil, pop)
    searchWrap:SetSize(292, 24)
    searchWrap:SetPoint("TOPLEFT", side, "TOPRIGHT", 10, 0)
    MakeBackdrop(searchWrap, Z_ROW, Z_BORDER)
    local eb = CreateFrame("EditBox", nil, searchWrap)
    eb:SetPoint("TOPLEFT", 6, -2)
    eb:SetPoint("BOTTOMRIGHT", -6, 2)
    eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local ph = MakeLabel(searchWrap, "|cff666c78Search guides...|r", "GameFontNormalSmall")
    ph:SetPoint("LEFT", 6, 0)
    eb:SetScript("OnTextChanged", function(self)
      local txt = self:GetText() or ""
      ph:SetShown(txt == "")
      UI._browserSearch = txt
      UI:RefreshPicker()
    end)

    local allBtn = MakeButton(pop, "All Classes", 84, 24, function()
      NS.db.showAllClasses = not NS.db.showAllClasses
      NS:BuildGuides()
      UI:RefreshPicker()
      UI:Refresh()
    end, false)
    allBtn:SetPoint("LEFT", searchWrap, "RIGHT", 6, 0)
    self.pickerAllBtn = allBtn

    local syncBtn = MakeButton(pop, "Sync Quests", 90, 24, function()
      if NS.Engine and NS.Engine.SyncCompletedQuests then
        NS.Engine:SyncCompletedQuests(true)
      end
      UI:ClosePicker()
    end, true)
    syncBtn:SetPoint("LEFT", allBtn, "RIGHT", 6, 0)

    -- Suggested For You pinned card
    local sugCard = CreateFrame("Frame", nil, pop)
    sugCard:SetPoint("TOPLEFT", searchWrap, "BOTTOMLEFT", 0, -8)
    sugCard:SetPoint("TOPRIGHT", -8, -72)
    sugCard:SetHeight(48)
    MakeBackdrop(sugCard, Z_ORANGE_DIM, Z_ORANGE)
    self.sugCard = sugCard

    local sugTag = MakeLabel(sugCard, "|cfff5a623SUGGESTED FOR YOU|r", "GameFontNormalSmall")
    sugTag:SetPoint("TOPLEFT", 10, -7)
    local sugTitle = MakeLabel(sugCard, "", "GameFontNormal")
    sugTitle:SetPoint("TOPLEFT", 10, -22)
    sugTitle:SetWidth(365)
    sugTitle:SetJustifyH("LEFT")
    sugTitle:SetWordWrap(false)
    if sugTitle.SetMaxLines then sugTitle:SetMaxLines(1) end
    sugTitle:SetTextColor(0.96, 0.97, 0.99)
    self.sugTitle = sugTitle

    local sugBtn = MakeButton(sugCard, "Load", 64, 24, function()
      local rec = NS.Engine:GetRecommendedGuide()
      if rec then
        NS.Engine:SelectGuide(rec.id)
        UI:ClosePicker()
      end
    end, true)
    sugBtn:SetPoint("RIGHT", -10, 0)

    -- Scrollable guide cards
    local sf = CreateFrame("ScrollFrame", nil, pop, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", sugCard, "BOTTOMLEFT", 0, -8)
    sf:SetPoint("BOTTOMRIGHT", -26, 8)
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(452, 1)
    sf:SetScrollChild(content)
    self.pickerContent = content
    self.pickerRows = {}
    self.pickerHeaders = {}

    self.picker = pop
  end

  if self.picker:IsShown() then
    self:ClosePicker()
  else
    self:RefreshPicker()
    self.pickerCatcher:Show()
    self.picker:Show()
  end
end

function UI:RefreshPicker()
  if not self.pickerContent then return end
  for _, r in ipairs(self.pickerRows) do r:Hide() end
  for _, h in ipairs(self.pickerHeaders) do h:Hide() end

  if self.pickerAllBtn then
    self.pickerAllBtn.text:SetText(NS.db.showAllClasses and "My Class" or "All Classes")
  end

  local rec = NS.Engine and NS.Engine:GetRecommendedGuide() or nil
  if self.sugTitle then
    self.sugTitle:SetText(rec and rec.title or "—")
  end
  if self.browserSideInfo then
    self.browserSideInfo:SetText(string.format("Lv %d %s\n%d Guides", NS:GetPlayerLevel(), NS:GetPlayerClass(), #(NS.guideOrder or {})))
  end

  local q = (self._browserSearch or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  local selCat = self._browserCat or "Leveling (1-60)"

  for id, btn in pairs(self.browserTabBtns or {}) do
    local act = (q == "" and id == selCat)
    MakeBackdrop(btn, act and Z_ORANGE_DIM or Z_ROW, act and Z_ORANGE or Z_BORDER)
    btn.text:SetTextColor(act and 0.96 or 0.85, act and 0.65 or 0.86, act and 0.14 or 0.90)
  end

  local list = {}
  for _, gid in ipairs(NS.guideOrder or {}) do
    local g = NS.guides[gid]
    if g then
      if q ~= "" then
        local hay = ((g.title or "") .. " " .. (g.desc or "") .. " " .. (g.category or "")):lower()
        if hay:find(q, 1, true) then
          table.insert(list, g)
        end
      elseif (g.category or "Other") == selCat then
        table.insert(list, g)
      end
    end
  end

  -- Sort learned professions first when viewing Professions
  if q == "" and selCat == "Professions (1-300)" and NS.HasProfession then
    local learned, other = {}, {}
    for _, g in ipairs(list) do
      if g.profName and NS:HasProfession(g.profName) then
        table.insert(learned, g)
      else
        table.insert(other, g)
      end
    end
    list = {}
    for _, g in ipairs(learned) do table.insert(list, g) end
    for _, g in ipairs(other) do table.insert(list, g) end
  elseif q == "" and selCat == "Gold Farming" then
    -- Sort your current class's gold guides first, then [Any Class], then other classes
    local pClass = NS.GetPlayerClass and NS:GetPlayerClass() or ""
    local myCls, anyCls, otherCls = {}, {}, {}
    for _, g in ipairs(list) do
      local matchedMine, matchedAny = false, false
      if type(g.goldClasses) == "table" then
        for _, c in ipairs(g.goldClasses) do
          if c == pClass then matchedMine = true end
          if c == "ALL" then matchedAny = true end
        end
      end
      if matchedMine then
        table.insert(myCls, g)
      elseif matchedAny then
        table.insert(anyCls, g)
      else
        table.insert(otherCls, g)
      end
    end
    list = {}
    for _, g in ipairs(myCls) do table.insert(list, g) end
    for _, g in ipairs(anyCls) do table.insert(list, g) end
    for _, g in ipairs(otherCls) do table.insert(list, g) end
  end

  local activeG = NS.Engine:GetActiveGuide()
  local y = -2
  for i, g in ipairs(list) do
    local rf = self.pickerRows[i]
    if not rf then
      rf = CreateFrame("Button", nil, self.pickerContent)
      rf:SetSize(452, 58)
      MakeBackdrop(rf, Z_ROW, Z_BORDER)
      rf._cnt = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._cnt:SetPoint("TOPRIGHT", -10, -8)
      rf._title = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._title:SetPoint("TOPLEFT", 10, -8)
      rf._title:SetPoint("RIGHT", rf._cnt, "LEFT", -8, 0)
      rf._title:SetJustifyH("LEFT")
      rf._title:SetWordWrap(false)
      if rf._title.SetMaxLines then rf._title:SetMaxLines(1) end
      rf._desc = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._desc:SetPoint("TOPLEFT", 10, -25)
      rf._desc:SetWidth(432)
      rf._desc:SetJustifyH("LEFT")
      rf._desc:SetWordWrap(true)
      if rf._desc.SetMaxLines then rf._desc:SetMaxLines(2) end
      rf._desc:SetTextColor(0.62, 0.66, 0.74)
      local pBg = CreateFrame("Frame", nil, rf)
      pBg:SetPoint("BOTTOMLEFT", 1, 1)
      pBg:SetPoint("BOTTOMRIGHT", -1, 1)
      pBg:SetHeight(3)
      MakeBackdrop(pBg, { 0.05, 0.05, 0.07, 1 }, { 0, 0, 0, 0 })
      local pFill = pBg:CreateTexture(nil, "ARTWORK")
      pFill:SetPoint("TOPLEFT", 0, 0)
      pFill:SetPoint("BOTTOMLEFT", 0, 0)
      pFill:SetColorTexture(unpack(Z_ORANGE))
      rf._pFill = pFill
      rf._pBg = pBg
      self.pickerRows[i] = rf
    end

    local done, total = NS.Engine:GetGuideProgress(g)
    local isSel = activeG and activeG.id == g.id
    local isSug = rec and rec.id == g.id
    rf:ClearAllPoints()
    rf:SetPoint("TOPLEFT", 0, y)
    MakeBackdrop(rf, isSel and Z_ORANGE_DIM or Z_ROW, isSel and Z_ORANGE or Z_BORDER)
    local badge = isSug and " |cff38d972[SUGGESTED]|r" or ""
    rf._title:SetText((g.title or "") .. badge)
    rf._title:SetTextColor(isSel and 0.96 or 0.94, isSel and 0.65 or 0.95, isSel and 0.14 or 0.97)
    rf._desc:SetText(TruncateClean(g.desc or g.category or "", 115))

    local pct = total > 0 and (done / total) or 0
    if g.profName and NS.HasProfession and NS:HasProfession(g.profName) then
      local pRank, pMax = NS:GetProfessionSkill(g.profName)
      rf._cnt:SetText(string.format("%d/%d", pRank, pMax > 0 and pMax or 300))
      rf._cnt:SetTextColor(pRank >= 300 and 0.22 or 0.96, pRank >= 300 and 0.85 or 0.65, pRank >= 300 and 0.45 or 0.14)
      pct = math.min(1, pRank / 300)
    else
      rf._cnt:SetText(string.format("%d/%d", done, total))
      rf._cnt:SetTextColor(done == total and total > 0 and 0.22 or 0.72, done == total and total > 0 and 0.85 or 0.74, done == total and total > 0 and 0.45 or 0.80)
    end
    rf._pFill:SetWidth(math.max(1, 450 * pct))
    rf._pFill:SetShown(pct > 0)
    if pct >= 1 then
      rf._pFill:SetColorTexture(unpack(Z_GREEN))
    else
      rf._pFill:SetColorTexture(unpack(Z_ORANGE))
    end

    rf:SetScript("OnClick", function()
      NS.Engine:SelectGuide(g.id)
      UI:ClosePicker()
    end)
    rf:SetScript("OnEnter", function(self)
      self:SetAlpha(0.92)
      if GameTooltip then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(g.title or "", 1, 0.82, 0, true)
        if g.desc and g.desc ~= "" then
          GameTooltip:AddLine(g.desc, 0.85, 0.87, 0.92, true)
        end
        GameTooltip:Show()
      end
    end)
    rf:SetScript("OnLeave", function(self)
      self:SetAlpha(1.0)
      if GameTooltip then GameTooltip:Hide() end
    end)
    rf:Show()
    y = y - 63
  end
  self.pickerContent:SetHeight(math.max(80, -y + 6))
end

-- Shopping List Popup (live GoblinPi AH pricing)
function UI:ToggleShoppingList()
  if not self.shopFrame then
    local sf = CreateFrame("Frame", "ForeverGuideShopFrame", UIParent)
    sf:SetSize(380, 320)
    sf:SetPoint("CENTER")
    sf:SetMovable(true)
    sf:EnableMouse(true)
    sf:RegisterForDrag("LeftButton")
    sf:SetScript("OnDragStart", sf.StartMoving)
    sf:SetScript("OnDragStop", sf.StopMovingOrSizing)
    sf:SetFrameStrata("DIALOG")
    MakeBackdrop(sf, { 0.06, 0.065, 0.08, 0.97 }, Z_ORANGE)
    sf:Hide()

    local title = MakeLabel(sf, "|cfff5a623Shopping List (GoblinPi AH)|r", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)

    local close = MakeButton(sf, "X", 24, 20, function() sf:Hide() end, false)
    close:SetPoint("TOPRIGHT", -8, -8)

    local scroll = CreateFrame("ScrollFrame", nil, sf, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -34)
    scroll:SetPoint("BOTTOMRIGHT", -26, 46)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(340, 1)
    scroll:SetScrollChild(content)
    self.shopContent = content
    self.shopRows = {}

    local totalLbl = MakeLabel(sf, "", "GameFontNormalSmall")
    totalLbl:SetPoint("BOTTOMLEFT", 12, 12)
    totalLbl:SetJustifyH("LEFT")
    totalLbl:SetWidth(356)
    self.shopTotalLbl = totalLbl

    self.shopFrame = sf
  end

  if self.shopFrame:IsShown() then
    self.shopFrame:Hide()
  else
    self:RefreshShoppingList()
    self.shopFrame:Show()
  end
end

function UI:RefreshShoppingList()
  if not self.shopFrame or not self.shopContent then return end
  for _, r in ipairs(self.shopRows) do r:Hide() end
  local g = NS.Engine:GetActiveGuide()
  local list, totalAH, totalFees = NS.Engine:GetShoppingList(g)
  for i, it in ipairs(list) do
    local rf = self.shopRows[i]
    if not rf then
      rf = CreateFrame("Frame", nil, self.shopContent)
      rf:SetSize(338, 28)
      MakeBackdrop(rf, Z_ROW, Z_BORDER)
      rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._name:SetPoint("LEFT", 8, 0)
      rf._name:SetWidth(185)
      rf._name:SetJustifyH("LEFT")
      rf._cnt = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._cnt:SetPoint("LEFT", 196, 0)
      rf._cnt:SetWidth(46)
      rf._cnt:SetJustifyH("RIGHT")
      rf._cost = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._cost:SetPoint("RIGHT", -8, 0)
      rf._cost:SetWidth(88)
      rf._cost:SetJustifyH("RIGHT")
      self.shopRows[i] = rf
    end
    rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
    rf._name:SetText(it.name)
    local okCol = it.missing == 0 and "|cff38d972" or "|cfff5a623"
    rf._cnt:SetText(string.format("%s%d/%d|r", okCol, it.owned, it.qty))
    if it.missing == 0 then
      rf._cost:SetText("|cff38d972DONE|r")
    elseif it.ahUnit > 0 then
      rf._cost:SetText(NS:FormatMoney(it.missingCost))
    else
      rf._cost:SetText("|cff8f96a8No AH data|r")
    end
    rf:Show()
  end
  self.shopContent:SetHeight(math.max(40, #list * 30))

  local srcNote = NS:HasGoblinPiPrices()
    and ("GoblinPi " .. NS:GetActiveAHFaction())
    or "Install/sync GoblinPi for live AH prices"
  self.shopTotalLbl:SetText(string.format(
    "Missing AH Mats: %s  ·  Vendor Fees: %s\n|cff8f96a8%s|r",
    NS:FormatMoney(totalAH),
    NS:FormatMoney(totalFees),
    srcNote
  ))
end

-- Settings Modal (with Zygor Compact / Lock / Opacity / Scale / Arrival Auto-Advance)
function UI:ToggleSettings()
  if not self.settingsFrame then
    local sf = CreateFrame("Frame", "ForeverGuideSettingsFrame", UIParent)
    sf:SetSize(316, 468)
    sf:SetPoint("CENTER")
    sf:SetMovable(true)
    sf:EnableMouse(true)
    sf:RegisterForDrag("LeftButton")
    sf:SetScript("OnDragStart", sf.StartMoving)
    sf:SetScript("OnDragStop", sf.StopMovingOrSizing)
    sf:SetFrameStrata("DIALOG")
    MakeBackdrop(sf, { 0.06, 0.065, 0.08, 0.98 }, Z_ORANGE)
    sf:Hide()

    local title = MakeLabel(sf, "|cfff5a623ForeverGuide Settings|r", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    local close = MakeButton(sf, "X", 22, 20, function() sf:Hide() end, false)
    close:SetPoint("TOPRIGHT", -8, -8)

    local opts = {
      { key = "compactMode", label = "Compact 1-Step Mode (Zygor HUD)" },
      { key = "locked", label = "Lock guide & arrow positions" },
      { key = "autoAdvanceArrival", label = "Auto-advance travel steps on arrival" },
      { key = "smartArrowTravel", label = "Smart Arrow Travel (Hearth / FP / Zep)" },
      { key = "showArrow", label = "Show floating waypoint arrow" },
      { key = "useBlizzPin", label = "Sync Blizzard World Map pin" },
      { key = "autoQuest", label = "Auto-accept & turn-in guide quests" },
      { key = "autoGossip", label = "Auto-select guide gossip quests" },
      { key = "autoSellJunk", label = "Auto-sell grey junk at vendors" },
      { key = "autoRepair", label = "Auto-repair gear at vendors" },
      { key = "gearAdvisor", label = "Gear Upgrade Advisor popup" },
      { key = "showActiveItem", label = "Floating Active Quest Item button" },
      { key = "showXpBar", label = "Show XP/hr & Ding ETA strip" },
      { key = "showAllClasses", label = "Show all classes & factions" },
    }
    for i, o in ipairs(opts) do
      local cb = CreateFrame("CheckButton", nil, sf, "UICheckButtonTemplate")
      cb:SetSize(22, 22)
      cb:SetPoint("TOPLEFT", 10, -34 - (i - 1) * 24)
      cb:SetChecked(NS.db[o.key] == true)
      local lbl = MakeLabel(sf, o.label, "GameFontNormalSmall")
      lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0)
      lbl:SetTextColor(0.92, 0.93, 0.96)
      cb:SetScript("OnClick", function(self)
        NS.db[o.key] = self:GetChecked() and true or false
        if o.key == "showAllClasses" then NS:BuildGuides() end
        if o.key == "showArrow" and NS.Arrow then
          if NS.db.showArrow then NS.Arrow:Refresh() else NS.Arrow:Clear() end
        end
        UI:ApplyAppearance()
        UI:Refresh()
      end)
    end

    -- Opacity & Scale quick steppers
    local opLbl = MakeLabel(sf, "", "GameFontNormalSmall")
    opLbl:SetPoint("TOPLEFT", 14, -380)
    local scLbl = MakeLabel(sf, "", "GameFontNormalSmall")
    scLbl:SetPoint("TOPLEFT", 14, -408)
    local function UpdateStepLabels()
      opLbl:SetText(string.format("Opacity: |cfff5a623%d%%|r", math.floor(((NS.db.opacity or 0.92) * 100) + 0.5)))
      scLbl:SetText(string.format("Scale: |cfff5a623%.2fx|r", NS.db.scale or 1.0))
    end
    UpdateStepLabels()

    local opMinus = MakeButton(sf, "-", 28, 20, function()
      NS.db.opacity = math.max(0.45, math.floor(((NS.db.opacity or 0.92) - 0.08) * 100 + 0.5) / 100)
      UpdateStepLabels(); UI:ApplyAppearance()
    end, false)
    opMinus:SetPoint("TOPRIGHT", -46, -378)
    local opPlus = MakeButton(sf, "+", 28, 20, function()
      NS.db.opacity = math.min(1.0, math.floor(((NS.db.opacity or 0.92) + 0.08) * 100 + 0.5) / 100)
      UpdateStepLabels(); UI:ApplyAppearance()
    end, false)
    opPlus:SetPoint("LEFT", opMinus, "RIGHT", 6, 0)

    local scMinus = MakeButton(sf, "-", 28, 20, function()
      NS.db.scale = math.max(0.75, math.floor(((NS.db.scale or 1.0) - 0.05) * 100 + 0.5) / 100)
      UpdateStepLabels(); UI:ApplyAppearance()
    end, false)
    scMinus:SetPoint("TOPRIGHT", -46, -406)
    local scPlus = MakeButton(sf, "+", 28, 20, function()
      NS.db.scale = math.min(1.35, math.floor(((NS.db.scale or 1.0) + 0.05) * 100 + 0.5) / 100)
      UpdateStepLabels(); UI:ApplyAppearance()
    end, false)
    scPlus:SetPoint("LEFT", scMinus, "RIGHT", 6, 0)

    local resetXp = MakeButton(sf, "Reset XP/hr", 120, 22, function()
      if NS.Features then NS.Features:ResetXP() end
      UI:RefreshXPBar()
      NS:Print("XP/hr session stats reset.")
    end, false)
    resetXp:SetPoint("BOTTOMLEFT", 12, 12)

    local resetPos = MakeButton(sf, "Reset Positions", 128, 22, function()
      SlashCmdList["FOREVERGUIDE"]("reset")
    end, false)
    resetPos:SetPoint("BOTTOMRIGHT", -12, 12)

    self.settingsFrame = sf
  end

  if self.settingsFrame:IsShown() then
    self.settingsFrame:Hide()
  else
    self.settingsFrame:Show()
  end
end

-- ---------- Main Zygor-Style Guide Window (Compact 246px / Expanded 462px) ----------
function UI:CreateFrame()
  if self.frame then return end
  local cfg = NS.db or {}

  local f = CreateFrame("Frame", "ForeverGuideFrame", UIParent)
  f:SetSize(332, cfg.compactMode ~= false and 246 or 462)
  f:SetPoint(cfg.point or "RIGHT", UIParent, cfg.point or "RIGHT", cfg.x or -24, cfg.y or 40)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self)
    if NS.db and NS.db.locked then return end
    self:StartMoving()
  end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, _, x, y = self:GetPoint()
    if NS.db then
      NS.db.point = p
      NS.db.x = x
      NS.db.y = y
    end
  end)
  f:SetFrameStrata("MEDIUM")
  MakeBackdrop(f, { 0.08, 0.085, 0.10, cfg.opacity or 0.92 }, Z_BORDER)
  self.frame = f

  -- Slim 28px Zygor Header
  local hdr = CreateFrame("Frame", nil, f)
  hdr:SetPoint("TOPLEFT", 0, 0)
  hdr:SetPoint("TOPRIGHT", 0, 0)
  hdr:SetHeight(28)
  MakeBackdrop(hdr, { 0.06, 0.065, 0.08, 0.98 }, Z_BORDER)

  local badge = CreateFrame("Frame", nil, hdr)
  badge:SetSize(26, 18)
  badge:SetPoint("LEFT", 5, 0)
  MakeBackdrop(badge, Z_ORANGE, Z_ORANGE)
  local badgeTxt = MakeLabel(badge, "GPS", "GameFontNormalSmall")
  badgeTxt:SetPoint("CENTER")
  badgeTxt:SetTextColor(0.06, 0.06, 0.07)

  local closeBtn = MakeButton(hdr, "X", 20, 18, function() f:Hide() end, false)
  closeBtn:SetPoint("RIGHT", -4, 0)

  local optsBtn = MakeButton(hdr, "Opt", 28, 18, function() UI:ToggleSettings() end, false)
  optsBtn:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)

  local talBtn = MakeButton(hdr, "Tal", 26, 18, function()
    if NS.Talents and NS.Talents.Toggle then NS.Talents:Toggle() end
  end, false)
  talBtn:SetPoint("RIGHT", optsBtn, "LEFT", -2, 0)

  local lockBtn = MakeButton(hdr, "L", 18, 18, function()
    NS.db.locked = not NS.db.locked
    UI:ApplyAppearance()
  end, false)
  lockBtn:SetPoint("RIGHT", talBtn, "LEFT", -2, 0)
  self.lockBtn = lockBtn

  local compBtn = MakeButton(hdr, "v", 18, 18, function()
    NS.db.compactMode = not NS.db.compactMode
    UI:Refresh()
  end, false)
  compBtn:SetPoint("RIGHT", lockBtn, "LEFT", -2, 0)
  self.compBtn = compBtn

  local nextHdrBtn = MakeButton(hdr, ">", 18, 18, function() NS.Engine:NextStep() end, false)
  nextHdrBtn:SetPoint("RIGHT", compBtn, "LEFT", -3, 0)

  local stepCountLbl = MakeLabel(hdr, "1/1", "GameFontNormalSmall")
  stepCountLbl:SetPoint("RIGHT", nextHdrBtn, "LEFT", -3, 0)
  stepCountLbl:SetTextColor(0.82, 0.84, 0.89)
  self.stepCountLbl = stepCountLbl

  local prevHdrBtn = MakeButton(hdr, "<", 18, 18, function() NS.Engine:PrevStep() end, false)
  prevHdrBtn:SetPoint("RIGHT", stepCountLbl, "LEFT", -3, 0)

  -- Clickable guide title opens the Tabbed Guide Browser
  local titleBtn = CreateFrame("Button", nil, hdr)
  titleBtn:SetPoint("LEFT", badge, "RIGHT", 6, 0)
  titleBtn:SetPoint("RIGHT", prevHdrBtn, "LEFT", -4, 0)
  titleBtn:SetHeight(22)
  local titleTxt = MakeLabel(titleBtn, "GoblinGPS", "GameFontNormalSmall")
  titleTxt:SetPoint("LEFT", 0, 0)
  titleTxt:SetPoint("RIGHT", 0, 0)
  titleTxt:SetJustifyH("LEFT")
  titleTxt:SetWordWrap(false)
  if titleTxt.SetMaxLines then titleTxt:SetMaxLines(1) end
  titleTxt:SetTextColor(0.96, 0.97, 0.99)
  titleBtn:SetScript("OnClick", function() UI:TogglePicker() end)
  titleBtn:SetScript("OnEnter", function() titleTxt:SetTextColor(0.96, 0.65, 0.14) end)
  titleBtn:SetScript("OnLeave", function() titleTxt:SetTextColor(0.96, 0.97, 0.99) end)
  self.pickTitleTxt = titleTxt

  -- Flush 3px Zygor Orange-Gold Progress Bar
  local progBg = CreateFrame("Frame", nil, f)
  progBg:SetPoint("TOPLEFT", 1, -28)
  progBg:SetPoint("TOPRIGHT", -1, -28)
  progBg:SetHeight(3)
  MakeBackdrop(progBg, { 0.04, 0.04, 0.05, 1 }, { 0, 0, 0, 0 })
  local progFill = progBg:CreateTexture(nil, "ARTWORK")
  progFill:SetPoint("TOPLEFT", 0, 0)
  progFill:SetPoint("BOTTOMLEFT", 0, 0)
  progFill:SetColorTexture(unpack(Z_ORANGE))
  progFill:SetWidth(1)
  self.progFill = progFill
  self.progBg = progBg

  -- Body container
  local body = CreateFrame("Frame", nil, f)
  body:SetPoint("TOPLEFT", 0, -31)
  body:SetPoint("BOTTOMRIGHT", 0, 0)
  self.body = body

  -- Multi-Guide Tab Bar (22px, bounce between up to 5 open guides; right-click to close)
  local tabBar = CreateFrame("Frame", nil, body)
  tabBar:SetPoint("TOPLEFT", 5, -4)
  tabBar:SetPoint("TOPRIGHT", -5, -4)
  tabBar:SetHeight(20)
  self.tabBar = tabBar
  self.guideTabBtns = {}

  local addTabBtn = MakeButton(tabBar, "+", 20, 19, function() UI:TogglePicker() end, false)
  addTabBtn:SetPoint("RIGHT", 0, 0)
  addTabBtn:SetScript("OnEnter", function(self)
    self:SetAlpha(0.84)
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:AddLine("Open Another Guide Tab", 1, 0.82, 0)
      GameTooltip:AddLine("Pick a guide to add it to your tab bar (up to 5 open).", 0.82, 0.84, 0.90)
      GameTooltip:Show()
    end
  end)
  addTabBtn:SetScript("OnLeave", function(self)
    self:SetAlpha(1.0)
    if GameTooltip then GameTooltip:Hide() end
  end)
  self.addTabBtn = addTabBtn

  -- Active Step Card (168px tall)
  local card = CreateFrame("Frame", nil, body)
  card:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, -4)
  card:SetPoint("TOPRIGHT", tabBar, "BOTTOMRIGHT", 0, -4)
  card:SetHeight(168)
  MakeBackdrop(card, { 0.10, 0.105, 0.13, 0.94 }, Z_BORDER)
  self.card = card

  local actIcon = card:CreateTexture(nil, "ARTWORK")
  actIcon:SetSize(18, 18)
  actIcon:SetPoint("TOPLEFT", 8, -7)
  self.actIcon = actIcon

  self.stepTitle = MakeLabel(card, "", "GameFontNormal")
  self.stepTitle:SetPoint("LEFT", actIcon, "RIGHT", 6, 0)
  self.stepTitle:SetPoint("TOPRIGHT", -8, -8)
  self.stepTitle:SetJustifyH("LEFT")
  self.stepTitle:SetTextColor(0.96, 0.65, 0.14)

  local nextGuideBtn = MakeButton(card, "Next Guide ->", 88, 18, function()
    local g = NS.Engine:GetActiveGuide()
    local target = (g and g.nextGuideId and NS.guides[g.nextGuideId]) or NS.Engine:GetRecommendedGuide()
    if target then
      NS.Engine:SelectGuide(target.id)
    end
  end, true)
  nextGuideBtn:SetPoint("TOPRIGHT", -6, -6)
  nextGuideBtn:Hide()
  self.nextGuideBtn = nextGuideBtn

  local cardSf = CreateFrame("ScrollFrame", nil, card, "UIPanelScrollFrameTemplate")
  cardSf:SetPoint("TOPLEFT", 8, -28)
  cardSf:SetPoint("BOTTOMRIGHT", -22, 6)
  self.cardSf = cardSf
  local cardChild = CreateFrame("Frame", nil, cardSf)
  cardChild:SetSize(288, 1)
  cardSf:SetScrollChild(cardChild)
  self.cardChild = cardChild

  self.stepText = MakeLabel(cardChild, "", "GameFontNormalSmall")
  self.stepText:SetPoint("TOPLEFT", 2, 0)
  self.stepText:SetWidth(284)
  self.stepText:SetJustifyH("LEFT")
  self.stepText:SetWordWrap(true)
  self.stepText:SetTextColor(0.93, 0.94, 0.97)

  self.stepSub = MakeLabel(cardChild, "", "GameFontNormalSmall")
  self.stepSub:SetPoint("TOPLEFT", self.stepText, "BOTTOMLEFT", 0, -5)
  self.stepSub:SetWidth(284)
  self.stepSub:SetJustifyH("LEFT")
  self.stepSub:SetWordWrap(true)

  -- Slim Inline Action Bar (24px, 7 buttons directly under active step)
  local bar = CreateFrame("Frame", nil, body)
  bar:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -4)
  bar:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -4)
  bar:SetHeight(24)
  self.actionBar = bar

  local wpBtn = MakeButton(bar, "Pin", 36, 22, function() NS.Engine:ApplyWaypointForActive() end, false)
  wpBtn:SetPoint("LEFT", 0, 0)

  local tgtBtn = CreateFrame("Button", "ForeverGuideTargetBtn", bar, "SecureActionButtonTemplate")
  tgtBtn:SetSize(48, 22)
  tgtBtn:SetPoint("LEFT", wpBtn, "RIGHT", 3, 0)
  MakeBackdrop(tgtBtn, Z_ROW, Z_BORDER)
  local tgtTxt = tgtBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  tgtTxt:SetPoint("CENTER")
  tgtTxt:SetText("Target")
  tgtTxt:SetTextColor(0.92, 0.93, 0.96)
  tgtBtn:SetAttribute("type", "macro")
  tgtBtn:SetAttribute("macrotext", "")
  self.tgtBtn = tgtBtn

  local doneBtn = MakeButton(bar, "Done", 42, 22, function() NS.Engine:ToggleDone() end, true)
  doneBtn:SetPoint("LEFT", tgtBtn, "RIGHT", 3, 0)
  self.doneBtn = doneBtn

  local skipBtn = MakeButton(bar, "Skip", 36, 22, function() NS.Engine:ToggleSkip() end, false)
  skipBtn:SetPoint("LEFT", doneBtn, "RIGHT", 3, 0)

  local dungsBtn = MakeButton(bar, "Dungs", 48, 22, function() UI:ToggleDungeonFinder() end, true)
  dungsBtn:SetPoint("LEFT", skipBtn, "RIGHT", 5, 0)

  local matsBtn = MakeButton(bar, "Mats", 42, 22, function() UI:ToggleShoppingList() end, false)
  matsBtn:SetPoint("LEFT", dungsBtn, "RIGHT", 3, 0)

  local syncBtn = MakeButton(bar, "Sync", 42, 22, function()
    if NS.Engine and NS.Engine.SyncCompletedQuests then
      NS.Engine:SyncCompletedQuests(true)
    end
  end, false)
  syncBtn:SetPoint("LEFT", matsBtn, "RIGHT", 3, 0)

  -- Step Outline Scroll List (shown in Expanded Mode only)
  local listWrap = CreateFrame("Frame", nil, body)
  listWrap:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -4)
  listWrap:SetPoint("BOTTOMRIGHT", -5, 22)
  self.listWrap = listWrap

  local sf = CreateFrame("ScrollFrame", nil, listWrap, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 0, 0)
  sf:SetPoint("BOTTOMRIGHT", -20, 0)
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(296, 1)
  sf:SetScrollChild(content)
  self.listContent = content
  self.listRows = {}

  -- Sleek XP/hr & Session Strip (18px, clickable to open Gold Farm Tracker & Lockouts)
  local xpBar = CreateFrame("Button", nil, body)
  xpBar:SetPoint("BOTTOMLEFT", 5, 3)
  xpBar:SetScript("OnClick", function()
    if NS.GoldTracker and NS.GoldTracker.Toggle then NS.GoldTracker:Toggle() end
  end)
  xpBar:SetPoint("BOTTOMRIGHT", -5, 3)
  xpBar:SetHeight(17)
  MakeBackdrop(xpBar, { 0.06, 0.065, 0.08, 0.90 }, Z_BORDER)
  self.xpBar = xpBar
  self.xpLbl = MakeLabel(xpBar, "", "GameFontNormalSmall")
  self.xpLbl:SetPoint("CENTER")
  self.xpLbl:SetTextColor(0.75, 0.78, 0.85)

  self:ApplyAppearance()
end

-- ---------- Dungeon Entrance Finder & Live Fastest-Route Popup ----------
function UI:ToggleDungeonFinder()
  if not self.dungFrame then
    local df = CreateFrame("Frame", "ForeverGuideDungeonFrame", UIParent)
    df:SetSize(560, 436)
    df:SetPoint("CENTER")
    df:SetMovable(true)
    df:EnableMouse(true)
    df:RegisterForDrag("LeftButton")
    df:SetScript("OnDragStart", df.StartMoving)
    df:SetScript("OnDragStop", df.StopMovingOrSizing)
    df:SetFrameStrata("DIALOG")
    MakeBackdrop(df, { 0.06, 0.065, 0.08, 0.98 }, Z_ORANGE)
    df:Hide()

    local title = MakeLabel(df, "|cfff5a623Dungeon Entrances & Fastest Travel Routes|r", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)

    local close = MakeButton(df, "X", 24, 20, function() df:Hide() end, false)
    close:SetPoint("TOPRIGHT", -8, -8)

    local searchWrap = CreateFrame("Frame", nil, df)
    searchWrap:SetSize(228, 24)
    searchWrap:SetPoint("TOPLEFT", 10, -36)
    MakeBackdrop(searchWrap, Z_ROW, Z_BORDER)
    local eb = CreateFrame("EditBox", nil, searchWrap)
    eb:SetPoint("TOPLEFT", 6, -2)
    eb:SetPoint("BOTTOMRIGHT", -6, 2)
    eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged", function()
      UI._dungSearch = eb:GetText() or ""
      UI:RefreshDungeonFinder()
    end)
    local placeholder = MakeLabel(searchWrap, "|cff666c78Search dungeon or zone...|r", "GameFontNormalSmall")
    placeholder:SetPoint("LEFT", 6, 0)
    eb:HookScript("OnTextChanged", function(self)
      placeholder:SetShown((self:GetText() or "") == "")
    end)
    self.dungSearchBox = eb

    self._dungFilter = "All"
    self.dungFilterBtns = {}
    local filters = {
      { id = "All", label = "All", w = 52 },
      { id = "MyLevel", label = "My Level", w = 74 },
      { id = "Forever", label = "Forever", w = 70 },
      { id = "Raids", label = "Raids", w = 62 },
    }
    local fx = 246
    for _, fl in ipairs(filters) do
      local btn = MakeButton(df, fl.label, fl.w, 22, function()
        UI._dungFilter = fl.id
        UI:RefreshDungeonFinder()
      end, false)
      btn:SetPoint("TOPLEFT", fx, -37)
      self.dungFilterBtns[fl.id] = btn
      fx = fx + fl.w + 6
    end

    local listWrap = CreateFrame("Frame", nil, df)
    listWrap:SetPoint("TOPLEFT", 10, -68)
    listWrap:SetSize(228, 358)
    MakeBackdrop(listWrap, Z_PANEL, Z_BORDER)

    local sf = CreateFrame("ScrollFrame", nil, listWrap, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 4, -4)
    sf:SetPoint("BOTTOMRIGHT", -22, 4)
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(198, 1)
    sf:SetScrollChild(content)
    self.dungListContent = content
    self.dungRows = {}

    local right = CreateFrame("Frame", nil, df)
    right:SetPoint("TOPLEFT", listWrap, "TOPRIGHT", 10, 0)
    right:SetPoint("BOTTOMRIGHT", -10, 10)
    MakeBackdrop(right, Z_PANEL, Z_BORDER)

    local dTitle = MakeLabel(right, "", "GameFontNormal")
    dTitle:SetPoint("TOPLEFT", 10, -10)
    dTitle:SetPoint("TOPRIGHT", -10, -10)
    dTitle:SetJustifyH("LEFT")
    dTitle:SetTextColor(0.96, 0.65, 0.14)
    self.dungTitle = dTitle

    local dSub = MakeLabel(right, "", "GameFontNormalSmall")
    dSub:SetPoint("TOPLEFT", 10, -28)
    dSub:SetPoint("TOPRIGHT", -10, -28)
    dSub:SetJustifyH("LEFT")
    dSub:SetTextColor(0.72, 0.76, 0.84)
    self.dungSub = dSub

    local routeBox = CreateFrame("Frame", nil, right)
    routeBox:SetPoint("TOPLEFT", 8, -48)
    routeBox:SetPoint("TOPRIGHT", -8, -48)
    routeBox:SetHeight(148)
    MakeBackdrop(routeBox, { 0.06, 0.065, 0.08, 0.96 }, Z_ORANGE)

    local routeSf = CreateFrame("ScrollFrame", nil, routeBox, "UIPanelScrollFrameTemplate")
    routeSf:SetPoint("TOPLEFT", 6, -6)
    routeSf:SetPoint("BOTTOMRIGHT", -22, 6)
    local routeChild = CreateFrame("Frame", nil, routeSf)
    routeChild:SetSize(252, 1)
    routeSf:SetScrollChild(routeChild)

    local routeLbl = MakeLabel(routeChild, "", "GameFontNormalSmall")
    routeLbl:SetPoint("TOPLEFT", 2, -2)
    routeLbl:SetWidth(248)
    routeLbl:SetJustifyH("LEFT")
    routeLbl:SetWordWrap(true)
    routeLbl:SetTextColor(0.92, 0.93, 0.96)
    self.dungRouteLbl = routeLbl
    self.dungRouteChild = routeChild

    local pinRouteBtn = MakeButton(right, "Pin Route", 92, 24, function()
      local d = UI._selectedDungeon
      if not d or not NS.Travel or not NS.Arrow then return end
      local r = NS.Travel:ComputeRoute(d)
      local wp = r and r.firstWaypoint
      if wp then
        NS.Arrow:SetTarget(wp.mapID, wp.x, wp.y, wp.label or d.name)
        NS:Print("Route Leg 1 pinned: |cfff5a623" .. tostring(wp.label) .. "|r")
      end
    end, true)
    pinRouteBtn:SetPoint("TOPLEFT", routeBox, "BOTTOMLEFT", 0, -8)

    local pinEntBtn = MakeButton(right, "Pin Entrance", 96, 24, function()
      local d = UI._selectedDungeon
      if not d or not NS.Arrow then return end
      NS.Arrow:SetTarget(d.mapID, d.x, d.y, d.label or (d.name .. " Entrance"))
      NS:Print(string.format("Entrance pinned: |cfff5a623%s|r (%s %.1f, %.1f)", d.name, d.zone, d.x * 100, d.y * 100))
    end, true)
    pinEntBtn:SetPoint("LEFT", pinRouteBtn, "RIGHT", 6, 0)

    local loadBtn = MakeButton(right, "Load Guide", 90, 24, function()
      local d = UI._selectedDungeon
      if not d or not NS.OpenDungeonGuide then return end
      NS:OpenDungeonGuide(d.id)
      df:Hide()
      if UI.frame and not UI.frame:IsShown() then UI.frame:Show() end
    end, false)
    loadBtn:SetPoint("LEFT", pinEntBtn, "RIGHT", 6, 0)

    local infoBox = CreateFrame("Frame", nil, right)
    infoBox:SetPoint("TOPLEFT", pinRouteBtn, "BOTTOMLEFT", 0, -8)
    infoBox:SetPoint("BOTTOMRIGHT", -8, 8)
    MakeBackdrop(infoBox, Z_ROW, Z_BORDER)

    local infoSf = CreateFrame("ScrollFrame", nil, infoBox, "UIPanelScrollFrameTemplate")
    infoSf:SetPoint("TOPLEFT", 6, -6)
    infoSf:SetPoint("BOTTOMRIGHT", -22, 6)
    local infoChild = CreateFrame("Frame", nil, infoSf)
    infoChild:SetSize(252, 1)
    infoSf:SetScrollChild(infoChild)

    local infoLbl = MakeLabel(infoChild, "", "GameFontNormalSmall")
    infoLbl:SetPoint("TOPLEFT", 2, -2)
    infoLbl:SetWidth(248)
    infoLbl:SetJustifyH("LEFT")
    infoLbl:SetWordWrap(true)
    infoLbl:SetTextColor(0.90, 0.92, 0.95)
    self.dungInfoLbl = infoLbl
    self.dungInfoChild = infoChild

    self.dungFrame = df
  end

  if self.dungFrame:IsShown() then
    self.dungFrame:Hide()
  else
    self:RefreshDungeonFinder()
    self.dungFrame:Show()
  end
end

function UI:RefreshDungeonFinder()
  if not self.dungFrame or not self.dungListContent then return end
  local dungeons = NS.DUNGEONS or {}
  local playerLv = NS:GetPlayerLevel()
  local fac = NS:GetPlayerFaction()
  local isHorde = (fac ~= "Alliance")
  local q = (self._dungSearch or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  local flt = self._dungFilter or "All"

  for id, btn in pairs(self.dungFilterBtns or {}) do
    local act = (id == flt)
    MakeBackdrop(btn, act and Z_ORANGE_DIM or Z_ROW, act and Z_ORANGE or Z_BORDER)
    btn.text:SetTextColor(act and 0.96 or 0.85, act and 0.65 or 0.86, act and 0.14 or 0.90)
  end

  local matches = {}
  for _, d in ipairs(dungeons) do
    local okFlt = true
    if flt == "MyLevel" then
      if playerLv >= 60 then
        okFlt = (d.maxLevel >= 55)
      else
        okFlt = (playerLv >= (d.minLevel - 5) and playerLv <= (d.maxLevel + 5))
      end
    elseif flt == "Forever" then
      okFlt = (d.isForever == true)
    elseif flt == "Raids" then
      okFlt = (d.isRaid == true)
    end
    if okFlt and q ~= "" then
      local hay = (d.name .. " " .. d.zone):lower()
      okFlt = (hay:find(q, 1, true) ~= nil)
    end
    if okFlt then table.insert(matches, d) end
  end

  local selValid = false
  if self._selectedDungeon then
    for _, d in ipairs(matches) do
      if d.id == self._selectedDungeon.id then selValid = true; break end
    end
  end
  if not selValid then self._selectedDungeon = matches[1] end

  for _, r in ipairs(self.dungRows) do r:Hide() end
  for i, d in ipairs(matches) do
    local rf = self.dungRows[i]
    if not rf then
      rf = CreateFrame("Button", nil, self.dungListContent)
      rf:SetSize(196, 28)
      MakeBackdrop(rf, Z_ROW, Z_BORDER)
      rf._lv = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._lv:SetPoint("LEFT", 6, 0)
      rf._lv:SetWidth(38)
      rf._lv:SetJustifyH("LEFT")
      rf._name = MakeLabel(rf, "", "GameFontNormalSmall")
      rf._name:SetPoint("LEFT", 44, 0)
      rf._name:SetPoint("RIGHT", -6, 0)
      rf._name:SetJustifyH("LEFT")
      self.dungRows[i] = rf
    end
    rf:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
    local isSel = self._selectedDungeon and self._selectedDungeon.id == d.id
    MakeBackdrop(rf, isSel and Z_ORANGE_DIM or Z_ROW, isSel and Z_ORANGE or Z_BORDER)
    local lvTxt = d.isRaid and "60" or (d.minLevel .. "-" .. d.maxLevel)
    local lvCol = (playerLv >= (d.minLevel - 2) and playerLv <= (d.maxLevel + 2)) and "|cff38d972"
      or (playerLv < (d.minLevel - 2) and "|cfff5a623" or "|cff8f96a8")
    rf._lv:SetText(lvCol .. lvTxt .. "|r")
    local tag = d.isRaid and "|cffa335ee[R]|r " or (d.isForever and "|cff00e5ff[F]|r " or "")
    local shortName = d.name:gsub(" %(Raid%)", ""):gsub("Scarlet Monastery: ", "SM: ")
    rf._name:SetText(tag .. shortName)
    rf._name:SetTextColor(isSel and 0.96 or 0.92, isSel and 0.65 or 0.93, isSel and 0.14 or 0.96)
    rf:SetScript("OnClick", function()
      UI._selectedDungeon = d
      UI:RefreshDungeonFinder()
    end)
    rf:Show()
  end
  self.dungListContent:SetHeight(math.max(40, #matches * 30))

  local sel = self._selectedDungeon
  if not sel then
    self.dungTitle:SetText("No matching dungeons")
    self.dungSub:SetText("")
    self.dungRouteLbl:SetText("Try clearing your search or switching filter chips.")
    self.dungInfoLbl:SetText("")
    return
  end

  local lvStr = sel.isRaid and "Level 60 Raid" or ("Levels " .. sel.minLevel .. "-" .. sel.maxLevel)
  local fTag = sel.isForever and "  |cff00e5ff[WoW Forever]|r" or ""
  self.dungTitle:SetText(sel.name .. fTag)
  local contName = ""
  if NS.Travel and NS.Travel.ZONES and NS.Travel.ZONES[sel.mapID] then
    contName = " · " .. NS.Travel:GetContinentLabel(NS.Travel.ZONES[sel.mapID].cont)
  end
  self.dungSub:SetText(string.format("%s · %s (%.1f, %.1f)%s", lvStr, sel.zone, sel.x * 100, sel.y * 100, contName))

  local route = NS.Travel and NS.Travel:ComputeRoute(sel) or nil
  self.dungRouteLbl:SetText(route and NS.Travel:FormatRouteText(route) or "Travel helper unavailable.")
  self.dungRouteChild:SetHeight(math.max(120, (self.dungRouteLbl:GetStringHeight() or 100) + 12))

  local qText = isHorde and (sel.questsHorde or "—") or (sel.questsAlliance or "—")
  local info = table.concat({
    "|cfff5a623Pre-Quests & Keys (" .. fac .. "):|r\n" .. qText,
    "|cff5dade2Boss Route:|r\n" .. (sel.bosses or "—"),
    "|cff38d972Notable Drops / Notes:|r\n" .. (sel.drops or "—"),
  }, "\n\n")
  self.dungInfoLbl:SetText(info)
  self.dungInfoChild:SetHeight(math.max(100, (self.dungInfoLbl:GetStringHeight() or 100) + 12))
end

function UI:RefreshXPBar()
  if not self.xpBar or not self.xpLbl then return end
  if not (NS.db and NS.db.showXpBar ~= false) then
    self.xpBar:Hide()
    return
  end
  self.xpBar:Show()
  if NS.GoldTracker and NS.GoldTracker.GetSessionStats then
    local gst = NS.GoldTracker:GetSessionStats()
    if gst.active then
      local pTag = gst.paused and " (Paused)" or ""
      local lPill = NS.GoldTracker:FormatLockoutPill()
      self.xpLbl:SetText(string.format("|cff38d972GPH: %s/hr|r%s · %s · %s", NS:FormatMoneyPlain(gst.gph), pTag, gst.elapsedText, lPill))
      return
    end
  end
  if NS.Features and NS.Features.GetXPStats then
    local st = NS.Features:GetXPStats()
    local lCount = NS.GoldTracker and select(1, NS.GoldTracker:GetLockoutStatus()) or 0
    local lSuffix = (lCount > 0 and NS.GoldTracker) and (" · " .. NS.GoldTracker:FormatLockoutPill()) or " · |cff8f96a8[GPH]|r"
    if st.level < st.maxLevel then
      local xph = st.xpPerHour >= 1000 and string.format("%.1fk", st.xpPerHour / 1000) or tostring(st.xpPerHour)
      self.xpLbl:SetText(string.format("Lv %d · %d%% · %s XP/hr · Ding: %s%s", st.level, st.pct, xph, st.ttlText, lSuffix))
    else
      local sign = st.goldDelta >= 0 and "+" or ""
      self.xpLbl:SetText(string.format("Lv %d · Session: %s%s%s", st.level, sign, NS:FormatMoneyPlain(st.goldDelta), lSuffix))
    end
  end
end

function UI:Refresh()
  if not self.frame then return end
  self:ApplyAppearance()

  local isCompact = (NS.db.compactMode ~= false)
  if NS.db.collapsed then
    self.body:Hide()
    self.progBg:Hide()
    self.frame:SetHeight(28)
    return
  end
  self.body:Show()
  self.progBg:Show()
  if isCompact then
    self.listWrap:Hide()
    self.frame:SetHeight(276)
    if self.compBtn then self.compBtn.text:SetText("v") end
  else
    self.listWrap:Show()
    self.frame:SetHeight(486)
    if self.compBtn then self.compBtn.text:SetText("^") end
  end

  self:RefreshGuideTabs()

  local g = NS.Engine:GetActiveGuide()
  if not g or not g.steps or #g.steps == 0 then
    self.pickTitleTxt:SetText("No Guide Loaded")
    self.stepTitle:SetText("Click title to choose a guide")
    return
  end

  local doneCnt, totalCnt = NS.Engine:GetGuideProgress(g)
  local pct = totalCnt > 0 and (doneCnt / totalCnt) or 0
  local fullW = math.max(10, (self.progBg:GetWidth() or 328))
  self.progFill:SetWidth(math.max(1, fullW * pct))
  self.progFill:SetShown(pct > 0)
  if pct >= 1 then
    self.progFill:SetColorTexture(unpack(Z_GREEN))
  else
    self.progFill:SetColorTexture(unpack(Z_ORANGE))
  end

  local curIdx = math.max(1, math.min(totalCnt, NS.charDB.activeStep or 1))
  self.pickTitleTxt:SetText((g.title or "Guide"):sub(1, 28))
  self.stepCountLbl:SetText(string.format("%d/%d", curIdx, totalCnt))

  local ev = NS.Engine:EvaluateStep(g, curIdx)
  if ev then
    local st = ev.step
    self.actIcon:SetTexture(ActionIconForStep(st, ev))
    self.stepTitle:SetText(st.title or "")
    if self.cardSf then
      local titleH = self.stepTitle:GetStringHeight() or 14
      local topOff = math.max(28, math.min(44, math.ceil(titleH) + 13))
      self.cardSf:SetPoint("TOPLEFT", 8, -topOff)
    end

    local bodyText = st.text or ""
    if type(st.dynamicText) == "function" then
      local ok, dyn = pcall(st.dynamicText)
      if ok and type(dyn) == "string" and dyn ~= "" then
        bodyText = dyn
      end
    end
    if st.note and st.note ~= "" then
      bodyText = bodyText .. "\n|cff8f96a8" .. st.note .. "|r"
    end
    self.stepText:SetText(bodyText)

    local lines = {}
    if NS.Travel and NS.Travel.activeGuidance and type(NS.Travel.activeGuidance.guideSummary) == "string" and NS.Travel.activeGuidance.guideSummary ~= "" then
      table.insert(lines, "|cff5dade2[Route]|r " .. NS.Travel.activeGuidance.guideSummary)
    end
    if ev.profName and ev.targetSkill and ev.targetSkill > 0 then
      local pSkill = ev.profSkill or 0
      local pMax = (ev.profMax and ev.profMax > 0) and ev.profMax or 300
      if pSkill >= ev.targetSkill then
        table.insert(lines, string.format("|cff38d972Skill: %s %d/%d (Reached %d!)|r", ev.profName, pSkill, pMax, ev.targetSkill))
      else
        local unl = (pSkill == 0 and (ev.profMax or 0) == 0) and " (Unlearned)" or ""
        table.insert(lines, string.format("|cfff5a623Skill: %s %d/%d -> %d|r%s", ev.profName, pSkill, pMax, ev.targetSkill, unl))
      end
    end
    if ev.quests and #ev.quests > 0 then
      if ev.isHubMulti then
        local progLbl = (ev.action == "accept") and "accepted" or ((ev.action == "objective") and "ready" or "finished")
        table.insert(lines, string.format("|cfff5a623Goals (%d/%d %s):|r", ev.questsSatisfied or 0, ev.questsTotal or #ev.quests, progLbl))
      end
      for _, qr in ipairs(ev.quests) do
        local badge
        if qr.done then
          badge = "|cff38d972[Done]|r "
        elseif qr.ready then
          badge = "|cff7bed9f[Ready?]|r "
        elseif qr.active then
          badge = "|cff5dade2[Active]|r "
        elseif ev.action == "accept" then
          badge = "|cfff5a623[Accept!]|r "
        else
          badge = "|cfff5a623[Todo]|r "
        end
        table.insert(lines, badge .. tostring(qr.title or ("Quest #" .. tostring(qr.id))))
      end
    end
    if ev.objectives and #ev.objectives > 0 then
      for _, o in ipairs(ev.objectives) do
        local c = o.finished and "  |cff38d972[x]|r " or "  |cfff5a623[ ]|r "
        table.insert(lines, c .. tostring(o.text or ""))
      end
    end
    if ev.items and #ev.items > 0 then
      for _, it in ipairs(ev.items) do
        if it.learned then
          table.insert(lines, string.format("|cff38d972[x]|r %s |cff38d972(Learned!)|r", it.name))
        else
          local c = it.missing == 0 and "|cff38d972[x]|r " or "|cfff5a623[ ]|r "
          local priceStr = (it.buyable and it.missing > 0 and it.ahUnit > 0) and ("  (" .. NS:FormatMoneyPlain(it.missingCost) .. ")") or ""
          table.insert(lines, string.format("%s%s: %d/%d%s", c, it.name, it.owned, it.qty, priceStr))
        end
      end
    end
    self.stepSub:SetText(table.concat(lines, "\n"))
    if self.cardChild then
      local tH = self.stepText:GetStringHeight() or 20
      local sH = self.stepSub:GetStringHeight() or 0
      self.cardChild:SetHeight(math.max(90, tH + sH + 14))
    end

    if self.tgtBtn and not (InCombatLockdown and InCombatLockdown()) then
      local npc = st.npc or (st.waypoint and st.waypoint.npc) or ""
      self.tgtBtn:SetAttribute("macrotext", npc ~= "" and ("/target " .. npc) or "")
      self.tgtBtn:SetAlpha(npc ~= "" and 1.0 or 0.45)
    end
    self.doneBtn.text:SetText(ev.done and "Undo" or "Done")
    if NS.Features and NS.Features.UpdateActiveItemForStep then
      NS.Features:UpdateActiveItemForStep(ev)
    end
  end

  if self.nextGuideBtn then
    local lv = NS:GetPlayerLevel()
    local isOutleveled = (g.category == "Leveling (1-60)" and g.maxLevel and lv > g.maxLevel and g.nextGuideId)
    local isFinished = (doneCnt >= totalCnt and totalCnt > 0 and g.nextGuideId)
    self.nextGuideBtn:SetShown(isOutleveled or isFinished)
  end

  self:RefreshXPBar()

  -- Step Outline List (only populated when expanded)
  if not isCompact then
    for _, rf in ipairs(self.listRows) do rf:Hide() end
    for i = 1, totalCnt do
      local sEv = NS.Engine:EvaluateStep(g, i)
      local rf = self.listRows[i]
      if not rf then
        rf = CreateFrame("Button", nil, self.listContent)
        rf:SetSize(294, 22)
        MakeBackdrop(rf, Z_ROW, Z_BORDER)
        rf._txt = MakeLabel(rf, "", "GameFontNormalSmall")
        rf._txt:SetPoint("LEFT", 7, 0)
        rf._txt:SetWidth(280)
        rf._txt:SetJustifyH("LEFT")
        self.listRows[i] = rf
      end
      rf:SetPoint("TOPLEFT", 0, -(i - 1) * 24)
      local isCur = (i == curIdx)
      MakeBackdrop(rf, isCur and Z_ORANGE_DIM or Z_ROW, isCur and Z_ORANGE or Z_BORDER)
      local icon = sEv.done and "|cff38d972[v]|r " or (isCur and "|cfff5a623[>]|r " or (sEv.skipped and "|cff8f96a8[-]|r " or "|cff666c78[ ]|r "))
      local qSuffix = ""
      if sEv.isHubMulti and (sEv.questsTotal or 0) > 0 then
        local sat = sEv.questsSatisfied or 0
        local qCol = (sat >= sEv.questsTotal) and "|cff38d972" or ((sat > 0) and "|cfff5a623" or "|cff8f96a8")
        qSuffix = string.format(" %s(%d/%d)|r", qCol, sat, sEv.questsTotal)
      end
      rf._txt:SetText(icon .. (sEv.step.title or ("Step " .. i)) .. qSuffix)
      rf:SetScript("OnClick", function() NS.Engine:JumpToStep(i) end)
      rf:Show()
    end
    self.listContent:SetHeight(math.max(40, totalCnt * 24))
  end

  if self.shopFrame and self.shopFrame:IsShown() then
    self:RefreshShoppingList()
  end
end

local function ShortTabLabel(g)
  local t = (g and g.title) or "Guide"
  t = t:gsub("^%[.-%]%s*", "")
  t = t:gsub("^Zone:%s*", ""):gsub("^Dungeon:%s*", ""):gsub("^Tier 0%.5:%s*", ""):gsub("^Tier 1:%s*", ""):gsub("^Event:%s*", "")
  t = t:gsub("%s*%(.-%)%s*$", "")
  t = t:gsub("^%s+", ""):gsub("%s+$", "")
  if t == "" then t = (g and g.title) or "Guide" end
  if #t > 14 then t = t:sub(1, 13) .. "." end
  return t
end

function UI:RefreshGuideTabs()
  if not self.tabBar or not NS.Engine or not NS.Engine.GetOpenTabs then return end
  local tabs = NS.Engine:GetOpenTabs()
  local curId = NS.charDB and NS.charDB.activeGuideId
  local count = math.max(1, #tabs)
  local availW = math.max(120, (self.tabBar:GetWidth() or 320) - 24)
  local tabW = math.floor((availW - (count - 1) * 3) / count)

  for _, b in ipairs(self.guideTabBtns) do b:Hide() end

  for i, gid in ipairs(tabs) do
    local g = NS.guides[gid]
    if g then
      local btn = self.guideTabBtns[i]
      if not btn then
        btn = CreateFrame("Button", nil, self.tabBar)
        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        txt:SetPoint("LEFT", 4, 0)
        txt:SetPoint("RIGHT", -4, 0)
        txt:SetJustifyH("CENTER")
        txt:SetWordWrap(false)
        if txt.SetMaxLines then txt:SetMaxLines(1) end
        btn.text = txt
        self.guideTabBtns[i] = btn
      end
      btn:SetSize(tabW, 19)
      btn:ClearAllPoints()
      btn:SetPoint("LEFT", (i - 1) * (tabW + 3), 0)
      local isCur = (gid == curId)
      MakeBackdrop(btn, isCur and Z_ORANGE_DIM or Z_ROW, isCur and Z_ORANGE or Z_BORDER)
      btn.text:SetText(ShortTabLabel(g))
      btn.text:SetTextColor(isCur and 0.96 or 0.78, isCur and 0.65 or 0.80, isCur and 0.14 or 0.86)
      btn:SetScript("OnClick", function(_, mouseBtn)
        if mouseBtn == "RightButton" then
          NS.Engine:CloseGuideTab(gid)
        else
          NS.Engine:SelectGuide(gid)
        end
      end)
      btn:SetScript("OnEnter", function(self)
        self:SetAlpha(0.90)
        if GameTooltip then
          GameTooltip:SetOwner(self, "ANCHOR_TOP")
          GameTooltip:AddLine(g.title or gid, 1, 0.82, 0)
          local saved = (NS.charDB and NS.charDB.guideSteps and NS.charDB.guideSteps[gid]) or (isCur and NS.charDB.activeStep) or 1
          GameTooltip:AddLine(string.format("Step %d/%d", saved, g.steps and #g.steps or 1), 0.82, 0.84, 0.90)
          GameTooltip:AddLine("Left-click: Switch  ·  Right-click: Close tab", 0.58, 0.62, 0.70)
          GameTooltip:Show()
        end
      end)
      btn:SetScript("OnLeave", function(self)
        self:SetAlpha(1.0)
        if GameTooltip then GameTooltip:Hide() end
      end)
      btn:Show()
    end
  end
end

function UI:Toggle()
  if not self.frame then self:CreateFrame() end
  if self.frame:IsShown() then
    self:ClosePicker()
    self.frame:Hide()
  else
    self.frame:Show()
    self:Refresh()
  end
end

function NS:InitUI()
  UI:CreateFrame()
  NS.Engine:AutoAdvance(false)
  UI:Refresh()
end
