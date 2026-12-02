-- 트리 교환 탐색용 측정: 찍힌 notable 제거 손실 / 후보 notable 추가 이득 (포인트당)
-- luajit tree_exchange.lua <build.xml> <pattern> <maxcost>   -> @@TX@@ JSON 줄들 (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = assert(io.open(ARGS[1], "rb")); local xml = f:read("*a"); f:close()
local pat, maxcost = ARGS[2]:lower(), tonumber(ARGS[3] or 8)
local PROTECT = { ["Chaos Inoculation"] = true, ["Mind Over Matter"] = true, ["Eternal Youth"] = true }
local function S() local o = build.calcsTab.mainOutput
  return { DPS = o.CombinedDPS, EHP = o.TotalEHP, Phys = o.PhysicalMaximumHitTaken, MoM = o.sharedMindOverMatter } end
local function recalc() build.buildFlag = true; runCallback("OnFrame") end
loadBuildFromXML(xml, "tx")
local base = S(); io.write("@@TX@@" .. dk.encode({ kind = "base", m = base }) .. "\n")
local rem, add = {}, {}
for id, n in pairs(build.spec.allocNodes) do
  if n.type == "Notable" and not n.ascendancyName and not PROTECT[n.dn] then rem[#rem + 1] = id end
end
for id, n in pairs(build.spec.nodes) do
  if n.type == "Notable" and not n.ascendancyName and not n.alloc and n.path and #n.path <= maxcost
     then
    local txt = table.concat(n.sd or {}, " / "):lower()
    for alt in pat:gmatch("[^|]+") do if txt:find(alt, 1, true) then add[#add + 1] = id break end end
  end
end
for _, id in ipairs(rem) do
  loadBuildFromXML(xml, "tx"); local ps = build.spec; local n = ps.nodes[id]
  local before = ps:CountAllocNodes(); ps:DeallocNode(n); recalc()
  io.write("@@TX@@" .. dk.encode({ kind = "rem", id = id, name = n.dn, pts = before - ps:CountAllocNodes(), m = S() }) .. "\n")
end
for _, id in ipairs(add) do
  loadBuildFromXML(xml, "tx"); local ps = build.spec; local n = ps.nodes[id]
  local before = ps:CountAllocNodes(); ps:AllocNode(n); recalc()
  io.write("@@TX@@" .. dk.encode({ kind = "add", id = id, name = n.dn, pts = ps:CountAllocNodes() - before, m = S() }) .. "\n")
end
