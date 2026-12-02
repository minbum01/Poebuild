-- 고정판 + 누수 수리: 몸통 희귀 MoM(Shaper 15 + Exarch Pinnacle 14), 신발 희귀(Hunter -> Bound by Destiny 4개 조건)
local s = dofile(SPEC_DIR .. "mom_fixed.lua")
s.name = "mom_fixed2"
for i, it in ipairs(s.items) do
  if it.slot == "Boots" then s.items[i] = { slot = "Boots", raw = "Rarity: RARE\nT1 Boots\nSorcerer Boots\nCrusader Item\nHunter Item\n+73 to maximum Mana\n+30% to Lightning Resistance\n30% increased Movement Speed" }
  elseif it.slot == "Body Armour" then s.items[i] = { slot = "Body Armour", raw = "Rarity: RARE\nMoM Shell\nVaal Regalia\nShaper Item\nSearing Exarch Item\nSockets: B-B-B-B-B-B\nImplicits: 1\nWhile a Pinnacle Atlas Boss is in your Presence, 14% of Damage is taken from Mana before Life\n15% of Damage is taken from Mana before Life\n+73 to maximum Mana\n+45% to Lightning Resistance" } end
end
return s
