-- 희귀 아이템 최적 옵션 탐색 (PoB TradeQueryGenerator 와 같은 방식: calcFunc repSlotName/repItem)
-- luajit rare_builder.lua <build.xml> <slot> <base> <tags,콤마> <influences,콤마>   (cwd=PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = assert(io.open(ARGS[1], "rb")); loadBuildFromXML(f:read("*a"), "rb"); f:close()
local slot, base, tags, infl = ARGS[2], ARGS[3], {}, ARGS[5] or ""
for t in ARGS[4]:gmatch("[^,]+") do tags[t] = true end
local calcFunc, baseOut = build.calcsTab:GetMiscCalculator()
local cur = build.itemsTab.items[build.itemsTab.slots[slot].selItemId]
-- 현재 아이템의 고정옵션(타락 등)은 유지
local implicits = {}
for _, ml in ipairs(cur and cur.implicitModLines or {}) do implicits[#implicits + 1] = ml.line end
local function mkItem(lines)
  local raw = { "Rarity: RARE", "Test", base }
  for i in infl:gmatch("[^,]+") do raw[#raw + 1] = i .. " Item" end
  raw[#raw + 1] = "Implicits: " .. #implicits
  for _, l in ipairs(implicits) do raw[#raw + 1] = l end
  for _, l in ipairs(lines) do raw[#raw + 1] = l end
  return new("Item"):Item(table.concat(raw, "\n"))
end
local function score(out) return (out.CombinedDPS or 0) / math.max(baseOut.CombinedDPS, 1) + (out.TotalEHP or 0) / math.max(baseOut.TotalEHP, 1) end
local emptyOut = calcFunc({ repSlotName = slot, repItem = mkItem({}) })
local s0 = score(emptyOut)
local cands = {}
for _, src in ipairs({ "Item", "Exarch", "Eater" }) do end
for id, mod in pairs(data.itemMods.Item) do
  local ok = false
  for i, k in ipairs(mod.weightKey or {}) do
    if tags[k] and (mod.weightVal[i] or 0) > 0 then ok = true break end
    if k ~= "default" and (mod.weightVal[i] or 0) == 0 and tags[k] then break end
  end
  if ok and (mod.type == "Prefix" or mod.type == "Suffix") then
    local lines = {}
    for _, l in ipairs(mod) do lines[#lines + 1] = (l:gsub("%((%-?[%d%.]+)%-(%-?[%d%.]+)%)", "%2")) end
    local out = calcFunc({ repSlotName = slot, repItem = mkItem(lines) })
    local g = score(out) - s0
    if g > 1e-5 then cands[#cands + 1] = { id = id, type = mod.type, group = mod.group, lines = lines, gain = g, level = mod.level } end
  end
end
-- 그룹별 최고 티어만
local bestByGroup = {}
for _, c in ipairs(cands) do if not bestByGroup[c.group] or c.gain > bestByGroup[c.group].gain then bestByGroup[c.group] = c end end
local list = {}; for _, c in pairs(bestByGroup) do list[#list + 1] = c end
table.sort(list, function(a, b) return a.gain > b.gain end)
-- 반복 탐욕: 매 단계 현재 선택 위에서 남은 후보의 한계 이득을 다시 계산 (접두3/접미3, 그룹 중복 금지)
local chosen, np, ns, lines, usedG = {}, 0, 0, {}, {}
local curScore = s0
while np < 3 or ns < 3 do
  local best, bestS
  for _, c in ipairs(list) do
    if not usedG[c.group] and ((c.type == "Prefix" and np < 3) or (c.type == "Suffix" and ns < 3)) then
      local trial = {}; for _, l in ipairs(lines) do trial[#trial + 1] = l end
      for _, l in ipairs(c.lines) do trial[#trial + 1] = l end
      local sc = score(calcFunc({ repSlotName = slot, repItem = mkItem(trial) }))
      if not bestS or sc > bestS then best, bestS = c, sc end
    end
  end
  if not best or bestS <= curScore + 1e-6 then break end
  usedG[best.group] = true; curScore = bestS
  for _, l in ipairs(best.lines) do lines[#lines + 1] = l end
  if best.type == "Prefix" then np = np + 1 else ns = ns + 1 end
end
local top = {}; for i = 1, math.min(15, #list) do top[i] = { type = list[i].type, lines = list[i].lines, gain = list[i].gain } end
io.write("@@RARE@@" .. dk.encode({ slot = slot, implicits = implicits, chosen = lines, top = top, raw = (function() local it = mkItem(lines); return it:BuildRaw() end)() }) .. "\n")
