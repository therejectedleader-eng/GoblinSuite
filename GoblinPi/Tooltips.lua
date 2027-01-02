local _, NS = ...
local GetItemInfo = NS.GetItemInfo or (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo

local lastPaint = setmetatable({}, { __mode = "k" })

local function AddGoblinPiTooltip(tooltip, data)
  if not NS.db or not NS.db.settings or not NS.db.settings.tooltips then return end
  local link = nil
  local itemId = nil
  if tooltip and tooltip.GetItem then
    local ok, _, l = pcall(tooltip.GetItem, tooltip)
    if ok then link = l end
  end
  if not link and type(data) == "table" then
    link = data.hyperlink
    itemId = tonumber(data.id)
  end
  if not itemId and link then
    itemId = NS:GetItemIDFromLink(link)
  end
  if not link and itemId and GetItemInfo then
    local _, l = GetItemInfo(itemId)
    link = l
  end
  if not itemId or itemId <= 0 then return end

  local nowKey = tostring((GetTime and GetTime()) or 0) .. ":" .. tostring(itemId)
  if lastPaint[tooltip] == nowKey then return end
  lastPaint[tooltip] = nowKey

  local activeFac = NS:GetActiveFaction()
  local rec = NS:GetPriceRecord(itemId, activeFac)
  local vendorPrice = nil
  if GetItemInfo and (link or itemId) then
    vendorPrice = select(11, GetItemInfo(link or itemId))
  end
  local deInfo = link and NS:GetDisenchantInfo(link, 0) or nil
  local wl = NS:GetWatchlistEntry(itemId, activeFac)

  local others = {}
  for _, fac in ipairs({ "Horde", "Alliance", "Neutral" }) do
    if fac ~= activeFac then
      local orec = NS:GetPriceRecord(itemId, fac)
      if orec and orec.mb and orec.mb > 0 then
        local short = fac:sub(1, 1)
        table.insert(others, short .. ": " .. NS:FormatMoneyPlain(orec.mb))
      end
    end
  end

  local showInv = NS.db.settings.inventoryTooltips ~= false
  local invRows, invTotal = {}, 0
  if showInv and NS.Inventory and NS.Inventory.GetItemSummary then
    invRows, invTotal = NS.Inventory:GetItemSummary(itemId)
  end

  local suffixEval = (link and NS.GearFlipper and NS.GearFlipper.EvaluateSuffixItem)
    and NS.GearFlipper:EvaluateSuffixItem(itemId, link)
    or nil

  if not rec and #others == 0 and (not vendorPrice or vendorPrice == 0) and not deInfo and not wl and invTotal <= 0 and not suffixEval then
    return
  end

  tooltip:AddLine(" ")
  tooltip:AddLine("|cffffd100GoblinPi|r |cff8f96a8[" .. activeFac .. "]|r")

  if rec then
    if rec.mb and rec.mb > 0 then
      local riskName = NS.RISK_NAMES[rec.fr or 0] or "LOW"
      local riskCol = (rec.fr == 2 and "|cffff5555") or (rec.fr == 1 and "|cfff39c12") or "|cff2ecc71"
      tooltip:AddDoubleLine("  Min Buyout:", NS:FormatMoney(rec.mb) .. " " .. riskCol .. "[" .. riskName .. "]|r")
    end
    if rec.sv and rec.sv > 0 then
      tooltip:AddDoubleLine("  Sold Value:", NS:FormatMoney(rec.sv))
    end
    if rec.rv and rec.rv > 0 then
      tooltip:AddDoubleLine("  Realm Value:", NS:FormatMoney(rec.rv))
    end
    if rec.ds and rec.ds > 0 then
      tooltip:AddDoubleLine(
        "  Daily Sales / Sell %:",
        string.format("|cffffffff%.1f/day|r  (%.0f%%)", rec.ds, rec.sc or 0)
      )
    end
  end

  local deVal = deInfo and deInfo.expectedCopper or 0
  local activeCut = NS:GetActiveAHCut(activeFac)
  local ahGross = (rec and rec.sv and rec.sv > 0) and rec.sv
    or ((rec and rec.mb and rec.mb > 0) and rec.mb)
    or ((rec and rec.rv and rec.rv > 0) and rec.rv)
    or 0
  local vendVal = vendorPrice or 0
  local estDeposit = vendVal > 0 and math.floor(vendVal * 0.30 + 0.5) or 0
  local ahNet = ahGross > 0 and (math.floor(ahGross * activeCut + 0.5) - estDeposit) or 0
  local groupName = NS.FindItemGroup and NS:FindItemGroup(itemId) or nil

  if groupName then
    tooltip:AddDoubleLine("  Group:", "|cff5dade2" .. groupName .. "|r")
  end
  if vendVal > 0 then
    tooltip:AddDoubleLine("  Vendor:", NS:FormatMoney(vendVal))
  end
  if deVal > 0 then
    tooltip:AddDoubleLine("  DE Value (95%):", NS:FormatMoney(deVal))
  end
  if ahGross > 0 then
    local cutPct = math.floor((1 - activeCut) * 100 + 0.5)
    local depText = estDeposit > 0 and (" - " .. NS:FormatMoneyPlain(estDeposit) .. " dep") or ""
    tooltip:AddDoubleLine(
      string.format("  AH Net (%d%%%s):", 100 - cutPct, depText),
      NS:FormatMoney(ahNet)
    )
  end

  if suffixEval and suffixEval.targetPrice and suffixEval.targetPrice > 0 then
    local tCol = suffixEval.tier == "S" and "|cff2ecc71[S-Tier]|r" or "|cfff5a623[A-Tier]|r"
    tooltip:AddDoubleLine(
      string.format("  Suffix Flip %s:", tCol),
      string.format("~%s |cff8f96a8(%s)|r", NS:FormatMoney(suffixEval.targetPrice), suffixEval.suffixShort)
    )
  end

  -- Recommendation badge with exact delta over vendor
  local flipNet = (suffixEval and suffixEval.targetPrice) and (math.floor(suffixEval.targetPrice * activeCut + 0.5) - estDeposit) or 0
  if deVal > 0 or ahGross > 0 or vendVal > 0 or flipNet > 0 then
    local badge = "|cffc7c7cf[VENDOR]|r"
    if flipNet > ahNet and flipNet > deVal and flipNet > vendVal then
      local diff = flipNet - vendVal
      badge = string.format("|cff2ecc71[FLIP / POST AH]|r |cff2ecc71(+%s suffix est)|r", NS:FormatMoneyPlain(diff))
    elseif deVal > vendVal and deVal >= ahNet and deVal > 0 then
      local diff = deVal - vendVal
      badge = string.format("|cffa335ee[DISENCHANT]|r |cff2ecc71(+%s vs vendor)|r", NS:FormatMoneyPlain(diff))
    elseif ahNet > vendVal and ahNet > deVal then
      local diff = ahNet - vendVal
      badge = string.format("|cff2ecc71[POST AH]|r |cff2ecc71(+%s vs vendor)|r", NS:FormatMoneyPlain(diff))
    elseif ahGross > 0 and ahNet <= vendVal then
      local diff = vendVal - ahNet
      badge = string.format("|cffc7c7cf[VENDOR]|r |cffff8074(-%s on AH)|r", NS:FormatMoneyPlain(diff))
    end
    tooltip:AddDoubleLine("  Recommended:", badge)
  end

  if #others > 0 then
    tooltip:AddDoubleLine("  Other AH:", "|cff5dade2" .. table.concat(others, "  |  ") .. "|r")
  end

  if wl and wl.max and wl.max > 0 then
    tooltip:AddDoubleLine("  Watchlist Target:", "|cffffd100<= " .. NS:FormatMoneyPlain(wl.max) .. "|r")
  end

  if invTotal > 0 and #invRows > 0 then
    tooltip:AddDoubleLine("  |cffffd100Inventory:|r", string.format("|cffffffffTotal: %d|r", invTotal))
    for _, row in ipairs(invRows) do
      local hex = NS.Inventory:GetClassColorHex(row.class)
      local breakdown = NS.Inventory:FormatRowBreakdown(row)
      tooltip:AddDoubleLine(
        string.format("    |cff%s%s|r", hex, row.name),
        string.format("|cffffffff%d|r |cff8f96a8(%s)|r", row.total, breakdown)
      )
    end
  end

  tooltip:Show()
end

function NS:InitTooltips()
  -- Modern Retail / WoW Forever tooltip post-call API
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
      and _G.Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
    pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tooltip, data)
      if tooltip == GameTooltip or tooltip == ItemRefTooltip then
        AddGoblinPiTooltip(tooltip, data)
      end
    end)
  end
  -- Legacy Classic script hook (guarded by HasScript so WoW Forever never throws)
  for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
    if tt and tt.HasScript and tt:HasScript("OnTooltipSetItem") and tt.HookScript then
      pcall(tt.HookScript, tt, "OnTooltipSetItem", AddGoblinPiTooltip)
    end
  end
end
