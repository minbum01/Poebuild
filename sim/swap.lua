-- 교체 실험: 기준 빌드에서 슬롯 아이템/설정을 바꿔가며 DPS·EHP·마나·MoM 변화 측정.
-- luajit swap.lua <base.xml> <experiments.lua>   (cwd = PoB/src)
-- experiments.lua = { { name="...", items={ {slot="Amulet", raw=[[...]]}, ... }, config={...}, nodesAdd={...}, nodesRemove={...} }, ... }
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local f = assert(io.open(ARGS[1], "rb")); local baseXml = f:read("*a"); f:close()
local exps = dofile(ARGS[2])
local dk = require "dkjson"
local function snap()
  local o = build.calcsTab.mainOutput
  return { DPS = o.FullDPS and o.FullDPS > 0 and o.FullDPS or o.CombinedDPS, CombinedDPS = o.CombinedDPS, EHP = o.TotalEHP,
    Mana = o.Mana, ManaUnreserved = o.ManaUnreserved, ES = o.EnergyShield, MoM = o.sharedMindOverMatter,
    PhysMaxHit = o.PhysicalMaximumHitTaken, LightMaxHit = o.LightningMaximumHitTaken, FireMaxHit = o.FireMaximumHitTaken }
end
table.insert(exps, 1, { name = "BASE" })
for _, e in ipairs(exps) do
  loadBuildFromXML(baseXml, "swap")
  local it, ps = build.itemsTab, build.spec
  for _, entry in ipairs(e.items or {}) do
    it:CreateDisplayItemFromRaw(entry.raw, true)
    local item = it.displayItem
    if item then it:AddDisplayItem(true); it.slots[entry.slot]:SetSelItemId(item.id) end
  end
  for _, nm in ipairs(e.nodesAdd or {}) do for _, n in pairs(ps.nodes) do if n.dn == nm and n.path and not n.alloc then ps:AllocNode(n) break end end end
  for _, nm in ipairs(e.nodesRemove or {}) do for _, n in pairs(ps.nodes) do if n.dn == nm and n.alloc then ps:DeallocNode(n) end end end
  if e.level then build.characterLevelAutoMode = false; build.characterLevel = e.level end
  if e.disableGroup then
    for _, sg in ipairs(build.skillsTab.socketGroupList) do if sg.label == e.disableGroup then sg.enabled = false end end
  end
  for k, v in pairs(e.config or {}) do build.configTab.input[k] = v end
  build.configTab:BuildModList(); build.buildFlag = true; runCallback("OnFrame")
  if e.save then local sf = io.open(e.save, "wb"); sf:write(build:SaveDB("code")); sf:close() end
  io.write("@@SWAP@@" .. dk.encode({ name = e.name, r = snap() }) .. "\n")
end
