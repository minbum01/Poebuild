-- 빌드 유효성 점검: 고정옵션(<=2, 중복X), 포인트 예산. 위반 시 @@AUDIT@@FAIL
local P = arg[1]
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = io.open(P); loadBuildFromXML(f:read("*a"), "a"); f:close()
local bad = {}
for name, s in pairs(build.itemsTab.slots) do
  local it = s.selItemId and build.itemsTab.items[s.selItemId]
  if it and it.corrupted and not name:find("Flask") then
    local seen, n = {}, 0
    for _, m in ipairs(it.implicitModLines) do n = n + 1; if seen[m.line] then bad[#bad + 1] = name .. " 중복: " .. m.line end; seen[m.line] = true end
    if n > 2 and not (it.rarity == "UNIQUE" and n <= 2) then bad[#bad + 1] = name .. " 고정옵션 " .. n .. "줄" end
  end
end
-- 도유(Allocates) 는 목걸이에 1개만
do local s = build.itemsTab.slots["Amulet"]; local it = s and build.itemsTab.items[s.selItemId]
  if it then local c = 0
    for _, m in ipairs(it.implicitModLines) do if m.line:find("^Allocates ") then c = c + 1 end end
    for _, m in ipairs(it.enchantModLines or {}) do if m.line:find("Allocates ") then c = c + 1 end end
    for _, m in ipairs(it.explicitModLines) do if m.line:find("^Allocates ") and m.crafted then c = c + 1 end end
    if c > 1 then bad[#bad + 1] = "도유 " .. c .. "개" end end end
-- 젬 레벨 <= naturalMaxLevel
for _, g in ipairs(build.skillsTab.socketGroupList) do for _, gi in ipairs(g.gemList) do
  if gi.gemData and gi.gemData.naturalMaxLevel and gi.level > gi.gemData.naturalMaxLevel then bad[#bad + 1] = ("젬 %s 레벨 %d > %d"):format(gi.nameSpec, gi.level, gi.gemData.naturalMaxLevel) end end end
local used = build.spec:CountAllocNodes(); local budget = build.characterLevel - 1 + 23
if used > budget then bad[#bad + 1] = ("포인트 %d/%d"):format(used, budget) end
print(#bad == 0 and "@@AUDIT@@OK" or ("@@AUDIT@@FAIL " .. table.concat(bad, " | ")))
