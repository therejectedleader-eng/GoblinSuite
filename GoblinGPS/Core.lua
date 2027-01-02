local ADDON_NAME, NS = ...
_G.ForeverGuide = NS

NS.version = "3.8.1"
NS.guides = {}
NS.guideOrder = {}
NS._recentlyAccepted = {}

-- WoW Forever 1.60.1 / Retail 12.1.5 safe API shims (do NOT mutate _G)
NS.GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
NS.GetItemCount = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
NS.IsEquippedItem = (C_Item and C_Item.IsEquippedItem) or _G.IsEquippedItem
NS.IsUsableItem = (C_Item and C_Item.IsUsableItem) or _G.IsUsableItem
NS.IsEquippableItem = (C_Item and C_Item.IsEquippableItem) or _G.IsEquippableItem
NS.EquipItemByName = (C_Item and C_Item.EquipItemByName) or _G.EquipItemByName
NS.GetDetailedItemLevelInfo = (C_Item and C_Item.GetDetailedItemLevelInfo) or _G.GetDetailedItemLevelInfo
NS.GetContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
NS.GetContainerItemInfo = (C_Container and C_Container.GetContainerItemInfo) or _G.GetContainerItemInfo
NS.UseContainerItem = (C_Container and C_Container.UseContainerItem) or _G.UseContainerItem
NS.PickupContainerItem = (C_Container and C_Container.PickupContainerItem) or _G.PickupContainerItem
local GetItemInfo = NS.GetItemInfo
local GetItemCount = NS.GetItemCount
local IsEquippedItem = NS.IsEquippedItem

local DEFAULTS = {
  point = "RIGHT",
  x = -24,
  y = 40,
  arrowPoint = "TOP",
  arrowX = 0,
  arrowY = -120,
  itemBtnPoint = "RIGHT",
  itemBtnX = -380,
  itemBtnY = 120,
  showArrow = true,
  autoQuest = true,
  autoGossip = true,
  autoSellJunk = true,
  autoRepair = true,
  gearAdvisor = true,
  showActiveItem = true,
  showXpBar = true,
  collapsed = false,
  compactMode = true,
  locked = false,
  opacity = 0.92,
  scale = 1.0,
  autoAdvanceArrival = true,
  smartArrowTravel = true,
  useBlizzPin = true,
  showAllClasses = false,
}

local CHAR_DEFAULTS = {
  activeGuideId = nil,
  activeStep = 1,
  openTabs = {},
  guideSteps = {},
  manualDone = {},
  skipped = {},
}

local function CopyDefaults(src, dst)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      CopyDefaults(v, dst[k])
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

function NS:Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[GoblinGPS]|r " .. tostring(msg))
end

function NS:InitDB()
  if type(ForeverGuideDB) ~= "table" then ForeverGuideDB = {} end
  if type(ForeverGuideCharDB) ~= "table" then ForeverGuideCharDB = {} end
  CopyDefaults(DEFAULTS, ForeverGuideDB)
  CopyDefaults(CHAR_DEFAULTS, ForeverGuideCharDB)
  self.db = ForeverGuideDB
  self.charDB = ForeverGuideCharDB
end

function NS:GetPlayerClass()
  if UnitClass then
    local ok, _, token = pcall(UnitClass, "player")
    if ok and type(token) == "string" and token ~= "" then
      return token
    end
  end
  return "PALADIN"
end

function NS:GetPlayerFaction()
  if UnitFactionGroup then
    local ok, fac = pcall(UnitFactionGroup, "player")
    if ok and fac == "Alliance" then return "Alliance" end
  end
  return "Horde"
end

function NS:GetPlayerRace()
  if UnitRace then
    local ok, _, raceFile = pcall(UnitRace, "player")
    if ok and type(raceFile) == "string" and raceFile ~= "" then
      return raceFile
    end
  end
  return "Scourge"
end

function NS:GetPlayerLevel()
  if UnitLevel then
    local ok, lv = pcall(UnitLevel, "player")
    if ok and type(lv) == "number" and lv > 0 then
      return lv
    end
  end
  return 1
end

