-- Thread of Hope 기하 검색: (GV홈,시드)의 목표 노드(바뀐 notable + Divine Flesh 키스톤 + GV홈) 를 고리로 가장 많이 덮는 (ToH홈, 고리) 조합.
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = io.open(ARGS[1], "rb"); loadBuildFromXML(f:read("*a"), "th"); f:close()
local G = dk.decode(io.open(ARGS[2]):read("*a"))
local ps = build.spec; local tree = ps.tree
local rings = {}
for _, r in ipairs(data.jewelRadius) do if r.label == "Variable" then rings[#rings + 1] = r end end
local out, seen = {}, {}
for _, g in ipairs(G) do
  if not seen[g.socket] then seen[g.socket] = true
    local targets = {}
    for _, t in ipairs(g.top) do targets[#targets + 1] = t.id end
    for id in pairs(ps.nodes[g.socket].nodesInRadius[3]) do local tn = tree.nodes[id]; if tn and tn.isKeystone then targets[#targets + 1] = id; break end end
    targets[#targets + 1] = g.socket
    for sid, s in pairs(ps.nodes) do
      if s.type == "Socket" and not s.expansionJewel and sid ~= g.socket and s.path then
        for ri, r in ipairs(rings) do
          local cov, names = 0, {}
          for _, tid in ipairs(targets) do local t = ps.nodes[tid]; local dx, dy = t.x - s.x, t.y - s.y; local d2 = dx * dx + dy * dy
            if d2 >= r.inner * r.inner and d2 <= r.outer * r.outer then cov = cov + 1; names[#names + 1] = t.dn end end
          if cov >= 3 then out[#out + 1] = { gv = g.socket, seed = g.seed, toh = sid, ring = ri, inner = r.inner, outer = r.outer, cov = cov, total = #targets, cost = s.alloc and 0 or #s.path, names = names } end
        end
      end
    end
  end
end
table.sort(out, function(a, b) if a.cov ~= b.cov then return a.cov > b.cov end return a.cost < b.cost end)
io.write("@@TOH@@" .. dk.encode(out) .. "\n")
