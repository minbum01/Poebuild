-- B안(coil_A_pc) 예약 분석: 오라/스펠슬링거 하나씩 끄기
local function off(label) return function() end end
return {
  { name = "Clarity 끔 (WE 10% 상실)", disableGroup = "Clarity" },
  { name = "PoL 끔 (WE 화염냉기 20% 상실)", disableGroup = "PoL" },
  { name = "Spellslinger 끔", disableGroup = "Spellslinger" },
}
