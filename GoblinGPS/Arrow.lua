local _, NS = ...

local Arrow = {}
NS.Arrow = Arrow

local BG_HOVER = { 0.07, 0.08, 0.10, 0.55 }
local BORDER_HOVER = { 0.96, 0.65, 0.14, 0.70 }
local CLEAR = { 0, 0, 0, 0 }
local PI = math.pi
local TWO_PI = PI * 2

Arrow.target = nil
Arrow._lastMoveSpeed = 7.0
Arrow._lastArriveKey = nil
Arrow._lastArriveAt = 0
Arrow._corpseMode = false
Arrow._deathSnapshot = nil

local function MakeBackdrop(frame, bg, border)
  if not frame.SetBackdrop then
    Mixin(frame, BackdropTemplateMixin)
  end
  frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
  })
  frame:SetBackdropColor(unpack(bg or CLEAR))
  frame:SetBackdropBorderColor(unpack(border or CLEAR))
end

local function NormalizeAngle(a)
  while a > PI do a = a - TWO_PI end
  while a < -PI do a = a + TWO_PI end
  return a
end

-- Smooth Zygor-style gradient: Neon Green (0) -> Yellow (90°) -> Red (180°)
local function AngleColor(absA)
  local half = PI * 0.5
  if absA <= half then
    local t = absA / half
    local r = 0.15 + (0.98 - 0.15) * t
    local g = 0.95 + (0.84 - 0.95) * t
    local b = 0.35 + (0.15 - 0.35) * t
    return r, g, b
  else
    local t = math.min(1, (absA - half) / half)
    local r = 0.98 + (0.95 - 0.98) * t
    local g = 0.84 + (0.22 - 0.84) * t
    local b = 0.15 + (0.18 - 0.15) * t
    return r, g, b
  end
end

