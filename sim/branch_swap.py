#!/usr/bin/env python3
"""가지 교체: 지정 notable 가지 해제 → 남는 포인트를 탐욕 재배분(매 단계 상위 후보 실측). python3 sim/branch_swap.py base.xml out.xml Name1,Name2"""
import json, math, pathlib, subprocess, sys, concurrent.futures as cf, shutil
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
base, out, names = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
cur = str(ROOT / "builds/_bs_0.xml")
r0 = evaluate(base, [{"name": "rm", "ops": [{"op": "node-", "name": n} for n in names], "save": cur}])[0]
print("해제 후:", round(r0["m"]["DPS"]), round(r0["m"]["EHP"]), flush=True)
def np_cands(xml):
    r = subprocess.run(["luajit", str(ROOT / "sim/node_power.lua"), str(pathlib.Path(xml).resolve()), "CombinedDPS,TotalEHP"], cwd=POB, capture_output=True, text=True, errors="replace")
    return json.loads(next(l for l in r.stdout.splitlines() if l.startswith("@@NP@@"))[6:])
step = 0
while True:
    m = evaluate(cur, [{"name": "b", "ops": []}])[0]["m"]
    budget_left = 117 - int(subprocess.run(["luajit", "-e", f'dofile("../../Poebuild/sim/headless.lua") local f=io.open("{pathlib.Path(cur).resolve()}") loadBuildFromXML(f:read("*a"),"x") print("@@P@@"..build.spec:CountAllocNodes())'], cwd=POB, capture_output=True, text=True).stdout.split("@@P@@")[1].split()[0])
    if budget_left <= 0: break
    L = np_cands(cur)
    g = lambda x: (x.get("CombinedDPS_path", 0) / m["DPS"] + x.get("TotalEHP_path", 0) / m["EHP"]) / x["dist"]
    top = sorted([x for x in L if not x["alloc"] and 0 < x["dist"] <= budget_left], key=g, reverse=True)[:8]
    if not top: break
    cs = [{"name": x["name"], "ops": [{"op": "node+", "id": x["id"]}], "save": str(ROOT / f"builds/_bs_{step+1}_{i}.xml"), "dist": x["dist"]} for i, x in enumerate(top)]
    res = sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(cur, p), [cs[i::4] for i in range(4)]), [])
    best = max(res, key=lambda r: (score(r["m"]) - score(m)) / next(c["dist"] for c in cs if c["name"] == r["name"]))
    cur = next(c["save"] for c in cs if c["name"] == best["name"]); step += 1
    print(f"+{best['name']} -> DPS {best['m']['DPS']:,.0f} EHP {best['m']['EHP']:,.0f} (남은 {budget_left})", flush=True)
shutil.copy(cur, out); print("done")
