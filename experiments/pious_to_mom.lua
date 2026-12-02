-- piousqd KBoC(마나 3만, CI+ES)에 MoM 뼈대를 하나씩/전부 넣었을 때 변화
SPEC_DIR = "/home/user/Poebuild/builds/specs/"
local C = dofile(SPEC_DIR .. "common.lua")
local function item(slot) for _, it in ipairs(C.items) do if it.slot == slot then return it.raw end end end
local MotC, Ayl, Font = item("Helmet"), item("Amulet"), item("Weapon 2")
return {
  { name = "+ Mind Over Matter 키스톤", nodesAdd = { "Mind Over Matter" } },
  { name = "투구 Indigon → Foulborn MotC", items = { { slot = "Helmet", raw = MotC } } },
  { name = "목걸이 Choir → Foulborn Aylardex", items = { { slot = "Amulet", raw = Ayl } } },
  { name = "보조무기 GoG → Font of Thunder", items = { { slot = "Weapon 2", raw = Font } } },
  { name = "MoM + MotC", nodesAdd = { "Mind Over Matter" }, items = { { slot = "Helmet", raw = MotC } } },
  { name = "MoM + MotC + Font", nodesAdd = { "Mind Over Matter" }, items = { { slot = "Helmet", raw = MotC }, { slot = "Weapon 2", raw = Font } } },
  { name = "MoM + MotC + Font + Aylardex", nodesAdd = { "Mind Over Matter" }, items = { { slot = "Helmet", raw = MotC }, { slot = "Weapon 2", raw = Font }, { slot = "Amulet", raw = Ayl } } },
}
