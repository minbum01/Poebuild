#!/usr/bin/env python3
"""트리 교환: 제거 손실/추가 이득을 포인트당 점수로 비교해 교환 반복. python3 sim/tree_exchange.py base.xml out.xml [rounds]"""
import json, math, os, pathlib, subprocess, sys, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
PAT = "mana|attack speed|wand|projectile|elemental|lightning|cold|fire|power charge|intelligence|damage|penetrat|accuracy|area"
def measure(xml):
    r = subprocess.run(["luajit", str(ROOT / "sim/tree_exchange.lua"), str(pathlib.Path(xml).resolve()), PAT, "8"], cwd=POB, capture_output=True, text=True, errors="replace")
    return [json.loads(l[6:]) for l in r.stdout.splitlines() if l.startswith("@@TX@@")]
sc = lambda m: math.log10(max(m["DPS"], 1)) + math.log10(max(m["EHP"], 1))
base_xml, out_xml = sys.argv[1], sys.argv[2]; rounds = int(sys.argv[3]) if len(sys.argv) > 3 else 6
cur = base_xml; log = []
for rd in range(rounds):
    rows = measure(cur); b = next(r for r in rows if r["kind"] == "base")["m"]; s0 = sc(b)
    rem = sorted([r for r in rows if r["kind"] == "rem" and r["pts"] > 0], key=lambda r: (s0 - sc(r["m"])) / r["pts"])
    add = sorted([r for r in rows if r["kind"] == "add" and r["pts"] > 0], key=lambda r: (sc(r["m"]) - s0) / r["pts"], reverse=True)
    if not rem or not add: break
    done = False
    for a in add[:5]:
        gain = (sc(a["m"]) - s0) / a["pts"]
        # 필요한 포인트만큼 손실 낮은 것부터 제거
        ops, freed, loss = [], 0, 0
        for r in rem:
            if freed >= a["pts"]: break
            ops.append({"op": "node-", "id": r["id"]}); freed += r["pts"]; loss += (s0 - sc(r["m"]))
        if gain * a["pts"] <= loss: continue
        ops += [{"op": "node+", "id": a["id"]}, {"op": "fill"}, {"op": "trim", "protect": ["Chaos Inoculation", "Eternal Youth"]}]
        nxt = str(ROOT / f"builds/_tx_{rd}.xml")
        t = evaluate(cur, [{"name": "tx", "ops": ops, "save": nxt}])[0]
        if score(t["m"]) > score(b | {"leak": 0, "leakMin": 0}) + 1e-4:
            log.append(f"R{rd}: -{[r['name'] for r in rem[:len(ops)-3]]} +{a['name']} -> DPS {t['m']['DPS']:,.0f} EHP {t['m']['EHP']:,.0f}")
            print(log[-1], flush=True); cur = nxt; done = True; break
    if not done: break
import shutil; shutil.copy(cur, out_xml)
json.dump(log, open(ROOT / "research/opt/tree_exchange_log.json", "w"), ensure_ascii=False, indent=1)
print("done", out_xml)
