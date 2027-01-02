local _, NS = ...

-- Account-wide character & alt inventory tracker (Bags, Reagent Bag, Bank, Mail, Equipped)
local Inventory = {}
NS.Inventory = Inventory

local GetContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
local GetContainerItemInfo = (C_Container and C_Container.GetContainerItemInfo) or _G.GetContainerItemInfo

local CLASS_HEX = {
  WARRIOR = "c79c6e",
  PALADIN = "f58cba",
  HUNTER  = "abd473",
  ROGUE   = "fff569",
  PRIEST  = "ffffff",
  SHAMAN  = "0070de",
  MAGE    = "3fc7eb",
  WARLOCK = "8788ee",
  DRUID   = "ff7d0a",
  DEATHKNIGHT = "c41f3b",
  MONK    = "00ff96",
  DEMONHUNTER = "a330c9",
  EVOKER  = "33937f",
}

Inventory.bankOpen = false
Inventory._scanTimer = false

local function GetCurrentCharIdentity()
  local name, realm = nil, nil
  if _G.UnitFullName then
    local ok, n, r = pcall(_G.UnitFullName, "player")
    if ok then name, realm = n, r end
  end
  if (not name or name == "") and _G.UnitName then
    local ok, n = pcall(_G.UnitName, "player")
    if ok then name = n end
  end
  if (not realm or realm == "") and _G.GetRealmName then
    local ok, r = pcall(_G.GetRealmName)
    if ok then realm = r end
  end
  name = (type(name) == "string" and name ~= "") and name or "Unknown"
  realm = (type(realm) == "string" and realm ~= "") and realm or "Realm"

  local classToken = "WARRIOR"
  if _G.UnitClass then
    local ok, _, tok = pcall(_G.UnitClass, "player")
    if ok and type(tok) == "string" and tok ~= "" then
      classToken = tok
    end
  end

  local faction = "Horde"
  if _G.UnitFactionGroup then
    local ok, fac = pcall(_G.UnitFactionGroup, "player")
    if ok and fac == "Alliance" then faction = "Alliance" end
  end

  local key = name .. "-" .. realm
  return key, name, realm, classToken, faction
end

local function EnsureCharRecord()
  if not NS.db then return nil end
  if type(NS.db.inventory) ~= "table" then NS.db.inventory = {} end
  local key, name, realm, classToken, faction = GetCurrentCharIdentity()
  local rec = NS.db.inventory[key]
  if type(rec) ~= "table" then
    rec = { bags = {}, bank = {}, mail = {}, equipped = {} }
    NS.db.inventory[key] = rec
  end
  rec.name = name
  rec.realm = realm
  rec.class = classToken
  rec.faction = faction
  if type(rec.bags) ~= "table" then rec.bags = {} end
  if type(rec.bank) ~= "table" then rec.bank = {} end
  if type(rec.mail) ~= "table" then rec.mail = {} end
  if type(rec.equipped) ~= "table" then rec.equipped = {} end
  if _G.GetMoney then
    local okM, copper = pcall(_G.GetMoney)
    if okM and type(copper) == "number" and copper >= 0 then
      rec.gold = copper
    end
  end
  rec.updatedAt = time()
  return rec, key
end

local function CacheLinkName(id, link)
  if not id or not link or type(link) ~= "string" then return end
  local nm = link:match("%[([^%]]+)%]")
  if nm and nm ~= "" and NS.db then
    if type(NS.db.itemNames) ~= "table" then NS.db.itemNames = {} end
    NS.db.itemNames[id] = nm
  end
end

local function ReadSlotItem(bag, slot)
  if not GetContainerItemInfo then return nil, 0 end
  local ok, a, b, _, _, _, _, g, _, _, j = pcall(GetContainerItemInfo, bag, slot)
  if not ok then return nil, 0 end
  if type(a) == "table" then
    local id = tonumber(a.itemID)
    local qty = tonumber(a.stackCount) or 1
    if id and id > 0 and qty > 0 then
      CacheLinkName(id, a.hyperlink)
      return id, qty
    end
    return nil, 0
  else
    local qty = tonumber(b) or 0
    local id = tonumber(j) or (type(g) == "string" and tonumber(g:match("item:(%d+)")))
    if id and id > 0 and qty > 0 then
      CacheLinkName(id, g)
      return id, qty
    end
    return nil, 0
  end
