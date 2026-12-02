-- PoB 자체 테스트 빌드(spec/TestBuilds)를 계산해 저장된 기대값과 비교 (cwd = PoB/src)
dofile((debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./") .. "headless.lua")
local lfs = require "lfs"
local total, bad = 0, 0
local function walk(path)
  for file in lfs.dir(path) do
    if file ~= "." and file ~= ".." then
      local f = path .. "/" .. file
      if lfs.attributes(f).mode == "directory" then walk(f)
      elseif file:match("%.lua$") then
        local tb = LoadModule(f)
        loadBuildFromXML(tb.xml, file)
        local o = build.calcsTab.mainOutput
        local nb = 0
        for k, v in pairs(tb.output) do
          total = total + 1
          local r = o[k]
          local ok = (type(v) == "number" and type(r) == "number") and (math.abs(v - r) <= math.max(1e-4, math.abs(v) * 1e-6)) or v == r
          if not ok then bad = bad + 1; nb = nb + 1; if nb <= 3 then print(file, k, v, r) end end
        end
      end
    end
  end
end
walk("../spec/TestBuilds")
print(("checked %d values, mismatched %d"):format(total, bad))
