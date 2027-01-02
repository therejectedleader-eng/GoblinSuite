local _, NS = ...

local Travel = {}
NS.Travel = Travel

-- Zone metadata covering Classic + WoW Forever mapIDs
-- cont: "EK" (Eastern Kingdoms) or "KAL" (Kalimdor)
-- region: north_ek / mid_ek / south_ek / north_kal / mid_kal / south_kal
Travel.ZONES = {
  -- Eastern Kingdoms: North
  [1420] = {
    name = "Tirisfal Glades", cont = "EK", region = "north_ek",
    fpHorde = { name = "Undercity", mapID = 1458, x = 0.633, y = 0.485 },
    fpAlliance = { name = "Chillwind Camp (WPL)", mapID = 1422, x = 0.429, y = 0.851 },
  },
  [1458] = {
    name = "Undercity", cont = "EK", region = "north_ek",
    fpHorde = { name = "Undercity", mapID = 1458, x = 0.633, y = 0.485 },
    fpAlliance = { name = "Chillwind Camp (WPL)", mapID = 1422, x = 0.429, y = 0.851 },
  },
  [1421] = {
    name = "Silverpine Forest", cont = "EK", region = "north_ek",
    fpHorde = { name = "The Sepulcher", mapID = 1421, x = 0.456, y = 0.426 },
    fpAlliance = { name = "Southshore (Hillsbrad)", mapID = 1424, x = 0.493, y = 0.523 },
  },
  [1424] = {
    name = "Hillsbrad Foothills", cont = "EK", region = "north_ek",
    fpHorde = { name = "Tarren Mill", mapID = 1424, x = 0.601, y = 0.186 },
    fpAlliance = { name = "Southshore", mapID = 1424, x = 0.493, y = 0.523 },
  },
  [1416] = {
    name = "Alterac Mountains", cont = "EK", region = "north_ek",
    fpHorde = { name = "Tarren Mill (Hillsbrad)", mapID = 1424, x = 0.601, y = 0.186 },
    fpAlliance = { name = "Southshore (Hillsbrad)", mapID = 1424, x = 0.493, y = 0.523 },
  },
  [1422] = {
    name = "Western Plaguelands", cont = "EK", region = "north_ek",
    fpHorde = { name = "Undercity (Tirisfal)", mapID = 1458, x = 0.633, y = 0.485 },
    fpAlliance = { name = "Chillwind Camp", mapID = 1422, x = 0.429, y = 0.851 },
  },
  [1423] = {
    name = "Eastern Plaguelands", cont = "EK", region = "north_ek",
    fpHorde = { name = "Light's Hope Chapel", mapID = 1423, x = 0.802, y = 0.570 },
    fpAlliance = { name = "Light's Hope Chapel", mapID = 1423, x = 0.816, y = 0.593 },
  },
  [1425] = {
    name = "The Hinterlands", cont = "EK", region = "north_ek",
    fpHorde = { name = "Revantusk Village", mapID = 1425, x = 0.817, y = 0.818 },
    fpAlliance = { name = "Aerie Peak", mapID = 1425, x = 0.111, y = 0.462 },
  },
  [1417] = {
    name = "Arathi Highlands", cont = "EK", region = "north_ek",
    fpHorde = { name = "Hammerfall", mapID = 1417, x = 0.730, y = 0.327 },
    fpAlliance = { name = "Refuge Pointe", mapID = 1417, x = 0.458, y = 0.461 },
  },

  -- Eastern Kingdoms: Mid
  [1437] = {
    name = "Wetlands", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Hammerfall (Arathi)", mapID = 1417, x = 0.730, y = 0.327 },
    fpAlliance = { name = "Menethil Harbor", mapID = 1437, x = 0.095, y = 0.597 },
  },
  [1426] = {
    name = "Dun Morogh", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Kargath (Badlands)", mapID = 1418, x = 0.040, y = 0.448 },
    fpAlliance = { name = "Ironforge", mapID = 1455, x = 0.555, y = 0.478 },
  },
  [1455] = {
    name = "Ironforge", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Kargath (Badlands)", mapID = 1418, x = 0.040, y = 0.448 },
    fpAlliance = { name = "Ironforge", mapID = 1455, x = 0.555, y = 0.478 },
  },
  [1432] = {
    name = "Loch Modan", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Kargath (Badlands)", mapID = 1418, x = 0.040, y = 0.448 },
    fpAlliance = { name = "Thelsamar", mapID = 1432, x = 0.339, y = 0.509 },
  },
  [1418] = {
    name = "Badlands", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Kargath", mapID = 1418, x = 0.040, y = 0.448 },
    fpAlliance = { name = "Thelsamar (Loch Modan)", mapID = 1432, x = 0.339, y = 0.509 },
  },
  [1427] = {
    name = "Searing Gorge", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Thorium Point", mapID = 1427, x = 0.348, y = 0.308 },
    fpAlliance = { name = "Thorium Point", mapID = 1427, x = 0.379, y = 0.308 },
  },
  [1428] = {
    name = "Burning Steppes", cont = "EK", region = "mid_ek",
    fpHorde = { name = "Flame Crest", mapID = 1428, x = 0.656, y = 0.242 },
    fpAlliance = { name = "Morgan's Vigil", mapID = 1428, x = 0.843, y = 0.683 },
  },

  -- Eastern Kingdoms: South
  [1429] = {
    name = "Elwynn Forest", cont = "EK", region = "south_ek",
    fpHorde = { name = "Grom'gol Base Camp (STV)", mapID = 1434, x = 0.325, y = 0.294 },
    fpAlliance = { name = "Stormwind City", mapID = 1453, x = 0.663, y = 0.621 },
  },
  [1453] = {
    name = "Stormwind City", cont = "EK", region = "south_ek",
    fpHorde = { name = "Grom'gol (STV)", mapID = 1434, x = 0.325, y = 0.294 },
    fpAlliance = { name = "Stormwind City", mapID = 1453, x = 0.663, y = 0.621 },
  },
  [1436] = {
    name = "Westfall", cont = "EK", region = "south_ek",
    fpHorde = { name = "Grom'gol (STV)", mapID = 1434, x = 0.325, y = 0.294 },
    fpAlliance = { name = "Sentinel Hill", mapID = 1436, x = 0.565, y = 0.526 },
  },
  [1433] = {
    name = "Redridge Mountains", cont = "EK", region = "south_ek",
    fpHorde = { name = "Flame Crest (Burning Steppes)", mapID = 1428, x = 0.656, y = 0.242 },
    fpAlliance = { name = "Lakeshire", mapID = 1433, x = 0.306, y = 0.594 },
  },
  [1431] = {
    name = "Duskwood", cont = "EK", region = "south_ek",
    fpHorde = { name = "Grom'gol (STV)", mapID = 1434, x = 0.325, y = 0.294 },
    fpAlliance = { name = "Darkshire", mapID = 1431, x = 0.775, y = 0.443 },
  },
  [1430] = {
    name = "Deadwind Pass", cont = "EK", region = "south_ek",
    fpHorde = { name = "Stonard (Swamp of Sorrows)", mapID = 1435, x = 0.461, y = 0.548 },
    fpAlliance = { name = "Darkshire (Duskwood)", mapID = 1431, x = 0.775, y = 0.443 },
  },
  [1435] = {
    name = "Swamp of Sorrows", cont = "EK", region = "south_ek",
    fpHorde = { name = "Stonard", mapID = 1435, x = 0.461, y = 0.548 },
    fpAlliance = { name = "Nethergarde Keep (Blasted Lands)", mapID = 1419, x = 0.655, y = 0.243 },
  },
  [1419] = {
    name = "Blasted Lands", cont = "EK", region = "south_ek",
    fpHorde = { name = "Stonard (Swamp of Sorrows)", mapID = 1435, x = 0.461, y = 0.548 },
    fpAlliance = { name = "Nethergarde Keep", mapID = 1419, x = 0.655, y = 0.243 },
  },
  [1434] = {
    name = "Stranglethorn Vale", cont = "EK", region = "south_ek",
    fpHorde = { name = "Grom'gol Base Camp", mapID = 1434, x = 0.325, y = 0.294 },
    fpAlliance = { name = "Booty Bay", mapID = 1434, x = 0.275, y = 0.778 },
  },
  [2548] = {
    name = "Riverglades", cont = "EK", region = "south_ek",
    fpHorde = { name = "Rog'mar", mapID = 2548, x = 0.596, y = 0.450 },
    fpAlliance = { name = "Farholde Keep", mapID = 2548, x = 0.606, y = 0.816 },
  },

  -- Kalimdor: North
  [1438] = {
    name = "Teldrassil", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Zoram'gar (Ashenvale)", mapID = 1440, x = 0.122, y = 0.338 },
    fpAlliance = { name = "Rut'theran Village", mapID = 1438, x = 0.584, y = 0.940 },
  },
  [1457] = {
    name = "Darnassus", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Zoram'gar (Ashenvale)", mapID = 1440, x = 0.122, y = 0.338 },
    fpAlliance = { name = "Rut'theran Village (Teldrassil)", mapID = 1438, x = 0.584, y = 0.940 },
  },
  [1439] = {
    name = "Darkshore", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Zoram'gar (Ashenvale)", mapID = 1440, x = 0.122, y = 0.338 },
    fpAlliance = { name = "Auberdine", mapID = 1439, x = 0.363, y = 0.456 },
  },
  [1448] = {
    name = "Felwood", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Bloodvenom Post", mapID = 1448, x = 0.344, y = 0.540 },
    fpAlliance = { name = "Talonbranch Glade", mapID = 1448, x = 0.625, y = 0.242 },
  },
  [1450] = {
    name = "Moonglade", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Moonglade (Horde)", mapID = 1450, x = 0.321, y = 0.666 },
    fpAlliance = { name = "Moonglade (Alliance)", mapID = 1450, x = 0.481, y = 0.674 },
  },
  [1452] = {
    name = "Winterspring", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Everlook", mapID = 1452, x = 0.605, y = 0.363 },
    fpAlliance = { name = "Everlook", mapID = 1452, x = 0.623, y = 0.366 },
  },
  [2482] = {
    name = "Mount Hyjal", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Everlook (Winterspring)", mapID = 1452, x = 0.605, y = 0.363 },
    fpAlliance = { name = "Everlook (Winterspring)", mapID = 1452, x = 0.623, y = 0.366 },
  },
  [1440] = {
    name = "Ashenvale", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Zoram'gar Outpost", mapID = 1440, x = 0.122, y = 0.338 },
    fpAlliance = { name = "Astranaar", mapID = 1440, x = 0.344, y = 0.480 },
  },
  [1447] = {
    name = "Azshara", cont = "KAL", region = "north_kal",
    fpHorde = { name = "Valormok", mapID = 1447, x = 0.220, y = 0.496 },
    fpAlliance = { name = "Talrendis Point", mapID = 1447, x = 0.119, y = 0.776 },
  },

  -- Kalimdor: Mid
  [1411] = {
    name = "Durotar", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Orgrimmar", mapID = 1454, x = 0.452, y = 0.639 },
    fpAlliance = { name = "Ratchet (Barrens)", mapID = 1413, x = 0.631, y = 0.372 },
  },
  [1454] = {
    name = "Orgrimmar", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Orgrimmar", mapID = 1454, x = 0.452, y = 0.639 },
    fpAlliance = { name = "Ratchet (Barrens)", mapID = 1413, x = 0.631, y = 0.372 },
  },
  [1412] = {
    name = "Mulgore", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Thunder Bluff", mapID = 1456, x = 0.470, y = 0.498 },
    fpAlliance = { name = "Ratchet (Barrens)", mapID = 1413, x = 0.631, y = 0.372 },
  },
  [1456] = {
    name = "Thunder Bluff", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Thunder Bluff", mapID = 1456, x = 0.470, y = 0.498 },
    fpAlliance = { name = "Ratchet (Barrens)", mapID = 1413, x = 0.631, y = 0.372 },
  },
  [1413] = {
    name = "The Barrens", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Crossroads", mapID = 1413, x = 0.515, y = 0.303 },
    fpAlliance = { name = "Ratchet", mapID = 1413, x = 0.631, y = 0.372 },
  },
  [1442] = {
    name = "Stonetalon Mountains", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Sun Rock Retreat", mapID = 1442, x = 0.451, y = 0.598 },
    fpAlliance = { name = "Stonetalon Peak", mapID = 1442, x = 0.364, y = 0.072 },
  },
  [1443] = {
    name = "Desolace", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Shadowprey Village", mapID = 1443, x = 0.216, y = 0.741 },
    fpAlliance = { name = "Nijel's Point", mapID = 1443, x = 0.647, y = 0.105 },
  },
  [1445] = {
    name = "Dustwallow Marsh", cont = "KAL", region = "mid_kal",
    fpHorde = { name = "Brackenwall Village", mapID = 1445, x = 0.356, y = 0.319 },
    fpAlliance = { name = "Theramore Isle", mapID = 1445, x = 0.675, y = 0.513 },
  },

  -- Kalimdor: South
  [1441] = {
    name = "Thousand Needles", cont = "KAL", region = "south_kal",
    fpHorde = { name = "Freewind Post", mapID = 1441, x = 0.451, y = 0.491 },
    fpAlliance = { name = "Gadgetzan (Tanaris)", mapID = 1446, x = 0.510, y = 0.293 },
  },
  [1444] = {
    name = "Feralas", cont = "KAL", region = "south_kal",
    fpHorde = { name = "Camp Mojache", mapID = 1444, x = 0.754, y = 0.444 },
    fpAlliance = { name = "Feathermoon Stronghold", mapID = 1444, x = 0.302, y = 0.432 },
  },
  [1446] = {
    name = "Tanaris", cont = "KAL", region = "south_kal",
    fpHorde = { name = "Gadgetzan", mapID = 1446, x = 0.516, y = 0.255 },
    fpAlliance = { name = "Gadgetzan", mapID = 1446, x = 0.510, y = 0.293 },
  },
  [1449] = {
    name = "Un'Goro Crater", cont = "KAL", region = "south_kal",
    fpHorde = { name = "Marshal's Refuge", mapID = 1449, x = 0.452, y = 0.058 },
    fpAlliance = { name = "Marshal's Refuge", mapID = 1449, x = 0.452, y = 0.058 },
  },
  [1451] = {
    name = "Silithus", cont = "KAL", region = "south_kal",
    fpHorde = { name = "Cenarion Hold", mapID = 1451, x = 0.487, y = 0.367 },
    fpAlliance = { name = "Cenarion Hold", mapID = 1451, x = 0.506, y = 0.345 },
  },
}

