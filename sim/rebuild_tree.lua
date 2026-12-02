-- 트리 재연결: 목표 노드(notable/keystone/소켓/명시 노드)만 남기고 비운 뒤, 가장 가까운 목표부터 최단경로로 재할당.
-- luajit rebuild_tree.lua <in.xml> <out.xml> [extraKeepIds,...]   (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = io.open(ARGS[1], "rb"); loadBuildFromXML(f:read("*a"), "rt"); f:close()
local ps = build.spec
local before = ps:CountAllocNodes()
local targets, keep = {}, {}
for id in (ARGS[3] or ""):gmatch("%d+") do keep[tonumber(id)] = true end
-- Healthy Mind 반경 생명력 노드는 가치가 있으므로 유지 대상
local hmSock
for nid, iid in pairs(ps.jewels) do local it = build.itemsTab.items[iid]; if it and it.title == "Healthy Mind" then hmSock = nid end end
for id, n in pairs(ps.allocNodes) do
  if not n.ascendancyName and n.type ~= "ClassStart" and n.type ~= "AscendClassStart" then
    local t = table.concat(n.sd or {}, " ")
    local inHM = hmSock and ps.nodes[hmSock].nodesInRadius and ps.nodes[hmSock].nodesInRadius[3][id] and t:find("maximum Life")
    if n.type == "Notable" or n.type == "Keystone" or n.type == "Socket" or n.type == "Mastery" or keep[id] or inHM then targets[#targets + 1] = id end
  end
end
local mastery = {}; for k, v in pairs(ps.masterySelections) do mastery[k] = v end
-- 비우기 (어센던시 유지)
for id, n in pairs(ps.allocNodes) do
  if not n.ascendancyName and n.type ~= "ClassStart" and n.type ~= "AscendClassStart" then n.alloc = false; ps.allocNodes[id] = nil end
end
ps:BuildAllDependsAndPaths()
-- 가장 가까운 목표부터
local remaining = {}; for _, id in ipairs(targets) do remaining[id] = true end
while next(remaining) do
  local best, bd
  for id in pairs(remaining) do local n = ps.nodes[id]; if n.alloc then remaining[id] = nil elseif n.path and (not bd or #n.path < bd) then best, bd = id, #n.path end end
  if not best then break end
  ps:AllocNode(ps.nodes[best]); remaining[best] = nil
end
for k, v in pairs(mastery) do if ps.nodes[k] and ps.nodes[k].alloc then ps.masterySelections[k] = v end end
ps:BuildAllDependsAndPaths(); build.buildFlag = true; runCallback("OnFrame")
local after = ps:CountAllocNodes()
local lost = 0; for id in pairs(remaining) do lost = lost + 1 end
local out = io.open(ARGS[2], "wb"); out:write(build:SaveDB("code")); out:close()
print(("@@RT@@ before=%d after=%d targets=%d unreached=%d"):format(before, after, #targets, lost))