function NS:GetProfessionSkill(profName)
  if type(profName) ~= "string" or profName == "" then return 0, 0 end
  local wanted = profName:lower()

  -- Path 1: WoW Forever 1.60.1 / Retail 12.1.5 GetProfessions + GetProfessionInfo
  if type(_G.GetProfessions) == "function" and type(_G.GetProfessionInfo) == "function" then
    local okP, p1, p2, p3, p4, p5, p6 = pcall(_G.GetProfessions)
    if okP then
      local slots = { p1, p2, p3, p4, p5, p6 }
      for k = 1, 6 do
        local idx = slots[k]
        if idx then
          local ok, name, _, skillLevel, maxSkillLevel = pcall(_G.GetProfessionInfo, idx)
          if ok and type(name) == "string" and not (type(_G.issecretvalue) == "function" and _G.issecretvalue(name)) then
            if name:lower() == wanted then
              return tonumber(skillLevel) or 0, tonumber(maxSkillLevel) or 0
            end
          end
        end
      end
      return 0, 0
    end
  end

  -- Path 2: Classic fallback GetNumSkillLines + GetSkillLineInfo
  if type(_G.GetNumSkillLines) == "function" and type(_G.GetSkillLineInfo) == "function" then
    local okC, count = pcall(_G.GetNumSkillLines)
    if okC and type(count) == "number" and count > 0 then
      for i = 1, count do
        local ok, name, isHeader, _, rank, _, _, maxRank = pcall(_G.GetSkillLineInfo, i)
        if ok and not isHeader and type(name) == "string" and name:lower() == wanted then
          return tonumber(rank) or 0, tonumber(maxRank) or 0
        end
      end
    end
  end

  return 0, 0
end

function NS:HasProfession(profName)
  local rank, maxRank = self:GetProfessionSkill(profName)
  return (rank > 0) or (maxRank > 0)
end

function NS:IsQuestCompleted(questID)
  local qid = tonumber(questID)
  if not qid or qid <= 0 then return false end
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
    local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, qid)
    if ok then return done == true end
  end
  if _G.IsQuestFlaggedCompleted then
    local ok, done = pcall(_G.IsQuestFlaggedCompleted, qid)
    if ok then return done == true end
  end
  return false
end

function NS:IsQuestActive(questID)
  local qid = tonumber(questID)
  if not qid or qid <= 0 then return false end
  if C_QuestLog and C_QuestLog.IsOnQuest then
    local ok, active = pcall(C_QuestLog.IsOnQuest, qid)
    if ok and active == true then return true end
  end
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
    local ok, idx = pcall(C_QuestLog.GetLogIndexForQuestID, qid)
    if ok and idx and idx > 0 then return true end
  end
  if _G.GetQuestLogIndexByID then
    local ok, idx = pcall(_G.GetQuestLogIndexByID, qid)
    if ok and idx and idx > 0 then return true end
  end
  if self._recentlyAccepted and self._recentlyAccepted[qid] then
    local ts = self._recentlyAccepted[qid]
    if not GetTime or (GetTime() - ts) < 5 then
      return true
    else
      self._recentlyAccepted[qid] = nil
    end
  end
  return false
end

function NS:GetQuestObjectives(questID)
  local qid = tonumber(questID)
  if not qid or qid <= 0 then return {} end
  if C_QuestLog and C_QuestLog.GetQuestObjectives then
    local ok, list = pcall(C_QuestLog.GetQuestObjectives, qid)
    if ok and type(list) == "table" then
      return list
    end
  end
  return {}
end

function NS:GetQuestTitle(questID)
  local qid = tonumber(questID)
  if not qid or qid <= 0 then return "Unknown Quest" end
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then
    local ok, title = pcall(C_QuestLog.GetTitleForQuestID, qid)
    if ok and type(title) == "string" and title ~= "" then
      return title
    end
  end
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetInfo then
    local ok, idx = pcall(C_QuestLog.GetLogIndexForQuestID, qid)
    if ok and idx and idx > 0 then
      local ok2, info = pcall(C_QuestLog.GetInfo, idx)
      if ok2 and type(info) == "table" and type(info.title) == "string" and info.title ~= "" then
        return info.title
      end
    end
  end
  if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
    pcall(C_QuestLog.RequestLoadQuestByID, qid)
  end
  return "Quest #" .. tostring(qid)
