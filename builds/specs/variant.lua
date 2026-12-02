-- 갑옷(coil/kaom) x 딜형(A/B) 공통 생성기
return function(armour, dps)
  local C = dofile(SPEC_DIR .. "common.lua")
  local items = C.concat(C.items, { { socket = "auto", raw = C.watchersEye }, { socket = "auto", raw = C.boundByDestiny } })
  local mainSlot, supports
  if armour == "coil" then
    items[#items + 1] = { slot = "Body Armour", raw = [[Rarity: UNIQUE
Lightning Coil
Desert Brigandine
Variant: Pre 1.3.0
Variant: Pre 3.19.0
Variant: Current
Selected Variant: 3
Implicits: 0
Adds 1 to (20-30) Lightning Damage to Attacks
(90-120)% increased Armour and Evasion
+(60-80) to maximum Life
-60% to Lightning Resistance
50% of Physical Damage from Hits taken as Lightning Damage]] }
    mainSlot = "Body Armour"
  else
    items[#items + 1] = { slot = "Body Armour", raw = [[Rarity: UNIQUE
Replica Kaom's Heart
Glorious Plate
Implicits: 0
Has no Sockets
(30-40)% increased Lightning Damage
+500 to maximum Mana]] }
    -- 링크 장갑: Elder(보조젬 옵션) + Hunter(Bound by Destiny 4개 조건) 이중 영향력. 보조 2개는 Elder 장갑 옵션 검색 결과 중 공격용.
    for i, it in ipairs(items) do
      if it.slot == "Gloves" then
        items[i] = { slot = "Gloves", raw = "Rarity: RARE\nLink Gloves\nSorcerer Gloves\nElder Item\nHunter Item\nSockets: B-B-B-B\nSocketed Gems are Supported by Level 20 Faster Attacks Support\nSocketed Gems are Supported by Level 20 Faster Projectiles Support\n+30% to Lightning Resistance" }
      end
    end
    mainSlot = "Gloves"
  end
  local gems
  if dps == "A" then
    gems = { "Kinetic Blast of Clustering 20/20", "Elemental Damage with Attacks 20/20", "Invert the Rules 20/20", "Physical to Lightning 20/20", "Greater Fork 20/20", "Sacred Wisps 20/20" }
  else
    gems = { "Kinetic Blast of Clustering 20/20", "Increased Critical Damage 20/20", "Invert the Rules 20/20", "Physical to Lightning 20/20", "Greater Fork 20/20", "Sacred Wisps 20/20" }
  end
  if armour == "kaom" then gems = { gems[1], gems[2], gems[3], gems[4] } end   -- 장갑 4홈 (+옵션 보조 2개)
  local skills = {
    { label = "Main", slot = mainSlot, main = true, gems = gems },
    { label = "Clarity", slot = "Helmet", gems = { "Clarity 20/20" } },
    { label = "Spellslinger", slot = "Boots", gems = { "Spellslinger 20/20", "Tornado 20/20" } },
  }
  local nodes, fill = C.tree, {}
  if dps == "A" then
    nodes = C.concat(C.tree, { "Elemental Overload" })
    fill = { { pattern = "maximum mana", value = C.manaValue } }
  else
    -- 치명타: 다이아몬드 플라스크(Mageblood 상시)
    items[#items + 1] = { slot = "Flask 1", raw = "Rarity: MAGIC\nDiamond Flask" }
    fill = { { pattern = "critical", value = C.critValue } }
  end
  local config = {}
  for k, v in pairs(C.config) do config[k] = v end
  return { name = armour .. "_" .. dps, class = "Templar", ascendancy = "Hierophant", level = 95,
    reservePoints = C.reservePoints, nodes = nodes, fill = fill, items = items, skills = skills, config = config }
end