-- Transit hub waypoints (Zeppelins, Boats, Tram, Teleporter)
Travel.TRANSIT = {
  ORG_TO_UC = { mapID = 1411, x = 0.508, y = 0.138, label = "Orgrimmar -> Undercity Zeppelin" },
  ORG_TO_GG = { mapID = 1411, x = 0.506, y = 0.126, label = "Orgrimmar -> Grom'gol Zeppelin" },
  UC_TO_ORG = { mapID = 1420, x = 0.606, y = 0.588, label = "Undercity -> Orgrimmar Zeppelin" },
  GG_TO_ORG = { mapID = 1434, x = 0.314, y = 0.296, label = "Grom'gol -> Orgrimmar Zeppelin" },
  RATCHET_BOAT = { mapID = 1413, x = 0.636, y = 0.386, label = "Ratchet -> Booty Bay Boat" },
  BB_BOAT = { mapID = 1434, x = 0.258, y = 0.730, label = "Booty Bay -> Ratchet Boat" },
  MENETHIL_THERAMORE = { mapID = 1437, x = 0.050, y = 0.635, label = "Menethil -> Theramore Boat" },
  THERAMORE_MENETHIL = { mapID = 1445, x = 0.716, y = 0.564, label = "Theramore -> Menethil Boat" },
  MENETHIL_AUBERDINE = { mapID = 1437, x = 0.048, y = 0.571, label = "Menethil -> Auberdine Boat" },
  AUBERDINE_MENETHIL = { mapID = 1439, x = 0.324, y = 0.438, label = "Auberdine -> Menethil Boat" },
  SW_TRAM = { mapID = 1453, x = 0.640, y = 0.082, label = "Deeprun Tram -> Ironforge" },
  IF_TRAM = { mapID = 1455, x = 0.768, y = 0.512, label = "Deeprun Tram -> Stormwind" },
  GNOMER_TELE = { mapID = 1434, x = 0.275, y = 0.775, label = "Scooty's Gnomeregan Teleporter (Booty Bay)" },
  HYJAL_PASS = { mapID = 1452, x = 0.498, y = 0.472, label = "Darkwhisper Gorge -> Mount Hyjal" },
  POWDERFUSE_STEAMWHEEDLE = { mapID = 2548, x = 0.745, y = 0.560, label = "Powderfuse Port -> Tanaris Boat" },
  STEAMWHEEDLE_POWDERFUSE = { mapID = 1446, x = 0.672, y = 0.239, label = "Steamwheedle -> Riverglades Boat" },
}

