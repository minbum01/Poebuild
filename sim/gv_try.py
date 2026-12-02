#!/usr/bin/env python3
"""상위 GV 시드 x (직접 연결 / Impossible Escape(Eternal Youth) 추가) 시뮬레이션."""
import sys, json, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = sys.argv[1]
seeds = json.load(open(ROOT / "research/opt/gv_seeds.json"))
GV = lambda s: f"Rarity: UNIQUE\nGlorious Vanity\nTimeless Jewel\nVariant: Doryani (Corrupted Soul)\nVariant: Xibaqua (Divine Flesh)\nVariant: Zerphi (Eternal Youth) (Pre 3.11.0)\nVariant: Mazcotl (Immortal Ambition)\nSelected Variant: 2\nLimited to: 1 Historic\nRadius: Large\nBathed in the blood of {s} sacrificed in the name of Xibaqua\nPassives in radius are Conquered by the Vaal\nHistoric"
IE = "Rarity: UNIQUE\nImpossible Escape\nViridian Jewel\nLimited to: 1\nRadius: Small\nPassive Skills in radius of Eternal Youth can be allocated without being connected to your tree\nCorrupted"
L = json.load(open(ROOT / "research/opt/np_fix1.json"))
b0 = evaluate(BASE, [{"name": "b", "ops": []}])[0]["m"]
VAL = {str(x["id"]): -(x.get("CombinedDPS_path", 0) / b0["DPS"] + x.get("TotalEHP_path", 0) / b0["EHP"]) for x in L if x["alloc"]}
TR = {"op": "trim", "protect": ["Chaos Inoculation", "Eternal Youth", "Elemental Overload", "Overcharge", "Instability", "Infused"], "values": VAL}
cs = [{"name": "기준", "ops": []}]
for r in seeds[:6]:
    gv = {"op": "jewel", "match": "Glorious Vanity", "raw": GV(r["seed"])}
    adds = [{"op": "node+", "id": i} for i in r["pick"]]
    cs.append({"name": f"seed {r['seed']} 직접", "ops": [gv] + adds + [TR], "save": str(ROOT / f"builds/_gv_{r['seed']}_d.xml")})
    if False: cs.append({"name": f"seed {r['seed']} +IE", "ops": [gv, {"op": "jewel", "auto": True, "raw": IE}] + adds + [TR], "save": str(ROOT / f"builds/_gv_{r['seed']}_ie.xml")})
res = sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])
res.sort(key=lambda r: score(r["m"]), reverse=True)
for r in res:
    m = r["m"]; print(f"{r['name']:22s} ok={r['ok']} DPS {m['DPS']:>10,.0f} EHP {m['EHP']:>8,.0f} 마나 {m['Mana']:>6,.0f} 누수 {m['leak']:.1f}/{m['leakMin']:.1f} Net {m['Net']:+.0f} 점수 {score(m):.3f}", flush=True)
json.dump(res, open(ROOT / "research/opt/gv_try.json", "w"), ensure_ascii=False)
