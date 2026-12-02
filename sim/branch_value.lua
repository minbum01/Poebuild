-- 가지 효율: 찍힌 notable/keystone/socket 각각 해제 시 (해제 포인트, DPS, EHP)  (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = io.open(ARGS[1], "rb"); local xml = f:read("*a"); f:close()
loadBuildFromXML(xml, "bv")
local o = build.calcsTab.mainOutput; local base = { DPS = o.CombinedDPS, EHP = o.TotalEHP }
local ids = {}
for id, n in pairs(build.spec.allocNodes) do
  if not n.ascendancyName and (n.type == "Notable" or n.type == "Keystone" or n.type == "Socket") then ids[#ids + 1] = id end
end
local rows = {}
for _, id in ipairs(ids) do
  loadBuildFromXML(xml, "bv"); local ps = build.spec; local n = ps.nodes[id]
  local b = ps:CountAllocNodes(); ps:DeallocNode(n); build.buildFlag = true; runCallback("OnFrame")
  local oo = build.calcsTab.mainOutput
  rows[#rows + 1] = { id = id, name = n.dn, type = n.type, pts = b - ps:CountAllocNodes(), DPS = oo.CombinedDPS, EHP = oo.TotalEHP, text = table.concat(n.sd or {}, " / ") }
end
io.write("@@BV@@" .. dk.encode({ base = base, rows = rows }) .. "\n")