-- Paired city <-> home-zone maps treated as direct ride (no FP needed)
local HOME_PAIRS = {
  [1458] = 1420, [1420] = 1458, -- Undercity <-> Tirisfal Glades
  [1454] = 1411, [1411] = 1454, -- Orgrimmar <-> Durotar
  [1455] = 1426, [1426] = 1455, -- Ironforge <-> Dun Morogh
  [1453] = 1429, [1429] = 1453, -- Stormwind <-> Elwynn Forest
}

local BIND_MAP_MATCHES = {
  { pat = "orgrimmar", mapID = 1454 },
  { pat = "undercity", mapID = 1458 },
  { pat = "brill", mapID = 1420 },
  { pat = "thunder bluff", mapID = 1456 },
  { pat = "kargath", mapID = 1418 },
  { pat = "grom'gol", mapID = 1434 },
  { pat = "booty bay", mapID = 1434 },
  { pat = "crossroads", mapID = 1413 },
  { pat = "ratchet", mapID = 1413 },
  { pat = "gadgetzan", mapID = 1446 },
  { pat = "light's hope", mapID = 1423 },
  { pat = "stormwind", mapID = 1453 },
  { pat = "ironforge", mapID = 1455 },
  { pat = "darnassus", mapID = 1457 },
  { pat = "menethil", mapID = 1437 },
  { pat = "theramore", mapID = 1445 },
  { pat = "everlook", mapID = 1452 },
  { pat = "tarren mill", mapID = 1424 },
  { pat = "camp mojache", mapID = 1444 },
  { pat = "feathermoon", mapID = 1444 },
  { pat = "darkshire", mapID = 1431 },
  { pat = "southshore", mapID = 1424 },
  { pat = "stonard", mapID = 1435 },
  { pat = "brackenwall", mapID = 1445 },
  { pat = "flame crest", mapID = 1428 },
  { pat = "morgan's vigil", mapID = 1428 },
  { pat = "lakeshire", mapID = 1433 },
  { pat = "sentinel hill", mapID = 1436 },
  { pat = "auberdine", mapID = 1439 },
  { pat = "astranaar", mapID = 1440 },
  { pat = "shadowprey", mapID = 1443 },
  { pat = "nijel's point", mapID = 1443 },
  { pat = "marshal's refuge", mapID = 1449 },
  { pat = "cenarion hold", mapID = 1451 },
  { pat = "valormok", mapID = 1447 },
  { pat = "sepulcher", mapID = 1421 },
  { pat = "chillwind", mapID = 1422 },
  { pat = "thelsamar", mapID = 1432 },
  { pat = "revantusk", mapID = 1425 },
  { pat = "aerie peak", mapID = 1425 },
  { pat = "hammerfall", mapID = 1417 },
  { pat = "refuge pointe", mapID = 1417 },
  { pat = "sun rock", mapID = 1442 },
  { pat = "bloodvenom", mapID = 1448 },
  { pat = "talonbranch", mapID = 1448 },
  { pat = "splintertree", mapID = 1440 },
  { pat = "zoram'gar", mapID = 1440 },
  { pat = "camp taurajo", mapID = 1413 },
  { pat = "freewind", mapID = 1441 },
  { pat = "nethergarde", mapID = 1419 },
  { pat = "thorium point", mapID = 1427 },
  { pat = "rog'mar", mapID = 2548 },
  { pat = "farholde", mapID = 2548 },
  { pat = "powderfuse", mapID = 2548 },
}

local function GetCurrentMapAndName()
  local mapID = nil
  if C_Map and C_Map.GetBestMapForUnit then
    local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
    if ok and type(id) == "number" and id > 0 then
      mapID = id
    end
  end
  local name = nil
  if mapID and Travel.ZONES[mapID] then
    name = Travel.ZONES[mapID].name
  elseif mapID and C_Map and C_Map.GetMapInfo then
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    if ok and info and info.name then
      name = info.name
    end
  end
  if not name and _G.GetRealZoneText then
    local ok, z = pcall(_G.GetRealZoneText)
    if ok and type(z) == "string" and z ~= "" then
      name = z
    end
  end
  return mapID, name or (mapID and ("Map " .. tostring(mapID)) or "Unknown / Instance")
end

local function GetFactionFP(zoneInfo, fac)
  if not zoneInfo then return nil end
  if fac == "Alliance" then
    return zoneInfo.fpAlliance or zoneInfo.fpHorde
  end
  return zoneInfo.fpHorde or zoneInfo.fpAlliance
end

