-- 개선안: coil_A + 권능 충전 최대화(Ralakesh 3.30판 -1 포함) + Watcher's Eye PoL 줄로 화염/냉기 처리
local s = dofile(SPEC_DIR .. "variant.lua")("coil", "A")
s.name = "coil_A_pc"
s.nodes[#s.nodes + 1] = "Overcharge"; s.nodes[#s.nodes + 1] = "Instability"; s.nodes[#s.nodes + 1] = "Infused"
for i, it in ipairs(s.items) do
  if it.slot == "Boots" then
    s.items[i] = { slot = "Boots", raw = [[Rarity: UNIQUE
Ralakesh's Impatience
Riveted Boots
+20% to Cold Resistance
+20% to Chaos Resistance
20% increased Movement Speed
-1 to Maximum Power Charges
Count as having maximum number of Power Charges
Corrupted Blood cannot be inflicted on you]] }
  elseif it.slot == "Ring 1" or it.slot == "Ring 2" then
    s.items[i] = { slot = it.slot, raw = it.raw:gsub("Hunter Item\n", "Hunter Item\nImplicits: 1\n+1 to Maximum Power Charges\n") .. "\nCorrupted" }
  elseif it.slot == "Helmet" then
    s.items[i] = { slot = "Helmet", raw = it.raw:gsub("Selected Variant: 2\n", "Selected Variant: 2\nImplicits: 1\n+1 to Maximum Power Charges\n") .. "\nCorrupted" }
  elseif it.raw:find("^Rarity: UNIQUE\nWatcher's Eye") then
    s.items[i] = { socket = "auto", raw = [[Rarity: UNIQUE
Watcher's Eye
Prismatic Jewel
Limited to: 1
(4-6)% increased maximum Energy Shield
(4-6)% increased maximum Life
(4-6)% increased maximum Mana
10% of Damage taken from Mana before Life while affected by Clarity
20% of Fire and Cold Damage taken as Lightning Damage while affected by Purity of Lightning]] }
  end
end
-- 신발 Spellslinger 이동 -> 주얼 홈 대신 반지? 신발이 고유라 홈 유지. PoL 오라 추가
s.skills[#s.skills + 1] = { label = "PoL", slot = "Helmet", gems = { "Purity of Lightning 20/20" } }
s.config.usePowerCharges = true
return s
