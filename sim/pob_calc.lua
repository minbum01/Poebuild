-- 사용법 (cwd = PoB/src): luajit pob_calc.lua <build.xml>
-- 빌드를 불러와 PoB 계산 결과를 JSON 한 줄로 stdout 마지막 줄에 출력한다.
local xmlPath = arg[1]
local f = assert(io.open(xmlPath, "rb"), "cannot open " .. tostring(xmlPath))
local xmlText = f:read("*a"); f:close()

dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
loadBuildFromXML(xmlText, "sim")

-- 기준 트리 버전 강제 (기본 3_30). POB_TREE=keep 이면 변환 안 함.
local target = os.getenv("POB_TREE") or "3_30"
local conv
if target ~= "keep" and build.spec.treeVersion ~= target then
  local function count() local n = 0; for _ in pairs(build.spec.allocNodes) do n = n + 1 end; return n end
  conv = { from = build.spec.treeVersion, to = target, nodesBefore = count() }
  build.treeTab:ConvertToVersion(target, true, false)
  runCallback("OnFrame")
  conv.nodesAfter = count()
end
if os.getenv("POB_SAVE") then
  local sf = assert(io.open(os.getenv("POB_SAVE"), "wb")); sf:write(build:SaveDB("code")); sf:close()
end

local out = build.calcsTab.mainOutput
local keys = {
  -- 공격력
  "FullDPS", "CombinedDPS", "TotalDPS", "TotalDot", "BleedDPS", "IgniteDPS", "PoisonDPS",
  "ImpaleDPS", "AverageHit", "Speed", "HitChance", "CritChance", "CritMultiplier",
  -- 방어
  "Life", "LifeUnreserved", "EnergyShield", "Mana", "ManaUnreserved", "Ward",
  "Armour", "Evasion", "PhysicalDamageReduction", "EffectiveBlockChance", "EffectiveSpellBlockChance",
  "FireResist", "ColdResist", "LightningResist", "ChaosResist",
  "TotalEHP", "PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken",
  "LightningMaximumHitTaken", "ChaosMaximumHitTaken",
  "LifeRegenRecovery", "LifeLeechGainRate", "EffectiveMovementSpeedMod",
  "Str", "Dex", "Int",
}
local res = { stats = {} }
for _, k in ipairs(keys) do
  if type(out[k]) == "number" then res.stats[k] = out[k] end
end

-- 메인 스킬 정보
local sg = build.skillsTab.socketGroupList[build.mainSocketGroup]
if sg and sg.displaySkillList then
  local ds = sg.displaySkillList[sg.mainActiveSkill or 1]
  if ds and ds.activeEffect then res.mainSkill = ds.activeEffect.grantedEffect.name end
end
res.className = build.spec and build.spec.curClassName
res.ascendancy = build.spec and build.spec.curAscendClassName
res.level = build.characterLevel
res.treeVersion = build.spec and build.spec.treeVersion
res.treeConverted = conv

-- 경고 (마나 부족, 속성 요구치 미달 등)
res.warnings = {}
if build.controls and build.controls.warnings then
  for _, w in ipairs(build.controls.warnings.lines or {}) do table.insert(res.warnings, w) end
end

local dkjson = require "dkjson"
io.write("\n@@POBJSON@@" .. dkjson.encode(res) .. "\n")
