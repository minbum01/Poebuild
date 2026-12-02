-- B안 v3: 투구 Indigon(타락 MoM 5%) + 희귀 몸통(Elevated Shaper MoM 15% + Exarch MoM 10%) -> 공통 MoM 만으로 100%+
-- MotC/Lightning Coil 제외. 전투 조건은 기준 빌드(piousqd)와 동일하게.
local s = dofile(SPEC_DIR .. "mom_v2.lua")
s.name = "mom_v3"
for i, it in ipairs(s.items) do
  if it.slot == "Helmet" then
    s.items[i] = { slot = "Helmet", raw = [[Rarity: UNIQUE
Indigon
Hubris Circlet
Shaper Item
Elder Item
Variant: Pre 3.5.0
Variant: Current
Selected Variant: 2
Implicits: 1
5% of Damage is taken from Mana before Life
(150-180)% increased Energy Shield
10% increased maximum Mana
Recover (8-10)% of Life when you use a Mana Flask
Non-instant Mana Recovery from Flasks is also Recovered as Life
(50-60)% increased Cost of Skills for each 200 total Mana Spent Recently
25% increased Spell Damage for each 200 total Mana you have Spent Recently, up to 2000%
Corrupted]] }
  elseif it.slot == "Body Armour" then
    s.items[i] = { slot = "Body Armour", raw = [[Rarity: RARE
MoM Shell
Vaal Regalia
Shaper Item
Searing Exarch Item
Sockets: B-B-B-B-B-B
Implicits: 1
While a Pinnacle Atlas Boss is in your Presence, 14% of Damage is taken from Mana before Life
15% of Damage is taken from Mana before Life
+73 to maximum Mana
+45% to Lightning Resistance]] }
  end
end
s.config = s.config or {}
for k, v in pairs({ multiplierManaSpentRecently = 15000, conditionEnemyShocked = true, conditionShockEffect = 15, conditionEnemyChilled = true,
  conditionEnemyLightningExposure = true, buffOnslaught = true, conditionEnemyUnnerved = true, skillForkCount = 2 }) do s.config[k] = v end
return s
