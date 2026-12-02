#!/usr/bin/env python3
"""칸별 타락(고정옵션 교체) 탐색: 단일/이중(그룹 다름). python3 sim/corrupt_search.py base.xml cand.json out.xml"""
import json, re, sys, pathlib, itertools, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE, CAND, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
cand = json.load(open(CAND))["corrupted"]
par = lambda base, cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(base, p), [cs[i::4] for i in range(4)]), [])
cur = BASE; log = []
for slot in sorted(cand):
    lines = [t for t in cand[slot] if "\n" not in t]
    single = par(cur, [{"name": t, "ops": [{"op": "implicits", "slot": slot, "lines": [t]}]} for t in lines] + [{"name": "(현재 유지)", "ops": []}])
    keep = next(r for r in single if r["name"] == "(현재 유지)")
    top = [r["name"] for r in sorted([r for r in single if r["name"] != "(현재 유지)"], key=lambda r: score(r["m"]), reverse=True)[:5]]
    pairs = [list(p) for p in itertools.combinations(top, 2) if p[0].split(" ")[-2:] != p[1].split(" ")[-2:]]
    dbl = par(cur, [{"name": " + ".join(p), "ops": [{"op": "implicits", "slot": slot, "lines": p}]} for p in pairs]) if pairs else []
    best = max(single + dbl, key=lambda r: score(r["m"]))
    if best["name"] != "(현재 유지)":
        lines_ = best["name"].split(" + ")
        nxt = str(ROOT / f"builds/_cor_{slot.replace(' ', '_')}.xml")
        evaluate(cur, [{"name": "s", "ops": [{"op": "implicits", "slot": slot, "lines": lines_}], "save": nxt}]); cur = nxt
    log.append(f"{slot}: {best['name']} -> DPS {best['m']['DPS']:,.0f} EHP {best['m']['EHP']:,.0f} Net {best['m'].get('Net',0):+.0f}"); print(log[-1], flush=True)
import shutil; shutil.copy(cur, OUT)
json.dump(log, open(ROOT / "research/opt/corrupt_search_log.json", "w"), ensure_ascii=False, indent=1)
