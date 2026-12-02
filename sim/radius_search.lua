-- 보석 홈 검색기: 홈별 반경(Large/Medium) 안 노드 중 패턴 합계와 미할당 비용.
-- luajit radius_search.lua <build.xml> <lua패턴: 숫자 캡처> <반경 index: 1=Small 2=Medium 3=Large>  (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = assert(io.open(ARGS[1], "rb")); loadBuildFromXML(f:read("*a"), "r"); f:close()
local pat, ri = ARGS[2], tonumber(ARGS[3] or 3)
local ps = build.spec
local rows = {}
for id, sock in pairs(ps.nodes) do
  if sock.type == "Socket" and not sock.expansionJewel and sock.nodesInRadius and sock.nodesInRadius[ri] then
    local sumAlloc, sumAll, n = 0, 0, 0
    for nid, nd in pairs(sock.nodesInRadius[ri]) do
      for _, s in ipairs(nd.sd or {}) do
        local v = tonumber(s:match(pat))
        if v then sumAll = sumAll + v; n = n + 1; if nd.alloc then sumAlloc = sumAlloc + v end end
      end
    end
    if sumAll > 0 then rows[#rows + 1] = { id = id, alloc = sumAlloc, all = sumAll, n = n, cost = sock.alloc and 0 or #(sock.path or {}), used = ps.jewels[id] and ps.jewels[id] > 0 } end
  end
end
table.sort(rows, function(a, b) return a.all > b.all end)
print("socket  이미찍힌합  반경전체합  노드수  홈비용  사용중")
for i = 1, math.min(12, #rows) do local r = rows[i]; print(("%6d  %8d  %8d  %5d  %5d  %s"):format(r.id, r.alloc, r.all, r.n, r.cost, r.used and "Y" or "")) end
