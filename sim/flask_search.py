#!/usr/bin/env python3
"""Mageblood + 마법 유틸 플라스크 4개 탐색 vs Auxium(플라스크 없음). python3 sim/flask_search.py base.xml out.xml"""
import json, re, sys, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
from uniq import raw as U
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
BASE, OUT = sys.argv[1], sys.argv[2]
par = lambda base, cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(base, p), [cs[i::4] for i in range(4)]), [])
BASES = ["Diamond", "Ruby", "Sapphire", "Topaz", "Granite", "Quicksilver", "Amethyst", "Quartz", "Jade", "Basalt", "Aquamarine", "Stibnite", "Sulphur", "Silver", "Bismuth", "Corundum", "Iron"]
fl = lambda b, suf="": f"Rarity: MAGIC\nAbecedarian's {b} Flask\n25% increased effect" + (f"\n{suf}" if suf else "")
clear = [{"op": "item", "slot": f"Flask {i}", "raw": "Rarity: NORMAL\nIron Flask"} for i in range(1, 6)]
mb = {"op": "item", "slot": "Belt", "raw": U("Mageblood")}
# 0) 정직 기준: 현재(Auxium) + 플라스크 제거
honest = evaluate(BASE, [{"name": "Auxium, 플라스크 없음", "ops": clear, "save": str(ROOT / "builds/_flask_honest.xml")}])[0]
print("Auxium 플라스크없음:", honest["m"]["DPS"], honest["m"]["EHP"], flush=True)
# 1) Mageblood + 단일 플라스크
single = par(BASE, [{"name": b, "ops": [mb] + clear + [{"op": "item", "slot": "Flask 1", "raw": fl(b)}]} for b in BASES])
mb0 = evaluate(BASE, [{"name": "MB0", "ops": [mb] + clear}])[0]
rank = sorted(single, key=lambda r: score(r["m"]), reverse=True)
print("단일 플라스크 순위:", [(r["name"], round(r["m"]["DPS"]), round(r["m"]["EHP"])) for r in rank[:8]], flush=True)
top4 = [r["name"] for r in rank[:4]]
# 2) 접미사: ModFlask 의 suffix 중 during Effect 류
txt = (POB / "Data/ModFlask.lua").read_text(encoding="utf-8")
sufs = sorted(set(re.sub(r"\((-?[\d.]+)-(-?[\d.]+)\)", r"\2", s) for s in re.findall(r'type = "Suffix", affix = "[^"]*", "([^"]*during Effect[^"]*)"', txt) if "UNUSED" not in s and "Life" not in s))
ops = [mb] + clear
for i, b in enumerate(top4, 1):
    cs = [{"name": f"{b}|{s}", "ops": ops + [{"op": "item", "slot": f"Flask {i}", "raw": fl(b, s)}]} for s in sufs] + [{"name": f"{b}|", "ops": ops + [{"op": "item", "slot": f"Flask {i}", "raw": fl(b)}]}]
    res = par(BASE, cs); best = max(res, key=lambda r: score(r["m"]))
    s = best["name"].split("|", 1)[1]
    ops = ops + [{"op": "item", "slot": f"Flask {i}", "raw": fl(b, s)}]; print(f"Flask {i}: {b} + [{s}] -> DPS {best['m']['DPS']:,.0f} EHP {best['m']['EHP']:,.0f}", flush=True)
fin = evaluate(BASE, [{"name": "MB final", "ops": ops, "save": str(ROOT / "builds/_flask_mb.xml")}])[0]
pick = fin if score(fin["m"]) > score(honest["m"]) else honest
import shutil; shutil.copy(ROOT / ("builds/_flask_mb.xml" if pick is fin else "builds/_flask_honest.xml"), OUT)
print("Mageblood+4:", fin["m"]["DPS"], fin["m"]["EHP"], "| 선택:", "Mageblood" if pick is fin else "Auxium")
json.dump({"honest": honest, "mageblood": fin, "ops": ops}, open(ROOT / "research/opt/flask_search.json", "w"), ensure_ascii=False, indent=1)
