-- 빌드 스펙(Lua 테이블 파일) -> PoB 빌드 XML.   luajit build_from_spec.lua <spec.lua> <out.xml>  (cwd = PoB/src)
-- 스펙 형식은 builds/specs/README.md 참고.
local ARGS = { unpack(arg) }
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
SPEC_DIR = ARGS[1]:match("(.*/)") or "./"
local spec = dofile(ARGS[1])
local log = {}
local function note(s) log[#log + 1] = s end

-- 1) 클래스/어센던시/레벨이 있는 빈 빌드
local treeVersion = spec.treeVersion or "3_30"
local tree = main:LoadTree(treeVersion)
local classId, ascId
for id, cls in pairs(tree.classes) do
  if cls.name == spec.class then
    classId = id
    for aid, asc in pairs(cls.classes) do if asc.name == spec.ascendancy then ascId = aid end end
  end
end
assert(classId, "unknown class " .. tostring(spec.class)); assert(ascId or not spec.ascendancy, "unknown ascendancy")
local xml = ([[<?xml version="1.0" encoding="UTF-8"?>
<PathOfBuilding><Build level="%d" targetVersion="3_0" className="%s" ascendClassName="%s" mainSocketGroup="1" viewMode="CALCS"/>
<Tree activeSpec="1"><Spec treeVersion="%s" classId="%d" ascendClassId="%d" nodes=""/></Tree>
<Skills/><Items/><Config/></PathOfBuilding>]]):format(spec.level or 95, spec.class, spec.ascendancy or "None", treeVersion, classId, ascId or 0)
loadBuildFromXML(xml, spec.name or "spec")
local ps = build.spec

