-- 트리 전체 Glorious Vanity 검색: 모든 일반 주얼 홈 x 시드(100~8000). LUT 조회만(시뮬레이션 아님).
-- 각 (홈,시드): 반경 안 키스톤 수(→ Divine Flesh), 바뀐 notable 중 상위 점수 합. 상위 결과 JSON.
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = io.open(ARGS[1], "rb"); loadBuildFromXML(f:read("*a"), "gg"); f:close()
local ps = build.spec; local tree = ps.tree
local legionNodes = tree.legion.nodes
local W = { { "increased maximum Mana", 3 }, { "of Damage taken from Mana before Life", 20 }, { "Maximum Power Charge", 30 },
  { "increased Attack Speed", 2 }, { "increased Elemental Damage", 1 }, { "increased Lightning Damage", 1 }, { "increased Damage", 0.6 },
  { "Penetrate", 3 }, { "increased maximum Energy Shield", 0.3 }, { "Chance to Block", 1 }, { "reduced Damage taken", 4 } }
local function score(txt) local s = 0
  for _, w in ipairs(W) do for num in txt:gmatch("(%d+%.?%d*)%%? [^/]-" .. w[1]:gsub("%p", "%%%0")) do s = s + tonumber(num) * w[2] end end
  return s end
local function nodeText(ln, tbl)
  local out = {}
  for _, line in ipairs(ln.sd or {}) do local l = line
    for _, sk in ipairs(ln.sortedStats or {}) do local sm = ln.stats[sk]; if sm and sm.min ~= sm.max and tbl[sm.index + 1] then
      l = l:gsub("%(" .. sm.min .. "%-" .. sm.max .. "%)", tostring(tbl[sm.index + 1])) end end
    out[#out + 1] = l end
  return table.concat(out, " / ") end
local sockets = {}
for id, n in pairs(ps.nodes) do if n.type == "Socket" and not n.expansionJewel and n.nodesInRadius and n.nodesInRadius[3] then sockets[#sockets + 1] = n end end
local all = {}
for _, sock in ipairs(sockets) do
  local nots, ks = {}, {}
  for id in pairs(sock.nodesInRadius[3]) do local tn = tree.nodes[id]
    if tn and not tn.ascendancyName then
      if tn.isKeystone then ks[#ks + 1] = tn.dn elseif tn.isNotable then nots[#nots + 1] = tn end end end
  if #ks > 0 then
    local best = {}
    for seed = 100, 8000 do
      local picks = {}
      for _, tn in ipairs(nots) do
        local tbl = data.readLUT(seed, tn.id, 1)
        if tbl and tbl[1] and tbl[1] >= data.timelessJewelAdditions then
          local ln = legionNodes[tbl[1] + 1 - data.timelessJewelAdditions]
          if ln then local t = nodeText(ln, tbl); local s = score(t); if s > 0 then picks[#picks + 1] = { id = tn.id, at = tn.dn, name = ln.dn, txt = t, s = s } end end
        end
      end
      table.sort(picks, function(a, b) return a.s > b.s end)
      local tot = 0; local top = {}
      for i = 1, math.min(5, #picks) do tot = tot + picks[i].s; top[i] = picks[i] end
      best[#best + 1] = { seed = seed, s = tot, top = top }
    end
    table.sort(best, function(a, b) return a.s > b.s end)
    for i = 1, 3 do all[#all + 1] = { socket = sock.id, keystones = ks, alloc = sock.alloc and true or false, dist = sock.path and #sock.path or -1, seed = best[i].seed, s = best[i].s, top = best[i].top } end
    io.stderr:write(("socket %d ks=%s best seed %d score %.0f\n"):format(sock.id, table.concat(ks, ","), best[1].seed, best[1].s))
  end
end
table.sort(all, function(a, b) return a.s > b.s end)
local dk = require "dkjson"
io.write("@@GG@@" .. dk.encode(all) .. "\n")
