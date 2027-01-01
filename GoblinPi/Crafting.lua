local _, NS = ...

-- GoblinPi Crafting Profit Calculator (Live AH prices + Cross-Alt Reagent Stock)
local Crafting = {}
NS.Crafting = Crafting

-- Curated Classic / WoW Forever high-demand profitable recipes
-- Each recipe: { id = outItemId, name = ..., prof = ..., outQty = 1, mats = { { id, qty, name }, ... } }
Crafting.RECIPES = {
  -- Tailoring
  { id = 14046, name = "Runecloth Bag", prof = "Tailoring", outQty = 1, mats = {
    { id = 14048, qty = 5, name = "Bolt of Runecloth" },
    { id = 8170,  qty = 2, name = "Rugged Leather" },
    { id = 14341, qty = 1, name = "Rune Thread" },
  }},
  { id = 14048, name = "Bolt of Runecloth", prof = "Tailoring", outQty = 1, mats = {
    { id = 14047, qty = 5, name = "Runecloth" },
  }},
  { id = 14342, name = "Mooncloth", prof = "Tailoring", outQty = 1, mats = {
    { id = 14256, qty = 2, name = "Felcloth" },
  }},
  { id = 14155, name = "Mooncloth Bag", prof = "Tailoring", outQty = 1, mats = {
    { id = 14048, qty = 4, name = "Bolt of Runecloth" },
    { id = 14342, qty = 1, name = "Mooncloth" },
    { id = 14341, qty = 1, name = "Rune Thread" },
  }},
  { id = 10050, name = "Mageweave Bag", prof = "Tailoring", outQty = 1, mats = {
    { id = 4339,  qty = 4, name = "Bolt of Mageweave" },
    { id = 8343,  qty = 2, name = "Heavy Silken Thread" },
  }},
  { id = 18407, name = "Felcloth Gloves", prof = "Tailoring", outQty = 1, mats = {
    { id = 14048, qty = 4, name = "Bolt of Runecloth" },
    { id = 14256, qty = 4, name = "Felcloth" },
    { id = 12662, qty = 4, name = "Demonic Rune" },
    { id = 14341, qty = 2, name = "Rune Thread" },
  }},
  { id = 13863, name = "Runecloth Gloves", prof = "Tailoring", outQty = 1, mats = {
    { id = 14048, qty = 4, name = "Bolt of Runecloth" },
    { id = 8170,  qty = 4, name = "Rugged Leather" },
    { id = 14341, qty = 1, name = "Rune Thread" },
  }},
  { id = 14156, name = "Bottomless Bag", prof = "Tailoring", outQty = 1, mats = {
    { id = 14048, qty = 8, name = "Bolt of Runecloth" },
    { id = 14342, qty = 12, name = "Mooncloth" },
    { id = 11382, qty = 2, name = "Core Leather" },
    { id = 14344, qty = 2, name = "Large Brilliant Shard" },
  }},

  -- Alchemy
  { id = 13444, name = "Major Mana Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 13463, qty = 3, name = "Dreamfoil" },
    { id = 13467, qty = 2, name = "Icecap" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13446, name = "Major Healing Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 13464, qty = 2, name = "Golden Sansam" },
    { id = 13465, qty = 1, name = "Mountain Silversage" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13452, name = "Elixir of the Mongoose", prof = "Alchemy", outQty = 1, mats = {
    { id = 13465, qty = 2, name = "Mountain Silversage" },
    { id = 13466, qty = 2, name = "Plaguebloom" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13457, name = "Greater Fire Protection Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 7068,  qty = 1, name = "Elemental Fire" },
    { id = 13463, qty = 1, name = "Dreamfoil" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13458, name = "Greater Nature Protection Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 7067,  qty = 1, name = "Elemental Earth" },
    { id = 13463, qty = 1, name = "Dreamfoil" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13459, name = "Greater Shadow Protection Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 3824,  qty = 1, name = "Shadow Oil" },
    { id = 13463, qty = 1, name = "Dreamfoil" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 5634, name = "Free Action Potion", prof = "Alchemy", outQty = 1, mats = {
    { id = 6370,  qty = 2, name = "Blackmouth Oil" },
    { id = 3820,  qty = 1, name = "Stranglekelp" },
    { id = 3372,  qty = 1, name = "Leaded Vial" },
  }},
  { id = 13512, name = "Flask of Supreme Power", prof = "Alchemy", outQty = 1, mats = {
    { id = 13463, qty = 30, name = "Dreamfoil" },
    { id = 13465, qty = 10, name = "Mountain Silversage" },
    { id = 13468, qty = 1, name = "Black Lotus" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 13510, name = "Flask of the Titans", prof = "Alchemy", outQty = 1, mats = {
    { id = 8838,  qty = 30, name = "Gromsblood" },
    { id = 13423, qty = 10, name = "Stonescale Oil" },
    { id = 13468, qty = 1, name = "Black Lotus" },
    { id = 8925,  qty = 1, name = "Crystal Vial" },
  }},
  { id = 12360, name = "Arcanite Bar (Transmute)", prof = "Alchemy", outQty = 1, mats = {
    { id = 12359, qty = 1, name = "Thorium Bar" },
    { id = 12363, qty = 1, name = "Arcane Crystal" },
  }},

  -- Blacksmithing
  { id = 12404, name = "Dense Sharpening Stone", prof = "Blacksmithing", outQty = 1, mats = {
    { id = 12365, qty = 1, name = "Dense Stone" },
  }},
  { id = 12643, name = "Dense Weightstone", prof = "Blacksmithing", outQty = 1, mats = {
    { id = 12365, qty = 1, name = "Dense Stone" },
    { id = 14047, qty = 1, name = "Runecloth" },
  }},
  { id = 12645, name = "Thorium Shield Spike", prof = "Blacksmithing", outQty = 1, mats = {
    { id = 12359, qty = 4, name = "Thorium Bar" },
    { id = 12809, qty = 4, name = "Dense Grinding Stone" },
    { id = 7076,  qty = 2, name = "Essence of Earth" },
  }},
  { id = 7969, name = "Mithril Spurs", prof = "Blacksmithing", outQty = 1, mats = {
    { id = 3860,  qty = 4, name = "Mithril Bar" },
    { id = 7912,  qty = 3, name = "Solid Grinding Stone" },
  }},
  { id = 12640, name = "Lionheart Helm", prof = "Blacksmithing", outQty = 1, mats = {
    { id = 12359, qty = 80, name = "Thorium Bar" },
    { id = 12360, qty = 12, name = "Arcanite Bar" },
    { id = 12800, qty = 40, name = "Wicked Claw" },
    { id = 12361, qty = 10, name = "Blue Sapphire" },
    { id = 12364, qty = 4, name = "Azerothian Diamond" },
  }},

  -- Engineering
  { id = 10646, name = "Goblin Sapper Charge", prof = "Engineering", outQty = 1, mats = {
    { id = 4338,  qty = 1, name = "Mageweave Cloth" },
    { id = 10505, qty = 3, name = "Solid Blasting Powder" },
    { id = 10561, qty = 1, name = "Unstable Trigger" },
  }},
  { id = 18641, name = "Dense Dynamite", prof = "Engineering", outQty = 2, mats = {
    { id = 15992, qty = 2, name = "Dense Blasting Powder" },
    { id = 14047, qty = 3, name = "Runecloth" },
  }},

  -- Leatherworking
  { id = 15063, name = "Devilsaur Gauntlets", prof = "Leatherworking", outQty = 1, mats = {
    { id = 8170,  qty = 30, name = "Rugged Leather" },
    { id = 15417, qty = 8, name = "Devilsaur Leather" },
    { id = 14341, qty = 1, name = "Rune Thread" },
  }},
  { id = 15062, name = "Devilsaur Leggings", prof = "Leatherworking", outQty = 1, mats = {
    { id = 8170,  qty = 30, name = "Rugged Leather" },
    { id = 15417, qty = 14, name = "Devilsaur Leather" },
    { id = 14341, qty = 1, name = "Rune Thread" },
  }},
  { id = 15564, name = "Rugged Armor Kit", prof = "Leatherworking", outQty = 1, mats = {
    { id = 8170,  qty = 5, name = "Rugged Leather" },
  }},
  { id = 15407, name = "Cured Rugged Hide", prof = "Leatherworking", outQty = 1, mats = {
    { id = 8171,  qty = 1, name = "Rugged Hide" },
    { id = 15409, qty = 1, name = "Refined Deeprock Salt" },
  }},
}

-- Vendor fallback prices for common thread/vial reagents not always on AH
local VENDOR_MAT_PRICE = {
  [14341] = 5000,  -- Rune Thread (50s)
  [8343]  = 2000,  -- Heavy Silken Thread (20s)
  [8925]  = 500,   -- Crystal Vial (5s)
  [3372]  = 40,    -- Leaded Vial (40c)
}

local function GetUnitPrice(itemId)
  local mp = (NS.GetMarketPrice and NS:GetMarketPrice(itemId)) or 0
  if mp and mp > 0 then return mp, true end
  if VENDOR_MAT_PRICE[itemId] then return VENDOR_MAT_PRICE[itemId], false end
  return 0, false
end

function Crafting:EvaluateAll(profFilter, onlyProfitable)
  local ahCut = (NS.GetActiveFaction and NS:GetActiveFaction() == "Neutral") and (NS.NEUTRAL_AH_CUT or 0.85) or (NS.AH_CUT or 0.95)
  local out = {}
  local seenOut = {}

  -- 1. Evaluate curated recipes with live prices & cross-alt inventory
  for _, r in ipairs(self.RECIPES) do
    if not profFilter or profFilter == "All" or r.prof == profFilter then
      local saleUnit = (NS.GetMarketPrice and NS:GetMarketPrice(r.id)) or 0
      local grossSale = saleUnit * (r.outQty or 1)
      local netSale = math.floor(grossSale * ahCut)
      local craftCost = 0
      local missingPrice = (saleUnit <= 0)
      local craftable = 999999
      local matDetails = {}

      for _, m in ipairs(r.mats) do
        local uPrice = GetUnitPrice(m.id)
        if uPrice <= 0 then missingPrice = true end
        craftCost = craftCost + uPrice * m.qty

        local owned = 0
        if NS.Inventory and NS.Inventory.GetItemSummary then
          local _, grandTot = NS.Inventory:GetItemSummary(m.id)
          owned = grandTot or 0
        end
        local canMake = math.floor(owned / math.max(1, m.qty))
        if canMake < craftable then craftable = canMake end

        matDetails[#matDetails + 1] = {
          id = m.id,
          name = m.name,
          req = m.qty,
          owned = owned,
          unitPrice = uPrice,
          totalPrice = uPrice * m.qty,
        }
      end
      if craftable == 999999 then craftable = 0 end

      local profit = netSale - craftCost
      local roi = (craftCost > 0) and ((profit / craftCost) * 100) or 0
      if (not onlyProfitable) or (not missingPrice and profit > 0) then
        seenOut[r.id] = true
        out[#out + 1] = {
          id = r.id,
          name = r.name,
          prof = r.prof,
          outQty = r.outQty or 1,
          cost = craftCost,
          sale = grossSale,
          netSale = netSale,
          profit = profit,
          roi = roi,
          craftable = craftable,
          missingPrice = missingPrice,
          mats = matDetails,
        }
      end
    end
  end

  -- 2. Merge any extra recipes synced from Raspberry Pi PriceData.lua
  local fac = NS.GetActiveFaction and NS:GetActiveFaction() or "Horde"
  local ft = NS.GetFactionTable and NS:GetFactionTable(fac)
  local piRecipes = (ft and ft.recipes) or (_G.GoblinPi_PriceData and _G.GoblinPi_PriceData.recipes)
  if type(piRecipes) == "table" then
    for _, pr in pairs(piRecipes) do
      local outId = tonumber(pr.out) or 0
      if outId > 0 and not seenOut[outId] then
        local prof = pr.prof or "Other"
        if not profFilter or profFilter == "All" or prof == profFilter then
          local profit = tonumber(pr.profit) or 0
          if (not onlyProfitable) or profit > 0 then
            out[#out + 1] = {
              id = outId,
              name = pr.name or ("Item #" .. outId),
              prof = prof,
              outQty = 1,
              cost = tonumber(pr.cost) or 0,
              sale = tonumber(pr.sale) or 0,
              netSale = math.floor((tonumber(pr.sale) or 0) * ahCut),
              profit = profit,
              roi = tonumber(pr.roi) or 0,
              craftable = 0,
              missingPrice = false,
              mats = {},
            }
          end
        end
      end
    end
  end

  table.sort(out, function(a, b)
    if a.missingPrice ~= b.missingPrice then return not a.missingPrice end
    if a.profit ~= b.profit then return a.profit > b.profit end
    return (a.name or "") < (b.name or "")
  end)

  return out
end
