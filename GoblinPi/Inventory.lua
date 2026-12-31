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
  rec.updatedAt = time()
  return rec, key
end

local function ReadSlotItem(bag, slot)
  if not GetContainerItemInfo then return nil, 0 end
  local ok, a, b, _, _, _, _, g, _, _, j = pcall(GetContainerItemInfo, bag, slot)
  if not ok then return nil, 0 end
  if type(a) == "table" then
    local id = tonumber(a.itemID)
    local qty = tonumber(a.stackCount) or 1
    if id and id > 0 and qty > 0 then
      return id, qty
    end
    return nil, 0
  else
    local qty = tonumber(b) or 0
    local id = tonumber(j) or (type(g) == "string" and tonumber(g:match("item:(%d+)")))
    if id and id > 0 and qty > 0 then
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

function NS:InitInventory()
  local f = CreateFrame("Frame")
  local events = {
    "PLAYER_ENTERING_WORLD",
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
