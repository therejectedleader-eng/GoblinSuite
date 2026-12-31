local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

local DEFAULT_GROUPS = {
  Raid_Consumes = {
    13452, 9206, 13454, 9264, 21546, 13445, 20007, 13444, 13446,
    13457, 13459, 13458, 5634, 3387, 13510, 13512, 13511, 20749,
    20750, 20748, 12404, 18262,
  },
  Endgame_Mats = {
    13468, 13463, 13465, 13466, 13467, 13464, 8846, 8838, 8845,
    12363, 12360, 12359, 7080, 7078, 7082, 7076, 12811, 14344,
    16203, 16204, 14047, 12810, 15407, 14342,
  },
  BoEs_And_Recipes = {
    647, 2243, 1168, 2244, 14551, 942, 14552, 14555, 14554,
    943, 12640, 16252, 18259, 13519, 13521, 12717, 12692,
  },
  My_Goal_Mats = {
    12360, 12363, 12800, 18335, 20725, 13512, 12810, 12359,
    7910, 7909, 11371, 14342, 15407, 20520, 14344, 12692,
  },
}

function NS:SeedDefaultGroups()
  for name, ids in pairs(DEFAULT_GROUPS) do
    if not self.db.groups[name] then
      self.db.groups[name] = {}
      for _, id in ipairs(ids) do
        table.insert(self.db.groups[name], id)
      end
    end
  end
end

function NS:GetGroupNames()
  local seen = {}
  local names = {}
  if GoblinPi_PriceData and type(GoblinPi_PriceData.groups) == "table" then
    for name in pairs(GoblinPi_PriceData.groups) do
      if not seen[name] then
        seen[name] = true
        table.insert(names, name)
      end
    end
  end
  if self.db and self.db.groups then
    for name in pairs(self.db.groups) do
      if not seen[name] then
        seen[name] = true
        table.insert(names, name)
      end
    end
  end
  table.sort(names)
  return names
end

function NS:GetGroupItems(groupName)
  local seen = {}
  local out = {}
  local function merge(list)
    if type(list) ~= "table" then return end
    for _, id in ipairs(list) do
      if type(id) == "number" and id > 0 and not seen[id] then
        seen[id] = true
        table.insert(out, id)
      end
    end
  end
  if GoblinPi_PriceData and type(GoblinPi_PriceData.groups) == "table" then
    merge(GoblinPi_PriceData.groups[groupName])
  end
  if self.db and self.db.groups then
    merge(self.db.groups[groupName])
  end
  return out
end

function NS:AddItemToGroup(groupName, itemId)
  if not groupName or groupName == "" or not itemId or itemId <= 0 then return false end
  if not self.db.groups[groupName] then
    self.db.groups[groupName] = {}
  end
  for _, v in ipairs(self.db.groups[groupName]) do
    if v == itemId then return false end
  end
  table.insert(self.db.groups[groupName], itemId)
  return true
end

-- Returns the best matching group name for an item (preferring user/synced specific groups).
function NS:FindItemGroup(itemId)
  if not itemId or itemId <= 0 then return nil end
  local names = self:GetGroupNames()
  for _, gname in ipairs(names) do
    local list = self:GetGroupItems(gname)
    for _, id in ipairs(list) do
      if id == itemId then
        return gname
      end
    end
  end
  return nil
end

-- Automatically assigns looted random BoEs (greens/blues/purples), recipes, containers,
-- consumables, and trade goods into the right GoblinPi group based on WoW item metadata.
function NS:AutoAssignItemGroup(itemId, itemLink)
  if not itemId or itemId <= 0 then return nil end
  local existing = self:FindItemGroup(itemId)
  if existing then return existing end

  local lookup = itemLink or itemId
  if not GetItemInfo then return nil end
  local name, _, quality, _, _, itemType, itemSubType, _, _, _, _, classID = GetItemInfo(lookup)
  if not name then return nil end

  local subL = tostring(itemSubType or ""):lower()
  local typeL = tostring(itemType or ""):lower()
  local target = nil

  if classID == 9 or typeL == "recipe" or name:match("^Recipe:") or name:match("^Plans:") or name:match("^Pattern:") or name:match("^Formula:") or name:match("^Schematic:") or name:match("^Manual:") then
    target = "12_Recipes_Plans_And_Formulas"
  elseif classID == 1 or typeL == "container" then
    target = "13_Containers_And_Bags"
  elseif classID == 2 or classID == 4 or typeL == "weapon" or typeL == "armor" then
    if quality == 2 then
      target = "14_BoE_Uncommon_Greens"
    elseif quality == 3 then
      target = "15_BoE_Rare_Blues"
    elseif quality == 4 then
      target = "16_BoE_Epic_Purples"
    end
  elseif classID == 0 or typeL == "consumable" then
    if subL:find("food", 1, true) or subL:find("drink", 1, true) then
      target = "07_Cooking_Fish_And_Meat"
    else
      target = "09_Consumables_Potions_And_Oils"
    end
  elseif classID == 7 or typeL == "trade goods" then
    if subL:find("herb", 1, true) then
      target = "01_Herbs_And_Lotus"
    elseif subL:find("metal", 1, true) or subL:find("stone", 1, true) then
      target = "02_Ores_Bars_And_Stone"
    elseif subL:find("cloth", 1, true) then
      target = "03_Cloth_And_Bolts"
    elseif subL:find("leather", 1, true) then
      target = "04_Leather_Hides_And_Scales"
    elseif subL:find("enchant", 1, true) then
      target = "05_Enchanting_Mats"
    elseif subL:find("elemental", 1, true) then
      target = "06_Elementals_And_Essences"
    elseif subL:find("meat", 1, true) or subL:find("cooking", 1, true) then
      target = "07_Cooking_Fish_And_Meat"
    elseif subL:find("part", 1, true) or subL:find("explosive", 1, true) or subL:find("device", 1, true) then
      target = "08_Engineering_Parts_And_Explosives"
    elseif subL:find("gem", 1, true) then
      target = "10_Gems_And_Pearls"
    else
      target = "11_Misc_Trade_Goods"
    end
  end

  if target then
    self:AddItemToGroup(target, itemId)
    return target
  end
  return nil
end

function NS:ExportGroupTSM(groupName)
  local ids = self:GetGroupItems(groupName)
  local parts = { "group:" .. groupName }
  for _, id in ipairs(ids) do
    table.insert(parts, "i:" .. tostring(id))
  end
  return table.concat(parts, ",")
end
