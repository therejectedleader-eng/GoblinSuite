local _, NS = ...

local Engine = {}
NS.Engine = Engine

function Engine:GetRecommendedGuide()
  local lv = NS:GetPlayerLevel()
  local fac = NS:GetPlayerFaction()
  local race = NS:GetPlayerRace()

  if lv < 60 then
    -- Prefer race-matched starter guide for levels 1-12
    for _, gid in ipairs(NS.guideOrder) do
      local g = NS.guides[gid]
      if g and g.category == "Leveling (1-60)" and (not g.faction or g.faction == fac) and g.races then
        if lv >= (g.minLevel or 1) and lv <= (g.maxLevel or 60) then
          for _, r in ipairs(g.races) do
            if r == race then return g end
          end
        end
      end
    end
    for _, gid in ipairs(NS.guideOrder) do
      local g = NS.guides[gid]
      if g and g.category == "Leveling (1-60)" and (not g.faction or g.faction == fac) then
        if lv >= (g.minLevel or 1) and lv <= (g.maxLevel or 60) then
          return g
        end
      end
    end
  end

  if NS.guides["tier05_chain"] then
    local done, total = self:GetGuideProgress(NS.guides["tier05_chain"])
    if done < total then return NS.guides["tier05_chain"] end
  end
  if NS.guides["tier1_cleansing"] then return NS.guides["tier1_cleansing"] end
  local firstId = NS.guideOrder[1]
  return firstId and NS.guides[firstId] or nil
end

function Engine:GetActiveGuide()
  local id = NS.charDB and NS.charDB.activeGuideId
  if id and NS.guides[id] then
    return NS.guides[id]
  end
  local rec = self:GetRecommendedGuide()
  if rec then
    if NS.charDB then NS.charDB.activeGuideId = rec.id end
    return rec
  end
  local firstId = NS.guideOrder[1]
  return firstId and NS.guides[firstId] or nil
end

function Engine:GetStepKey(guide, idx)
  return tostring(guide.id) .. ":" .. tostring(idx)
end

local MAX_OPEN_TABS = 5

