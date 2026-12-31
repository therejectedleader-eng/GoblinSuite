local _, NS = ...

local Accounting = {}
NS.Accounting = Accounting

function Accounting:RecordEntry(action, itemId, itemName, qty, unitCopper, totalCopper, ahCut, profit)
  if not NS.db then return end
  local entry = {
    ts = date("!%Y-%m-%dT%H:%M:%SZ"),
    char = UnitName("player") or "Unknown",
    action = action,
    itemId = itemId or 0,
    name = tostring(itemName or ("Item " .. tostring(itemId or 0))),
    qty = qty or 1,
    unit = unitCopper or 0,
    total = totalCopper or 0,
    cut = ahCut or 0,
    profit = profit or 0,
  }
  table.insert(NS.db.accounting, entry)
  -- Keep last 500 entries to stay snappy
  while #NS.db.accounting > 500 do
    table.remove(NS.db.accounting, 1)
  end
end

function Accounting:RecordBuy(itemId, itemName, qty, unitCopper, totalCopper)
  self:RecordEntry("BUY", itemId, itemName, qty, unitCopper, totalCopper, 0, 0)
  NS:Print(string.format("Logged BUY: %s x%d for %s", tostring(itemName), qty or 1, NS:FormatMoney(totalCopper)))
end

Accounting._seenMail = {}

function Accounting:RecordSale(itemId, itemName, qty, netTotal, ahCut)
  -- Estimate unit cost from most recent matching BUY (by itemId, then case-insensitive name)
  local estCost = 0
  local targetId = tonumber(itemId) or 0
  local targetNameL = itemName and tostring(itemName):lower() or ""
  for i = #NS.db.accounting, 1, -1 do
    local e = NS.db.accounting[i]
    if e.action == "BUY" and (e.unit or 0) > 0 then
      local idMatch = (targetId > 0 and e.itemId == targetId)
      local nameMatch = (targetNameL ~= "" and type(e.name) == "string" and e.name:lower() == targetNameL)
      if idMatch or (targetId == 0 and nameMatch) then
        estCost = e.unit * (qty or 1)
        break
      end
    end
  end
  if estCost == 0 and targetId > 0 and targetNameL ~= "" then
    for i = #NS.db.accounting, 1, -1 do
      local e = NS.db.accounting[i]
      if e.action == "BUY" and (e.unit or 0) > 0 and type(e.name) == "string" and e.name:lower() == targetNameL then
        estCost = e.unit * (qty or 1)
        break
      end
    end
  end
  local profit = estCost > 0 and (netTotal - estCost) or 0
  self:RecordEntry("SELL", targetId, itemName, qty, math.floor(netTotal / math.max(1, qty or 1)), netTotal, ahCut or 0, profit)
end

function Accounting:CaptureMailSale(mailIndex)
  if not mailIndex or not GetInboxInvoiceInfo or not GetInboxHeaderInfo then return false end
  local okInv, invoiceType, itemName, _, _, _, _, consignment, _, _, _, count11, count12 = pcall(GetInboxInvoiceInfo, mailIndex)
  if not okInv or invoiceType ~= "seller" then return false end
  local okHdr, _, _, sender, subject, money, _, daysLeft = pcall(GetInboxHeaderInfo, mailIndex)
  if not okHdr or not money or money <= 0 then return false end
  local qty = math.max(1, tonumber(count11) or tonumber(count12) or 1)
  local fp = string.format("%s|%s|%d|%d|%.2f", tostring(sender or ""), tostring(subject or ""), money, qty, tonumber(daysLeft) or 0)
  if self._seenMail[fp] then return false end
  self._seenMail[fp] = true
  local itemId = (NS.FindItemIDByName and NS:FindItemIDByName(itemName)) or 0
  self:RecordSale(itemId, itemName or "AH Sale", qty, money, consignment or 0)
  return true
end

function Accounting:GetSummary()
  local spent, revenue, cut, profit = 0, 0, 0, 0
  for _, e in ipairs((NS.db and NS.db.accounting) or {}) do
    if e.action == "BUY" then
      spent = spent + (e.total or 0)
    elseif e.action == "SELL" then
      revenue = revenue + (e.total or 0)
      cut = cut + (e.cut or 0)
      profit = profit + (e.profit or 0)
    end
  end
  return { spent = spent, revenue = revenue, cut = cut, profit = profit, count = #(NS.db.accounting or {}) }
end

function NS:InitAccounting()
  -- Hook mailbox AH sales capture for both single money take and AutoLootMailItem / Open All
  if hooksecurefunc then
    if TakeInboxMoney then
      hooksecurefunc("TakeInboxMoney", function(mailIndex)
        Accounting:CaptureMailSale(mailIndex)
      end)
    end
    if AutoLootMailItem then
      hooksecurefunc("AutoLootMailItem", function(mailIndex)
        Accounting:CaptureMailSale(mailIndex)
      end)
    end
  end
end
