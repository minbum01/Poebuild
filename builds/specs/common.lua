-- 공통 재료 (사용자 요청서의 고정 뼈대). 희귀 아이템 수치는 자리표시자: 저항 캡 + 영향력 표시만 넣음.
local C = {}

C.tree = {
  -- 키스톤
  "Chaos Inoculation", "Mind Over Matter",
  -- Glorious Vanity(Xibaqua) 자리: 홈 33631 반경 안 키스톤은 Eternal Youth 하나뿐 -> Divine Flesh 로 바뀜
  "Eternal Youth",
  -- 나머지 포인트는 각 스펙의 fill 규칙(검색 기반)으로 채움
  -- 어센던시 (Hierophant 8포인트)
  "Divine Guidance", "Conviction of Power", "Sanctuary of Thought",
}

C.items = {
  { slot = "Helmet", raw = [[Rarity: UNIQUE
Foulborn Mind of the Council
Harlequin Mask
Variant: Pre 3.10.0
Variant: Current
Selected Variant: 2
(230-260)% increased Evasion and Energy Shield
+(15-20) to maximum Energy Shield
30% of Physical Damage is taken from Mana before Life
10% chance to Shock
+20% chance to be Shocked
30% of Lightning Damage is taken from Mana before Life
Attack Skills have Added Lightning Damage equal to 6% of maximum Mana
Lose 3% of Mana when you use an Attack Skill]] },
  { slot = "Amulet", raw = [[Rarity: UNIQUE
Foulborn The Aylardex
Agate Amulet
Variant: Pre 2.5.0
Variant: Current
Selected Variant: 2
Implicits: 1
+(16-24) to Strength and Intelligence
Eldritch Battery
+(50-70) to maximum Mana
+1 to Maximum Power Charges
10% increased Mana Regeneration Rate per Power Charge
(80-100)% increased Power Charge Duration
1% of Damage is taken from Mana before Life per Power Charge
40% reduced Critical Strike Chance per Power Charge]] },
  { slot = "Weapon 1", raw = [[Rarity: UNIQUE
Grace of the Goddess
Prophecy Wand
Variant: Pre 3.26.0
Variant: Current
Selected Variant: 2
Implicits: 1
(36-40)% increased Spell Damage
(300-350)% increased Physical Damage
Gain (10-50)% of Physical Damage as Extra Fire Damage
Gain (10-50)% of Physical Damage as Extra Cold Damage
Gain (10-50)% of Physical Damage as Extra Lightning Damage
+1 to maximum number of Sacred Wisps
+1 to number of Sacred Wisps Summoned]] },
  { slot = "Weapon 2", raw = [[Rarity: UNIQUE
Font of Thunder
Mirrored Spiked Shield
Variant: 3.16.0
Variant: Current
Selected Variant: 2
Implicits: 1
+5% chance to Suppress Spell Damage
(400-500)% increased Evasion and Energy Shield
(25-40)% increased Mana Regeneration Rate
+50% chance to be Shocked
40% of Cold Damage taken as Lightning Damage
40% of Fire Damage taken as Lightning Damage]] },
  { slot = "Belt", raw = [[Rarity: UNIQUE
Mageblood
Heavy Belt
Implicits: 1
+(25-35) to Strength
+(30-50) to Dexterity
+(15-25)% to Fire Resistance
+(15-25)% to Cold Resistance
Magic Utility Flasks cannot be Used
Leftmost (2-4) Magic Utility Flasks constantly apply their Flask Effects to you
Magic Utility Flask Effects cannot be removed]] },
  -- 희귀(자리표시자): Crusader+Hunter 이중 영향력 4개 -> Bound by Destiny 4개 조건 충족용
  { slot = "Ring 1", raw = "Rarity: RARE\nPlaceholder Ring A\nAmethyst Ring\nCrusader Item\nHunter Item\n+45% to Fire Resistance\n+45% to Cold Resistance\n+45% to Lightning Resistance" },
  { slot = "Ring 2", raw = "Rarity: RARE\nPlaceholder Ring B\nAmethyst Ring\nCrusader Item\nHunter Item\n+45% to Fire Resistance\n+45% to Cold Resistance\n+45% to Lightning Resistance" },
  { slot = "Gloves", raw = "Rarity: RARE\nPlaceholder Gloves\nSorcerer Gloves\nCrusader Item\nHunter Item\n+30% to Lightning Resistance" },
  { slot = "Boots", raw = "Rarity: RARE\nPlaceholder Boots\nSorcerer Boots\nCrusader Item\nHunter Item\n+30% to Lightning Resistance" },
  -- 주얼
  { socket = 33631, raw = [[Rarity: UNIQUE
Glorious Vanity
Timeless Jewel
Variant: Doryani (Corrupted Soul)
Variant: Xibaqua (Divine Flesh)
Variant: Zerphi (Eternal Youth) (Pre 3.11.0)
Variant: Mazcotl (Immortal Ambition)
Selected Variant: 2
Radius: Large
Bathed in the blood of 1000 sacrificed in the name of Xibaqua
Passives in radius are Conquered by the Vaal
Historic]] },
}

-- 주얼 홈(auto) 3개 + 여유 -> fill 전에 예약
C.reservePoints = 6

-- fill 점수 함수 (노드 원문 텍스트 -> 점수)
function C.manaValue(t)
  local v = 0
  for n in t:gmatch("(%d+)%% increased maximum Mana") do v = v + tonumber(n) end
  for n in t:gmatch("%+(%d+) to maximum Mana") do v = v + tonumber(n) / 20 end
  return v
end
function C.critValue(t)
  local v = 0
  for n in t:gmatch("(%d+)%% increased Critical Strike Chance") do v = v + tonumber(n) / 5 end
  for n in t:gmatch("%+(%d+)%% to Critical Strike Multiplier") do v = v + tonumber(n) / 2 end
  for n in t:gmatch("%+(%d+)%% to Global Critical Strike Multiplier") do v = v + tonumber(n) / 2 end
  return v
end

C.watchersEye = [[Rarity: UNIQUE
Watcher's Eye
Prismatic Jewel
Limited to: 1
(4-6)% increased maximum Energy Shield
(4-6)% increased maximum Life
(4-6)% increased maximum Mana
10% of Damage taken from Mana before Life while affected by Clarity]]

C.config = {
  enemyIsBoss = "Pinnacle",       -- 보스 기준
  usePowerCharges = true,
  conditionStationary = false,
}

-- 표 합치기 도우미
function C.concat(...) local r = {} for _, t in ipairs({...}) do for _, v in ipairs(t) do r[#r + 1] = v end end return r end

-- Bound by Destiny: 2개=Crusader(감전 면역), 4개=Hunter(원소->카오스 10%), 6개=아무거나(희귀 4칸뿐이라 미충족)
C.boundByDestiny = [[Rarity: UNIQUE
Bound by Destiny
Prismatic Jewel
Limited to: 1
Unaffected by Shock if 2 Crusader Items are Equipped
10% of Elemental Damage taken as Chaos Damage if 4 Hunter Items are Equipped
+1 to Maximum Power Charges if 6 Crusader Items are Equipped]]
return C
