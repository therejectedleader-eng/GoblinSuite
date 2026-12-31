local _, NS = ...

-- Zygor / RestedXP Quality-of-Life Features for WoW Forever 1.60.1:
-- 1. Active Quest Item / Hearthstone Floating Button (SecureActionButtonTemplate)
-- 2. Auto-Sell Grey Junk & Auto-Repair at Merchants (hold Shift to skip)
-- 3. Gear Upgrade Advisor Toast (bag ilvl vs equipped ilvl)
-- 4. Best Vendor Value Badge on Multi-Choice Quest Rewards (QUEST_COMPLETE)
-- 5. XP/hr, Time-to-Level (Ding ETA) & Session Gold Tracker

local Features = {}
NS.Features = Features

local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local IsUsableItem = NS.IsUsableItem or (C_Item and C_Item.IsUsableItem) or _G.IsUsableItem
local IsEquippableItem = NS.IsEquippableItem or (C_Item and C_Item.IsEquippableItem) or _G.IsEquippableItem
local EquipItemByName = NS.EquipItemByName or (C_Item and C_Item.EquipItemByName) or _G.EquipItemByName
local GetDetailedItemLevelInfo = NS.GetDetailedItemLevelInfo or (C_Item and C_Item.GetDetailedItemLevelInfo) or _G.GetDetailedItemLevelInfo
local GetContainerNumSlots = NS.GetContainerNumSlots or (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
local GetContainerItemInfo = NS.GetContainerItemInfo or (C_Container and C_Container.GetContainerItemInfo) or _G.GetContainerItemInfo
local UseContainerItem = NS.UseContainerItem or (C_Container and C_Container.UseContainerItem) or _G.UseContainerItem
local PickupContainerItem = NS.PickupContainerItem or (C_Container and C_Container.PickupContainerItem) or _G.PickupContainerItem

local BG_DARK = { 0.06, 0.07, 0.09, 0.95 }
local BG_ROW = { 0.13, 0.14, 0.18, 0.94 }
local BORDER = { 0.22, 0.24, 0.30, 1 }
local GOLD = { 0.96, 0.77, 0.26, 1 }

Features._dismissedUpgrades = {}
Features._pendingItem = nil
Features._travelHearthHint = false

function Features:SetTravelHearthHint(flag)
  local want = flag and true or false
  if want == self._travelHearthHint then return end
  self._travelHearthHint = want
  if NS.Engine and NS.Engine.GetActiveGuide then
    local g = NS.Engine:GetActiveGuide()
    local cur = NS.charDB and NS.charDB.activeStep or 1
    local ev = g and NS.Engine:EvaluateStep(g, cur) or nil
    self:UpdateActiveItemForStep(ev)
  end
end

local function MakeBackdrop(frame, bg, border)
  if not frame.SetBackdrop then Mixin(frame, BackdropTemplateMixin) end
  frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
  })
  frame:SetBackdropColor(unpack(bg or BG_DARK))
  frame:SetBackdropBorderColor(unpack(border or GOLD))
end

local function SlotListForEquipLoc(equipLoc)
  local map = {
    INVTYPE_HEAD = { 1 },
    INVTYPE_NECK = { 2 },
    INVTYPE_SHOULDER = { 3 },
    INVTYPE_CLOAK = { 15 },
    INVTYPE_CHEST = { 5 },
    INVTYPE_ROBE = { 5 },
    INVTYPE_WRIST = { 9 },
    INVTYPE_HAND = { 10 },
    INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 },
    INVTYPE_FEET = { 8 },
    INVTYPE_FINGER = { 11, 12 },
    INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_WEAPON = { 16 },
    INVTYPE_2HWEAPON = { 16 },
    INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPONOFFHAND = { 17 },
    INVTYPE_SHIELD = { 17 },
    INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 },
    INVTYPE_RANGEDRIGHT = { 18 },
    INVTYPE_THROWN = { 18 },
    INVTYPE_RELIC = { 18 },
  }
  return map[equipLoc]
end

