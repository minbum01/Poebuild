#!/usr/bin/env python3
"""GV 를 다른 홈으로 옮겨 시드 적용 + 반경 키스톤 1개 + 상위 notable 할당 + 노드파워 trim. 상위 홈 비교."""
import sys, json, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = sys.argv[1]; NPICK = int(sys.argv[2]) if len(sys.argv) > 2 else 5
G = json.load(open(ROOT / "research/opt/gv_global.json"))
L = json.load(open(ROOT / "research/opt/np_fix1.json"))
b0 = evaluate(BASE, [{"name": "b", "ops": []}])[0]["m"]
VAL = {str(x["id"]): -(x.get("CombinedDPS_path", 0) / b0["DPS"] + x.get("TotalEHP_path", 0) / b0["EHP"]) for x in L if x["alloc"]}
GV = lambda s: f"Rarity: UNIQUE\nGlorious Vanity\nTimeless Jewel\nVariant: Doryani (Corrupted Soul)\nVariant: Xibaqua (Divine Flesh)\nVariant: Zerphi (Eternal Youth) (Pre 3.11.0)\nVariant: Mazcotl (Immortal Ambition)\nSelected Variant: 2\nLimited to: 1 Historic\nRadius: Large\nBathed in the blood of {s} sacrificed in the name of Xibaqua\nPassives in radius are Conquered by the Vaal\nHistoric"
seen, cs = set(), [{"name": "기준", "ops": []}]
for r in G:
    key = (r["socket"], r["seed"])
    if r["socket"] in seen: continue
    seen.add(r["socket"])
    ops = []
    if r["socket"] != 33631:
        ops += [{"op": "jewel", "match": "Glorious Vanity", "raw": ""}, {"op": "node-", "name": "Eternal Youth"}]
    # 기존에 그 홈을 쓰던 주얼이 있으면 덮어씀(Cobalt 등) → 손실 반영됨
    ops += [{"op": "jewel", "node": r["socket"], "raw": GV(r["seed"])}, {"op": "node+", "name": "Divine Flesh"}]
    ops += [{"op": "node+", "id": t["id"]} for t in r["top"][:NPICK]]
    ops += [{"op": "trim", "protect": ["Chaos Inoculation", "Elemental Overload", "Overcharge", "Instability", "Infused", "Divine Flesh"], "values": VAL}]
    cs.append({"name": f"홈 {r['socket']} 시드 {r['seed']} ({r['keystones'][0]})", "ops": ops, "save": str(ROOT / f"builds/_gm_{r['socket']}.xml")})
    if len(seen) >= 10: break
res = sum(cf.ThreadPoolExecutor(3).map(lambda p: evaluate(BASE, p), [cs[i::3] for i in range(3)]), [])
res.sort(key=lambda r: score(r["m"]), reverse=True)
for r in res:
    m = r["m"]; print(f"{r['name']:46s} ok={r['ok']} DPS {m['DPS']:>10,.0f} EHP {m['EHP']:>8,.0f} 마나 {m['Mana']:>6,.0f} 누수 {m['leak']:.1f}/{m['leakMin']:.1f} Net {m['Net']:+.0f} 점수 {score(m):.3f}", flush=True)
json.dump(res, open(ROOT / "research/opt/gv_move.json", "w"), ensure_ascii=False)
