-- B안 + Healthy Mind (홈 31683: radius_search 로 찾은 최다 생명력% 홈) + Spellslinger 제거(EHP +50%, DPS 0 변화)
local s = dofile(SPEC_DIR .. "coil_A_pc.lua")
s.name = "mom_hm"
for _, id in ipairs({ 31683, 13714, 65167, 15073, 55485, 49379, 18402, 19287, 61875, 8930, 65034, 19939, 62021 }) do
  table.insert(s.nodes, id)
end
table.insert(s.items, 1, { socket = 31683, raw = [[Rarity: UNIQUE
Healthy Mind
Cobalt Jewel
Limited to: 1
Radius: Large
20% increased maximum Mana
Increases and Reductions to Life in Radius are Transformed to apply to Mana at 200% of their value
Corrupted]] })
for i = #s.skills, 1, -1 do if s.skills[i].label == "Spellslinger" then table.remove(s.skills, i) end end
return s