local function GetItemIlvl(link)
  if not link then return 0 end
  if GetDetailedItemLevelInfo then
    local ok, ilvl = pcall(GetDetailedItemLevelInfo, link)
    if ok and type(ilvl) == "number" and ilvl > 0 then return ilvl end
  end
  if GetItemInfo then
    local ok, _, _, _, ilvl = pcall(GetItemInfo, link)
    if ok and type(ilvl) == "number" and ilvl > 0 then return ilvl end
  end
  return 0
end

local function GetBagItem(bag, slot)
  if GetContainerItemInfo then
    local ok, a, b, _, d, _, _, g = pcall(GetContainerItemInfo, bag, slot)
    if not ok then return nil end
    if type(a) == "table" then
      return a.itemID, a.hyperlink, a.quality or 1, a.isBound == true
    else
      local id = g and NS.GetItemIDFromLink and NS:GetItemIDFromLink(g) or (type(g) == "string" and tonumber(g:match("item:(%d+)")))
      return id, g, d or 1, false
    end
  end
  return nil
end

-- ---------- 1. Active Quest Item Floating Button ----------
function Features:CreateItemButton()
  if self.itemBtn then return end
  local cfg = NS.db or {}
  local btn = CreateFrame("Button", "ForeverGuideItemBtn", UIParent, "SecureActionButtonTemplate")
  btn:SetSize(44, 44)
  btn:SetPoint(cfg.itemBtnPoint or "RIGHT", UIParent, cfg.itemBtnPoint or "RIGHT", cfg.itemBtnX or -380, cfg.itemBtnY or 120)
  btn:SetMovable(true)
  btn:EnableMouse(true)
  btn:RegisterForDrag("LeftButton")
  btn:SetScript("OnDragStart", btn.StartMoving)
  btn:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, _, x, y = self:GetPoint()
    if NS.db then
      NS.db.itemBtnPoint = p
      NS.db.itemBtnX = x
      NS.db.itemBtnY = y
    end
  end)
  btn:SetFrameStrata("MEDIUM")
  MakeBackdrop(btn, BG_DARK, GOLD)

  local icon = btn:CreateTexture(nil, "ARTWORK")
  icon:SetPoint("TOPLEFT", 3, -3)
  icon:SetPoint("BOTTOMRIGHT", -3, 3)
  btn._icon = icon

  local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  lbl:SetPoint("TOP", btn, "BOTTOM", 0, -2)
  lbl:SetTextColor(0.96, 0.77, 0.26)
  btn._lbl = lbl

  btn:SetScript("OnEnter", function(self)
    if self._itemId and GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      if GameTooltip.SetItemByID then
        pcall(GameTooltip.SetItemByID, GameTooltip, self._itemId)
      else
        GameTooltip:AddLine(self._itemName or ("Item " .. self._itemId), 1, 0.82, 0.16)
      end
      GameTooltip:AddLine("Click to use · Drag to move", 0.72, 0.75, 0.82)
      GameTooltip:Show()
    end
  end)
  btn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  btn:Hide()
  self.itemBtn = btn
end

function Features:UpdateActiveItemForStep(ev)
  if not self.itemBtn then self:CreateItemButton() end
  local btn = self.itemBtn
  if not (NS.db and NS.db.showActiveItem ~= false) then
    if not (InCombatLockdown and InCombatLockdown()) then btn:Hide() end
    return
  end

  local itemId = nil
  local st = ev and ev.step
  if st and st.useItem and st.useItem > 0 and NS:GetItemOwnedCount(st.useItem) > 0 then
    itemId = st.useItem
  elseif ev and ev.items then
    for _, it in ipairs(ev.items) do
      if it.id and it.id > 0 and it.owned > 0 and IsUsableItem then
        local ok, usable = pcall(IsUsableItem, it.id)
        if ok and usable then
          itemId = it.id
          break
        end
      end
    end
  end

  if not itemId and self._travelHearthHint and NS:GetItemOwnedCount(6948) > 0 then
    itemId = 6948
  end

  if InCombatLockdown and InCombatLockdown() then
    self._pendingItem = itemId
    return
  end
  self._pendingItem = nil

  if not itemId then
    btn:SetAttribute("type", nil)
    btn:SetAttribute("item", nil)
    btn._itemId = nil
    btn:Hide()
    return
  end

  local name, _, _, _, _, _, _, _, _, tex = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
  if GetItemInfo then
    local ok, n, _, _, _, _, _, _, _, _, tx = pcall(GetItemInfo, itemId)
    if ok then name, tex = n, tx end
  end
  btn._itemId = itemId
  btn._itemName = name or ("Item " .. tostring(itemId))
  btn._icon:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
  btn._lbl:SetText(btn._itemName:sub(1, 14))
  btn:SetAttribute("type", "item")
  btn:SetAttribute("item", "item:" .. tostring(itemId))
  btn:Show()
