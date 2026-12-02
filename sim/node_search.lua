-- 트리 노드 검색기: 정규식에 맞는 notable/keystone 을 경로비용과 함께 순위화.
-- luajit node_search.lua <Class> <Ascendancy> <lua패턴(소문자)> [allocated,node,names,...]  (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local cls, asc, pat, pre = ARGS[1], ARGS[2], ARGS[3], ARGS[4]
local tree = main:LoadTree("3_30")
local classId, ascId
for id, c in pairs(tree.classes) do if c.name == cls then classId = id; for a, ac in pairs(c.classes) do if ac.name == asc then ascId = a end end end end
loadBuildFromXML(([[<PathOfBuilding><Build level="95" targetVersion="3_0" className="%s" ascendClassName="%s" mainSocketGroup="1"/><Tree activeSpec="1"><Spec treeVersion="3_30" classId="%d" ascendClassId="%d" nodes=""/></Tree><Skills/><Items/><Config/></PathOfBuilding>]]):format(cls, asc, classId, ascId))
local ps = build.spec
if pre then for name in pre:gmatch("[^,]+") do for _, n in pairs(ps.nodes) do if n.dn == name and not n.ascendancyName and n.path then ps:AllocNode(n) end end end end
local rows = {}
for _, n in pairs(ps.nodes) do
  if (n.type == "Notable" or n.type == "Keystone") and not n.ascendancyName and n.path and not n.alloc then
    local txt = table.concat(n.sd or {}, " / ")
    if txt:lower():find(pat) then rows[#rows + 1] = { cost = #n.path, n = n, txt = txt } end
  end
end
table.sort(rows, function(a, b) return a.cost < b.cost end)
for i = 1, math.min(#rows, tonumber(os.getenv("TOP") or 40)) do
  local r = rows[i]
  print(("%3d  [%d] %s%s :: %s"):format(r.cost, r.n.id, r.n.dn, r.n.type == "Keystone" and " (KS)" or "", r.txt))
end