function Engine:EnsureOpenTabs()
  if not NS.charDB then return {} end
  if type(NS.charDB.openTabs) ~= "table" then NS.charDB.openTabs = {} end
  if type(NS.charDB.guideSteps) ~= "table" then NS.charDB.guideSteps = {} end

  local clean = {}
  local seen = {}
  for _, gid in ipairs(NS.charDB.openTabs) do
    if gid and NS.guides[gid] and not seen[gid] then
      seen[gid] = true
      clean[#clean + 1] = gid
    end
  end
  local curId = NS.charDB.activeGuideId
  if curId and NS.guides[curId] and not seen[curId] then
    clean[#clean + 1] = curId
  end
  while #clean > MAX_OPEN_TABS do
    if clean[1] ~= curId then
      table.remove(clean, 1)
    else
      table.remove(clean, 2)
    end
  end
  NS.charDB.openTabs = clean
  return clean
end

function Engine:GetOpenTabs()
  return self:EnsureOpenTabs()
end

function Engine:SelectGuide(guideId)
  if not NS.guides[guideId] then return end
  if type(NS.charDB.guideSteps) ~= "table" then NS.charDB.guideSteps = {} end
  local oldId = NS.charDB.activeGuideId
  if oldId and oldId ~= guideId and NS.guides[oldId] then
    NS.charDB.guideSteps[oldId] = NS.charDB.activeStep or 1
  end

  local tabs = self:EnsureOpenTabs()
  local found = false
  for _, gid in ipairs(tabs) do
    if gid == guideId then found = true; break end
  end
  if not found then
    if #tabs >= MAX_OPEN_TABS then
      -- Replace oldest inactive tab
      local removed = false
      for i = 1, #tabs do
        if tabs[i] ~= oldId then
          table.remove(tabs, i)
          removed = true
          break
        end
      end
      if not removed then table.remove(tabs, 1) end
    end
    tabs[#tabs + 1] = guideId
    NS.charDB.openTabs = tabs
  end

  NS.charDB.activeGuideId = guideId
  local savedStep = NS.charDB.guideSteps[guideId]
  NS.charDB.activeStep = (type(savedStep) == "number" and savedStep >= 1) and savedStep or 1
  self:AutoAdvance(false)
  if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
end

function Engine:CloseGuideTab(guideId)
  local tabs = self:EnsureOpenTabs()
  if #tabs <= 1 then return false end
  local idx = nil
  for i, gid in ipairs(tabs) do
    if gid == guideId then idx = i; break end
  end
  if not idx then return false end
  if type(NS.charDB.guideSteps) == "table" and NS.charDB.activeGuideId == guideId then
    NS.charDB.guideSteps[guideId] = NS.charDB.activeStep or 1
  end
  table.remove(tabs, idx)
  NS.charDB.openTabs = tabs

  if NS.charDB.activeGuideId == guideId then
    local nextId = tabs[math.min(idx, #tabs)] or tabs[1]
    if nextId then
      NS.charDB.activeGuideId = nil
      self:SelectGuide(nextId)
      return true
    end
  end
  if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
  return true
end

function Engine:EvaluateStep(guide, idx)
  local step = guide and guide.steps and guide.steps[idx]
  if not step then return nil end

  local key = self:GetStepKey(guide, idx)
  local manualDone = NS.charDB and NS.charDB.manualDone and NS.charDB.manualDone[key] == true
  local skipped = NS.charDB and NS.charDB.skipped and NS.charDB.skipped[key] == true

  -- Gather unique ordered quest IDs attached to this step
  local qids = {}
  local seenQ = {}
  local function addQ(qid)
    local n = tonumber(qid)
    if n and n > 0 and not seenQ[n] then
      seenQ[n] = true
      table.insert(qids, n)
    end
  end
  if step.questId then addQ(step.questId) end
  if step.altQuestIds then
    for _, qid in ipairs(step.altQuestIds) do addQ(qid) end
  end
  if step.anyQuestIds then
    for _, qid in ipairs(step.anyQuestIds) do addQ(qid) end
  end

  local isHubMulti = (guide and guide.category == "Leveling (1-60)" and #qids > 1 and not step.anyQuestIds and not step.anyComplete)
  local action = step.action
  local questRows = {}
  local questsDone = 0
  local questsSatisfied = 0
  local activeQuestIds = {}
  local activeQuestId = nil

  for _, qid in ipairs(qids) do
    local qDone = NS:IsQuestCompleted(qid)
    local qActive = (not qDone) and NS:IsQuestActive(qid)
    local qReady = false
    if qActive then
      table.insert(activeQuestIds, qid)
      if not activeQuestId then activeQuestId = qid end
      local objs = NS:GetQuestObjectives(qid)
      if #objs > 0 then
        qReady = true
        for _, o in ipairs(objs) do
          if not o.finished then
            qReady = false
            break
          end
        end
      end
    end
    if qDone then
      questsDone = questsDone + 1
    end
    local satisfied = qDone
    if action == "accept" then
      satisfied = qDone or qActive
    elseif action == "objective" then
      satisfied = qDone or qReady
    end
    if satisfied then
      questsSatisfied = questsSatisfied + 1
    end
    table.insert(questRows, {
      id = qid,
      title = NS.GetQuestTitle and NS:GetQuestTitle(qid) or ("Quest #" .. tostring(qid)),
      done = qDone,
      active = qActive,
      ready = qReady,
      satisfied = satisfied,
    })
  end

  local done = manualDone
  if not done and #qids > 0 then
    if isHubMulti then
      if questsSatisfied >= #qids then
        done = true
      end
    else
      if questsSatisfied > 0 then
        done = true
      end
    end
  end
  if not done and step.ownItemId and step.ownItemId > 0 then
    if NS:GetItemOwnedCount(step.ownItemId) > 0 then
      done = true
    end
  end

  local profName = step.profName or (guide and guide.profName)
  local profSkill, profMax = 0, 0
  if profName and NS.GetProfessionSkill then
    profSkill, profMax = NS:GetProfessionSkill(profName)
    if not done and step.targetSkill and step.targetSkill > 0 and profSkill >= step.targetSkill then
      done = true
    end
    if not done and step.targetMaxSkill and step.targetMaxSkill > 0 and profMax >= step.targetMaxSkill and (not step.targetSkill or profSkill >= step.targetSkill) then
      done = true
    end
  end

  local itemsStatus = {}
  local allItemsReady = true
  if step.items and #step.items > 0 then
    for _, it in ipairs(step.items) do
      local need = tonumber(it.qty) or 1
      local isLearned = (it.learnedByMaxSkill and profMax >= it.learnedByMaxSkill) and true or false
      local owned = isLearned and need or NS:GetItemOwnedCount(it.id)
      local ahUnit = (not isLearned and it.buyable) and NS:GetAHPrice(it.id) or 0
      local missing = isLearned and 0 or math.max(0, need - owned)
      if missing > 0 then allItemsReady = false end
      table.insert(itemsStatus, {
        id = it.id,
        name = NS:GetItemName(it.id, it.name),
        owned = owned,
        qty = need,
        missing = missing,
        learned = isLearned,
        buyable = it.buyable == true,
        ahUnit = ahUnit,
        missingCost = (ahUnit > 0 and missing > 0) and (ahUnit * missing) or 0,
      })
    end
    if not done and step.completeByItems and allItemsReady then
      done = true
    end
  end

  local objectives = {}
  if isHubMulti and #activeQuestIds > 1 then
    for _, qid in ipairs(activeQuestIds) do
      local qTitle = NS.GetQuestTitle and NS:GetQuestTitle(qid) or ("Quest #" .. tostring(qid))
      for _, obj in ipairs(NS:GetQuestObjectives(qid)) do
        table.insert(objectives, {
          text = qTitle .. ": " .. tostring(obj.text or ""),
          finished = obj.finished,
        })
      end
    end
  elseif activeQuestId then
    objectives = NS:GetQuestObjectives(activeQuestId)
  end

  return {
    key = key,
    idx = idx,
    step = step,
    done = done,
    manualDone = manualDone,
    skipped = skipped,
    activeQuestId = activeQuestId,
    action = action,
    quests = questRows,
    questsDone = questsDone,
    questsSatisfied = questsSatisfied,
    questsTotal = #qids,
    isHubMulti = isHubMulti,
    profName = profName,
    profSkill = profSkill,
    profMax = profMax,
    targetSkill = step.targetSkill,
    items = itemsStatus,
    objectives = objectives,
  }
end

function Engine:SyncCompletedQuests(switchToBest)
  local seenDone = {}
  local seenActive = {}
  local totalCompleted = 0
  local totalActive = 0
  local syncedSteps = 0
  local lv = NS:GetPlayerLevel()
  local fac = NS:GetPlayerFaction()
  local activeLevelGuide = nil

  for _, gid in ipairs(NS.guideOrder or {}) do
    local g = NS.guides[gid]
    if g and g.steps and g.category ~= "Dungeons & Entrances" then
      local furthestActivityIdx = 0
      local guideHasActiveQuest = false
      local evals = {}

      for i = 1, #g.steps do
        local ev = self:EvaluateStep(g, i)
        evals[i] = ev
        if ev then
          if ev.quests then
            for _, q in ipairs(ev.quests) do
              if q.done and not seenDone[q.id] then
                seenDone[q.id] = true
                totalCompleted = totalCompleted + 1
              elseif q.active and not seenActive[q.id] then
                seenActive[q.id] = true
                totalActive = totalActive + 1
              end
              if q.active then
                guideHasActiveQuest = true
              end
            end
          end
          if ev.done or (ev.questsDone and ev.questsDone > 0) or ev.activeQuestId ~= nil then
            if i > furthestActivityIdx then
              furthestActivityIdx = i
            end
          end
        end
      end

      -- Mark passed non-quest travel/hearth steps done if player already progressed past them
      if furthestActivityIdx > 1 and NS.charDB and NS.charDB.manualDone then
        for i = 1, furthestActivityIdx - 1 do
          local ev = evals[i]
          if ev and (ev.questsTotal or 0) == 0 and not ev.done and not ev.skipped then
            NS.charDB.manualDone[ev.key] = true
            syncedSteps = syncedSteps + 1
          end
        end
      end

      if not activeLevelGuide and guideHasActiveQuest and g.category == "Leveling (1-60)" then
        if (not g.faction or g.faction == fac) and lv >= ((g.minLevel or 1) - 2) and lv <= ((g.maxLevel or 60) + 2) then
          activeLevelGuide = g
        end
      end
    end
  end

  local targetGuide = nil
  if switchToBest then
    targetGuide = activeLevelGuide or self:GetRecommendedGuide()
    if targetGuide then
      NS.charDB.activeGuideId = targetGuide.id
      local targetStep = nil
      local firstOpen = nil
      for i = 1, #targetGuide.steps do
        local ev = self:EvaluateStep(targetGuide, i)
        if ev and not ev.done and not ev.skipped then
          if not firstOpen then firstOpen = i end
          if not targetStep and ev.activeQuestId then
            targetStep = i
          end
        end
      end
      NS.charDB.activeStep = targetStep or firstOpen or #targetGuide.steps
      self:ApplyWaypointForActive()
      if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
      local cls = NS:GetPlayerClass()
      NS:Print(string.format(
        "Synced quest history (Lv %d %s): |cff2ecc71%d|r completed quests detected, |cff5dade2%d|r active in log -> |cffffd100%s|r (Step %d).",
        lv, cls, totalCompleted, totalActive, targetGuide.title, NS.charDB.activeStep
      ))
    end
  end

  return {
    completed = totalCompleted,
    active = totalActive,
    syncedSteps = syncedSteps,
    guide = targetGuide,
  }
end

function Engine:GetGuideProgress(guide)
  if not guide or not guide.steps then return 0, 0 end
  local total = #guide.steps
  local doneCount = 0
  for i = 1, total do
    local st = self:EvaluateStep(guide, i)
    if st and (st.done or st.skipped) then
      doneCount = doneCount + 1
    end
  end
  return doneCount, total
end

function Engine:GetShoppingList(guide)
  local g = guide or self:GetActiveGuide()
  if not g or not g.steps then return {}, 0, 0 end

  local byId = {}
  local order = {}
  local totalFees = 0

  for i = 1, #g.steps do
    local ev = self:EvaluateStep(g, i)
    if ev and not ev.done and not ev.skipped then
      if ev.step.goldFee and ev.step.goldFee > 0 then
        totalFees = totalFees + ev.step.goldFee
      end
      for _, it in ipairs(ev.items) do
        if it.buyable then
          local cur = byId[it.id]
          if not cur then
            cur = {
              id = it.id,
              name = it.name,
              qty = 0,
              owned = it.owned,
              ahUnit = it.ahUnit,
            }
            byId[it.id] = cur
            table.insert(order, cur)
          end
          cur.qty = cur.qty + it.qty
        end
      end
    end
  end

  local totalAH = 0
  for _, row in ipairs(order) do
    row.missing = math.max(0, row.qty - row.owned)
    row.missingCost = (row.ahUnit > 0 and row.missing > 0) and (row.ahUnit * row.missing) or 0
    totalAH = totalAH + row.missingCost
  end
  return order, totalAH, totalFees
end

function Engine:ApplyWaypointForActive()
  local g = self:GetActiveGuide()
  if not g or not NS.Arrow then return end
  local idx = math.max(1, math.min(#g.steps, NS.charDB.activeStep or 1))
  local step = g.steps[idx]
  local wp = nil
  if step and type(step.dynamicWaypoint) == "function" then
    local ok, dynWp = pcall(step.dynamicWaypoint)
    if ok and type(dynWp) == "table" and dynWp.mapID and dynWp.x and dynWp.y then
      wp = dynWp
    end
  end
  if not wp and step and type(step.items) == "table" and #step.items > 0 then
    local profName = step.profName or (g and g.profName)
    local _, profMax = 0, 0
    if profName and NS.GetProfessionSkill then
      _, profMax = NS:GetProfessionSkill(profName)
    end
    local allCollected = true
    for _, it in ipairs(step.items) do
      local isLearned = (it.learnedByMaxSkill and profMax >= it.learnedByMaxSkill) and true or false
      local owned = isLearned and (it.qty or 1) or ((it.id and NS.GetItemOwnedCount and NS:GetItemOwnedCount(it.id)) or 0)
      if owned < (it.qty or 1) then
        allCollected = false
        if type(it.waypoint) == "table" and it.waypoint.mapID and it.waypoint.x and it.waypoint.y then
          wp = it.waypoint
        end
        break
      end
    end
    if allCollected and type(step.turninWaypoint) == "table" and step.turninWaypoint.mapID and step.turninWaypoint.x and step.turninWaypoint.y then
      wp = step.turninWaypoint
    end
  end
  if not wp and step then
    wp = step.waypoint
  end
  if wp then
    NS.Arrow:SetTarget(wp.mapID, wp.x, wp.y, wp.label or step.title)
  else
    NS.Arrow:Clear()
  end
end

function Engine:AutoAdvance(forceReset)
  local g = self:GetActiveGuide()
  if not g or not g.steps or #g.steps == 0 then return end
  local cur = NS.charDB.activeStep or 1
  if forceReset or cur < 1 or cur > #g.steps then cur = 1 end

  local ev = self:EvaluateStep(g, cur)
  if ev and not ev.done and not ev.skipped then
    NS.charDB.activeStep = cur
    if type(NS.charDB.guideSteps) == "table" then NS.charDB.guideSteps[g.id] = cur end
    self:ApplyWaypointForActive()
    return
  end

  for i = 1, #g.steps do
    local s = self:EvaluateStep(g, i)
    if s and not s.done and not s.skipped then
      NS.charDB.activeStep = i
      if type(NS.charDB.guideSteps) == "table" then NS.charDB.guideSteps[g.id] = i end
      self:ApplyWaypointForActive()
      return
    end
  end

  -- All complete
  NS.charDB.activeStep = #g.steps
  if type(NS.charDB.guideSteps) == "table" then NS.charDB.guideSteps[g.id] = #g.steps end
  if NS.Arrow then NS.Arrow:Clear() end
end

function Engine:JumpToStep(idx)
  local g = self:GetActiveGuide()
  if not g or not g.steps then return end
  local n = math.max(1, math.min(#g.steps, tonumber(idx) or 1))
  NS.charDB.activeStep = n
  if type(NS.charDB.guideSteps) == "table" then NS.charDB.guideSteps[g.id] = n end
  self:ApplyWaypointForActive()
  if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
end

function Engine:NextStep()
  local g = self:GetActiveGuide()
  if not g then return end
  self:JumpToStep((NS.charDB.activeStep or 1) + 1)
end

function Engine:PrevStep()
  self:JumpToStep((NS.charDB.activeStep or 1) - 1)
end

function Engine:ToggleDone(idx)
  local g = self:GetActiveGuide()
  if not g then return end
  local n = idx or NS.charDB.activeStep or 1
  local key = self:GetStepKey(g, n)
  if NS.charDB.manualDone[key] then
    NS.charDB.manualDone[key] = nil
  else
    NS.charDB.manualDone[key] = true
    NS.charDB.skipped[key] = nil
    self:AutoAdvance(false)
  end
  if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
end

function Engine:ToggleSkip(idx)
  local g = self:GetActiveGuide()
  if not g then return end
  local n = idx or NS.charDB.activeStep or 1
  local key = self:GetStepKey(g, n)
  if NS.charDB.skipped[key] then
    NS.charDB.skipped[key] = nil
  else
    NS.charDB.skipped[key] = true
    self:AutoAdvance(false)
  end
  if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
end

function Engine:OnWaypointArrived()
  local g = self:GetActiveGuide()
  if not g or not g.steps then return false end
  local cur = math.max(1, math.min(#g.steps, NS.charDB.activeStep or 1))
  local ev = self:EvaluateStep(g, cur)
  if not ev or ev.done or ev.skipped then return false end
  local st = ev.step
  if not st then return false end
  local isTravel = (st.tag == "GOTO" or st.action == "goto" or st.action == "fly")
  if isTravel and (ev.questsTotal or 0) == 0 then
    NS.charDB.manualDone[ev.key] = true
    NS.charDB.skipped[ev.key] = nil
    self:AutoAdvance(false)
    if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
    NS:Print("Arrived — advancing to next step.")
    return true
  end
  return false
end

local function IsGuideQuestID(qid)
  qid = tonumber(qid)
  if not qid or qid <= 0 then return false end
  local g = Engine:GetActiveGuide()
  if not g or not g.steps then return false end
  for _, step in ipairs(g.steps) do
    if step.questId == qid then return true end
    if step.altQuestIds then
      for _, a in ipairs(step.altQuestIds) do
        if a == qid then return true end
      end
    end
    if step.anyQuestIds then
      for _, a in ipairs(step.anyQuestIds) do
        if a == qid then return true end
      end
    end
  end
  return false
end

function NS:InitEngine()
  local f = CreateFrame("Frame")
  for _, ev in ipairs({
    "PLAYER_ENTERING_WORLD",
    "ZONE_CHANGED_NEW_AREA",
    "ZONE_CHANGED",
    "QUEST_DATA_LOAD_RESULT",
    "SKILL_LINES_CHANGED",
    "TRADE_SKILL_UPDATE",
    "QUEST_ACCEPTED",
    "QUEST_TURNED_IN",
    "QUEST_REMOVED",
    "QUEST_LOG_UPDATE",
    "BAG_UPDATE_DELAYED",
    "GOSSIP_SHOW",
    "QUEST_DETAIL",
    "QUEST_PROGRESS",
    "QUEST_COMPLETE",
  }) do
    pcall(f.RegisterEvent, f, ev)
  end

  local pendingTitleRefresh = false
  local pendingQuestRefresh = false
  f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_ENTERING_WORLD" then
      -- Rebuild guides once player class/faction/race are guaranteed populated
      NS:BuildGuides()
      local hadGuide = (NS.charDB and NS.charDB.activeGuideId ~= nil and NS.guides[NS.charDB.activeGuideId] ~= nil)
      Engine:SyncCompletedQuests(not hadGuide)
      Engine:AutoAdvance(false)
      if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
      if NS.UI and NS.UI.RefreshDungeonFinder and NS.UI.dungFrame and NS.UI.dungFrame:IsShown() then
        NS.UI:RefreshDungeonFinder()
      end
    elseif event == "QUEST_DATA_LOAD_RESULT" then
      if not pendingTitleRefresh then
        pendingTitleRefresh = true
        if C_Timer and C_Timer.After then
          C_Timer.After(0.15, function()
            pendingTitleRefresh = false
            if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
          end)
        else
          pendingTitleRefresh = false
          if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
        end
      end
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
      local g = Engine:GetActiveGuide()
      local cur = NS.charDB and NS.charDB.activeStep or 1
      local st = g and g.steps and g.steps[cur]
      if st and type(st.dynamicWaypoint) == "function" then
        Engine:ApplyWaypointForActive()
      end
      if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
      if NS.UI and NS.UI.RefreshDungeonFinder and NS.UI.dungFrame and NS.UI.dungFrame:IsShown() then
        NS.UI:RefreshDungeonFinder()
      end
    elseif event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" or event == "QUEST_REMOVED" or event == "QUEST_LOG_UPDATE" or event == "BAG_UPDATE_DELAYED" or event == "SKILL_LINES_CHANGED" or event == "TRADE_SKILL_UPDATE" then
      if event == "QUEST_ACCEPTED" then
        local qid = tonumber(arg2) or tonumber(arg1)
        if qid and qid > 0 then
          NS._recentlyAccepted = NS._recentlyAccepted or {}
          NS._recentlyAccepted[qid] = (GetTime and GetTime()) or 1
        end
      elseif event == "QUEST_TURNED_IN" or event == "QUEST_REMOVED" then
        local qid = tonumber(arg1)
        if qid and qid > 0 and NS._recentlyAccepted then
          NS._recentlyAccepted[qid] = nil
        end
      end
      Engine:AutoAdvance(false)
      if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
      if (event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" or event == "QUEST_REMOVED") and not pendingQuestRefresh then
        if C_Timer and C_Timer.After then
          pendingQuestRefresh = true
          C_Timer.After(0.15, function()
            pendingQuestRefresh = false
            Engine:AutoAdvance(false)
            if NS.UI and NS.UI.Refresh then NS.UI:Refresh() end
          end)
        end
      end
    elseif event == "GOSSIP_SHOW" then
      if NS.db and NS.db.autoGossip ~= false and not (IsShiftKeyDown and IsShiftKeyDown()) and C_GossipInfo then
        if C_GossipInfo.GetActiveQuests and C_GossipInfo.SelectActiveQuest then
          local ok, active = pcall(C_GossipInfo.GetActiveQuests)
          if ok and type(active) == "table" then
            for _, q in ipairs(active) do
              if q.isComplete and IsGuideQuestID(q.questID) then
                pcall(C_GossipInfo.SelectActiveQuest, q.questID)
                return
              end
            end
          end
        end
        if C_GossipInfo.GetAvailableQuests and C_GossipInfo.SelectAvailableQuest then
          local ok, avail = pcall(C_GossipInfo.GetAvailableQuests)
          if ok and type(avail) == "table" then
            for _, q in ipairs(avail) do
              if IsGuideQuestID(q.questID) then
                pcall(C_GossipInfo.SelectAvailableQuest, q.questID)
                return
              end
            end
          end
        end
      end
    elseif event == "QUEST_DETAIL" then
      if NS.db.autoQuest and not (IsShiftKeyDown and IsShiftKeyDown()) and GetQuestID and AcceptQuest then
        if IsGuideQuestID(GetQuestID()) then
          pcall(AcceptQuest)
        end
      end
    elseif event == "QUEST_PROGRESS" then
      if NS.db.autoQuest and not (IsShiftKeyDown and IsShiftKeyDown()) and GetQuestID and CompleteQuest and IsQuestCompletable then
        if IsGuideQuestID(GetQuestID()) and IsQuestCompletable() then
          pcall(CompleteQuest)
        end
      end
    elseif event == "QUEST_COMPLETE" then
      if NS.db.autoQuest and not (IsShiftKeyDown and IsShiftKeyDown()) and GetQuestID and GetQuestReward and GetNumQuestChoices then
        if IsGuideQuestID(GetQuestID()) and (GetNumQuestChoices() or 0) <= 1 then
          pcall(GetQuestReward, 1)
        end
      end
    end
  end)
end