end

-- ---------- 2. Auto-Sell Grey Junk & Auto-Repair ----------
function Features:OnMerchantShow()
  if IsShiftKeyDown and IsShiftKeyDown() then return end

  if NS.db and NS.db.autoSellJunk ~= false and GetContainerNumSlots and UseContainerItem then
    local soldCount, soldCopper = 0, 0
    for bag = 0, 4 do
      local slots = GetContainerNumSlots(bag) or 0
      for slot = 1, slots do
        local itemId, link, quality = GetBagItem(bag, slot)
        if link and quality == 0 then
          local sellPrice = 0
          if GetItemInfo then
            local ok, v = pcall(function() return select(11, GetItemInfo(link)) end)
            if ok and type(v) == "number" then sellPrice = v end
          end
          if sellPrice > 0 then
            pcall(UseContainerItem, bag, slot)
            soldCount = soldCount + 1
            soldCopper = soldCopper + sellPrice
          end
        end
      end
    end
    if soldCount > 0 then
      NS:Print(string.format("Sold %d grey item(s) for %s.", soldCount, NS:FormatMoney(soldCopper)))
    end
  end

  if NS.db and NS.db.autoRepair ~= false and CanMerchantRepair and CanMerchantRepair() and GetRepairAllCost and RepairAllItems then
    local ok, cost, canRepair = pcall(GetRepairAllCost)
    if ok and canRepair and cost and cost > 0 and GetMoney() >= cost then
      pcall(RepairAllItems)
      NS:Print("Repaired gear for " .. NS:FormatMoney(cost) .. ".")
    end
  end
end

-- ---------- 3. Gear Upgrade Advisor Toast ----------
function Features:CreateUpgradeToast()
  if self.upgradeFrame then return end
  local f = CreateFrame("Frame", "ForeverGuideUpgradeToast", UIParent)
  f:SetSize(256, 78)
  f:SetPoint("TOP", UIParent, "TOP", 0, -230)
  f:SetFrameStrata("DIALOG")
  MakeBackdrop(f, BG_DARK, GOLD)
  f:Hide()

  local hdr = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hdr:SetPoint("TOPLEFT", 10, -7)
  hdr:SetText("|cff2ecc71Gear Upgrade|r")
  f._hdr = hdr

  local icon = f:CreateTexture(nil, "ARTWORK")
  icon:SetSize(32, 32)
  icon:SetPoint("TOPLEFT", 10, -24)
  f._icon = icon

  local nameLbl = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  nameLbl:SetPoint("LEFT", icon, "RIGHT", 8, 6)
  nameLbl:SetWidth(196)
  nameLbl:SetJustifyH("LEFT")
  f._name = nameLbl

  local eqBtn = CreateFrame("Button", nil, f)
  eqBtn:SetSize(64, 20)
  eqBtn:SetPoint("BOTTOMLEFT", 50, 8)
  MakeBackdrop(eqBtn, GOLD, GOLD)
  local eqTxt = eqBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  eqTxt:SetPoint("CENTER")
  eqTxt:SetText("Equip")
  eqTxt:SetTextColor(0.08, 0.08, 0.08)
  f._eqBtn = eqBtn

  local igBtn = CreateFrame("Button", nil, f)
  igBtn:SetSize(64, 20)
  igBtn:SetPoint("LEFT", eqBtn, "RIGHT", 8, 0)
  MakeBackdrop(igBtn, BG_ROW, BORDER)
  local igTxt = igBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  igTxt:SetPoint("CENTER")
  igTxt:SetText("Ignore")
  igTxt:SetTextColor(0.88, 0.89, 0.93)
  f._igBtn = igBtn

  self.upgradeFrame = f
