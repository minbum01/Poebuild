#!/usr/bin/env python3
"""가지 교체 반복: branch_value 측정 → 하위 가지 해제+재배분 → 개선 시 채택. python3 sim/branch_loop.py base.xml out.xml [rounds]"""
import json, math, pathlib, subprocess, sys, shutil
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
PROTECT = {"Chaos Inoculation", "Divine Flesh", "Overcharge", "Instability", "Infused", "Elemental Overload"}
base, out = sys.argv[1], sys.argv[2]; rounds = int(sys.argv[3]) if len(sys.argv) > 3 else 8
cur = base; tried = set(); fails = 0
for rd in range(rounds):
    r = subprocess.run(["luajit", str(ROOT / "sim/branch_value.lua"), str(pathlib.Path(cur).resolve())], cwd=POB, capture_output=True, text=True, errors="replace")
    d = json.loads(next(l for l in r.stdout.splitlines() if l.startswith("@@BV@@"))[6:]); b = d["base"]
    def loss(x):
        if x["DPS"] <= 0 or x["EHP"] <= 0: return 999
        return (math.log10(b["DPS"] / x["DPS"]) + math.log10(b["EHP"] / x["EHP"])) * 100 / max(x["pts"], 1)
    cand = [x for x in sorted(d["rows"], key=loss) if x["type"] == "Notable" and x["name"] not in PROTECT and x["name"] not in tried and x["pts"] >= 2]
    if not cand: break
    tgt = cand[0]["name"]; tried.add(tgt)
    nxt = str(ROOT / f"builds/_bl_{rd}.xml")
    subprocess.run([sys.executable, str(ROOT / "sim/branch_swap.py"), cur, nxt, tgt], capture_output=True, text=True)
    m0 = evaluate(cur, [{"name": "a", "ops": []}])[0]["m"]; m1 = evaluate(nxt, [{"name": "b", "ops": []}])[0]["m"]
    if score(m1) > score(m0) + 1e-4:
        print(f"R{rd}: {tgt}({cand[0]['pts']}pt) 교체 → DPS {m1['DPS']:,.0f} EHP {m1['EHP']:,.0f}", flush=True); cur = nxt; fails = 0; tried = set()
    else:
        print(f"R{rd}: {tgt} 교체 이득 없음 (DPS {m1['DPS']:,.0f} EHP {m1['EHP']:,.0f})", flush=True); fails += 1
        if fails >= 2: break
shutil.copy(cur, out); print("done", out)