local function ColorToHex(r, g, b)
  return string.format("%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function SafeNum(v)
  if type(_G.issecretvalue) == "function" and _G.issecretvalue(v) then
    return nil
  end
  if type(v) == "number" and v == v then
    return v
  end
  return nil
end

local function GetWorldPosFromMap(mapID, x, y)
  if not mapID or not (C_Map and type(C_Map.GetWorldPosFromMapPos) == "function") then
    return nil
  end
  local nx, ny = SafeNum(x), SafeNum(y)
  if not nx or not ny then return nil end
  local vec = (type(_G.CreateVector2D) == "function" and _G.CreateVector2D(nx, ny)) or { x = nx, y = ny }
  local ok, cont, pos = pcall(C_Map.GetWorldPosFromMapPos, mapID, vec)
  if not ok or type(pos) ~= "table" then return nil end
  local wx, wy = pos.x, pos.y
  if (wx == nil or wy == nil) and pos.GetXY then
    local gok, gx, gy = pcall(pos.GetXY, pos)
    if gok then wx, wy = gx, gy end
  end
  wx, wy = SafeNum(wx), SafeNum(wy)
  if not wx or not wy then return nil end
  return wx, wy, SafeNum(cont)
end

local function GetPlayerWorldPos()
  if type(_G.UnitPosition) == "function" then
    local ok, px, py, _, cont = pcall(_G.UnitPosition, "player")
    if ok then
      px, py = SafeNum(px), SafeNum(py)
      if px and py then
        return px, py, SafeNum(cont)
      end
    end
  end
  if C_Map and type(C_Map.GetBestMapForUnit) == "function" and type(C_Map.GetPlayerMapPosition) == "function" then
    local okMap, curMap = pcall(C_Map.GetBestMapForUnit, "player")
    curMap = okMap and SafeNum(curMap) or nil
    if curMap then
      local okPos, p = pcall(C_Map.GetPlayerMapPosition, curMap, "player")
      if okPos and type(p) == "table" then
        local mx, my = p.x, p.y
        if (mx == nil or my == nil) and p.GetXY then
          local gok, gx, gy = pcall(p.GetXY, p)
          if gok then mx, my = gx, gy end
        end
        mx, my = SafeNum(mx), SafeNum(my)
        if mx and my then
          return GetWorldPosFromMap(curMap, mx, my)
        end
      end
    end
  end
  return nil
end

local function GetSafeFacing()
  if type(_G.GetPlayerFacing) ~= "function" then return nil end
  local ok, f = pcall(_G.GetPlayerFacing)
  if not ok then return nil end
  return SafeNum(f)
end

local function GetSafeSpeed()
  if type(_G.GetUnitSpeed) ~= "function" then return nil end
  local ok, spd = pcall(_G.GetUnitSpeed, "player")
  if not ok then return nil end
  return SafeNum(spd)
end

local function FormatETA(dist, speed)
  local s = (speed and speed > 1.0) and speed or 7.0
  local sec = math.max(0, math.floor((dist / s) + 0.5))
  if sec >= 3600 then
    return string.format("%dh %dm", math.floor(sec / 3600), math.floor((sec % 3600) / 60))
  end
  return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function GetZoneName(mapID)
  if not mapID or not C_Map or not C_Map.GetMapInfo then return "Zone " .. tostring(mapID or "?") end
  local ok, info = pcall(C_Map.GetMapInfo, mapID)
  if ok and info and info.name then return info.name end
  return "Map " .. tostring(mapID)
end

local function IsPlayerDeadOrGhost()
  if type(_G.UnitIsDeadOrGhost) == "function" then
    local ok, v = pcall(_G.UnitIsDeadOrGhost, "player")
    if ok and v == true then return true end
  end
  if type(_G.UnitIsGhost) == "function" then
    local ok, v = pcall(_G.UnitIsGhost, "player")
    if ok and v == true then return true end
  end
  if type(_G.UnitIsDead) == "function" then
    local ok, v = pcall(_G.UnitIsDead, "player")
    if ok and v == true then return true end
  end
  return false
end

local function IsPlayerGhost()
  if type(_G.UnitIsGhost) == "function" then
    local ok, v = pcall(_G.UnitIsGhost, "player")
    if ok and v == true then return true end
  end
  return false
end

local function ExtractVecXY(pos)
  if type(pos) ~= "table" then return nil, nil end
  local x, y = pos.x, pos.y
  if (x == nil or y == nil) and pos.GetXY then
    local ok, gx, gy = pcall(pos.GetXY, pos)
    if ok then x, y = gx, gy end
  end
  x, y = SafeNum(x), SafeNum(y)
  if not x or not y or (x == 0 and y == 0) then return nil, nil end
  return x, y
end

function Arrow:GetCorpseTarget()
  if not IsPlayerDeadOrGhost() then return nil end

  local curMap = nil
  if C_Map and type(C_Map.GetBestMapForUnit) == "function" then
    local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
    if ok then curMap = SafeNum(m) end
  end

  -- 1. Modern Retail/Forever C_DeathInfo.GetCorpseMapPosition
  if C_DeathInfo and type(C_DeathInfo.GetCorpseMapPosition) == "function" then
    local tryMaps = {}
    local seen = {}
    local function addMap(m)
      if m and not seen[m] then
        seen[m] = true
        table.insert(tryMaps, m)
      end
    end
    if self._deathSnapshot and self._deathSnapshot.mapID then
      addMap(self._deathSnapshot.mapID)
    end
    addMap(curMap)
    if curMap and C_Map and type(C_Map.GetMapInfo) == "function" then
      local okInfo, info = pcall(C_Map.GetMapInfo, curMap)
      if okInfo and type(info) == "table" and SafeNum(info.parentMapID) then
        addMap(SafeNum(info.parentMapID))
      end
    end

    for _, mID in ipairs(tryMaps) do
      local ok, pos = pcall(C_DeathInfo.GetCorpseMapPosition, mID)
      if ok and pos then
        local cx, cy = ExtractVecXY(pos)
        if cx and cy then
          local tx, ty, tCont = GetWorldPosFromMap(mID, cx, cy)
          return {
            isCorpse = true,
            mapID = mID,
            x = cx,
            y = cy,
            tx = tx,
            ty = ty,
            tCont = tCont,
            label = "Corpse",
          }
        end
      end
    end
  end

  -- 2. Legacy GetCorpsePosition fallback
  if type(_G.GetCorpsePosition) == "function" and curMap then
    local ok, cx, cy = pcall(_G.GetCorpsePosition)
    cx, cy = ok and SafeNum(cx) or nil, ok and SafeNum(cy) or nil
    if cx and cy and not (cx == 0 and cy == 0) then
      local tx, ty, tCont = GetWorldPosFromMap(curMap, cx, cy)
      return {
        isCorpse = true,
        mapID = curMap,
        x = cx,
        y = cy,
        tx = tx,
        ty = ty,
        tCont = tCont,
        label = "Corpse",
      }
    end
  end

  -- 3. Snapshot of open-world death coordinates (recorded on PLAYER_DEAD)
  local snap = self._deathSnapshot
  if snap and not snap.inInstance and snap.tx and snap.ty then
    return {
      isCorpse = true,
      mapID = snap.mapID or curMap,
      x = snap.x or 0,
      y = snap.y or 0,
      tx = snap.tx,
      ty = snap.ty,
      tCont = snap.tCont,
      label = "Corpse",
    }
  end

  return nil
end

function Arrow:OnDeathStateChanged(event)
  if event == "PLAYER_DEAD" then
    local curMap = nil
    if C_Map and type(C_Map.GetBestMapForUnit) == "function" then
      local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
      if ok then curMap = SafeNum(m) end
    end
    local px, py, pCont = GetPlayerWorldPos()
    local mx, my = nil, nil
    if curMap and C_Map and type(C_Map.GetPlayerMapPosition) == "function" then
      local okP, p = pcall(C_Map.GetPlayerMapPosition, curMap, "player")
      if okP and p then mx, my = ExtractVecXY(p) end
    end
    local inInst = false
    if type(_G.IsInInstance) == "function" then
      local okI, flag = pcall(_G.IsInInstance)
      if okI and flag then inInst = true end
    end
    self._deathSnapshot = {
      mapID = curMap,
      x = mx,
      y = my,
      tx = px,
      ty = py,
      tCont = pCont,
      inInstance = inInst,
    }
  elseif not IsPlayerDeadOrGhost() then
    self._deathSnapshot = nil
    self._corpseMode = false
  end
  self:Refresh()
end

function Arrow:CreateFrame()
  if self.frame then return end
  local cfg = NS.db or {}
  local f = CreateFrame("Frame", "ForeverGuideArrowFrame", UIParent)
  f:SetSize(220, 124)
  f:SetPoint(cfg.arrowPoint or "TOP", UIParent, cfg.arrowPoint or "TOP", cfg.arrowX or 0, cfg.arrowY or -120)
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
      NS.db.arrowPoint = p
      NS.db.arrowX = x
      NS.db.arrowY = y
    end
  end)
  f:SetScript("OnMouseUp", function(_, button)
    if button == "RightButton" then
      if Arrow._corpseMode then return end
      if IsShiftKeyDown and IsShiftKeyDown() then
        Arrow:Clear()
        NS:Print("Waypoint arrow cleared.")
      elseif NS.Engine then
        local g = NS.Engine:GetActiveGuide()
        local cur = NS.charDB and NS.charDB.activeStep or 1
        local st = g and g.steps and g.steps[cur]
        if st and (st.tag == "GOTO" or st.action == "goto" or st.action == "fly") then
          NS.Engine:ToggleDone(cur)
        elseif NS.UI and NS.UI.TogglePicker then
          NS.UI:TogglePicker()
        end
      end
    end
  end)
  f:SetScript("OnEnter", function(self)
    if not (NS.db and NS.db.locked) then
      MakeBackdrop(self, BG_HOVER, BORDER_HOVER)
    end
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:AddLine("GoblinGPS Arrow", 0.96, 0.65, 0.14)
      GameTooltip:AddLine("Drag to move · Right-click: Skip travel", 0.85, 0.87, 0.90)
      GameTooltip:AddLine("Shift+Right-click: Clear arrow", 0.72, 0.75, 0.82)
      GameTooltip:Show()
    end
  end)
  f:SetScript("OnLeave", function(self)
    MakeBackdrop(self, CLEAR, CLEAR)
    if GameTooltip then GameTooltip:Hide() end
  end)
  f:SetFrameStrata("MEDIUM")
  MakeBackdrop(f, CLEAR, CLEAR)
  f:Hide()

  local tex = f:CreateTexture(nil, "ARTWORK")
  tex:SetSize(48, 48)
  tex:SetPoint("TOP", 0, -4)
  tex:SetTexture("Interface\\Minimap\\MinimapArrow")
  self.tex = tex

  local distLbl = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  distLbl:SetPoint("TOP", tex, "BOTTOM", 0, -2)
  distLbl:SetShadowOffset(1, -1)
  distLbl:SetShadowColor(0, 0, 0, 1)
  distLbl:SetText("")
  self.distLbl = distLbl

  local hintLbl = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hintLbl:SetPoint("TOP", distLbl, "BOTTOM", 0, -2)
  hintLbl:SetWidth(216)
  hintLbl:SetJustifyH("CENTER")
  hintLbl:SetWordWrap(true)
  hintLbl:SetShadowOffset(1, -1)
  hintLbl:SetShadowColor(0, 0, 0, 1)
  hintLbl:SetText("")
  self.hintLbl = hintLbl

  local titleLbl = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  titleLbl:SetPoint("TOP", hintLbl, "BOTTOM", 0, -2)
  titleLbl:SetWidth(212)
  titleLbl:SetJustifyH("CENTER")
  titleLbl:SetWordWrap(true)
  titleLbl:SetShadowOffset(1, -1)
  titleLbl:SetShadowColor(0, 0, 0, 1)
  titleLbl:SetTextColor(0.95, 0.96, 0.98)
  self.titleLbl = titleLbl

  f:SetScript("OnUpdate", function(_, elapsed)
    self._acc = (self._acc or 0) + elapsed
    if self._acc >= 0.05 then
      self._acc = 0
      Arrow:_Update()
    end
  end)

  self.frame = f