end

-- Classic / WoW Forever class armor & weapon proficiency tables
-- Armor subclassIDs (classID == 4): 0=Misc, 1=Cloth, 2=Leather, 3=Mail, 4=Plate, 6=Shield, 7=Libram, 8=Idol, 9=Totem
local ARMOR_SUBTYPE_TO_ID = {
  ["Miscellaneous"] = 0,
  ["Cloth"] = 1,
  ["Leather"] = 2,
  ["Mail"] = 3,
  ["Plate"] = 4,
  ["Shields"] = 6,
  ["Shield"] = 6,
  ["Librams"] = 7,
  ["Idols"] = 8,
  ["Totems"] = 9,
}

local SHIELD_CLASSES = { WARRIOR = true, PALADIN = true, SHAMAN = true }
local DUAL_WIELD_CLASSES = { ROGUE = true, WARRIOR = true, HUNTER = true, SHAMAN = true }
local RELIC_CLASS_BY_SUBCLASS = { [7] = "PALADIN", [8] = "DRUID", [9] = "SHAMAN" }

-- Weapon subclassIDs (classID == 2):
-- 0=1H Axe, 1=2H Axe, 2=Bow, 3=Gun, 4=1H Mace, 5=2H Mace, 6=Polearm, 7=1H Sword, 8=2H Sword,
-- 10=Staff, 13=Fist, 15=Dagger, 16=Thrown, 18=Crossbow, 19=Wand (20=Fishing Pole excluded)
local CLASS_WEAPONS = {
  MAGE    = { [7]=true, [10]=true, [15]=true, [19]=true },
  PRIEST  = { [4]=true, [10]=true, [15]=true, [19]=true },
  WARLOCK = { [7]=true, [10]=true, [15]=true, [19]=true },
  ROGUE   = { [2]=true, [3]=true, [4]=true, [7]=true, [13]=true, [15]=true, [16]=true, [18]=true },
  DRUID   = { [4]=true, [5]=true, [10]=true, [13]=true, [15]=true },
  HUNTER  = { [0]=true, [1]=true, [2]=true, [3]=true, [6]=true, [7]=true, [8]=true, [10]=true, [13]=true, [15]=true, [16]=true, [18]=true },
  SHAMAN  = { [0]=true, [1]=true, [4]=true, [5]=true, [10]=true, [13]=true, [15]=true },
  PALADIN = { [0]=true, [1]=true, [4]=true, [5]=true, [6]=true, [7]=true, [8]=true },
  WARRIOR = { [0]=true, [1]=true, [2]=true, [3]=true, [4]=true, [5]=true, [6]=true, [7]=true, [8]=true, [10]=true, [13]=true, [15]=true, [16]=true, [18]=true },
}

local function MaxArmorSubclassForClass(classToken, level)
  level = level or 1
  if classToken == "MAGE" or classToken == "PRIEST" or classToken == "WARLOCK" then
    return 1 -- Cloth only
  elseif classToken == "ROGUE" or classToken == "DRUID" then
    return 2 -- Leather max
  elseif classToken == "HUNTER" or classToken == "SHAMAN" then
    return (level >= 40) and 3 or 2 -- Leather 1-39, Mail 40+
  elseif classToken == "WARRIOR" or classToken == "PALADIN" then
    return (level >= 40) and 4 or 3 -- Mail 1-39, Plate 40+
  end
  return 1
end

