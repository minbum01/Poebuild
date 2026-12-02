-- 후보 평가기: 기준 빌드에 "변경 묶음"을 적용해 DPS/EHP/누수/마나 측정.
-- luajit opt.lua <base.xml> <candidates.json> [out_best.xml]   (cwd = PoB/src)
-- 변경(op): {op="implicit",slot,line} {op="anoint",line} {op="toggle",group,enabled}
--           {op="gem",group,index,name} {op="item",slot,raw} {op="node+",name} {op="node-",name} {op="config",key,value}
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = assert(io.open(ARGS[1], "rb")); local baseXml = f:read("*a"); f:close()
local cf = assert(io.open(ARGS[2], "rb")); local cands = dk.decode(cf:read("*a")); cf:close()

local function setItem(slot, raw)
  local it = build.itemsTab
  it:CreateDisplayItemFromRaw(raw, true)
  local item = it.displayItem
  if not item then return false end
  it:AddDisplayItem(true); it.slots[slot]:SetSelItemId(item.id); return true
end
local function slotRaw(slot)
  local id = build.itemsTab.slots[slot] and build.itemsTab.slots[slot].selItemId
  local item = id and build.itemsTab.items[id]
  return item and item:BuildRaw()
end
local function group(label)
  for _, sg in ipairs(build.skillsTab.socketGroupList) do if sg.label == label then return sg end end
end
local ops = {}
local function addLine(slot, line, extra)
  local raw = slotRaw(slot); if not raw then return false end
  local item = new("Item"):Item(raw)
  local ml = { line = line }
  for k, v in pairs(extra or {}) do ml[k] = v end
  table.insert(item.implicitModLines, ml)
  if not ml.crafted then item.corrupted = true end
  item:BuildAndParseRaw()
  return setItem(slot, item:BuildRaw())
end
ops.implicit = function(o) return addLine(o.slot, o.line) end
-- 타락 = 고정옵션 전체 교체 (최대 2줄, 이중 타락). 고유의 원래 고정옵션도 사라짐.
ops.implicits = function(o)
  local raw = slotRaw(o.slot); if not raw then return false end
  if #o.lines > 2 then return false end
  local item = new("Item"):Item(raw)
  item.implicitModLines = {}
  for _, l in ipairs(o.lines) do table.insert(item.implicitModLines, { line = l }) end
  item.corrupted = true
  item:BuildAndParseRaw()
  return setItem(o.slot, item:BuildRaw())
end
ops.anoint = function(o)  -- 도유는 1개: 기존 "Allocates" 줄 제거 후 추가
  local raw = slotRaw("Amulet"); if not raw then return false end
  local item = new("Item"):Item(raw)
  for i = #item.implicitModLines, 1, -1 do if item.implicitModLines[i].line:find("^Allocates ") then table.remove(item.implicitModLines, i) end end
  for i = #item.explicitModLines, 1, -1 do if item.explicitModLines[i].line:find("^Allocates ") then table.remove(item.explicitModLines, i) end end
  for i = #item.enchantModLines, 1, -1 do if item.enchantModLines[i].line:find("Allocates ") then table.remove(item.enchantModLines, i) end end
  table.insert(item.enchantModLines, { line = o.line, crafted = true })
  item:BuildAndParseRaw()
  return setItem("Amulet", item:BuildRaw())
end
ops.item = function(o) return setItem(o.slot, o.raw) end
ops.toggle = function(o) local g = group(o.group); if g then g.enabled = o.enabled end return g ~= nil end
ops.gem = function(o)
  local g = group(o.group); if not g then return false end
  g.gemList[o.index] = { nameSpec = o.name, level = o.level or 20, quality = o.quality or 20, enabled = true, enableGlobal1 = true, enableGlobal2 = true, count = 1 }
  build.skillsTab:ProcessSocketGroup(g)
  -- 레벨은 젬의 실제 최대치(naturalMaxLevel)를 넘지 않게 (각성 젬 5, Enhance 4 등)
  local gi = g.gemList[o.index]
  if gi.gemData and gi.gemData.naturalMaxLevel and gi.level > gi.gemData.naturalMaxLevel then gi.level = gi.gemData.naturalMaxLevel; build.skillsTab:ProcessSocketGroup(g) end
  return g.gemList[o.index].gemData ~= nil
