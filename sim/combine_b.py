#!/usr/bin/env python3
"""1차 탐색 결과를 조합: (1) 보조젬 6칸 좌표하강 (2) 부위별 최고 타락옵션 (3) 도유 -> 합쳐서 검증 후 저장."""
import json, re, sys, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score, table
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE, TAG, OUTXML = sys.argv[1], sys.argv[2], sys.argv[3]
R = lambda n: json.load(open(ROOT / f"research/opt/{TAG}_{n}.json"))
NOBUTTON = re.compile(r"Mine|Trap|Totem|Ballista|Cast On|Cast when|Cast while|Spellslinger|Arcanist|Barrage|Mirage|Blastchain|Locus|Manaforged|Kinetic Instability|Autoexertion", re.I)
par = lambda cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])

# (1) 보조젬
sup = [r for r in R("supports") if r["name"] != "BASE" and not NOBUTTON.search(r["name"])]
pool = [r["name"][1:] for r in sorted(sup, key=lambda r: r["m"]["DPS"], reverse=True)[:16]]
cur = {}  # index -> gem
best_ops = []
best = evaluate(BASE, [{"name": "BASE", "ops": []}])[0]
log = []
import os
LOCK = {int(x) for x in os.environ.get("LOCK_GEMS", "").split(",") if x}
for it in range(2):
    for idx in [i for i in range(2, 7) if i not in LOCK]:
        cs = [{"name": f"slot{idx}={g}", "ops": best_ops_f + [{"op": "gem", "group": "Main", "index": idx, "name": g}]}
              for g in pool if g not in cur.values() for best_ops_f in [[o for o in best_ops if not (o["op"] == "gem" and o["index"] == idx)]]]
        res = par(cs)
        top = max(res, key=lambda r: r["m"]["DPS"])
        if top["m"]["DPS"] > best["m"]["DPS"] * 1.001:
            g = top["name"].split("=", 1)[1]; cur[idx] = g
            best_ops = [o for o in best_ops if not (o["op"] == "gem" and o["index"] == idx)] + [{"op": "gem", "group": "Main", "index": idx, "name": g}]
            best = top; log.append(f"pass{it} slot{idx} -> {g}: DPS {top['m']['DPS']:,.0f}")
print("\n".join(log)); print("supports:", cur)

# (2) 부위별 최고 타락 (DPS 또는 EHP 점수 기준, 누수 0)
cor = [r for r in R("corrupted") if r["name"] != "BASE"]
by_slot = {}
for r in cor:
    slot = r["name"].split(":")[0]
    if score(r["m"]) > score(by_slot.get(slot, {"m": best["m"] | {"leak": 1}})["m"]) or slot not in by_slot:
        by_slot[slot] = r
# (3) 도유 상위 5개 후보
ano = sorted([r for r in R("anoints") if r["name"] != "BASE"], key=lambda r: score(r["m"]), reverse=True)[:5]

stage2 = []
cands = json.load(open(ROOT / f"experiments/cand_{TAG}.json"))
def cor_ops(r):
    slot, txt = r["name"].split(": ", 1)
    return [{"op": "implicits", "slot": slot, "lines": txt.split(" / ")[:2]}]   # 타락 = 고정옵션 교체(추가 아님)
# 타락: 부위별 후보 상위 3개씩 순차 적용 (좌표하강)
for slot in sorted(by_slot):
    rs = sorted([r for r in cor if r["name"].startswith(slot + ":")], key=lambda r: score(r["m"]), reverse=True)[:3]
    cs = [{"name": r["name"], "ops": best_ops + cor_ops(r)} for r in rs]
    res = par(cs)
    top = max(res, key=lambda r: score(r["m"]))
    if score(top["m"]) > score(best["m"]) + 1e-4:
        best_ops = best_ops + next(c["ops"] for c in cs if c["name"] == top["name"])[len(best_ops):]
        best = top; log.append(f"corrupt {top['name']}: DPS {top['m']['DPS']:,.0f} EHP {top['m']['EHP']:,.0f}")
cs = [{"name": r["name"], "ops": best_ops + [{"op": "anoint", "line": "Allocates " + r["name"][3:]}]} for r in ano]
res = par(cs); top = max(res, key=lambda r: score(r["m"]))
if score(top["m"]) > score(best["m"]):
    best_ops += [{"op": "anoint", "line": "Allocates " + top["name"][3:]}]; best = top; log.append(f"anoint {top['name']}: DPS {top['m']['DPS']:,.0f} EHP {top['m']['EHP']:,.0f}")
final = evaluate(BASE, [{"name": "FINAL", "ops": best_ops, "save": str(pathlib.Path(OUTXML).resolve())}])[0]
print("\n".join(log[-10:])); print("FINAL", final["m"])
json.dump({"ops": best_ops, "log": log, "final": final}, open(ROOT / f"research/opt/{TAG}_combined.json", "w"), ensure_ascii=False, indent=1)