function Travel:GetHearthInfo()
  local bind = nil
  if _G.GetBindLocation then
    local ok, b = pcall(_G.GetBindLocation)
    if ok and type(b) == "string" and b ~= "" then
      bind = b
    end
  end
  if not bind then return nil end

  local ready = false
  local rem = 0
  local fn = (C_Container and C_Container.GetItemCooldown) or _G.GetItemCooldown
  if fn then
    local ok, start, duration, enable = pcall(fn, 6948)
    if ok and type(start) == "number" and type(duration) == "number" then
      if start == 0 or duration == 0 or enable == 0 then
        ready = true
        rem = 0
      else
        local now = (_G.GetTime and _G.GetTime()) or 0
        rem = math.max(0, (start + duration) - now)
        ready = (rem <= 1)
      end
    end
  end

  local bindLower = bind:lower()
  local bindMapID = nil
  for _, entry in ipairs(BIND_MAP_MATCHES) do
    if bindLower:find(entry.pat, 1, true) then
      bindMapID = entry.mapID
      break
    end
  end
  local bindZone = bindMapID and Travel.ZONES[bindMapID] or nil
  return {
    name = bind,
    mapID = bindMapID,
    cont = bindZone and bindZone.cont or nil,
    region = bindZone and bindZone.region or nil,
    ready = ready,
    remaining = rem,
  }
end

local function SameOrPairedZone(a, b)
  if not a or not b then return false end
  if a == b then return true end
  return HOME_PAIRS[a] == b
end

local function IsSouthOrMidEK(region)
  return region == "south_ek" or region == "mid_ek"
end

function Travel:GetZoneName(mapID)
  local z = mapID and Travel.ZONES[mapID]
  if z then return z.name end
  if mapID and C_Map and C_Map.GetMapInfo then
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    if ok and info and info.name then return info.name end
  end
  return "Zone " .. tostring(mapID or "?")
end

function Travel:GetContinentLabel(cont)
  if cont == "EK" then return "Eastern Kingdoms" end
  if cont == "KAL" then return "Kalimdor" end
  return "Unknown"
end