end
ops["node+"] = function(o) for _, n in pairs(build.spec.nodes) do if (n.dn == o.name or n.id == o.id) and n.path and not n.alloc then build.spec:AllocNode(n) return true end end return false end
ops["node-"] = function(o) for _, n in pairs(build.spec.nodes) do if (n.dn == o.name or n.id == o.id) and n.alloc then build.spec:DeallocNode(n) return true end end return false end
ops.jewel = function(o)  -- {op="jewel", match="Watcher's Eye"|node=id|auto=true, raw}
  local it, ps = build.itemsTab, build.spec
  local node = o.node
  if o.auto then
    local best
    for id, n in pairs(ps.nodes) do
      if n.type == "Socket" and not n.expansionJewel and n.path and not (ps.jewels[id] and ps.jewels[id] > 0) and (not best or #n.path < #ps.nodes[best].path or (n.alloc and not ps.nodes[best].alloc)) then
        if n.alloc then best = id break end
        best = id
      end
    end
    node = best
  end
  if not node then for nid, iid in pairs(ps.jewels) do local item = it.items[iid]; if item and item.title and item.title:find(o.match, 1, true) then node = nid end end end
  if not node then return false end
  if not ps.nodes[node].alloc then ps:AllocNode(ps.nodes[node]) end
  it:PopulateSlots()
  if o.raw == "" then it.sockets[node]:SetSelItemId(0) return true end
  it:CreateDisplayItemFromRaw(o.raw, true); local item = it.displayItem; if not item then return false end
  it:AddDisplayItem(true); it.sockets[node]:SetSelItemId(item.id); return true
end
ops.addgroup = function(o)
  local lines = { "Label: " .. o.label, o.slot and ("Slot: " .. o.slot) or "" }
  for _, g in ipairs(o.gems) do lines[#lines + 1] = g .. " 20/20 1" end
  build.skillsTab:PasteSocketGroup(table.concat(lines, "\n")); return true
end
ops.fill = function(o)  -- {op="fill", pattern="maximum mana"} 남는 포인트를 마나 notable(점수/경로비용)로
  local ps = build.spec
  local budget = (build.characterLevel or 95) - 1 + 23 - (o.reserve or 0)
  local function val(t) local v = 0
    if o.kind == "crit" then
      for n in t:gmatch("(%d+)%% increased Critical Strike Chance") do v = v + tonumber(n) end
      for n in t:gmatch("(%d+)%% increased Global Critical Strike Chance") do v = v + tonumber(n) end
      for n in t:gmatch("%+(%d+)%% to Global Critical Strike Multiplier") do v = v + tonumber(n) * 1.5 end
      for n in t:gmatch("%+(%d+)%% to Critical Strike Multiplier") do v = v + tonumber(n) * 1.5 end
      return v end
    for n in t:gmatch("(%d+)%% increased maximum Mana") do v = v + tonumber(n) end
    for n in t:gmatch("%+(%d+) to maximum Mana") do v = v + tonumber(n) / 20 end
    return v end
  local added = 0
  while true do
    local used = ps:CountAllocNodes()
    local best, bs
    for _, n in pairs(ps.nodes) do
      if (n.type == "Notable" or n.type == "Normal") and not n.ascendancyName and not n.alloc and n.path and used + #n.path <= budget then
        local v = val(table.concat(n.sd or {}, " / "))
        if v > 0 and (not bs or v / #n.path > bs) then best, bs = n, v / #n.path end
      end
    end
    if not best then break end
    ps:AllocNode(best); added = added + 1
  end
  return true
end
ops.regroup = function(o)  -- 주스킬 묶음을 다른 슬롯으로, 앞 keep 개 젬만 유지
  local g = group(o.group); if not g then return false end
  g.slot = o.slot
  if o.keep then for i = #g.gemList, o.keep + 1, -1 do table.remove(g.gemList, i) end end
  build.skillsTab:ProcessSocketGroup(g); return true
end
ops.trim = function(o)  -- 예산 초과 시: 보호 대상 외 '끝 노드' 중 마나 가치 최저부터 해제
  local ps = build.spec
  local budget = (build.characterLevel or 95) - 1 + 23
  local protect = {}
  for _, nm in ipairs(o.protect or {}) do protect[nm] = true end
  local function val(n) local t = table.concat(n.sd or {}, " / "); local v = 0
    for x in t:gmatch("(%d+)%% increased maximum Mana") do v = v + tonumber(x) end
    for x in t:gmatch("%+(%d+) to maximum Mana") do v = v + tonumber(x) / 20 end
    for x in t:gmatch("(%d+)%% increased maximum Life") do v = v + tonumber(x) * 2 end  -- Healthy Mind 전환
    for x in t:gmatch("(%d+)%% increased") do v = v + tonumber(x) / 20 end
    if t:find("Maximum Power Charges") then v = v + 100 end   -- MoM(Aylardex) 직결
    if t:find("from Mana before Life") then v = v + 100 end
    if n.type == "Notable" then v = v + 1 end
    return v end
  if o.values then local vv = o.values; val = function(n) return vv[tostring(n.id)] or 1e9 end end
  local guard = 0
  while ps:CountAllocNodes() > budget and guard < 200 do
    guard = guard + 1
    local worst, wv
    for id, n in pairs(ps.allocNodes) do
      if (n.type == "Normal" or n.type == "Notable") and not n.ascendancyName and not protect[n.dn] and n.depends and #n.depends <= 1 then
        local v = val(n)
        if not wv or v < wv then worst, wv = n, v end
      end
    end
    if not worst then break end
    ps:DeallocNode(worst)
  end
  return ps:CountAllocNodes() <= budget
end
-- 클러스터: {op="cluster", large=raw, smalls={raw,...}}  바깥 대형 확장 홈(경로 최소)에 장착 → 하위 홈에 소형 장착 → 전 노드 할당
local function setSocketItem(nodeId, raw)
  local it, ps = build.itemsTab, build.spec
  it:PopulateSlots()
  it:CreateDisplayItemFromRaw(raw, true); local item = it.displayItem; if not item then return false end
  it:AddDisplayItem(true); it.sockets[nodeId]:SetSelItemId(item.id)
  ps:BuildClusterJewelGraphs(); it:PopulateSlots(); return true
end
ops.cluster = function(o)
  local ps = build.spec
  local best
  for id, n in pairs(ps.nodes) do
    if n.type == "Socket" and n.expansionJewel and n.expansionJewel.size == 2 and n.path and not (ps.jewels[id] and ps.jewels[id] > 0)
       and (not best or #n.path < #ps.nodes[best].path) then best = id end
  end
  if not best then return false end
  ps:AllocNode(ps.nodes[best])
  if not setSocketItem(best, o.large) then return false end
  local sg
  for _, g in pairs(ps.subGraphs) do if g.parentSocket and g.parentSocket.id == best then sg = g end end
  if not sg then return false end
  local subSockets = {}
  for _, n in ipairs(sg.nodes) do
    if n.type == "Socket" then subSockets[#subSockets + 1] = n.id end
  end
  table.sort(subSockets)
  for i, sid in ipairs(subSockets) do
    local raw = o.smalls and o.smalls[i]
    if raw then
      local n = ps.nodes[sid]; if n and n.path then ps:AllocNode(n) end
      setSocketItem(sid, raw)
    end
  end
  -- 모든 하위 그래프 노드 할당
  for pass = 1, 3 do
    for _, g in pairs(ps.subGraphs) do
      for _, n in ipairs(g.nodes) do
        local sn = ps.nodes[n.id]
        if sn and not sn.alloc and sn.path and sn.type ~= "Socket" then ps:AllocNode(sn) end
      end
    end
  end
  return true
end
ops.influence = function(o)  -- {op="influence", slot, name="Hunter"}: 현재 아이템에 영향력 추가
  local raw = slotRaw(o.slot); if not raw then return false end
  local a, b, c, rest = raw:match("^([^\n]*)\n([^\n]*)\n([^\n]*)\n(.*)$")
  return setItem(o.slot, a .. "\n" .. b .. "\n" .. c .. "\n" .. o.name .. " Item\n" .. rest)
end
ops.fixgems = function(o)  -- 모든 젬 레벨을 naturalMaxLevel 이하로
  for _, g in ipairs(build.skillsTab.socketGroupList) do
    for _, gi in ipairs(g.gemList) do
      if gi.gemData and gi.gemData.naturalMaxLevel and gi.level > gi.gemData.naturalMaxLevel then gi.level = gi.gemData.naturalMaxLevel end
    end
    build.skillsTab:ProcessSocketGroup(g)
  end
  return true
end
ops.config = function(o) build.configTab.input[o.key] = o.value; return true end

local types = { "Physical", "Lightning", "Cold", "Fire", "Chaos" }
-- PoB 미반영 마나 회복: "X% chance to Recover Y% of Mana when you use a Skill" (Watcher's Eye 등) → 기대값 X*Y*마나*공속
local function manualRecover(o)
  local tot = 0
  for _, it in pairs(build.itemsTab.items) do
    for _, ml in ipairs(it.explicitModLines or {}) do
      local c, p = ml.line:match("(%d+)%% chance to Recover (%d+)%% of Mana when you use a Skill")
      if c then tot = tot + tonumber(c) / 100 * tonumber(p) / 100 * (o.Mana or 0) * (o.Speed or 0) end
    end
  end
  return tot
end
local function metrics()
  local o = build.calcsTab.mainOutput
  local shift = build.calcsTab.mainEnv.player.damageShiftTable
  local leak = 0
  for _, src in ipairs(types) do
    local l = 0
    for _, dst in ipairs(types) do
      local pct = (shift[src] and shift[src][dst]) or (src == dst and 100 or 0)
      if pct > 0 and not (dst == "Chaos" and o.ChaosMaximumHitTaken == math.huge) then
        local mom = math.min((o.sharedMindOverMatter or 0) + (o[dst .. "MindOverMatter"] or 0), 100)
        l = l + pct * (100 - mom) / 100
      end
    end
    leak = math.max(leak, l)
  end
  local minHit = math.huge
  for _, t in ipairs(types) do local h = o[t .. "MaximumHitTaken"]; if h and h < minHit then minHit = h end end
  return { DPS = o.CombinedDPS, EHP = o.TotalEHP, leak = leak, Mana = o.Mana, ManaUnreserved = o.ManaUnreserved,
    MoMraw = build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "DamageTakenFromManaBeforeLife"), minHit = minHit,
    Phys = o.PhysicalMaximumHitTaken, Crit = o.CritChance, Charges = o.PowerCharges,
    Regen = o.ManaRegenRecovery or 0, Leech = o.ManaLeechGainRate or 0, Speed = o.Speed or 0,
    -- 마나 순수지: 재생+흡수 - (Mind of the Council "Lose 3% of Mana when you use an Attack Skill", PoB 미반영)
    Manual = manualRecover(o),
    Net = (o.ManaRegenRecovery or 0) + (o.ManaLeechGainRate or 0) + manualRecover(o)
          - ((build.calcsTab.mainEnv.player.itemList and (function() for _, it in pairs(build.itemsTab.items) do if it.title and it.title:find("Mind of the Council") then return 0.03 end end return 0 end)()) or 0) * (o.Mana or 0) * (o.Speed or 0) }
end
local function clean(v) if v == math.huge then return 1e15 end return v end
local best
-- 감전 효과 자동: 주스킬이 감전 가능하면 PoB 보스 공식(CalcOffence.lua:5384-5404)으로 효과 계산해 설정, 불가면 0
local function autoShock()
  local env = build.calcsTab.mainEnv; local o = build.calcsTab.mainOutput; local mh = o.MainHand or o
  local chance = (mh.ShockChanceOnHit or 0) + (mh.ShockChanceOnCrit or 0)
  local eff = 0
  if chance > 0 then
    local L = env.enemyLevel; local isBoss = (env.configInput.enemyIsBoss or "Pinnacle") ~= "None"
    local thr = data.monsterAilmentThresholdTable[L] * (isBoss and 7.68 or 1)
      * (L >= 66 and (isBoss and data.mapLevelBossLifeMult[L] or data.mapLevelLifeMult[L]) or 1)
      * (L >= 66 and isBoss and data.mapLevelBossAilmentMult[L] or 1)
      * env.enemyDB:More(nil, "Life") * env.enemyDB:More(nil, "AilmentThreshold")
    eff = math.floor(math.min(50 * (((mh.LightningHitAverage or 0) / thr) ^ 0.4) * (mh.ShockEffectMod or 1), mh.MaximumShock or 50))
  end
  local cur = build.configTab.input.conditionShockEffect or 0
  if eff ~= cur then
    build.configTab.input.conditionEnemyShocked = eff > 0
    build.configTab.input.conditionShockEffect = eff > 0 and eff or nil
    build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame")
  end
  return eff
end
local function runOne(i, c)
  loadBuildFromXML(baseXml, "opt")
  local ok = true
  for _, o in ipairs(c.ops or {}) do ok = ops[o.op](o) and ok end
  build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame")
  local shock = autoShock()
  local m = metrics(); m.Shock = shock
  -- 최악 시나리오: 권능 충전 최소치
  local o = build.calcsTab.mainOutput
  if (o.PowerChargesMin or 0) < (o.PowerCharges or 0) then
    build.configTab.input.overridePowerCharges = o.PowerChargesMin
    build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame")
    local w = metrics(); m.leakMin = w.leak; m.EHPmin = w.EHP
    build.configTab.input.overridePowerCharges = nil
  else m.leakMin = m.leak; m.EHPmin = m.EHP end
  for k, v in pairs(m) do m[k] = clean(v) end
  io.write("@@OPT@@" .. dk.encode({ i = i, name = c.name, ok = ok, m = m }) .. "\n")
  if c.save then local sf = io.open(c.save, "wb"); sf:write(build:SaveDB("code")); sf:close() end
end
for i, c in ipairs(cands) do
  local okRun, err = pcall(runOne, i, c)
  if not okRun then
    io.write("@@OPT@@" .. dk.encode({ i = i, name = c.name, ok = false, err = tostring(err),
      m = { DPS = 0, EHP = 0, EHPmin = 0, leak = 100, leakMin = 100, Mana = 0, ManaUnreserved = 0, MoMraw = 0, minHit = 0, Phys = 0, Crit = 0, Charges = 0 } }) .. "\n")
  end
end