function Features:CanPlayerEquipGear(classToken, playerLevel, classID, subclassID, itemSubType, equipLoc)
  if not equipLoc or equipLoc == "" then return false end
  if equipLoc == "INVTYPE_BODY" or equipLoc == "INVTYPE_TABARD" or equipLoc == "INVTYPE_BAG" or equipLoc == "INVTYPE_AMMO" then
    return false
  end

  if classID == 4 then
    -- Cloaks are always Cloth subclass (1) and wearable by every class
    if equipLoc == "INVTYPE_CLOAK" then return true end
    local sub = subclassID
    if type(sub) ~= "number" and type(itemSubType) == "string" then
      sub = ARMOR_SUBTYPE_TO_ID[itemSubType]
    end
    if sub == 0 then
      -- Rings, necks, trinkets, off-hand frills
      return true
    elseif sub == 6 or equipLoc == "INVTYPE_SHIELD" then
      return SHIELD_CLASSES[classToken] == true
    elseif RELIC_CLASS_BY_SUBCLASS[sub] then
      return RELIC_CLASS_BY_SUBCLASS[sub] == classToken
    elseif sub and sub >= 1 and sub <= 4 then
      return sub <= MaxArmorSubclassForClass(classToken, playerLevel)
    end
    return false
  elseif classID == 2 then
    if equipLoc == "INVTYPE_WEAPONOFFHAND" and not DUAL_WIELD_CLASSES[classToken] then
      return false
    end
    local allowed = CLASS_WEAPONS[classToken]
    if not allowed then return false end
    if type(subclassID) == "number" then
      return allowed[subclassID] == true
    end
    return false
  end
  return false
end

local function FindBagSlotByItemId(targetId, preferredBag, preferredSlot)
  if not GetContainerNumSlots or not targetId then return nil, nil end
  if preferredBag and preferredSlot then
    local id = GetBagItem(preferredBag, preferredSlot)
    if id == targetId then return preferredBag, preferredSlot end
  end
  for bag = 0, 4 do
    local slots = GetContainerNumSlots(bag) or 0
    for slot = 1, slots do
      local id = GetBagItem(bag, slot)
      if id == targetId then return bag, slot end
    end
  end
  return nil, nil
end

function Features:EquipUpgradeItem(info)
  if not info then return false end
  if InCombatLockdown and InCombatLockdown() then
    NS:Print("Cannot equip gear while in combat.")
    return false
  end

  local equipFn = NS.EquipItemByName or (C_Item and C_Item.EquipItemByName) or _G.EquipItemByName
  if equipFn then
    local ok = pcall(equipFn, info.link or info.id, info.targetSlot)
    if ok then return true end
  end

  local pickupFn = NS.PickupContainerItem or (C_Container and C_Container.PickupContainerItem) or _G.PickupContainerItem
  local bag, slot = FindBagSlotByItemId(info.id, info.bag, info.slot)
  if pickupFn and bag and slot then
    local ok = pcall(pickupFn, bag, slot)
    if ok then
      if info.targetSlot and _G.EquipCursorItem then
        pcall(_G.EquipCursorItem, info.targetSlot)
        return true
      elseif _G.AutoEquipCursorItem then
        pcall(_G.AutoEquipCursorItem)
        return true
      end
    end
  end

  return false
end

