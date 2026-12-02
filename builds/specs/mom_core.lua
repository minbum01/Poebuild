-- B안 최적화 출발점: v3 에서 임의로 넣었던 Purity of Lightning(오라+WE 줄) 제거. 나머지는 최적화가 결정.
local s = dofile(SPEC_DIR .. "mom_v3.lua")
s.name = "mom_core"
for i = #s.skills, 1, -1 do if s.skills[i].label == "PoL" then table.remove(s.skills, i) end end
for _, it in ipairs(s.items) do
  if it.raw and it.raw:find("Watcher's Eye") then it.raw = it.raw:gsub("\n[^\n]*Purity of Lightning[^\n]*", "") end
end
return s
