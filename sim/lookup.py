#!/usr/bin/env python3
"""PoB 내장 3.30 데이터에서 고유 아이템/젬/옵션 원문을 빠르게 찾는다 (웹검색보다 우선).
  python3 sim/lookup.py unique "Mind of the Council"     # 고유 아이템 원문 블록
  python3 sim/lookup.py grep "taken from Mana before Life" [--data]  # 데이터 전체 정규식 검색
  python3 sim/lookup.py gem "Kinetic Blast of Clustering"  # 젬 정의 블록
"""
import os, pathlib, re, sys
D = pathlib.Path(os.environ.get("POB_DIR", pathlib.Path(__file__).resolve().parent.parent.parent / "pob")) / "src" / "Data"

def uniques(name):
    for f in sorted((D / "Uniques").rglob("*.lua")):
        t = f.read_text(encoding="utf-8", errors="replace")
        for blk in re.findall(r"\[\[(.*?)\]\]", t, re.S):
            lines = blk.strip().splitlines()
            if lines and name.lower() in lines[0].lower():
                print(f"=== {f.relative_to(D)}\n{blk.strip()}\n")

def gem(name):
    for f in sorted((D / "Skills").glob("*.lua")):
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in re.finditer(r'\n\tname = "' + re.escape(name) + '"', t):
            s = t.rfind("\nskills[", 0, m.start()); e = t.find("\nskills[", m.end())
            print(f"=== {f.name}\n{t[s:e if e > 0 else None][:6000]}\n")

def grep(pat, scope):
    rx = re.compile(pat, re.I)
    for f in sorted(scope.rglob("*.lua")):
        if f.name == "ModCache.lua": continue
        for i, ln in enumerate(f.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if rx.search(ln): print(f"{f.relative_to(D.parent)}:{i}: {ln.strip()[:300]}")

cmd, arg = sys.argv[1], sys.argv[2]
{"unique": uniques, "gem": gem}.get(cmd, lambda a: grep(a, D if "--data" in sys.argv else D.parent))(arg)
