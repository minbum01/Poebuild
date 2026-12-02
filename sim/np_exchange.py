#!/usr/bin/env python3
"""PoB 내장 노드 파워(DPS, EHP) 기반 트리 교환. python3 sim/np_exchange.py base.xml out.xml [rounds]"""
import json, math, pathlib, subprocess, sys, shutil, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
PROTECT = ["Chaos Inoculation", "Eternal Youth", "Elemental Overload"]
def np_measure(xml):
    r = subprocess.run(["luajit", str(ROOT / "sim/node_power.lua"), str(pathlib.Path(xml).resolve()), "CombinedDPS,TotalEHP"], cwd=POB, capture_output=True, text=True, errors="replace")
    return json.loads(next(l for l in r.stdout.splitlines() if l.startswith("@@NP@@"))[6:])
base, out = sys.argv[1], sys.argv[2]; rounds = int(sys.argv[3]) if len(sys.argv) > 3 else 10
cur = base; log = []
for rd in range(rounds):
    b = evaluate(cur, [{"name": "b", "ops": []}])[0]["m"]
    L = np_measure(cur)
    v = lambda x, p: x.get("CombinedDPS" + p, 0) / max(b["DPS"], 1) + x.get("TotalEHP" + p, 0) / max(b["EHP"], 1)
    adds = sorted([x for x in L if not x["alloc"] and x["dist"] > 0 and x["type"] in ("Notable", "Keystone", "Normal") and v(x, "_path") > 0],
                  key=lambda x: v(x, "_path") / x["dist"], reverse=True)[:8]
    rem_vals = {str(x["id"]): -v(x, "_path") for x in L if x["alloc"]}
    cs = [{"name": f"+{a['name']}({a['dist']})", "ops": [{"op": "node+", "id": a["id"]}, {"op": "trim", "protect": PROTECT, "values": rem_vals}],
           "save": str(ROOT / f"builds/_np_{rd}_{i}.xml")} for i, a in enumerate(adds)]
    res = sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(cur, p), [cs[i::4] for i in range(4)]), [])
    best = max(res, key=lambda r: score(r["m"]))
    if score(best["m"]) <= score(b | {"leak": 0, "leakMin": 0}) + 1e-4:
        log.append(f"R{rd}: 개선 없음 (상위 후보: {[c['name'] for c in cs[:5]]})"); print(log[-1], flush=True); break
    cur = next(c["save"] for c in cs if c["name"] == best["name"])
    log.append(f"R{rd}: {best['name']} -> DPS {best['m']['DPS']:,.0f} EHP {best['m']['EHP']:,.0f}"); print(log[-1], flush=True)
shutil.copy(cur, out)
json.dump(log, open(ROOT / "research/opt/np_exchange_log.json", "w"), ensure_ascii=False, indent=1)
print("done", out)
