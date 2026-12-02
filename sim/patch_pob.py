"""PoB 전용 LuaJIT 문법을 일반 LuaJIT 문법으로 바꾼다.
- a ..= b / a += b / a -= b  ->  a = a .. b  등
- (expr)?.:method()        ->  (expr):method()   (nil이 될 수 없는 위치만)
그 뒤 luajit -bl 로 모든 파일 문법 검사."""
import pathlib, re, subprocess, sys

src = pathlib.Path(sys.argv[1])
compound = re.compile(r'^(\s*)([A-Za-z_][\w.\[\]"\']*)\s*(\.\.|\+|-|\*|/)=\s*(.+)$')
changed = []
for f in src.rglob("*.lua"):
    if "Export" in f.parts:
        continue
    text = f.read_text(encoding="utf-8", errors="surrogateescape")
    if subprocess.run(["luajit", "-bl", str(f)], capture_output=True).returncode == 0:
        continue
    lines = text.split("\n")
    for i, ln in enumerate(lines):
        m = compound.match(ln)
        if m:
            ind, lhs, op, rhs = m.groups()
            lines[i] = f"{ind}{lhs} = {lhs} {op} ({rhs})"
        lines[i] = lines[i].replace(")?.:", "):")
    f.write_text("\n".join(lines), encoding="utf-8", errors="surrogateescape")
    changed.append(f)

bad = []
for f in src.rglob("*.lua"):
    if "Export" in f.parts:
        continue
    r = subprocess.run(["luajit", "-bl", str(f)], capture_output=True)
    if r.returncode:
        bad.append(r.stderr.decode("utf-8", "replace").strip())
for f in changed:
    print("patched:", f.relative_to(src))
if bad:
    print("남은 문법 오류 (수동 확인 필요):", *bad, sep="\n  ")
    sys.exit(1)
