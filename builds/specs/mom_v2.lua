-- B안 v2: Healthy Mind + 현실 희귀템(T1 마나/지능) + KBoC 폭발 계산 + Precision(명중)
local s = dofile(SPEC_DIR .. "mom_hm.lua")
s.name = "mom_v2"
local ring = function(n) return "Rarity: RARE\nT1 Ring " .. n .. "\nAmethyst Ring\nCrusader Item\nHunter Item\nImplicits: 1\n+1 to Maximum Power Charges\n+78 to maximum Mana\n+55 to Intelligence\n+45% to Fire Resistance\n+45% to Cold Resistance\n+45% to Lightning Resistance\nCorrupted" end
for i, it in ipairs(s.items) do
  if it.slot == "Ring 1" then s.items[i].raw = ring("A")
  elseif it.slot == "Ring 2" then s.items[i].raw = ring("B")
  elseif it.slot == "Gloves" then s.items[i].raw = "Rarity: RARE\nT1 Gloves\nSorcerer Gloves\nCrusader Item\nHunter Item\n+73 to maximum Mana\n+30% to Lightning Resistance" end
end
for _, g in ipairs(s.skills) do if g.main then g.skillPart = 2 end end
s.skills[#s.skills + 1] = { label = "Precision", slot = "Gloves", gems = { "Precision 20/20" } }
return s
