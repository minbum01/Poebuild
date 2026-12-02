#!/usr/bin/env python3
"""Grand Spectrum: Cobalt(최소권능) 1개 고정 + 나머지 2개 조합 비교 (+원소저항 조합은 반지 재최적화)"""
import sys, re, json, pathlib, itertools, subprocess, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
t = (POB / "Data/Uniques/jewel.lua").read_text()
blks = [b for b in re.findall(r"\[\[(.*?)\]\]", t, re.S) if b.strip().startswith("Grand Spectrum")]
def gs(color, var):
    b = [x for x in blks if color in x][0].strip().splitlines()
    vs = [l for l in b if l.startswith("Variant:")]; i = next(i for i, l in enumerate(b) if l.startswith("Variant:")) + len(vs)
    return "Rarity: UNIQUE\n" + "\n".join(b[:i] + [f"Selected Variant: {var}"] + b[i:])
OPT = {"원소피해(Viridian)": gs("Viridian", 4), "원소저항(Crimson)": gs("Crimson", 3), "치명타(Cobalt)": gs("Cobalt", 3), "상태이상회피(Viridian)": gs("Viridian", 5)}
CO = gs("Cobalt", 5)
TR = {"op": "trim", "protect": ["Chaos Inoculation", "Eternal Youth", "Elemental Overload", "Overcharge", "Instability", "Infused"]}
BASE = sys.argv[1]
cs = [{"name": "현재 Cobalt×2", "ops": []}]
for a, b in itertools.combinations_with_replacement(OPT, 2):
    # 기존 GS 2개 중 하나 -> a, 새 홈 -> b
    cs.append({"name": f"Cobalt + {a} + {b}", "ops": [{"op": "jewel", "match": "Grand Spectrum", "raw": OPT[a]}, {"op": "jewel", "auto": True, "raw": OPT[b]}, TR],
               "save": str(ROOT / f"builds/_gsc_{list(OPT).index(a)}{list(OPT).index(b)}.xml")})
res = sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])
res.sort(key=lambda r: score(r["m"]), reverse=True)
for r in res:
    m = r["m"]; print(f"{r['name']:46s} 충전 {m['Charges']} DPS {m['DPS']:>10,.0f} EHP {m['EHP']:>8,.0f} 누수 {m['leak']:.1f}/{m['leakMin']:.1f} 점수 {score(m):.3f}", flush=True)
json.dump(res, open(ROOT / "research/opt/gs_combo.json", "w"), ensure_ascii=False)
