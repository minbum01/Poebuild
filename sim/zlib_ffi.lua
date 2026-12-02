-- 헤드리스 PoB의 빈 Inflate/Deflate 를 시스템 zlib(FFI)로 구현.
-- 시간의 보석(Glorious Vanity 등) LUT, 공유코드 처리에 필요.
local ffi = require "ffi"
ffi.cdef[[
typedef struct z_stream_s {
  const unsigned char *next_in; unsigned int avail_in; unsigned long total_in;
  unsigned char *next_out; unsigned int avail_out; unsigned long total_out;
  const char *msg; void *state; void *zalloc; void *zfree; void *opaque;
  int data_type; unsigned long adler; unsigned long reserved;
} z_stream;
const char *zlibVersion(void);
int inflateInit2_(z_stream *strm, int windowBits, const char *version, int stream_size);
int inflate(z_stream *strm, int flush);
int inflateEnd(z_stream *strm);
int deflateInit2_(z_stream *strm, int level, int method, int windowBits, int memLevel, int strategy, const char *version, int stream_size);
int deflate(z_stream *strm, int flush);
int deflateEnd(z_stream *strm);
]]
local z = ffi.load("z")
local CHUNK = 1048576

local function run(isInflate, data, wbits)
  local s = ffi.new("z_stream")
  local rc = isInflate and z.inflateInit2_(s, wbits, z.zlibVersion(), ffi.sizeof(s))
                        or z.deflateInit2_(s, 9, 8, wbits, 8, 0, z.zlibVersion(), ffi.sizeof(s))
  if rc ~= 0 then return nil end
  local inbuf = ffi.new("unsigned char[?]", #data); ffi.copy(inbuf, data, #data)
  s.next_in, s.avail_in = inbuf, #data
  local out, buf = {}, ffi.new("unsigned char[?]", CHUNK)
  repeat
    s.next_out, s.avail_out = buf, CHUNK
    rc = isInflate and z.inflate(s, 0) or z.deflate(s, 4)
    out[#out + 1] = ffi.string(buf, CHUNK - s.avail_out)
  until rc ~= 0 or (isInflate and s.avail_in == 0 and s.avail_out ~= 0)
  if isInflate then z.inflateEnd(s) else z.deflateEnd(s) end
  if rc < 0 then return nil end
  return table.concat(out)
end

function Inflate(data) return run(true, data, 15 + 32) end            -- zlib/gzip 자동 판별
function Deflate(data, isGzip) return run(false, data, isGzip and 31 or 15) end
