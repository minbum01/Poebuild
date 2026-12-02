-- 피해 종류별: 피해 전환 -> 각 종류의 마나 흡수율 -> 생명력으로 새는 비율, 최대 피격량, 회복량.
-- luajit defense_report.lua <build.xml> [config key=value ...]   (cwd = PoB/src)
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = assert(io.open(ARGS[1], "rb")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "report")
for i = 2, #ARGS do
  local k, v = ARGS[i]:match("^([^=]+)=(.*)$")
  if v == "true" then v = true elseif v == "false" then v = false elseif tonumber(v) then v = tonumber(v) end
  build.configTab.input[k] = v
end
if #ARGS > 1 then build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame") end

local o = build.calcsTab.mainOutput
local env = build.calcsTab.mainEnv
local shift = env.player.damageShiftTable
local types = { "Physical", "Lightning", "Cold", "Fire", "Chaos" }
local chaosImmune = env.modDB:Flag(nil, "ChaosInoculation") or o.ChaosMaximumHitTaken == math.huge
local res = { types = {}, pool = {}, recovery = {} }
for _, src in ipairs(types) do
  local row = { into = {}, toMana = 0, toLife = 0, ignored = 0, maxHit = o[src .. "MaximumHitTaken"] }
  local total = 0
  for _, dst in ipairs(types) do
    local pct = (shift[src] and shift[src][dst]) or (src == dst and 100 or 0)
    if pct > 0 then
      total = total + pct
      local mom = math.min((o.sharedMindOverMatter or 0) + (o[dst .. "MindOverMatter"] or 0), 100)
      row.into[#row.into + 1] = { type = dst, pct = pct, mom = mom }
      if dst == "Chaos" and chaosImmune then row.ignored = row.ignored + pct
      else row.toMana = row.toMana + pct * mom / 100; row.toLife = row.toLife + pct * (100 - mom) / 100 end
    end
  end
  row.totalShift = total   -- 100 초과 = PoB가 정규화하지 않는 과전환
  res.types[src] = row
end
res.pool = { Mana = o.Mana, ManaUnreserved = o.ManaUnreserved, Life = o.Life, EnergyShield = o.EnergyShield,
  PowerCharges = o.PowerCharges, PowerChargesMin = o.PowerChargesMin, sharedMoM = o.sharedMindOverMatter }
res.recovery = { ManaRegen = o.ManaRegenRecovery, ManaRecoupPct = o.ManaRecoup, ManaLeech = o.ManaLeechGainRate,
  ESRecharge = o.EnergyShieldRecharge, LifeRegen = o.LifeRegenRecovery, ManaCost = o.ManaCost, Speed = o.Speed,
  ManaLostPerAttackPct = env.modDB:Sum("BASE", nil, "ManaLostOnAttack") }
res.offence = { CombinedDPS = o.CombinedDPS, TotalDPS = o.TotalDPS, FullDPS = o.FullDPS, AverageHit = o.AverageHit,
  CritChance = o.CritChance, Speed = o.Speed }
local dk = require "dkjson"
io.write("\n@@REPORT@@" .. dk.encode(res) .. "\n")