function Features:ScanGearUpgrades()
  if not (NS.db and NS.db.gearAdvisor ~= false) then return end
  if not GetContainerNumSlots or not GetItemInfo then return end
  if InCombatLockdown and InCombatLockdown() then return end

  local pLevel = NS:GetPlayerLevel()
  local pClass = NS:GetPlayerClass()
  local usableFn = NS.IsUsableItem or (C_Item and C_Item.IsUsableItem) or _G.IsUsableItem or IsUsableItem
  local equippableFn = NS.IsEquippableItem or (C_Item and C_Item.IsEquippableItem) or _G.IsEquippableItem or IsEquippableItem
  local bestGain, bestInfo = 1, nil -- Require at least +2 ilvl

  for bag = 0, 4 do
    local slots = GetContainerNumSlots(bag) or 0
    for slot = 1, slots do
      local itemId, link = GetBagItem(bag, slot)
      if itemId and link and not self._dismissedUpgrades[itemId] then
        local ok, name, _, quality, _, reqLevel, _, itemSubType, _, equipLoc, tex, _, classID, subclassID = pcall(GetItemInfo, link)
        if ok and name and (classID == 2 or classID == 4) and equipLoc and equipLoc ~= "" and (reqLevel or 0) <= pLevel then
          local canWear = self:CanPlayerEquipGear(pClass, pLevel, classID, subclassID, itemSubType, equipLoc)
          if canWear and equippableFn then
            local eok, eq = pcall(equippableFn, link)
            if eok and eq == false then canWear = false end
          end
          if canWear and usableFn then
            local uok, u = pcall(usableFn, link)
            if uok and u == false then canWear = false end
          end
          local invSlots = canWear and SlotListForEquipLoc(equipLoc) or nil
          if canWear and invSlots then
            local bagIlvl = GetItemIlvl(link)
            local eqIlvl, targetSlot = 9999, invSlots[1]
            for _, invSlot in ipairs(invSlots) do
              local eqLink = GetInventoryItemLink and GetInventoryItemLink("player", invSlot)
              local sIlvl = eqLink and GetItemIlvl(eqLink) or 0
              if sIlvl < eqIlvl then
                eqIlvl = sIlvl
                targetSlot = invSlot
              end
            end
            if eqIlvl < 9999 and bagIlvl > eqIlvl then
              local gain = bagIlvl - eqIlvl
              if gain > bestGain then
                bestGain = gain
                bestInfo = {
                  id = itemId,
                  link = link,
                  name = name,
                  tex = tex,
                  gain = gain,
                  bagIlvl = bagIlvl,
                  quality = quality or 1,
                  bag = bag,
                  slot = slot,
                  targetSlot = targetSlot,
                }
              end
            end
          end
        end
      end
    end
  end

  if not self.upgradeFrame then self:CreateUpgradeToast() end
  if not bestInfo then
    self.upgradeFrame:Hide()
    return
  end

  local f = self.upgradeFrame
  f._hdr:SetText(string.format("|cff2ecc71Gear Upgrade (+%d ilvl -> %d)|r", bestInfo.gain, bestInfo.bagIlvl))
  f._icon:SetTexture(bestInfo.tex)
  f._name:SetText(bestInfo.link or bestInfo.name)
  f:EnableMouse(true)
  f:SetScript("OnEnter", function(self)
    if GameTooltip and bestInfo.link then
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      if GameTooltip.SetHyperlink then
        pcall(GameTooltip.SetHyperlink, GameTooltip, bestInfo.link)
      end
      GameTooltip:Show()
    end
  end)
  f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  f._eqBtn:SetScript("OnClick", function()
    if InCombatLockdown and InCombatLockdown() then
      NS:Print("Cannot equip gear while in combat.")
      return
    end
    Features:EquipUpgradeItem(bestInfo)
    Features._dismissedUpgrades[bestInfo.id] = true
    f:Hide()
    if C_Timer and C_Timer.After then
      C_Timer.After(0.4, function() Features:ScanGearUpgrades() end)
    end
  end)
  f._igBtn:SetScript("OnClick", function()
    Features._dismissedUpgrades[bestInfo.id] = true
    f:Hide()
  end)
  f:Show()
end

-- ---------- 4. Best Vendor Value Badge on Quest Rewards ----------
function Features:HighlightBestQuestReward()
  if not GetNumQuestChoices or not GetQuestItemLink or not GetItemInfo then return end
  local n = GetNumQuestChoices() or 0
  if n <= 1 then return end

  local bestIdx, bestVal = nil, 0
  for i = 1, n do
    local link = GetQuestItemLink("choice", i)
    if link then
      local ok, val = pcall(function() return select(11, GetItemInfo(link)) end)
      if ok and type(val) == "number" and val > bestVal then
        bestVal = val
        bestIdx = i
      end
    end
  end

  if self.bestRewardLbl then self.bestRewardLbl:Hide() end
  if bestIdx and bestVal > 0 then
    local btn = _G["QuestInfoRewardsFrameQuestInfoItem" .. bestIdx]
    if btn then
      if not self.bestRewardLbl then
        local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetTextColor(0.96, 0.77, 0.26)
        self.bestRewardLbl = lbl
      end
      self.bestRewardLbl:SetParent(btn)
      self.bestRewardLbl:ClearAllPoints()
      self.bestRewardLbl:SetPoint("BOTTOM", btn, "TOP", 0, 2)
      self.bestRewardLbl:SetText("Best: " .. NS:FormatMoneyPlain(bestVal))
      self.bestRewardLbl:Show()
    end
  end
end