function Travel:ComputeRoute(dungeon)
  if not dungeon then return nil end

  local fac = NS:GetPlayerFaction()
  local isHorde = (fac ~= "Alliance")
  local cls = NS:GetPlayerClass()
  local curMap, curZoneName = GetCurrentMapAndName()
  local curZone = curMap and Travel.ZONES[curMap] or nil
  local curCont = curZone and curZone.cont or nil

  local destMap = dungeon.mapID
  local destZone = destMap and Travel.ZONES[destMap] or nil
  local destZoneName = (destZone and destZone.name) or dungeon.zone or self:GetZoneName(destMap)
  local destCont = destZone and destZone.cont or nil
  local destRegion = destZone and destZone.region or nil

  local detail = (isHorde and dungeon.detailHorde) or dungeon.detail or ""
  local entranceWP = {
    mapID = destMap,
    x = dungeon.x,
    y = dungeon.y,
    label = dungeon.label or (dungeon.name .. " Entrance"),
  }

  local legs = {}
  local firstWP = nil
  local function AddLeg(text, wp)
    table.insert(legs, { text = text, waypoint = wp })
    if not firstWP and wp then firstWP = wp end
  end

  local destFP = GetFactionFP(destZone, fac)
  local function GetDestCoordStr()
    return string.format("%.1f, %.1f", (dungeon.x or 0) * 100, (dungeon.y or 0) * 100)
  end

  -- 1. Optional Mage Teleport shortcut
  if cls == "MAGE" then
    if curCont ~= destCont then
      if isHorde then
        local city = (destCont == "EK") and "Undercity" or "Orgrimmar"
        AddLeg("|cff3fc7ebMage Shortcut:|r Teleport to " .. city .. " to skip transit.")
      else
        local city = (destCont == "EK") and "Ironforge/Stormwind" or "Darnassus"
        AddLeg("|cff3fc7ebMage Shortcut:|r Teleport to " .. city .. " to skip transit.")
      end
    elseif destMap == 1454 or destMap == 1458 or destMap == 1456 or destMap == 1453 or destMap == 1455 then
      if curMap ~= destMap then
        AddLeg("|cff3fc7ebMage Shortcut:|r Teleport directly to " .. destZoneName .. ".")
      end
    end
  end

  -- 2. Optional Hearthstone shortcut
  local hearth = self:GetHearthInfo()
  if hearth and hearth.ready then
    if hearth.mapID == destMap and curMap ~= destMap then
      AddLeg("|cff2ecc71Hearth Shortcut:|r Hearthstone to " .. hearth.name .. " (READY).")
    elseif curCont and destCont and hearth.cont == destCont and curCont ~= destCont then
      AddLeg("|cff2ecc71Hearth Shortcut:|r Hearthstone to " .. hearth.name .. " (" .. self:GetContinentLabel(destCont) .. ", READY).")
    end
  end

  -- 3. Special case: Gnomeregan Horde Teleporter from Booty Bay
  if dungeon.id == "gnomeregan" and isHorde then
    if curMap == 1434 then
      AddLeg("Use Scooty's Gnomeregan Teleporter in Booty Bay (27.5, 77.5) with Goblin Transponder.", Travel.TRANSIT.GNOMER_TELE)
    elseif curCont == "EK" then
      AddLeg("Fly from " .. curZoneName .. " to Booty Bay (Stranglethorn Vale).", { mapID = 1434, x = 0.269, y = 0.771, label = "Booty Bay FP" })
      AddLeg("Use Scooty's Gnomeregan Teleporter in Booty Bay (27.5, 77.5) — requires Goblin Transponder.", Travel.TRANSIT.GNOMER_TELE)
    else
      AddLeg("Take the boat from Ratchet to Booty Bay (63.6, 38.6).", Travel.TRANSIT.RATCHET_BOAT)
      AddLeg("Use Scooty's Gnomeregan Teleporter in Booty Bay (27.5, 77.5) — requires Goblin Transponder.", Travel.TRANSIT.GNOMER_TELE)
    end
    AddLeg("Fallback (no transponder): Ride from Kargath through Searing Gorge & Loch Modan into Dun Morogh (" .. GetDestCoordStr() .. ").", entranceWP)

  -- 4. Special case: Same zone or city <-> starter zone pair
  elseif SameOrPairedZone(curMap, destMap) then
    if dungeon.id == "hyjal_summit" or dungeon.id == "barrow_deeps" then
      AddLeg("Ride directly to " .. dungeon.name .. " in Mount Hyjal (" .. GetDestCoordStr() .. ").", entranceWP)
    else
      AddLeg("Ride/run directly to " .. dungeon.name .. " in " .. destZoneName .. " (" .. GetDestCoordStr() .. ").", entranceWP)
    end

  -- 5. Same continent, different zone
  elseif curCont and destCont and curCont == destCont then
    local usedTram = false
    if not isHorde then
      local curSW = (curMap == 1453 or curMap == 1429)
      local curIF = (curMap == 1455 or curMap == 1426)
      local dstSW = (destMap == 1453 or destMap == 1429)
      local dstIF = (destMap == 1455 or destMap == 1426)
      if curSW and dstIF then
        AddLeg("Take the Deeprun Tram from Stormwind Dwarven District to Ironforge.", Travel.TRANSIT.SW_TRAM)
        usedTram = true
      elseif curIF and dstSW then
        AddLeg("Take the Deeprun Tram from Ironforge Tinker Town to Stormwind.", Travel.TRANSIT.IF_TRAM)
        usedTram = true
      end
    end

    if not usedTram then
      if destMap == 1427 or destMap == 1428 then
        -- Blackrock Mountain special phrasing
        if destFP then
          AddLeg("Fly from " .. curZoneName .. " to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
        end
        AddLeg("Ride into Blackrock Mountain (" .. destZoneName .. " " .. GetDestCoordStr() .. ").", entranceWP)
      elseif destMap == 2482 then
        -- Mount Hyjal via Darkwhisper Gorge
        if destFP then
          AddLeg("Fly from " .. curZoneName .. " to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
        end
        AddLeg("Ride south through Darkwhisper Gorge (Winterspring 49.8, 47.2) into Mount Hyjal.", Travel.TRANSIT.HYJAL_PASS)
        AddLeg("Continue to " .. dungeon.name .. " (" .. GetDestCoordStr() .. ").", entranceWP)
      elseif destMap == 1445 and dungeon.id == "alcaz_prison" then
        if destFP then
          AddLeg("Fly from " .. curZoneName .. " to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
        end
        AddLeg("Swim or mount-jump northeast to Alcaz Island dock, then climb to the prison cellar (" .. GetDestCoordStr() .. ").", entranceWP)
      else
        if destFP and not SameOrPairedZone(curMap, destFP.mapID) then
          AddLeg("Fly from " .. curZoneName .. " to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
        end
        AddLeg("Ride to " .. dungeon.name .. " in " .. destZoneName .. " (" .. GetDestCoordStr() .. ").", entranceWP)
      end
    else
      AddLeg("Run to " .. dungeon.name .. " (" .. GetDestCoordStr() .. ").", entranceWP)
    end

  -- 6. Cross-continent OR unknown/instance location
  else
    local prefix = (curCont == nil) and "From capital hub: " or ""
    if destCont == "EK" then
      if isHorde then
        if IsSouthOrMidEK(destRegion) and destMap ~= 1420 and destMap ~= 1458 then
          if destRegion == "south_ek" then
            AddLeg(prefix .. "Take the Zeppelin from Orgrimmar to Grom'gol (Durotar 50.6, 12.6).", Travel.TRANSIT.ORG_TO_GG)
            if destMap ~= 1434 and destFP then
              AddLeg("Fly from Grom'gol to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
            end
          else
            AddLeg(prefix .. "Take the Zeppelin from Orgrimmar to Grom'gol (Durotar 50.6, 12.6) — or Ratchet->Booty Bay boat.", Travel.TRANSIT.ORG_TO_GG)
            if destFP then
              AddLeg("Fly from Grom'gol to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
            end
          end
        else
          AddLeg(prefix .. "Take the Zeppelin from Orgrimmar to Undercity (Durotar 50.8, 13.8).", Travel.TRANSIT.ORG_TO_UC)
          if destMap ~= 1420 and destMap ~= 1458 and destFP then
            AddLeg("Fly from Undercity to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        end
      else
        -- Alliance heading to Eastern Kingdoms
        if destRegion == "south_ek" and destMap == 1434 then
          AddLeg(prefix .. "Take the boat from Ratchet to Booty Bay (Barrens 63.6, 38.6).", Travel.TRANSIT.RATCHET_BOAT)
        else
          AddLeg(prefix .. "Take the boat from Auberdine (Darkshore 32.4, 43.8) or Theramore (Dustwallow 71.6, 56.4) to Menethil Harbor.", Travel.TRANSIT.AUBERDINE_MENETHIL)
          if destMap ~= 1437 and destFP then
            AddLeg("Fly from Menethil Harbor to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        end
      end
    elseif destCont == "KAL" then
      if isHorde then
        if destRegion == "south_kal" and (curMap == 1434 or (curZone and curZone.region == "south_ek")) then
          AddLeg(prefix .. "Take the boat from Booty Bay to Ratchet (STV 25.8, 73.0).", Travel.TRANSIT.BB_BOAT)
          if destFP then
            AddLeg("Fly from Ratchet/Crossroads to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        elseif curZone and curZone.region == "south_ek" then
          AddLeg(prefix .. "Take the Zeppelin from Grom'gol to Orgrimmar (STV 31.4, 29.6).", Travel.TRANSIT.GG_TO_ORG)
          if destMap ~= 1454 and destMap ~= 1411 and destFP then
            AddLeg("Fly from Orgrimmar to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        else
          AddLeg(prefix .. "Take the Zeppelin from Undercity to Orgrimmar (Tirisfal 60.6, 58.8).", Travel.TRANSIT.UC_TO_ORG)
          if destMap ~= 1454 and destMap ~= 1411 and destFP then
            AddLeg("Fly from Orgrimmar to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        end
      else
        -- Alliance heading to Kalimdor
        if destRegion == "north_kal" then
          AddLeg(prefix .. "Take the boat from Menethil Harbor to Auberdine (Wetlands 4.8, 57.1).", Travel.TRANSIT.MENETHIL_AUBERDINE)
          if destMap ~= 1439 and destFP then
            AddLeg("Fly from Auberdine to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        else
          AddLeg(prefix .. "Take the boat from Menethil Harbor to Theramore (Wetlands 5.0, 63.5).", Travel.TRANSIT.MENETHIL_THERAMORE)
          if destMap ~= 1445 and destFP then
            AddLeg("Fly from Theramore to " .. destFP.name .. ".", { mapID = destFP.mapID, x = destFP.x, y = destFP.y, label = destFP.name .. " FP" })
          end
        end
      end
    end

    if destMap == 2482 then
      AddLeg("Ride south through Darkwhisper Gorge (Winterspring 49.8, 47.2) into Mount Hyjal.", Travel.TRANSIT.HYJAL_PASS)
    end
    AddLeg("Head to " .. dungeon.name .. " entrance (" .. destZoneName .. " " .. GetDestCoordStr() .. ").", entranceWP)
  end

  if detail ~= "" then
    AddLeg("|cff8f96a8Portal:|r " .. detail, entranceWP)
  end

  -- Compact 1-line summary
  local summary
  if SameOrPairedZone(curMap, destMap) then
    summary = "Direct ride in " .. destZoneName .. " (" .. GetDestCoordStr() .. ")"
  elseif curCont and destCont and curCont == destCont and destFP then
    summary = "Fly -> " .. destFP.name .. " -> " .. destZoneName
  elseif destCont == "EK" then
    summary = (isHorde and (IsSouthOrMidEK(destRegion) and "Zep: Org->Grom'gol" or "Zep: Org->UC") or "Boat: -> Menethil")
      .. (destFP and (" -> " .. destFP.name) or "")
  elseif destCont == "KAL" then
    summary = (isHorde and "Zep: -> Orgrimmar" or (destRegion == "north_kal" and "Boat: -> Auberdine" or "Boat: -> Theramore"))
      .. (destFP and (" -> " .. destFP.name) or "")
  else
    summary = destZoneName .. " (" .. GetDestCoordStr() .. ")"
  end

  return {
    curMapID = curMap,
    curZoneName = curZoneName,
    curCont = curCont,
    destZoneName = destZoneName,
    destCont = destCont,
    summary = summary,
    legs = legs,
    firstWaypoint = firstWP or entranceWP,
    entranceWaypoint = entranceWP,
  }
end

function Travel:FormatRouteText(route)
  if not route then return "No route available." end
  local lines = {}
  table.insert(lines, string.format("|cffffd100From:|r %s  |cffffd100->|r  |cff5dade2%s|r", route.curZoneName or "?", route.destZoneName or "?"))
  for i, leg in ipairs(route.legs or {}) do
    table.insert(lines, string.format("|cffffd100%d.|r %s", i, leg.text))
  end
  return table.concat(lines, "\n")
end

Travel.activeGuidance = nil

local function IsPlayerOnTaxi()
  if type(_G.UnitOnTaxi) ~= "function" then return false end
  local ok, flying = pcall(_G.UnitOnTaxi, "player")
  if not ok or (type(_G.issecretvalue) == "function" and _G.issecretvalue(flying)) then return false end
  return flying == true or flying == 1
end

-- Giant zones with multiple Flight Masters (so intra-zone flights like Crossroads -> Camp Taurajo work!)
Travel.MULTI_FP_ZONES = {
  [1413] = { -- The Barrens
    Horde = {
      { name = "Crossroads", mapID = 1413, x = 0.515, y = 0.303 },
      { name = "Ratchet", mapID = 1413, x = 0.631, y = 0.372 },
      { name = "Camp Taurajo", mapID = 1413, x = 0.445, y = 0.592 },
    },
  },
  [1434] = { -- Stranglethorn Vale
    Horde = {
      { name = "Grom'gol Base Camp", mapID = 1434, x = 0.325, y = 0.294 },
      { name = "Booty Bay", mapID = 1434, x = 0.269, y = 0.771 },
    },
  },
  [1440] = { -- Ashenvale
    Horde = {
      { name = "Zoram'gar Outpost", mapID = 1440, x = 0.122, y = 0.338 },
      { name = "Splintertree Post", mapID = 1440, x = 0.732, y = 0.616 },
    },
  },
  [1444] = { -- Feralas
    Alliance = {
      { name = "Feathermoon Stronghold", mapID = 1444, x = 0.302, y = 0.432 },
      { name = "Thalanaar", mapID = 1444, x = 0.895, y = 0.459 },
    },
  },
}

local function GetNearestFactionFP(mapID, zoneInfo, fac, wx, wy, worldPosFn)
  local multi = mapID and Travel.MULTI_FP_ZONES[mapID]
  local list = multi and multi[fac == "Alliance" and "Alliance" or "Horde"]
  if list and #list > 1 and wx and wy and worldPosFn then
    local best, bestDist = nil, nil
    for _, fp in ipairs(list) do
      local fx, fy = worldPosFn(fp.mapID, fp.x, fp.y)
      if fx and fy then
        local dx, dy = fx - wx, fy - wy
        local d = dx * dx + dy * dy
        if not bestDist or d < bestDist then
          bestDist = d
          best = fp
        end
      end
    end
    if best then return best end
  end
  return GetFactionFP(zoneInfo, fac)
end

local function StripZoneSuffix(name)
  if type(name) ~= "string" then return "" end
  return name:gsub("%s*%b()%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function GetPointDist(px, py, mapID, x, y, worldPosFn)
  if not (px and py and mapID and x and y and worldPosFn) then return nil end
  local wx, wy = worldPosFn(mapID, x, y)
  if not (wx and wy) then return nil end
  local dx, dy = wx - px, wy - py
  return math.sqrt(dx * dx + dy * dy)
end

local function FmtYards(d)
  if not d then return nil end
  return string.format("%d yd", math.floor(d + 0.5))
end

-- Computes smart live guidance for the floating arrow AND Guide Card:
-- Always points the physical arrow to the closest actionable Flight Master / Boat / Zeppelin
-- (never hides alternatives behind Hearthstone, and only suggests Hearth when its region/zone truly helps).
function Travel:GetArrowGuidance(destMapID, destX, destY, destLabel, curMapID, px, py, pCont, tx, ty, tCont, worldPosFn)
  local fac = NS:GetPlayerFaction()
  local isHorde = (fac ~= "Alliance")
  local cls = NS:GetPlayerClass()
  local curZone = curMapID and Travel.ZONES[curMapID] or nil
  local destZone = destMapID and Travel.ZONES[destMapID] or nil
  local curCont = pCont == 0 and "EK" or (pCont == 1 and "KAL" or (curZone and curZone.cont or nil))
  local destCont = tCont == 0 and "EK" or (tCont == 1 and "KAL" or (destZone and destZone.cont or nil))
  local destRegion = destZone and destZone.region or nil
  local curRegion = curZone and curZone.region or nil
  local destZoneName = (destZone and destZone.name) or self:GetZoneName(destMapID)
  local curFP = GetNearestFactionFP(curMapID, curZone, fac, px, py, worldPosFn)
  local destFP = GetNearestFactionFP(destMapID, destZone, fac, tx, ty, worldPosFn)
  local curFPShort = curFP and StripZoneSuffix(curFP.name) or nil
  local destFPShort = destFP and StripZoneSuffix(destFP.name) or nil
  local distToCurFP = curFP and GetPointDist(px, py, curFP.mapID, curFP.x, curFP.y, worldPosFn) or nil

  local distDirect = nil
  if px and py and tx and ty and (not pCont or not tCont or pCont == tCont) then
    local dx, dy = tx - px, ty - py
    distDirect = math.sqrt(dx * dx + dy * dy)
  end

  -- 1. Currently flying on a taxi
  if IsPlayerOnTaxi() then
    return {
      mode = "taxi",
      navMapID = destMapID, navX = destX, navY = destY, navLabel = destLabel,
      hintLine = "|cff5dade2In flight -> " .. destZoneName .. "|r",
      guideSummary = "|cff5dade2In flight -> " .. destZoneName .. "|r",
      suggestHearth = false,
    }
  end

  -- 2. Same zone or paired city <-> starter zone (unless giant multi-FP zone like Crossroads -> Camp Taurajo)
  local sameZoneDifferentFP = curFP and destFP and curFPShort ~= destFPShort
    and distDirect and distDirect > 1200
  if SameOrPairedZone(curMapID, destMapID) and not sameZoneDifferentFP then
    return {
      mode = "direct",
      navMapID = destMapID, navX = destX, navY = destY, navLabel = destLabel,
      hintLine = "",
      guideSummary = nil,
      suggestHearth = false,
    }
  end

  -- Evaluate if Hearthstone is genuinely useful (same target zone OR same region on other continent — never UC for Booty Bay!)
  local hearth = self:GetHearthInfo()
  local hearthHelpful = false
  local hearthAltText = nil
  if hearth and hearth.ready and hearth.mapID then
    if SameOrPairedZone(hearth.mapID, destMapID) and (not distDirect or distDirect > 900) then
      hearthHelpful = true
      hearthAltText = "Hearth -> " .. hearth.name .. " (READY)"
    elseif curCont and destCont and curCont ~= destCont and hearth.cont == destCont and hearth.region == destRegion then
      hearthHelpful = true
      hearthAltText = "Hearth -> " .. hearth.name .. " (READY)"
    end
  end

  local function WithAlternatives(res, extraAlt)
    local parts = {}
    if res.hintLine and res.hintLine ~= "" then parts[#parts + 1] = res.hintLine end
    if extraAlt and extraAlt ~= "" then parts[#parts + 1] = "|cff8f96a8" .. extraAlt .. "|r" end
    if hearthHelpful and hearthAltText then
      parts[#parts + 1] = "|cff38d972Alt: " .. hearthAltText .. "|r"
      res.suggestHearth = true
    end
    res.hintLine = table.concat(parts, "\n")
    res.guideSummary = table.concat(parts, "  ·  ")
    return res
  end

  -- 3. Cross-continent travel (Pick closest Boat / Zeppelin vs Nearest FP!)
  if curCont and destCont and curCont ~= destCont then
    local transit, hubFP, hubMapID
    if destCont == "EK" then
      if isHorde then
        local wantBootyBayBoat = (destMapID == 1434 and (tonumber(destY) or 0) >= 0.50)
          or (curMapID == 1413 and destRegion == "south_ek" and curFPShort == "Ratchet")
        if destMapID == 2548 and curMapID == 1446 then
          transit, hubFP, hubMapID = Travel.TRANSIT.STEAMWHEEDLE_POWDERFUSE, "Gadgetzan", 1446
        elseif wantBootyBayBoat then
          local dRatchet = GetPointDist(px, py, 1413, 0.636, 0.386, worldPosFn)
          local dOrgZep  = GetPointDist(px, py, 1411, 0.506, 0.126, worldPosFn)
          if curMapID == 1413 or (dRatchet and dOrgZep and dRatchet <= dOrgZep + 400) then
            transit, hubFP, hubMapID = Travel.TRANSIT.RATCHET_BOAT, "Ratchet", 1413
          else
            transit, hubFP, hubMapID = Travel.TRANSIT.ORG_TO_GG, "Orgrimmar", 1454
          end
        elseif IsSouthOrMidEK(destRegion) and destMapID ~= 1420 and destMapID ~= 1458 then
          transit, hubFP, hubMapID = Travel.TRANSIT.ORG_TO_GG, "Orgrimmar", 1454
        else
          transit, hubFP, hubMapID = Travel.TRANSIT.ORG_TO_UC, "Orgrimmar", 1454
        end
      else
        if destRegion == "south_ek" and destMapID == 1434 then
          transit, hubFP, hubMapID = Travel.TRANSIT.RATCHET_BOAT, "Ratchet", 1413
        elseif curRegion == "mid_kal" or curRegion == "south_kal" then
          transit, hubFP, hubMapID = Travel.TRANSIT.THERAMORE_MENETHIL, "Theramore Isle", 1445
        else
          transit, hubFP, hubMapID = Travel.TRANSIT.AUBERDINE_MENETHIL, "Auberdine", 1439
        end
      end
    else -- KAL
      if isHorde then
        if curMapID == 2548 and destRegion == "south_kal" then
          transit, hubFP, hubMapID = Travel.TRANSIT.POWDERFUSE_STEAMWHEEDLE, "Rog'mar", 2548
        elseif curRegion == "south_ek" then
          local dBB = GetPointDist(px, py, 1434, 0.258, 0.730, worldPosFn)
          local dGG = GetPointDist(px, py, 1434, 0.314, 0.296, worldPosFn)
          if (curMapID == 1434 and dBB and dGG and dBB < dGG) or (destRegion == "south_kal" and curMapID == 1434) then
            transit, hubFP, hubMapID = Travel.TRANSIT.BB_BOAT, "Booty Bay", 1434
          else
            transit, hubFP, hubMapID = Travel.TRANSIT.GG_TO_ORG, "Grom'gol Base Camp", 1434
          end
        else
          transit, hubFP, hubMapID = Travel.TRANSIT.UC_TO_ORG, "Undercity", 1458
        end
      else
        if destRegion == "north_kal" then
          transit, hubFP, hubMapID = Travel.TRANSIT.MENETHIL_AUBERDINE, "Menethil Harbor", 1437
        else
          transit, hubFP, hubMapID = Travel.TRANSIT.MENETHIL_THERAMORE, "Menethil Harbor", 1437
        end
      end
    end

    if transit then
      local mageTip = (cls == "MAGE") and " (or Teleport)" or ""
      local distToDock = GetPointDist(px, py, transit.mapID, transit.x, transit.y, worldPosFn)
      -- Check if player is closer to a local Flight Master that flies to the transit hub (e.g. Crossroads FP -> Ratchet/Org)
      local canFlyToHub = curFP and curFPShort ~= StripZoneSuffix(hubFP)
        and distToDock and distToDock > 550
        and (not distToCurFP or distToCurFP + 350 < distToDock)

      if (SameOrPairedZone(curMapID, transit.mapID) or SameOrPairedZone(curMapID, hubMapID)) and not canFlyToHub then
        local dockDistTxt = distToDock and (" (" .. FmtYards(distToDock) .. ")") or ""
        local fpAlt = (curFP and curFPShort ~= StripZoneSuffix(hubFP) and distToCurFP)
          and ("Nearest FP: " .. curFPShort .. " (" .. FmtYards(distToCurFP) .. ")")
          or nil
        return WithAlternatives({
          mode = "transit",
          navMapID = transit.mapID, navX = transit.x, navY = transit.y, navLabel = transit.label,
          hintLine = "|cfff5a623" .. transit.label .. dockDistTxt .. mageTip .. "|r",
          destFPName = destFPShort,
          suggestHearth = false,
        }, fpAlt)
      elseif curFP then
        local fpDistTxt = distToCurFP and (" (" .. FmtYards(distToCurFP) .. ")") or ""
        return WithAlternatives({
          mode = "transit",
          navMapID = curFP.mapID, navX = curFP.x, navY = curFP.y, navLabel = curFPShort .. " FP",
          hintLine = "|cff5dade2Fly " .. curFPShort .. fpDistTxt .. " -> " .. hubFP .. " (" .. transit.label .. ")" .. mageTip .. "|r",
          destFPName = hubFP,
          suggestHearth = false,
        }, nil)
      end
    end
  end

  -- 4. Same continent, different zone
  if curCont and destCont and curCont == destCont then
    if not isHorde then
      local curSW = (curMapID == 1453 or curMapID == 1429)
      local curIF = (curMapID == 1455 or curMapID == 1426)
      local dstSW = (destMapID == 1453 or destMapID == 1429)
      local dstIF = (destMapID == 1455 or destMapID == 1426)
      if curSW and dstIF then
        local t = Travel.TRANSIT.SW_TRAM
        return WithAlternatives({
          mode = "transit",
          navMapID = t.mapID, navX = t.x, navY = t.y, navLabel = t.label,
          hintLine = "|cff5dade2Take Deeprun Tram -> Ironforge|r",
          suggestHearth = false,
        }, nil)
      elseif curIF and dstSW then
        local t = Travel.TRANSIT.IF_TRAM
        return WithAlternatives({
          mode = "transit",
          navMapID = t.mapID, navX = t.x, navY = t.y, navLabel = t.label,
          hintLine = "|cff5dade2Take Deeprun Tram -> Stormwind|r",
          suggestHearth = false,
        }, nil)
      end
    end

    if curFP and destFP and curFPShort ~= destFPShort then
      local shouldFly = (not distDirect or distDirect > 900)
        and (not distToCurFP or not distDirect or distToCurFP < distDirect * 0.65)
      if shouldFly then
        local fpDistTxt = distToCurFP and (" (" .. FmtYards(distToCurFP) .. ")") or ""
        local hint
        if distToCurFP and distToCurFP < 25 then
          hint = "|cff38d972Talk to Flight Master -> Fly to " .. destFPShort .. "|r"
        else
          hint = "|cff5dade2Fly -> " .. destFPShort .. " (via " .. curFPShort .. fpDistTxt .. ")|r"
        end
        local rideAlt = (distDirect and distToCurFP and distDirect < distToCurFP * 2.2)
          and ("Direct ride: " .. FmtYards(distDirect))
          or nil
        return WithAlternatives({
          mode = "fly",
          navMapID = curFP.mapID, navX = curFP.x, navY = curFP.y, navLabel = curFPShort .. " FP",
          hintLine = hint,
          destFPName = destFPShort,
          suggestHearth = false,
        }, rideAlt)
      elseif distToCurFP and distDirect and distDirect > 650 then
        -- Riding directly is faster than backtracking to FP, but show FP distance so user knows!
        return WithAlternatives({
          mode = "direct",
          navMapID = destMapID, navX = destX, navY = destY, navLabel = destLabel,
          hintLine = "|cff8f96a8Direct ride (" .. FmtYards(distDirect) .. ") faster than " .. curFPShort .. " FP (" .. FmtYards(distToCurFP) .. ")|r",
          suggestHearth = false,
        }, nil)
      end
    end
  end

  return WithAlternatives({
    mode = "direct",
    navMapID = destMapID, navX = destX, navY = destY, navLabel = destLabel,
    hintLine = "",
    suggestHearth = false,
  }, nil)
end

function Travel:HideTaxiArrow()
  if self._taxiArrow then
    self._taxiArrow:Hide()
  end
end

function Travel:FindTaxiTargetButton(wantedLower)
  if not wantedLower or wantedLower == "" then return nil, nil end

  -- 1. Classic / WoW Forever TaxiFrame buttons (TaxiButton1..N)
  if type(_G.NumTaxiNodes) == "function" and type(_G.TaxiNodeName) == "function" then
    local okN, n = pcall(_G.NumTaxiNodes)
    if okN and type(n) == "number" then
      for i = 1, n do
        local okName, nodeName = pcall(_G.TaxiNodeName, i)
        if okName and type(nodeName) == "string" and nodeName:lower():find(wantedLower, 1, true) then
          local nodeType = type(_G.TaxiNodeGetType) == "function" and select(2, pcall(_G.TaxiNodeGetType, i)) or nil
          if nodeType ~= "CURRENT" then
            local btn = _G["TaxiButton" .. i]
            if btn and (not btn.IsShown or btn:IsShown()) then
              return btn, nodeName, _G.TaxiFrame or btn:GetParent()
            end
            return nil, nodeName, _G.TaxiFrame
          end
        end
      end
    end
  end

  -- 2. Modern Retail FlightMapFrame pins
  if _G.FlightMapFrame and _G.FlightMapFrame.EnumeratePinsByTemplate then
    local okPins, iter = pcall(_G.FlightMapFrame.EnumeratePinsByTemplate, _G.FlightMapFrame, "FlightMap_FlightPointPinTemplate")
    if okPins and iter then
      for pin in iter do
        local d = pin and pin.taxiNodeData
        if d and type(d.name) == "string" and d.name:lower():find(wantedLower, 1, true) then
          return pin, d.name, _G.FlightMapFrame
        end
      end
    end
  end

  return nil, nil, nil
end

function Travel:ShowTaxiArrow(destName)
  if not destName or destName == "" then
    self:HideTaxiArrow()
    return false
  end
  local wanted = StripZoneSuffix(destName):lower()
  local targetBtn, matchedName, parentFrame = self:FindTaxiTargetButton(wanted)
  if not targetBtn then
    self:HideTaxiArrow()
    return false, matchedName
  end

  if not self._taxiArrow then
    local af = CreateFrame("Frame", "ForeverGuideTaxiArrow", parentFrame or UIParent)
    af:SetSize(150, 74)
    af:SetFrameStrata("TOOLTIP")
    af:SetFrameLevel(99)

    local badge = CreateFrame("Frame", nil, af)
    badge:SetSize(148, 30)
    badge:SetPoint("TOP", af, "TOP", 0, 0)
    if not badge.SetBackdrop and _G.BackdropTemplateMixin then
      Mixin(badge, BackdropTemplateMixin)
    end
    if badge.SetBackdrop then
      badge:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
      })
      badge:SetBackdropColor(0.06, 0.07, 0.09, 0.96)
      badge:SetBackdropBorderColor(0.22, 0.85, 0.45, 1)
    end

    local lbl = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("CENTER", 0, 0)
    lbl:SetWidth(142)
    lbl:SetJustifyH("CENTER")
    af._lbl = lbl

    local arrowTex = af:CreateTexture(nil, "OVERLAY")
    arrowTex:SetSize(36, 36)
    arrowTex:SetPoint("TOP", badge, "BOTTOM", 0, -2)
    arrowTex:SetTexture("Interface\\Minimap\\MinimapArrow")
    arrowTex:SetRotation(math.pi) -- Point straight DOWN at the flight node
    arrowTex:SetVertexColor(0.22, 0.95, 0.45, 1)
    af._arrow = arrowTex

    af:SetScript("OnUpdate", function(self, elapsed)
      self._t = (self._t or 0) + elapsed
      local bob = math.sin(self._t * 6.0) * 5.0
      if self._targetBtn then
        self:ClearAllPoints()
        self:SetPoint("BOTTOM", self._targetBtn, "TOP", 0, 6 + bob)
      end
    end)

    self._taxiArrow = af
  end

  local af = self._taxiArrow
  if parentFrame and af.SetParent then
    pcall(af.SetParent, af, parentFrame)
  end
  af._targetBtn = targetBtn
  af._t = 0
  local shortName = StripZoneSuffix(matchedName or destName)
  af._lbl:SetText("|cff38d972FLY HERE|r\n|cffffd100" .. shortName .. "|r")
  af:ClearAllPoints()
  af:SetPoint("BOTTOM", targetBtn, "TOP", 0, 6)
  af:Show()
  return true, matchedName
end

function NS:InitTravel()
  local f = CreateFrame("Frame")
  pcall(f.RegisterEvent, f, "TAXIMAP_OPENED")
  pcall(f.RegisterEvent, f, "TAXIMAP_CLOSED")
  f:SetScript("OnEvent", function(_, event)
    if event == "TAXIMAP_CLOSED" then
      Travel:HideTaxiArrow()
      return
    end
    local g = Travel.activeGuidance
    if not g or not g.destFPName or g.destFPName == "" then
      Travel:HideTaxiArrow()
      return
    end

    local shown, matched = Travel:ShowTaxiArrow(g.destFPName)
    if not shown and C_Timer and C_Timer.After then
      C_Timer.After(0.15, function()
        Travel:ShowTaxiArrow(g.destFPName)
      end)
    end
    if matched then
      NS:Print("Flight Master: Click |cff38d972" .. matched .. "|r!")
    else
      NS:Print("Flight Master: Fly toward |cfff5a623" .. g.destFPName .. "|r.")
    end
  end)
end