end

local function ScanContainerList(bagList, outTable)
  if not GetContainerNumSlots then return end
  for _, bag in ipairs(bagList) do
    local okN, slots = pcall(GetContainerNumSlots, bag)
    slots = (okN and type(slots) == "number") and slots or 0
    for slot = 1, slots do
      local id, qty = ReadSlotItem(bag, slot)
      if id and qty > 0 then
        outTable[id] = (outTable[id] or 0) + qty
      end
    end
  end
end

function Inventory:ScanBags()
  local rec = EnsureCharRecord()
  if not rec then return end
  local maxBag = (_G.Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
  local list = {}
  for bag = 0, maxBag do
    list[#list + 1] = bag
  end
  local counts = {}
  ScanContainerList(list, counts)
  rec.bags = counts
  rec.updatedAt = time()
end

function Inventory:ScanBank()
  local rec = EnsureCharRecord()
  if not rec then return end
  local seen = {}
  local list = {}
  local function addBag(b)
    if type(b) == "number" and not seen[b] then
      seen[b] = true
      list[#list + 1] = b
    end
  end

  local bankMain = (_G.Enum and Enum.BagIndex and Enum.BagIndex.Bank) or -1
  addBag(bankMain)

  local reagentBank = (_G.Enum and Enum.BagIndex and Enum.BagIndex.Reagentbank) or -3
  addBag(reagentBank)

  local firstBankBag = ((_G.Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5) + 1
  local numBankBags = tonumber(_G.NUM_BANKBAGSLOTS) or 7
  for b = firstBankBag, firstBankBag + numBankBags - 1 do
    addBag(b)
  end

  -- Support modern Retail Character Bank tabs if present
  if _G.Enum and Enum.BagIndex then
    for i = 1, 6 do
      local tabId = Enum.BagIndex["CharacterBankTab_" .. i]
      if type(tabId) == "number" then addBag(tabId) end
    end
  end

  local counts = {}
  ScanContainerList(list, counts)
  rec.bank = counts
  rec.updatedAt = time()
end

function Inventory:ScanEquipped()
  local rec = EnsureCharRecord()
  if not rec or not _G.GetInventoryItemID then return end
  local counts = {}
  for slot = 1, 19 do
    local ok, id = pcall(_G.GetInventoryItemID, "player", slot)
    id = ok and tonumber(id) or nil
    if id and id > 0 then
      counts[id] = (counts[id] or 0) + 1
    end
  end
  rec.equipped = counts
  rec.updatedAt = time()
end

function Inventory:ScanMail()
  local rec = EnsureCharRecord()
  if not rec or not _G.GetInboxNumItems or not _G.GetInboxItem then return end
  local counts = {}
  local okN, numItems = pcall(_G.GetInboxNumItems)
  numItems = (okN and type(numItems) == "number") and numItems or 0
  local maxAttach = tonumber(_G.ATTACHMENTS_MAX_RECEIVE) or 12
  for i = 1, numItems do
    for a = 1, maxAttach do
      local okA, _, itemId, _, count = pcall(_G.GetInboxItem, i, a)
      if okA then
        local id = tonumber(itemId)
        local qty = tonumber(count) or 0
        if (not id or id <= 0) and _G.GetInboxItemLink then
          local okL, link = pcall(_G.GetInboxItemLink, i, a)
          if okL and type(link) == "string" then
            id = tonumber(link:match("item:(%d+)"))
          end
        end
        if id and id > 0 and qty > 0 then
          counts[id] = (counts[id] or 0) + qty
        end
      end
    end
  end
  rec.mail = counts
  rec.updatedAt = time()
end

function Inventory:GetClassColorHex(classToken)
  return CLASS_HEX[classToken or ""] or "ffffff"
end

function Inventory:GetItemSummary(itemId)
  itemId = tonumber(itemId)
  if not itemId or itemId <= 0 or not NS.db or type(NS.db.inventory) ~= "table" then
    return {}, 0, 0, 0, 0
  end

  local curKey = GetCurrentCharIdentity()
  local rows = {}
  local grandTotal, totalBags, totalBank, totalMail = 0, 0, 0, 0

  -- Note: On WoW Forever, UnitFullName's 2nd return value is the character's surname
  -- (e.g. "Telathan", "Demeur", "Sellers"), not a separate realm — include all saved alts.
  for key, rec in pairs(NS.db.inventory) do
    if type(rec) == "table" then
      local bags = (rec.bags and rec.bags[itemId]) or 0
      local bank = (rec.bank and rec.bank[itemId]) or 0
      local mail = (rec.mail and rec.mail[itemId]) or 0
      local eq = (rec.equipped and rec.equipped[itemId]) or 0
      local tot = bags + bank + mail + eq
      if tot > 0 then
        grandTotal = grandTotal + tot
        totalBags = totalBags + bags
        totalBank = totalBank + bank
        totalMail = totalMail + mail
        rows[#rows + 1] = {
          key = key,
          name = rec.name or key,
          class = rec.class or "WARRIOR",
          bags = bags,
          bank = bank,
          mail = mail,
          equipped = eq,
          total = tot,
          isCurrent = (key == curKey),
        }
      end
    end
  end

  table.sort(rows, function(a, b)
    if a.isCurrent ~= b.isCurrent then return a.isCurrent end
    if a.total ~= b.total then return a.total > b.total end
    return (a.name or "") < (b.name or "")
  end)

  return rows, grandTotal, totalBags, totalBank, totalMail
end

function Inventory:FormatRowBreakdown(row)
  local parts = {}
  if (row.bags or 0) > 0 then parts[#parts + 1] = string.format("%d Bags", row.bags) end
  if (row.bank or 0) > 0 then parts[#parts + 1] = string.format("%d Bank", row.bank) end
  if (row.mail or 0) > 0 then parts[#parts + 1] = string.format("%d Mail", row.mail) end
  if (row.equipped or 0) > 0 then parts[#parts + 1] = string.format("%d Eq", row.equipped) end
  return table.concat(parts, " · ")
end

local function EstimateItemUnitValue(itemId)
  local mp = (NS.GetMarketPrice and NS:GetMarketPrice(itemId)) or 0
  if mp and mp > 0 then return mp end
  local getInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
  if getInfo then
    local ok, _, _, _, _, _, _, _, _, _, _, sellPrice = pcall(getInfo, itemId)
    if ok and type(sellPrice) == "number" and sellPrice > 0 then
      return sellPrice
    end
  end
  return 0
end

function Inventory:GetAccountNetWorth()
  local curKey = GetCurrentCharIdentity()
  local chars = {}
  local totalGold, totalInv = 0, 0
  local invDB = (NS.db and NS.db.inventory) or {}

  for key, rec in pairs(invDB) do
    if type(rec) == "table" then
      local gold = tonumber(rec.gold) or 0
      local invVal = 0
      local function sumBag(tbl)
        if type(tbl) ~= "table" then return end
        for id, qty in pairs(tbl) do
          local q = tonumber(qty) or 0
          if q > 0 then
            invVal = invVal + EstimateItemUnitValue(tonumber(id) or 0) * q
          end
        end
      end
      sumBag(rec.bags)
      sumBag(rec.bank)
      sumBag(rec.mail)

      totalGold = totalGold + gold
      totalInv = totalInv + invVal
      chars[#chars + 1] = {
        key = key,
        name = rec.name or key,
        class = rec.class or "WARRIOR",
        gold = gold,
        invValue = invVal,
        total = gold + invVal,
        updatedAt = rec.updatedAt or 0,
        isCurrent = (key == curKey),
      }
    end
  end

  table.sort(chars, function(a, b)
    if a.isCurrent ~= b.isCurrent then return a.isCurrent end
    if a.total ~= b.total then return a.total > b.total end
    return (a.name or "") < (b.name or "")
  end)

  return {
    chars = chars,
    totalGold = totalGold,
    totalInvValue = totalInv,
    grandTotal = totalGold + totalInv,
  }
end

function Inventory:SearchAllAlts(query, includeEquipped)
  local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  local qId = tonumber(q)
  local invDB = (NS.db and NS.db.inventory) or {}
  local byItem = {}

  for key, rec in pairs(invDB) do
    if type(rec) == "table" then
      local itemIds = {}
      local function collect(tbl)
        if type(tbl) ~= "table" then return end
        for id, qty in pairs(tbl) do
          if (tonumber(qty) or 0) > 0 then itemIds[tonumber(id)] = true end
        end
      end
      collect(rec.bags); collect(rec.bank); collect(rec.mail)
      if includeEquipped then collect(rec.equipped) end

      for id in pairs(itemIds) do
        local bags = (rec.bags and rec.bags[id]) or 0
        local bank = (rec.bank and rec.bank[id]) or 0
        local mail = (rec.mail and rec.mail[id]) or 0
        local eq = includeEquipped and ((rec.equipped and rec.equipped[id]) or 0) or 0
        local tot = bags + bank + mail + eq
        if tot > 0 then
          local name = (NS.GetItemName and NS:GetItemName(id)) or ("Item #" .. tostring(id))
          local matched = (q == "") or (qId and qId == id) or (name:lower():find(q, 1, true) ~= nil)
          if matched then
            local entry = byItem[id]
            if not entry then
              local uVal = EstimateItemUnitValue(id)
              entry = { itemId = id, name = name, total = 0, unitVal = uVal, totalVal = 0, chars = {} }
              byItem[id] = entry
            end
            entry.total = entry.total + tot
            entry.totalVal = entry.total * entry.unitVal
            entry.chars[#entry.chars + 1] = {
              name = rec.name or key,
              class = rec.class or "WARRIOR",
              bags = bags, bank = bank, mail = mail, equipped = eq, total = tot,
            }
          end
        end
      end
    end
  end

  local results = {}
  for _, e in pairs(byItem) do
    table.sort(e.chars, function(a, b) return a.total > b.total end)
    results[#results + 1] = e
  end
  table.sort(results, function(a, b)
    if a.totalVal ~= b.totalVal then return a.totalVal > b.totalVal end
    return a.total > b.total
  end)
  return results
end

-- Post-Farm Bag Breakdown: splits current bags (0..5) into AUCTION / DISENCHANT / VENDOR
function Inventory:GetBagBreakdown()
  local maxBag = (_G.Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
  local getInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
  local ahCut = (NS.GetActiveFaction and NS:GetActiveFaction() == "Neutral") and (NS.NEUTRAL_AH_CUT or 0.85) or (NS.AH_CUT or 0.95)
  local auctionVal, deVal, vendorVal = 0, 0, 0
  local merged = {}

  if GetContainerNumSlots and GetContainerItemInfo then
    for bag = 0, maxBag do
      local okN, slots = pcall(GetContainerNumSlots, bag)
      slots = (okN and type(slots) == "number") and slots or 0
      for slot = 1, slots do
        local ok, a, b, _, d, _, _, g, _, _, j = pcall(GetContainerItemInfo, bag, slot)
        if ok then
          local id, qty, link, isBound, quality
          if type(a) == "table" then
            id = tonumber(a.itemID)
            qty = tonumber(a.stackCount) or 1
            link = a.hyperlink
            isBound = a.isBound == true
            quality = tonumber(a.quality)
          else
            qty = tonumber(b) or 0
            link = g
            id = tonumber(j) or (type(g) == "string" and tonumber(g:match("item:(%d+)")))
            isBound = false
            quality = tonumber(d)
          end
          if id and id > 0 and qty > 0 then
            local name, _, qInfo, _, _, _, _, _, _, _, sellPrice = nil, nil, quality, nil, nil, nil, nil, nil, nil, nil, 0
            if getInfo then
              local okI, n, _, q2, _, _, _, _, _, _, _, sp = pcall(getInfo, link or id)
              if okI then
                name = n
                qInfo = qInfo or tonumber(q2) or 1
                sellPrice = tonumber(sp) or 0
              end
            end
            qInfo = qInfo or 1
            name = name or (NS.GetItemName and NS:GetItemName(id)) or ("Item #" .. id)
            local ahUnit = (not isBound and qInfo > 0 and NS.GetMarketPrice and NS:GetMarketPrice(id)) or 0
            local netAH = math.floor(ahUnit * ahCut)
            local deUnit = 0
            if qInfo >= 2 and qInfo <= 4 and NS.GetDEValue then
              local okD, dv = pcall(NS.GetDEValue, NS, id)
              if okD and type(dv) == "number" and dv > 0 then deUnit = dv end
            end

            local action, unitVal = nil, 0
            if qInfo == 0 and sellPrice > 0 then
              action, unitVal = "VENDOR", sellPrice
            elseif isBound then
              if deUnit > sellPrice then
                action, unitVal = "DE", deUnit
              elseif sellPrice > 0 and qInfo <= 2 then
                action, unitVal = "VENDOR", sellPrice
              end
            else
              if netAH >= deUnit and netAH >= sellPrice and netAH > 0 then
                action, unitVal = "AUCTION", netAH
              elseif deUnit > sellPrice and deUnit > 0 then
                action, unitVal = "DE", deUnit
              elseif sellPrice > 0 then
                action, unitVal = "VENDOR", sellPrice
              end
            end

            if action and unitVal > 0 then
              local key = action .. ":" .. tostring(id)
              local rec = merged[key]
              if not rec then
                rec = { itemId = id, name = name, link = link, qty = 0, action = action, unitVal = unitVal, value = 0, quality = qInfo }
                merged[key] = rec
              end
              rec.qty = rec.qty + qty
              rec.value = rec.qty * unitVal
            end
          end
        end
      end
    end
  end

  local items = {}
  for _, rec in pairs(merged) do
    if rec.action == "AUCTION" then auctionVal = auctionVal + rec.value
    elseif rec.action == "DE" then deVal = deVal + rec.value
    else vendorVal = vendorVal + rec.value end
    items[#items + 1] = rec
  end
  table.sort(items, function(a, b) return a.value > b.value end)
  return {
    auctionVal = auctionVal,
    deVal = deVal,
    vendorVal = vendorVal,
    totalVal = auctionVal + deVal + vendorVal,
    items = items,
  }
end

-- ---------- One-Click Alt Mailer Rules ----------
function Inventory:GetMailRules()
  if not NS.db then return {} end
  if type(NS.db.mailRules) ~= "table" then NS.db.mailRules = {} end
  return NS.db.mailRules
end

function Inventory:AddMailRule(pattern, recipient)
  local pat = tostring(pattern or ""):gsub("^%s+", ""):gsub("%s+$", "")
  local to = tostring(recipient or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if pat == "" or to == "" then return false end
  local rules = self:GetMailRules()
  rules[#rules + 1] = { pattern = pat, to = to }
  return true
end

function Inventory:RemoveMailRule(idx)
  local rules = self:GetMailRules()
  if idx and rules[idx] then
    table.remove(rules, idx)
    return true
  end
  return false
end

function Inventory:GetMatchingBagSlotsForRule(rule)
  if type(rule) ~= "table" or not GetContainerNumSlots or not GetContainerItemInfo then return {} end
  local pat = tostring(rule.pattern or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if pat == "" then return {} end
  local patId = tonumber(pat)
  local maxBag = (_G.Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
  local getInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
  local matches = {}

  for bag = 0, maxBag do
    local okN, slots = pcall(GetContainerNumSlots, bag)
    slots = (okN and type(slots) == "number") and slots or 0
    for slot = 1, slots do
      local ok, a, b, _, d, _, _, g, _, _, j = pcall(GetContainerItemInfo, bag, slot)
      if ok then
        local id, qty, link, isBound, quality
        if type(a) == "table" then
          id = tonumber(a.itemID)
          qty = tonumber(a.stackCount) or 1
          link = a.hyperlink
          isBound = a.isBound == true
          quality = tonumber(a.quality)
        else
          qty = tonumber(b) or 0
          link = g
          id = tonumber(j) or (type(g) == "string" and tonumber(g:match("item:(%d+)")))
          isBound = false
          quality = tonumber(d)
        end
        if id and id > 0 and qty > 0 and not isBound then
          local name, _, q2, _, _, itemType = nil, nil, quality, nil, nil, nil
          if getInfo then
            local okI, n, _, qI, _, _, iType = pcall(getInfo, link or id)
            if okI then
              name = n
              q2 = q2 or tonumber(qI)
              itemType = iType
            end
          end
          name = name or (NS.GetItemName and NS:GetItemName(id)) or ""
          local hit = false
          if pat == "boe_greens" then
            hit = ((q2 or 1) == 2 and (itemType == "Armor" or itemType == "Weapon"))
          elseif pat == "boe_blues" then
            hit = ((q2 or 1) == 3 and (itemType == "Armor" or itemType == "Weapon"))
          elseif pat == "cloth" then
            hit = (name:lower():find("cloth", 1, true) ~= nil)
          elseif patId then
            hit = (id == patId)
          else
            hit = (name:lower():find(pat, 1, true) ~= nil)
          end
          if hit then
            matches[#matches + 1] = { bag = bag, slot = slot, itemId = id, qty = qty, name = name }
          end
        end
      end
    end
  end
  return matches
end

function NS:InitInventory()
  local f = CreateFrame("Frame")
  local events = {
    "PLAYER_ENTERING_WORLD",
    "PLAYER_MONEY",
    "BAG_UPDATE_DELAYED",
    "PLAYER_EQUIPMENT_CHANGED",
    "BANKFRAME_OPENED",
    "BANKFRAME_CLOSED",
    "PLAYERBANKSLOTS_CHANGED",
    "PLAYERREAGENTBANKSLOTS_CHANGED",
    "MAIL_SHOW",
    "MAIL_INBOX_UPDATE",
  }
  local hasInteraction = (_G.Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.Banker ~= nil)
  if hasInteraction then
    events[#events + 1] = "PLAYER_INTERACTION_MANAGER_FRAME_SHOW"
    events[#events + 1] = "PLAYER_INTERACTION_MANAGER_FRAME_HIDE"
  end
  for _, ev in ipairs(events) do
    pcall(f.RegisterEvent, f, ev)
  end

  local function ScheduleBagScan()
    if Inventory._scanTimer then return end
    Inventory._scanTimer = true
    local function run()
      Inventory._scanTimer = false
      Inventory:ScanBags()
      if Inventory.bankOpen then
        Inventory:ScanBank()
      end
    end
    if C_Timer and C_Timer.After then
      C_Timer.After(0.25, run)
    else
      run()
    end
  end

  f:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_ENTERING_WORLD" then
      ScheduleBagScan()
      Inventory:ScanEquipped()
    elseif event == "PLAYER_MONEY" then
      EnsureCharRecord()
    elseif event == "BAG_UPDATE_DELAYED" then
      ScheduleBagScan()
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
      Inventory:ScanEquipped()
    elseif event == "BANKFRAME_OPENED" or (event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" and hasInteraction and arg1 == Enum.PlayerInteractionType.Banker) then
      Inventory.bankOpen = true
      Inventory:ScanBank()
    elseif event == "BANKFRAME_CLOSED" or (event == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" and hasInteraction and arg1 == Enum.PlayerInteractionType.Banker) then
      Inventory.bankOpen = false
    elseif event == "PLAYERBANKSLOTS_CHANGED" or event == "PLAYERREAGENTBANKSLOTS_CHANGED" then
      Inventory:ScanBank()
    elseif event == "MAIL_SHOW" or event == "MAIL_INBOX_UPDATE" then
      Inventory:ScanMail()
    end
  end)

  -- Initial scan on load / reload
  Inventory:ScanBags()
  Inventory:ScanEquipped()
end
