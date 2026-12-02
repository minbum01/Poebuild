-- Glorious Vanity 시드 검색 (PoB LUT 조회, 시뮬레이션 아님). 반경 안 노드가 시드별로 바뀌는 효과를 원문으로 뽑아 가중치 점수.
-- luajit gv_seed_search.lua <build.xml> <socketId> [top]   (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = io.open(ARGS[1], "rb"); loadBuildFromXML(f:read("*a"), "gv"); f:close()
local sock, top = tonumber(ARGS[2]), tonumber(ARGS[3] or 15)
local ps = build.spec; local tree = ps.tree
local legionNodes, legionAdd = tree.legion.nodes, tree.legion.additions
local radNodes = {}
for id, n in pairs(ps.nodes[sock].nodesInRadius[3]) do
  local tn = tree.nodes[id]
  if tn and not tn.isKeystone and not tn.isJewelSocket and tn.type ~= "Mastery" and not tn.ascendancyName then radNodes[#radNodes + 1] = tn end
end
-- 가중치: 원문 패턴 → 점수/수치
local W = {
  { "increased maximum Mana", 3 }, { "to maximum Mana", 0.15 }, { "increased Mana Regeneration", 0.3 },
  { "of Damage taken from Mana before Life", 20 }, { "Maximum Power Charge", 30 },
  { "increased Attack Speed", 2 }, { "increased Elemental Damage", 1 }, { "increased Lightning Damage", 1 },
  { "increased Damage", 0.8 }, { "Elemental Resistances", 0.2 }, { "increased Spell Damage", 0.5 },
  { "increased maximum Energy Shield", 0.3 }, { "to Intelligence", 0.3 }, { "Penetrate", 3 },
}
local function score(txt) local s = 0
  for _, w in ipairs(W) do for num in txt:gmatch("(%d+%.?%d*)%%? " .. "[^/]-" .. w[1]:gsub("%p", "%%%0")) do s = s + tonumber(num) * w[2] end
    if not txt:find("%d") and txt:find(w[1], 1, true) then s = s + w[2] * 10 end end
  return s end
local function nodeText(ln, tbl)
  local out = {}
  for i, line in ipairs(ln.sd or {}) do
    local l = line
    for _, sk in ipairs(ln.sortedStats or {}) do local sm = ln.stats[sk]; if sm and sm.min ~= sm.max and tbl[sm.index + 1] then
      l = l:gsub("%(" .. sm.min .. "%-" .. sm.max .. "%)", tostring(tbl[sm.index + 1])) end end
    out[#out + 1] = l
  end
  return table.concat(out, " / ")
end
local results = {}
for seed = 100, 8000 do
  local total, det = 0, {}; good = nil
  for _, tn in ipairs(radNodes) do
    local tbl = data.readLUT(seed, tn.id, 1)
    if tbl and tbl[1] then
      local txt
      if tbl[1] >= data.timelessJewelAdditions then
        local ln = legionNodes[tbl[1] + 1 - data.timelessJewelAdditions]; if ln then txt = ln.dn .. ": " .. nodeText(ln, tbl) end
      else
        local parts = {}
        for i = 1, math.floor(#tbl / 2) do local ad = legionAdd[tbl[i] + 1]; if ad then parts[#parts + 1] = table.concat(ad.sd or {}, " / "):gsub("%((%d+)%-(%d+)%)", function(a, b) return tostring(tbl[i + math.floor(#tbl / 2)] or b) end) end end
        txt = (tn.isNotable and "+notable " or "+small ") .. table.concat(parts, " / ")
      end
      if txt then local s = score(txt); total = total + s; if s > 0 and tn.isNotable then det[#det + 1] = ("[%s] %s (%.0f)"):format(tn.dn, txt, s); good = good or {}; good[#good + 1] = { id = tn.id, s = s } end end
    end
  end
  -- 고득점 notable 만으로 재점수 (찍을 대상만 의미 있음)
  local ns = 0; table.sort(good or {}, function(a, b) return a.s > b.s end)
  local pick = {}; for i = 1, math.min(4, #(good or {})) do if good[i].s >= 20 then pick[#pick + 1] = good[i].id; ns = ns + good[i].s end end
  results[#results + 1] = { seed = seed, score = ns, det = det, pick = pick }
end
table.sort(results, function(a, b) return a.score > b.score end)
print(("반경 노드 %d개, 시드 %d개 조회"):format(#radNodes, #results))
local dk = require "dkjson"
local js = {}; for i = 1, top do js[i] = { seed = results[i].seed, score = results[i].score, pick = results[i].pick, det = results[i].det } end
print("@@GV@@" .. dk.encode(js))
for i = 1, top do local r = results[i]; print(("== seed %d  점수 %.0f"):format(r.seed, r.score)); for j = 1, math.min(5, #r.det) do print("   " .. r.det[j]) end end
