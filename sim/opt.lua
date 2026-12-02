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
ops.anoint = function(o) return addLine("Amulet", o.line, { crafted = true }) end
ops.item = function(o) return setItem(o.slot, o.raw) end
ops.toggle = function(o) local g = group(o.group); if g then g.enabled = o.enabled end return g ~= nil end
ops.gem = function(o)
  local g = group(o.group); if not g then return false end
  g.gemList[o.index] = { nameSpec = o.name, level = o.level or 20, quality = o.quality or 20, enabled = true, enableGlobal1 = true, enableGlobal2 = true, count = 1 }
  return true
end
ops["node+"] = function(o) for _, n in pairs(build.spec.nodes) do if (n.dn == o.name or n.id == o.id) and n.path and not n.alloc then build.spec:AllocNode(n) return true end end return false end
ops["node-"] = function(o) for _, n in pairs(build.spec.nodes) do if (n.dn == o.name or n.id == o.id) and n.alloc then build.spec:DeallocNode(n) return true end end return false end
ops.config = function(o) build.configTab.input[o.key] = o.value; return true end

local types = { "Physical", "Lightning", "Cold", "Fire", "Chaos" }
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
    Phys = o.PhysicalMaximumHitTaken, Crit = o.CritChance, Charges = o.PowerCharges }
end
local function clean(v) if v == math.huge then return 1e15 end return v end
local best
for i, c in ipairs(cands) do
  loadBuildFromXML(baseXml, "opt")
  local ok = true
  for _, o in ipairs(c.ops or {}) do ok = ops[o.op](o) and ok end
  build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame")
  local m = metrics()
  for k, v in pairs(m) do m[k] = clean(v) end
  io.write("@@OPT@@" .. dk.encode({ i = i, name = c.name, ok = ok, m = m }) .. "\n")
  if c.save then local sf = io.open(c.save, "wb"); sf:write(build:SaveDB("code")); sf:close() end
end