end

function Arrow:SetTarget(mapID, x, y, label, detail)
  if not mapID or not x or not y then
    self:Clear()
    return
  end
  local nx = tonumber(x) or 0
  local ny = tonumber(y) or 0
  if nx > 1 then nx = nx / 100 end
  if ny > 1 then ny = ny / 100 end
  local tx, ty, tCont = GetWorldPosFromMap(tonumber(mapID), nx, ny)
  self.target = {
    mapID = tonumber(mapID),
    x = nx,
    y = ny,
    tx = tx,
    ty = ty,
    tCont = tCont,
    label = tostring(label or "Waypoint"),
    detail = tostring(detail or ""),
  }

  -- Optional Blizzard World Map pin + super-tracking
  if NS.db and NS.db.useBlizzPin and C_Map and C_Map.SetUserWaypoint and _G.UiMapPoint then
    pcall(function()
      local pt = UiMapPoint.CreateFromCoordinates(self.target.mapID, nx, ny)
      if pt then
        C_Map.SetUserWaypoint(pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
          C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
      end
    end)
  end

  -- Optional TomTom mirror if installed
  if _G.TomTom and type(TomTom.AddWaypoint) == "function" then
    if self._tomtomUid and type(TomTom.RemoveWaypoint) == "function" then
      pcall(TomTom.RemoveWaypoint, TomTom, self._tomtomUid)
      self._tomtomUid = nil
    end
    local ok, uid = pcall(TomTom.AddWaypoint, TomTom, self.target.mapID, nx, ny, {
      title = self.target.label,
      persistent = false,
      minimap = true,
      world = true,
    })
    if ok then self._tomtomUid = uid end
  end

  self:Refresh()
end

function Arrow:Clear()
  self.target = nil
  self._guidance = nil
  self._guidanceCacheKey = nil
  if NS.Travel then NS.Travel.activeGuidance = nil end
  if NS.Features and NS.Features.SetTravelHearthHint then
    NS.Features:SetTravelHearthHint(false)
  end
  if self._tomtomUid and _G.TomTom and type(TomTom.RemoveWaypoint) == "function" then
    pcall(TomTom.RemoveWaypoint, TomTom, self._tomtomUid)
    self._tomtomUid = nil
  end
  if self.frame then self.frame:Hide() end
end

function Arrow:Refresh()
  if not self.frame then self:CreateFrame() end
  if NS.db and NS.db.showArrow == false then
    self.frame:Hide()
    return
  end
  local corpse = self:GetCorpseTarget()
  self._corpseMode = (corpse ~= nil)
  if not corpse and not self.target then
    self.frame:Hide()
    return
  end
  self.frame:Show()
  self:_Update()
end

function Arrow:_Update()
  local corpse = self:GetCorpseTarget()
  self._corpseMode = (corpse ~= nil)
  local t = corpse or self.target
  if not t or not self.frame or not self.frame:IsShown() then
    if self.frame and self.frame:IsShown() and not t then
      self.frame:Hide()
    end
    return
  end

  local isCorpse = (t.isCorpse == true)
  self.titleLbl:SetText(t.label)

  local facing = GetSafeFacing()
  local speed = GetSafeSpeed()
  if speed and speed > 1.0 then
    self._lastMoveSpeed = speed
  end
  local curMap = nil
  if C_Map and type(C_Map.GetBestMapForUnit) == "function" then
    local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
    if ok then curMap = SafeNum(m) end
  end

  if not facing then
    self.tex:SetRotation(0)
    self.tex:SetVertexColor(0.96, 0.65, 0.14, 0.70)
    self.distLbl:SetText(string.format("%s (%.1f, %.1f)", GetZoneName(t.mapID), (t.x or 0) * 100, (t.y or 0) * 100))
    return
  end

  local function ApplyVisual(relAngle, dist, suffix, allowAutoAdvance)
    self.tex:SetRotation(relAngle)
    local absA = math.abs(relAngle)
    local sfx = suffix or ""
    if isCorpse and dist < 30 then
      self.tex:SetVertexColor(0.15, 0.95, 0.35, 1)
      self.distLbl:SetText(string.format("|cff26f259RESURRECT RANGE (%d yd)|r", math.floor(dist + 0.5)))
      return
    elseif not isCorpse and dist < 15 then
      self.tex:SetVertexColor(0.15, 0.95, 0.35, 1)
      self.distLbl:SetText(string.format("|cff26f259ARRIVED (%d yd)|r", math.floor(dist + 0.5)))
      if allowAutoAdvance and (not NS.db or NS.db.autoAdvanceArrival ~= false) and NS.Engine and NS.Engine.OnWaypointArrived then
        local aKey = string.format("%s:%.3f:%.3f", tostring(t.mapID), t.x, t.y)
        local now = (_G.GetTime and _G.GetTime()) or 0
        if self._lastArriveKey ~= aKey or (now - (self._lastArriveAt or 0)) > 1.5 then
          self._lastArriveKey = aKey
          self._lastArriveAt = now
          pcall(NS.Engine.OnWaypointArrived, NS.Engine)
        end
      end
      return
    end
    local r, g, b = AngleColor(absA)
    self.tex:SetVertexColor(r, g, b, 1)
    local dStr = dist >= 1000 and string.format("%.1f km", dist / 1000) or string.format("%d yd", math.floor(dist + 0.5))
    local etaStr = FormatETA(dist, self._lastMoveSpeed)
    self.distLbl:SetText(string.format("|cff%s%s · %s%s|r", ColorToHex(r, g, b), dStr, etaStr, sfx))
  end

  -- Path A: World coordinates (exact same-zone AND cross-zone rotation on same continent)
  if t.tx == nil or t.ty == nil then
    t.tx, t.ty, t.tCont = GetWorldPosFromMap(t.mapID, t.x, t.y)
  end
  local px, py, pCont = GetPlayerWorldPos()

  -- Smart Travel Guidance (disabled while dead / running to corpse)
  local guidance = nil
  if not isCorpse and (not NS.db or NS.db.smartArrowTravel ~= false) and NS.Travel and NS.Travel.GetArrowGuidance then
    local now = (_G.GetTime and _G.GetTime()) or 0
    local gKey = string.format("%s|%s|%.3f|%.3f", tostring(curMap), tostring(t.mapID), t.x, t.y)
    if self._guidanceCacheKey ~= gKey or (now - (self._guidanceCacheAt or 0)) >= 0.5 then
      local okG, resG = pcall(
        NS.Travel.GetArrowGuidance, NS.Travel,
        t.mapID, t.x, t.y, t.label,
        curMap, px, py, pCont, t.tx, t.ty, t.tCont,
        GetWorldPosFromMap
      )
      if okG and resG then
        local prevSum = self._guidance and self._guidance.guideSummary
        self._guidance = resG
        self._guidanceCacheKey = gKey
        self._guidanceCacheAt = now
        if resG.navMapID and (resG.navMapID ~= t.mapID or resG.navX ~= t.x or resG.navY ~= t.y) then
          local ntx, nty, ntCont = GetWorldPosFromMap(resG.navMapID, resG.navX, resG.navY)
          resG.ntx, resG.nty, resG.ntCont = ntx, nty, ntCont
        else
          resG.ntx, resG.nty, resG.ntCont = t.tx, t.ty, t.tCont
        end
        if NS.Travel then NS.Travel.activeGuidance = resG end
        if resG.guideSummary ~= prevSum and NS.UI and NS.UI.frame and NS.UI.frame:IsShown() and NS.UI.Refresh then
          pcall(NS.UI.Refresh, NS.UI)
        end
      end
    end
    guidance = self._guidance
  end
  if NS.Travel then NS.Travel.activeGuidance = guidance end
  if NS.Features and NS.Features.SetTravelHearthHint then
    NS.Features:SetTravelHearthHint((not isCorpse) and guidance and guidance.suggestHearth == true or false)
  end
  if self.hintLbl then
    local hText = ""
    if isCorpse then
      hText = IsPlayerGhost() and "|cff66ccffReturn to your corpse|r" or "|cffff6666Release spirit to run back|r"
    else
      hText = (guidance and guidance.hintLine) or ""
    end
    self.hintLbl:SetText(hText)
    self.hintLbl:SetShown(hText ~= "")
  end

  local navMapID = (guidance and guidance.navMapID) or t.mapID
  local navTX = (guidance and guidance.ntx) or t.tx
  local navTY = (guidance and guidance.nty) or t.ty
  local navTCont = (guidance and guidance.ntCont) or t.tCont
  local allowArrive = (not isCorpse) and ((not guidance) or (guidance.mode == "direct"))

  if px and py and navTX and navTY then
    if pCont and navTCont and pCont ~= navTCont then
      self.tex:SetRotation(0)
      self.tex:SetVertexColor(0.96, 0.65, 0.14, 0.85)
      self.distLbl:SetText("|cfff5a623Other Cont: " .. GetZoneName(t.mapID) .. "|r")
      return
    end
    local dx = navTX - px
    local dy = navTY - py
    local dist = math.sqrt(dx * dx + dy * dy)
    -- WoW world coords: +X = North, +Y = West; facing 0=North, +pi/2=West; SetRotation(+rad)=CCW
    local targetAngle = math.atan2(dy, dx)
    local relAngle = NormalizeAngle(targetAngle - facing)
    local sfx = (curMap and curMap ~= navMapID) and (" · " .. GetZoneName(navMapID)) or ""
    ApplyVisual(relAngle, dist, sfx, allowArrive)
    return
  end

  -- Path B: Same-map normalized coordinate fallback (if GetWorldPosFromMapPos unavailable)
  if curMap and curMap == t.mapID and C_Map and type(C_Map.GetPlayerMapPosition) == "function" then
    local ok, p = pcall(C_Map.GetPlayerMapPosition, curMap, "player")
    if ok and type(p) == "table" then
      local mx, my = p.x, p.y
      if (mx == nil or my == nil) and p.GetXY then
        local gok, gx, gy = pcall(p.GetXY, p)
        if gok then mx, my = gx, gy end
      end
      mx, my = SafeNum(mx), SafeNum(my)
      if mx and my then
        local dx = t.x - mx
        local dy = t.y - my
        local worldW, worldH = 1000, 1000
        if C_Map.GetMapWorldSize then
          local wok, w, h = pcall(C_Map.GetMapWorldSize, curMap)
          if wok and SafeNum(w) and SafeNum(h) and w > 0 and h > 0 then
            worldW, worldH = w, h
          end
        end
        local dist = math.sqrt((dx * worldW) ^ 2 + (dy * worldH) ^ 2)
        local targetAngle = math.atan2(-dx, -dy)
        local relAngle = NormalizeAngle(targetAngle - facing)
        ApplyVisual(relAngle, dist, "")
        return
      end
    end
  end

  -- Path C: Graceful fallback when coordinates unavailable
  self.tex:SetRotation(0)
  self.tex:SetVertexColor(0.96, 0.65, 0.14, 0.85)
  self.distLbl:SetText(string.format("%s (%.1f, %.1f)", GetZoneName(t.mapID), t.x * 100, t.y * 100))
end

function NS:InitArrow()
  Arrow:CreateFrame()
  if not Arrow._eventFrame then
    local ef = CreateFrame("Frame")
    for _, ev in ipairs({
      "PLAYER_DEAD",
      "PLAYER_ALIVE",
      "PLAYER_UNGHOST",
      "PLAYER_ENTERING_WORLD",
      "ZONE_CHANGED_NEW_AREA",
    }) do
      pcall(ef.RegisterEvent, ef, ev)
    end
    ef:SetScript("OnEvent", function(_, event)
      Arrow:OnDeathStateChanged(event)
    end)
    Arrow._eventFrame = ef
  end
end