-- 2) 패시브: 이름(또는 숫자 id) 순서대로 최단경로 할당
local function findNode(want)
  if type(want) == "number" then return ps.nodes[want] end
  local hits = {}
  for _, n in pairs(ps.nodes) do
    if n.dn and n.dn:lower() == want:lower() and (not n.ascendancyName or n.ascendancyName == spec.ascendancy) then hits[#hits + 1] = n end
  end
  return hits
end
for _, want in ipairs(spec.nodes or {}) do
  local cands = type(want) == "number" and { findNode(want) } or findNode(want)
  -- 같은 이름 노드가 여럿이면 경로가 가장 짧은 것
  table.sort(cands, function(a, b) return #(a.path or {}) < #(b.path or {}) end)
  local n = cands[1]
  if not n then note("노드 없음: " .. tostring(want))
  elseif not n.alloc then
    if n.path then ps:AllocNode(n) else note("경로 없음: " .. tostring(want)) end
  end
end
-- 남는 포인트 채우기: spec.fill = { { pattern = "lua패턴", value = function(text) -> 점수 }, ... }
-- 후보는 패턴 검색으로 좁히고(전수 대입 아님), 점수/경로비용 이 가장 높은 notable 부터 예산까지 할당.
local function usedPoints() local u = ps:CountAllocNodes(); return u end
local budget = (spec.level or 95) - 1 + 23 - (spec.reservePoints or 0)
for _, rule in ipairs(spec.fill or {}) do
  while true do
    local best, bestScore
    for _, n in pairs(ps.nodes) do
      if (n.type == "Notable") and not n.ascendancyName and not n.alloc and n.path then
        local txt = table.concat(n.sd or {}, " / ")
        if txt:lower():find(rule.pattern) then
          local cost = #n.path
          local sc = rule.value(txt) / cost
          if usedPoints() + cost <= budget and (not bestScore or sc > bestScore) then best, bestScore = n, sc end
        end
      end
    end
    if not best then break end
    ps:AllocNode(best); note(("fill[%s]: %s (+%d)"):format(rule.pattern, best.dn, #best.path))
  end
end
build.characterLevelAutoMode = false
build.characterLevel = spec.level or 95
for mastery, effect in pairs(spec.masteries or {}) do
  -- 숙련: 이름이 같은 할당된 숙련 노드에 효과 문자열로 지정
  for id, n in pairs(ps.nodes) do
    if n.type == "Mastery" and n.dn == mastery and n.alloc then
      for _, e in ipairs(n.masteryEffects or {}) do
        local ed = ps.tree.masteryEffects[e.effect]
        if ed and table.concat(ed.sd, " / "):lower():find(effect:lower(), 1, true) then
          ps.masterySelections[id] = e.effect
        end
      end
    end
  end
end
ps:BuildAllDependsAndPaths()

-- 3) 아이템
local it = build.itemsTab
for _, entry in ipairs(spec.items or {}) do
  it:CreateDisplayItemFromRaw(entry.raw, true)
  local item = it.displayItem
  if not item then note("아이템 파싱 실패: " .. entry.raw:sub(1, 40))
  else
    it:AddDisplayItem(true)
    local slot
    if entry.socket then
      local nd
      if entry.socket == "auto" then
        -- 아직 안 쓴 일반 보석 홈 중 경로비용 최소
        for _, cand in pairs(ps.nodes) do
          if cand.type == "Socket" and not cand.expansionJewel and cand.path and not (ps.jewels[cand.id] and ps.jewels[cand.id] > 0)
             and (not nd or #cand.path < #nd.path) then nd = cand end
        end
        note("auto 홈 선택: " .. tostring(nd and nd.id) .. " (추가 포인트 " .. tostring(nd and (nd.alloc and 0 or #nd.path)) .. ")")
      else
        nd = type(entry.socket) == "number" and ps.nodes[entry.socket] or findNode(entry.socket)[1]
      end
      if nd and not nd.alloc then ps:AllocNode(nd) end
      it:PopulateSlots()
      slot = nd and it.sockets[nd.id]
    else
      slot = it.slots[entry.slot]
    end
    if slot then slot:SetSelItemId(item.id) else note("슬롯 없음: " .. tostring(entry.slot or entry.socket)) end
  end
end

-- 4) 스킬 묶음:  { slot = "Body Armour", gems = { "Kinetic Blast of Clustering 20/20", ... }, main = true }
local sk = build.skillsTab
for i, grp in ipairs(spec.skills or {}) do
  local lines = { "Label: " .. (grp.label or ""), grp.slot and ("Slot: " .. grp.slot) or "" }
  for _, g in ipairs(grp.gems) do
    local name, lvl, q = g:match("^(.-)%s+(%d+)/(%d+)$")
    lines[#lines + 1] = ("%s %s/%s %s"):format(name or g, lvl or 20, q or 0, "1")
  end
  local before = #sk.socketGroupList
  sk:PasteSocketGroup(table.concat(lines, "\n"))
  if #sk.socketGroupList == before then note("스킬 묶음 실패: " .. table.concat(grp.gems, ", ")) end
  local sg = sk.socketGroupList[#sk.socketGroupList]
  if sg and grp.enabled == false then sg.enabled = false end
  if grp.main then build.mainSocketGroup = #sk.socketGroupList end
  if sg and grp.skillPart then sg.gemList[1].skillPart = grp.skillPart; sg.gemList[1].skillPartCalcs = grp.skillPart end
end

-- 5) 설정
for k, v in pairs(spec.config or {}) do build.configTab.input[k] = v end
build.configTab:BuildModList()
build.buildFlag = true
runCallback("OnFrame")

-- 젬 이름 검증
for _, sg in ipairs(sk.socketGroupList) do
  for _, g in ipairs(sg.gemList) do
    if not g.gemData then note("젬 이름 인식 실패: " .. g.nameSpec) end
  end
end

local out = assert(io.open(ARGS[2], "wb")); out:write(build:SaveDB("code")); out:close()
local n = 0; for _ in pairs(ps.allocNodes) do n = n + 1 end
local u, a = ps:CountAllocNodes()
print(("@@BUILD@@ 패시브 %d/%d, 어센던시 %d/8"):format(u, budget + (spec.reservePoints or 0), a))
for _, l in ipairs(log) do print("@@WARN@@ " .. l) end
