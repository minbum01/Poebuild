-- 후보 풀 생성: 주 스킬을 보조 가능한 보조젬 / 도유 가능 notable / 부위별 타락 고정옵션. JSON 출력.
-- luajit gen_candidates.lua <build.xml>   (cwd = PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local dk = require "dkjson"
local f = assert(io.open(ARGS[1], "rb")); loadBuildFromXML(f:read("*a"), "g"); f:close()
local res = { supports = {}, anoints = {}, corrupted = {} }
local main = build.calcsTab.mainEnv.player.mainSkill
for _, gem in pairs(data.gems) do
  local ge = gem.grantedEffect
  if ge and ge.support and not gem.name:find("^Vaal") and calcLib.canGrantedEffectSupportActiveSkill(ge, main) then
    res.supports[#res.supports + 1] = gem.name
  end
end
table.sort(res.supports)
for _, n in pairs(build.spec.tree.nodes) do
  if n.isNotable and n.recipe and not n.ascendancyName then res.anoints[#res.anoints + 1] = { name = n.dn, text = table.concat(n.sd or {}, " / ") } end
end
local slotTag = { Helmet = "helmet", Amulet = "amulet", ["Ring 1"] = "ring", ["Ring 2"] = "ring", Gloves = "gloves", Boots = "boots",
  Belt = "belt", ["Body Armour"] = "body_armour", ["Weapon 1"] = "wand", ["Weapon 2"] = "shield" }
for slot, tag in pairs(slotTag) do
  local list, seen = {}, {}
  for id, mod in pairs(data.itemMods.Corrupted) do
    for i, k in ipairs(mod.weightKey or {}) do
      if k == tag and (mod.weightVal[i] or 0) > 0 then
        local lines = {}
        for _, l in ipairs(mod) do lines[#lines + 1] = (l:gsub("%((%-?[%d%.]+)%-(%-?[%d%.]+)%)", "%2")) end
        local txt = table.concat(lines, "\n")
        if not seen[txt] then seen[txt] = true; list[#list + 1] = txt end
        break
      end
    end
  end
  table.sort(list); res.corrupted[slot] = list
end
io.write("@@CAND@@" .. dk.encode(res) .. "\n")