end

function NS:GetItemOwnedCount(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 then return 0 end
  local cnt = 0
  if GetItemCount then
    local ok, val = pcall(GetItemCount, id, true)
    if ok and type(val) == "number" then cnt = val end
  end
  if cnt == 0 and IsEquippedItem then
    local ok, eq = pcall(IsEquippedItem, id)
    if ok and eq then cnt = 1 end
  end
  return cnt
end

function NS:GetItemName(itemId, fallback)
  local id = tonumber(itemId)
  if id and id > 0 and GetItemInfo then
    local ok, name = pcall(GetItemInfo, id)
    if ok and type(name) == "string" and name ~= "" then
      return name
    end
  end
  if fallback and fallback ~= "" then return fallback end
  return id and ("Item " .. tostring(id)) or "Unknown"
end

-- Live GoblinPi AH Price Bridge (reads GoblinPi_PriceData if GoblinPi is installed)
function NS:GetActiveAHFaction()
  if _G.GoblinPiDB and GoblinPiDB.settings and GoblinPiDB.settings.activeFaction then
    local f = GoblinPiDB.settings.activeFaction
    if f == "Horde" or f == "Alliance" or f == "Neutral" then
      return f
    end
  end
  return self:GetPlayerFaction()
end

function NS:GetAHPrice(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 then return 0 end
  local pd = _G.GoblinPi_PriceData
  if not pd then return 0 end
  local fac = self:GetActiveAHFaction()
  local rec = nil
  if pd.factions and pd.factions[fac] and pd.factions[fac].items then
    rec = pd.factions[fac].items[id]
  end
  if not rec and pd.items then
    rec = pd.items[id]
  end
  if not rec then return 0 end
  if rec.mb and rec.mb > 0 then return rec.mb end
  if rec.sv and rec.sv > 0 then return rec.sv end
  if rec.rv and rec.rv > 0 then return rec.rv end
  return 0
end

function NS:HasGoblinPiPrices()
  local pd = _G.GoblinPi_PriceData
  return (pd ~= nil and (pd.factions ~= nil or pd.items ~= nil))
end

function NS:FormatMoney(copper)
  if copper == nil then return "-" end
  local v = math.floor(math.abs(copper) + 0.5)
  local neg = copper < 0 and "-" or ""
  local g = math.floor(v / 10000)
  local s = math.floor((v % 10000) / 100)
  local c = v % 100
  if g > 0 then
    return string.format("%s|cffffd100%dg|r |cffc7c7cf%02ds|r", neg, g, s)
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
    return string.format("%s%dg %02ds", neg, g, s)
  elseif s > 0 then
    return string.format("%s%ds %02dc", neg, s, c)
  end
  return string.format("%s%dc", neg, c)
end

function NS:RegisterGuide(guide)
  if type(guide) ~= "table" or not guide.id or guide.id == "" then return end
  if not self.guides[guide.id] then
    table.insert(self.guideOrder, guide.id)
  end
  self.guides[guide.id] = guide
end

function NS:BuildGuides()
  self.guides = {}
  self.guideOrder = {}
  local fac = self:GetPlayerFaction()
  local showAll = (self.db and self.db.showAllClasses == true)
  if self.RegisterHordeLevelingGuides and (fac == "Horde" or showAll) then
    self:RegisterHordeLevelingGuides()
  end
  if self.RegisterAllianceLevelingGuides and (fac == "Alliance" or showAll) then
    self:RegisterAllianceLevelingGuides()
  end
  if self.RegisterTier05Guides then self:RegisterTier05Guides() end
  if self.RegisterTier1Guides then self:RegisterTier1Guides() end
  if self.RegisterEndgameGuides then self:RegisterEndgameGuides() end
  if self.RegisterClassGuides then self:RegisterClassGuides() end
  if self.RegisterDungeonGuides then self:RegisterDungeonGuides() end
  if self.RegisterCraftingProfessionGuides then self:RegisterCraftingProfessionGuides() end
  if self.RegisterGatheringProfessionGuides then self:RegisterGatheringProfessionGuides() end
  if self.RegisterGoldFarmingGuides then self:RegisterGoldFarmingGuides() end
  if self.RegisterEventGuides then self:RegisterEventGuides() end
  if self.RegisterForeverCustomGuides then self:RegisterForeverCustomGuides() end
end

local function SafeInit(label, fn)
  local ok, err = pcall(fn)
  if not ok then
    NS:Print("|cffff5555Init error (" .. tostring(label) .. "): " .. tostring(err) .. "|r")
  end
end

local bootFrame = CreateFrame("Frame")
pcall(bootFrame.RegisterEvent, bootFrame, "ADDON_LOADED")
bootFrame:SetScript("OnEvent", function(_, _, loadedName)
  if loadedName == ADDON_NAME then
    SafeInit("InitDB", function() NS:InitDB() end)
    SafeInit("BuildGuides", function() NS:BuildGuides() end)
    SafeInit("InitArrow", function() if NS.InitArrow then NS:InitArrow() end end)
    SafeInit("InitTravel", function() if NS.InitTravel then NS:InitTravel() end end)
    SafeInit("InitEngine", function() if NS.InitEngine then NS:InitEngine() end end)
    SafeInit("InitFeatures", function() if NS.InitFeatures then NS:InitFeatures() end end)
    SafeInit("InitGoldTracker", function() if NS.GoldTracker and NS.GoldTracker.Init then NS.GoldTracker:Init() end end)
    SafeInit("InitTalents", function() if NS.InitTalents then NS:InitTalents() end end)
    SafeInit("InitUI", function() if NS.InitUI then NS:InitUI() end end)
    NS:Print(string.format("Loaded v%s — %d guides ready. Type /ggps (or /fg) to open.", NS.version, #NS.guideOrder))
  end
end)

SLASH_FOREVERGUIDE1 = "/ggps"
SLASH_FOREVERGUIDE2 = "/goblingps"
SLASH_FOREVERGUIDE3 = "/fg"
SLASH_FOREVERGUIDE4 = "/foreverguide"
SlashCmdList["FOREVERGUIDE"] = function(msg)
  local cmd = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if cmd == "arrow" then
    NS.db.showArrow = not NS.db.showArrow
    if NS.Arrow then
      if NS.db.showArrow then
        NS.Arrow:Refresh()
      else
        NS.Arrow:Clear()
      end
    end
    NS:Print("Waypoint arrow: " .. (NS.db.showArrow and "|cff2ecc71ON|r" or "|cffff5555OFF|r"))
  elseif cmd == "compact" then
    NS.db.compactMode = not NS.db.compactMode
    if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
    NS:Print("Mode: " .. (NS.db.compactMode and "|cffffa623Compact (1-step)|r" or "|cff5dade2Expanded|r"))
  elseif cmd == "lock" then
    NS.db.locked = not NS.db.locked
    if NS.UI and NS.UI.ApplyAppearance then NS.UI:ApplyAppearance() end
    NS:Print("Window lock: " .. (NS.db.locked and "|cff2ecc71LOCKED|r" or "|cffffa623UNLOCKED|r"))
  elseif cmd == "shop" or cmd == "mats" then
    if NS.UI then NS.UI:ToggleShoppingList() end
  elseif cmd == "sync" or cmd == "scan" then
    if NS.Engine and NS.Engine.SyncCompletedQuests then
      NS.Engine:SyncCompletedQuests(true)
    end
  elseif cmd == "dung" or cmd == "dungeons" or cmd == "route" or cmd == "entrances" then
    if NS.UI and NS.UI.ToggleDungeonFinder then NS.UI:ToggleDungeonFinder() end
  elseif cmd == "prof" or cmd == "profs" or cmd == "profession" or cmd == "professions" or cmd:match("^profs?%s+") then
    local query = cmd:match("^profs?%s+(.+)$")
    if query and query ~= "" then
      for _, gid in ipairs(NS.guideOrder or {}) do
        local g = NS.guides[gid]
        if g and g.category == "Professions (1-300)" and g.title:lower():find(query, 1, true) then
          if NS.Engine then NS.Engine:SelectGuide(g.id) end
          if NS.UI and NS.UI.frame and not NS.UI.frame:IsShown() then NS.UI.frame:Show() end
          if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
          NS:Print("Switched to profession guide: |cffffd100" .. g.title .. "|r")
          return
        end
      end
      NS:Print("No profession guide matched '" .. query .. "'. Opening Guide Picker...")
    end
    if NS.UI then
      if NS.UI.frame and not NS.UI.frame:IsShown() then NS.UI.frame:Show() end
      NS.UI:TogglePicker()
    end
  elseif cmd == "forever" or cmd == "custom" or cmd == "riverglades" or cmd == "hyjal" then
    if NS.UI then
      NS.UI._browserCat = "WoW Forever"
      if NS.UI.frame and not NS.UI.frame:IsShown() then NS.UI.frame:Show() end
      NS.UI:TogglePicker()
    end
  elseif cmd == "events" or cmd == "event" or cmd == "holiday" or cmd == "holidays" then
    if NS.UI then
      NS.UI._browserCat = "Holidays & Events"
      if NS.UI.frame and not NS.UI.frame:IsShown() then NS.UI.frame:Show() end
      NS.UI:TogglePicker()
    end
  elseif cmd == "gold" or cmd == "farming" then
    if NS.UI then
      NS.UI._browserCat = "Gold Farming"
      if NS.UI.frame and not NS.UI.frame:IsShown() then NS.UI.frame:Show() end
      NS.UI:TogglePicker()
    end
  elseif cmd == "farm" or cmd == "gph" or cmd == "tracker" or cmd == "lockouts" or cmd == "history" then
    if NS.GoldTracker and NS.GoldTracker.Toggle then NS.GoldTracker:Toggle() end
  elseif cmd == "talents" or cmd == "talent" or cmd == "spec" then
    if NS.Talents and NS.Talents.Toggle then NS.Talents:Toggle() end
  elseif cmd == "settings" or cmd == "opts" or cmd == "config" then
    if NS.UI and NS.UI.ToggleSettings then NS.UI:ToggleSettings() end
  elseif cmd == "xp" then
    if NS.Features and NS.Features.ResetXP then
      NS.Features:ResetXP()
      NS:Print("XP/hr session stats reset.")
    end
    if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
  elseif cmd == "rec" or cmd == "recommended" then
    if NS.Engine and NS.Engine.GetRecommendedGuide then
      local rec = NS.Engine:GetRecommendedGuide()
      if rec then
        NS.Engine:SelectGuide(rec.id)
        NS:Print("Switched to recommended guide: |cffffd100" .. rec.title .. "|r")
      end
    end
  elseif cmd == "next" then
    if NS.Engine then NS.Engine:NextStep() end
  elseif cmd == "prev" then
    if NS.Engine then NS.Engine:PrevStep() end
  elseif cmd == "reset" then
    NS.db.point, NS.db.x, NS.db.y = "RIGHT", -24, 40
    NS.db.arrowPoint, NS.db.arrowX, NS.db.arrowY = "TOP", 0, -120
    NS.db.itemBtnPoint, NS.db.itemBtnX, NS.db.itemBtnY = "RIGHT", -380, 120
    if NS.UI and NS.UI.frame then
      NS.UI.frame:ClearAllPoints()
      NS.UI.frame:SetPoint("RIGHT", UIParent, "RIGHT", -24, 40)
    end
    if NS.Arrow and NS.Arrow.frame then
      NS.Arrow.frame:ClearAllPoints()
      NS.Arrow.frame:SetPoint("TOP", UIParent, "TOP", 0, -120)
    end
    if NS.Features and NS.Features.itemBtn then
      NS.Features.itemBtn:ClearAllPoints()
      NS.Features.itemBtn:SetPoint("RIGHT", UIParent, "RIGHT", -380, 120)
    end
    NS:Print("Positions reset.")
  else
    if NS.UI then NS.UI:Toggle() end
  end
end