-- ---------- 5. XP/hr, Ding ETA & Session Gold Tracker ----------
function Features:ResetXP()
  self.xp = {
    startTime = time(),
    startXP = (UnitXP and UnitXP("player")) or 0,
    lastXP = (UnitXP and UnitXP("player")) or 0,
    lastLevel = NS:GetPlayerLevel(),
    gainedXP = 0,
    startMoney = (GetMoney and GetMoney()) or 0,
  }
end

function Features:_OnXPUpdate()
  if not self.xp then self:ResetXP() end
  local curXP = (UnitXP and UnitXP("player")) or 0
  local curLv = NS:GetPlayerLevel()
  if curLv > (self.xp.lastLevel or curLv) then
    local prevMax = (UnitXPMax and UnitXPMax("player")) or 0
    self.xp.gainedXP = (self.xp.gainedXP or 0) + math.max(0, curXP)
    self.xp.lastLevel = curLv
    self.xp.lastXP = curXP
    if prevMax > 0 then
      -- keep estimate realistic without double counting
    end
  else
    local delta = curXP - (self.xp.lastXP or curXP)
    if delta > 0 then
      self.xp.gainedXP = (self.xp.gainedXP or 0) + delta
    end
    self.xp.lastXP = curXP
  end
end

function Features:GetXPStats()
  if not self.xp then self:ResetXP() end
  local lv = NS:GetPlayerLevel()
  local maxLv = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
  local curXP = (UnitXP and UnitXP("player")) or 0
  local maxXP = (UnitXPMax and UnitXPMax("player")) or 1
  local pct = math.floor((curXP / math.max(1, maxXP)) * 100)
  local elapsed = math.max(10, time() - (self.xp.startTime or time()))
  local xpPerHour = math.floor(((self.xp.gainedXP or 0) / elapsed) * 3600)
  local goldDelta = ((GetMoney and GetMoney()) or 0) - (self.xp.startMoney or 0)

  local ttlText = "—"
  if xpPerHour > 0 and lv < maxLv then
    local rem = math.max(0, maxXP - curXP)
    local mins = math.floor((rem / xpPerHour) * 60 + 0.5)
    if mins >= 60 then
      ttlText = string.format("%dh %dm", math.floor(mins / 60), mins % 60)
    else
      ttlText = string.format("%dm", math.max(1, mins))
    end
  end

  return {
    level = lv,
    maxLevel = maxLv,
    pct = pct,
    xpPerHour = xpPerHour,
    ttlText = ttlText,
    goldDelta = goldDelta,
  }
end

function NS:InitFeatures()
  Features:ResetXP()
  Features:CreateItemButton()
  Features:CreateUpgradeToast()

  local f = CreateFrame("Frame")
  for _, ev in ipairs({
    "MERCHANT_SHOW",
    "BAG_UPDATE_DELAYED",
    "QUEST_COMPLETE",
    "PLAYER_XP_UPDATE",
    "PLAYER_LEVEL_UP",
    "PLAYER_MONEY",
    "PLAYER_REGEN_ENABLED",
  }) do
    pcall(f.RegisterEvent, f, ev)
  end

  local scanPending = false
  f:SetScript("OnEvent", function(_, event)
    if event == "MERCHANT_SHOW" then
      Features:OnMerchantShow()
    elseif event == "QUEST_COMPLETE" then
      if C_Timer and C_Timer.After then
        C_Timer.After(0.1, function() Features:HighlightBestQuestReward() end)
      else
        Features:HighlightBestQuestReward()
      end
    elseif event == "PLAYER_XP_UPDATE" or event == "PLAYER_LEVEL_UP" or event == "PLAYER_MONEY" then
      Features:_OnXPUpdate()
      if NS.UI and NS.UI.RefreshXPBar then NS.UI:RefreshXPBar() end
    elseif event == "PLAYER_REGEN_ENABLED" then
      if Features._pendingItem ~= nil and NS.UI and NS.UI.Refresh then
        NS.UI:Refresh()
      end
    elseif event == "BAG_UPDATE_DELAYED" then
      if not scanPending and C_Timer and C_Timer.After then
        scanPending = true
        C_Timer.After(0.5, function()
          scanPending = false
          Features:ScanGearUpgrades()
        end)
      end
    end
  end)
end
