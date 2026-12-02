-- B안 고정판 출발점 (사용자 지정 고정: 투구 Foulborn MotC / 목걸이 Foulborn Aylardex / 방패 Font of Thunder /
-- 주얼 Glorious Vanity(Xibaqua)·Watcher's Eye(Clarity)·Bound by Destiny(Hunter) / CI·MoM·Divine Guidance).
-- v2 에서 임의로 넣었던 Purity of Lightning(오라+WE줄) 제거. 나머지는 탐색이 결정.
local s = dofile(SPEC_DIR .. "mom_v2.lua")
s.name = "mom_fixed"
for i = #s.skills, 1, -1 do if s.skills[i].label == "PoL" then table.remove(s.skills, i) end end
for _, it in ipairs(s.items) do
  if it.raw and it.raw:find("Watcher's Eye") then it.raw = it.raw:gsub("\n[^\n]*Purity of Lightning[^\n]*", "") end
end
for k, v in pairs({ multiplierManaSpentRecently = 15000, conditionEnemyShocked = true, conditionShockEffect = 15, conditionEnemyChilled = true,
  conditionEnemyLightningExposure = true, buffOnslaught = true, conditionEnemyUnnerved = true, skillForkCount = 2 }) do s.config[k] = v end
return s
