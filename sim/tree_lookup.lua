-- 3.30 트리 노드 이름으로 원문(stats) 출력: luajit tree_lookup.lua "Mind Over Matter" ... (cwd=PoB/src)
local t = dofile("TreeData/3_30/tree.lua")
for _, want in ipairs(arg) do
  for id, n in pairs(t.nodes) do
    if n.name and n.name:lower() == want:lower() then
      print(("== [%s] %s %s%s"):format(id, n.name, n.ascendancyName and ("("..n.ascendancyName..") ") or "", n.isKeystone and "KEYSTONE" or (n.isNotable and "notable" or "")))
      for _, s in ipairs(n.stats or {}) do print("   " .. s:gsub("\n", " / ")) end
    end
  end
end
