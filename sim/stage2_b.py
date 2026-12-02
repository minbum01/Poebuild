#!/usr/bin/env python3
"""2차 탐색: 어센던시 2포인트 / 오라 단독 / 오라+Watcher's Eye 줄 / 전환·방어 아이템 유무."""
import json, re, sys, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, table
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE, TAG = sys.argv[1], sys.argv[2]
POB = ROOT.parent / "pob/src"
par = lambda cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])
WE_BASE = "Rarity: UNIQUE\nWatcher's Eye\nPrismatic Jewel\nLimited to: 1\n6% increased maximum Energy Shield\n6% increased maximum Life\n6% increased maximum Mana\n10% of Damage taken from Mana before Life while affected by Clarity"
AURAS = ["Wrath", "Hatred", "Anger", "Zealotry", "Discipline", "Haste", "Grace", "Determination", "Malevolence", "Pride", "Purity of Elements", "Purity of Lightning", "Vitality"]
we_lines = sorted(set(re.sub(r"\((-?[\d.]+)-(-?[\d.]+)\)", r"\2", m) for m in re.findall(r'"([^"]*while affected by [A-Z][^"]*)"', (POB / "Data/Uniques/Special/WatchersEye.lua").read_text())))
cs = [{"name": "BASE", "ops": []}]
for n in ["Arcane Blessing", "Pursuit of Faith", "Ritual of Awakening", "Illuminated Devotion", "Sign of Purpose", "Mana Regeneration, Mana"]:
    cs.append({"name": f"어센던시 {n}", "ops": [{"op": "node+", "name": n}]})
for a in AURAS:
    cs.append({"name": f"오라 {a}", "ops": [{"op": "addgroup", "label": a, "gems": [a]}]})
for l in we_lines:
    aura = re.search(r"while affected by ([A-Z][a-z]+(?: of [A-Z][a-z]+)?)", l).group(1)
    if aura in ("Clarity",):
        ops = []
    elif aura == "Precision":
        ops = []
    elif aura in AURAS:
        ops = [{"op": "addgroup", "label": aura, "gems": [aura]}]
    else:
        continue
    cs.append({"name": f"WE+[{l}]", "ops": ops + [{"op": "jewel", "match": "Watcher's Eye", "raw": WE_BASE + "\n" + l}]})
GOG = [l for l in open(ROOT / "builds/specs/common.lua").read().split("[[") if l.startswith("Rarity: UNIQUE\nGrace of the Goddess")][0].split("]]")[0]
cs += [
  {"name": "보조무기 Font -> GoG 2번째", "ops": [{"op": "item", "slot": "Weapon 2", "raw": GOG}]},
  {"name": "Bound by Destiny 제거", "ops": [{"op": "jewel", "match": "Bound by Destiny", "raw": ""}]},
  {"name": "Glorious Vanity 제거", "ops": [{"op": "jewel", "match": "Glorious Vanity", "raw": ""}]},
  {"name": "Healthy Mind 제거", "ops": [{"op": "jewel", "match": "Healthy Mind", "raw": ""}]},
]
res = par(cs)
base = next(r for r in res if r["name"] == "BASE")["m"]
OUT = ROOT / "research/opt"
json.dump(res, open(OUT / f"{TAG}_stage2.json", "w"), ensure_ascii=False)
(OUT / f"{TAG}_stage2.md").write_text(f"# {TAG} 2차 (후보 {len(cs)-1})\n\n" + table(res, base, top=60) + "\n\n## 실패(적용 안 됨)\n" + "\n".join(r["name"] for r in res if not r["ok"]) + "\n", encoding="utf-8")
print(len(cs) - 1, "done")
