-- 공용 로더: HeadlessWrapper 를 불러오되, Inflate/Deflate 를 zlib FFI 로 교체한다. (cwd = PoB/src)
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
local f = assert(io.open("HeadlessWrapper.lua", "rb")); local src = f:read("*a"); f:close()
src = src:gsub('dofile%("_SimpleGraphic.def.lua"%)', '%0\ndofile("' .. here .. 'zlib_ffi.lua")', 1)
assert(loadstring(src, "@HeadlessWrapper.lua"))()
SIM_DIR = here
