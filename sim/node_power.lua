-- PoB 내장 노드 파워(PowerBuilder)를 지정 스탯 기준으로 실행 → 모든 노드의 추가/경로/제거 효과 JSON
-- luajit node_power.lua <build.xml> <stat1,stat2,...>   (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = assert(io.open(ARGS[1], "rb")); loadBuildFromXML(f:read("*a"), "np"); f:close()
local ct = build.calcsTab
local res = {}
for stat in ARGS[2]:gmatch("[^,]+") do
  local ps
  for _, e in ipairs(data.powerStatList) do if e.stat == stat then ps = e end end
  assert(ps, "powerStat 없음: " .. stat)
  ct.powerStat = ps; ct.powerMax = nil
  ct:PowerBuilder()   -- 코루틴 밖에서 호출 → 끝까지 실행
  for id, n in pairs(build.spec.nodes) do
    if n.power and n.power.singleStat and (n.type == "Notable" or n.type == "Keystone" or n.type == "Normal" or n.type == "Socket") and not n.ascendancyName then
      local r = res[id] or { id = id, name = n.dn, type = n.type, alloc = n.alloc and true or false, dist = n.power.distance or (n.path and #n.path) or 0, text = table.concat(n.sd or {}, " / ") }
      r[stat] = n.power.singleStat; r[stat .. "_path"] = n.power.pathPower
      res[id] = r
    end
  end
end
local list = {}; for _, r in pairs(res) do list[#list + 1] = r end
io.write("@@NP@@" .. dk.encode(list) .. "\n")
