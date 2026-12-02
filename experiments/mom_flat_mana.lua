-- 자리표시 희귀템 -> 실제 최고등급 마나/지능 (3.30 ModExplicit T1) 
local ring = function(n) return "Rarity: RARE\nT1 Ring " .. n .. "\nAmethyst Ring\nCrusader Item\nHunter Item\nImplicits: 1\n+1 to Maximum Power Charges\n+78 to maximum Mana\n+55 to Intelligence\n+45% to Fire Resistance\n+45% to Cold Resistance\n+45% to Lightning Resistance\nCorrupted" end
local gloves = "Rarity: RARE\nT1 Gloves\nSorcerer Gloves\nCrusader Item\nHunter Item\n+73 to maximum Mana\n+30% to Lightning Resistance"
return {
  { name = "반지 2개 T1 마나+지능", items = { { slot = "Ring 1", raw = ring("A") }, { slot = "Ring 2", raw = ring("B") } } },
  { name = "+ 장갑 T1 마나", items = { { slot = "Ring 1", raw = ring("A") }, { slot = "Ring 2", raw = ring("B") }, { slot = "Gloves", raw = gloves } } },
  { name = "+ 장갑 + 다이아몬드/마나 플라스크 무관, 레벨 100", items = { { slot = "Ring 1", raw = ring("A") }, { slot = "Ring 2", raw = ring("B") }, { slot = "Gloves", raw = gloves } }, level = 100 },
}
