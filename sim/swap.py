#!/usr/bin/env python3
"""python3 sim/swap.py <base.xml> <experiments.lua>  -> 기준 대비 변화표"""
import json, os, pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
POB_SRC = pathlib.Path(os.environ.get("POB_DIR", ROOT.parent / "pob")) / "src"
r = subprocess.run(["luajit", str(ROOT / "sim/swap.lua"), str(pathlib.Path(sys.argv[1]).resolve()), str(pathlib.Path(sys.argv[2]).resolve())],
                   cwd=POB_SRC, capture_output=True, text=True, errors="replace")
rows = [json.loads(l[8:]) for l in r.stdout.splitlines() if l.startswith("@@SWAP@@")]
if not rows: sys.exit(r.stdout[-2000:] + r.stderr[-2000:])
b = rows[0]["r"]
def f(v): return "∞" if v is None or v == float("inf") or v > 1e12 else f"{v:,.0f}"
def d(v, k): 
    if not b.get(k) or v.get(k) is None or b[k] in (0, None) or b[k] > 1e12 or v[k] > 1e12: return ""
    return f" ({(v[k]/b[k]-1)*100:+.0f}%)"
print("| 실험 | DPS | EHP | 마나(비예약) | MoM% | 물리/번개 최대피격 |"); print("|---|---|---|---|---|---|")
for x in rows:
    v = x["r"]
    print(f"| {x['name']} | {f(v['DPS'])}{d(v,'DPS')} | {f(v['EHP'])}{d(v,'EHP')} | {f(v['Mana'])} ({f(v['ManaUnreserved'])}) | {v['MoM'] or 0:.0f} | {f(v['PhysMaxHit'])} / {f(v['LightMaxHit'])} |")
