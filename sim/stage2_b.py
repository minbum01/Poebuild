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
# 고정 장비(투구/목걸이/방패/고정 주얼)는 교체 후보에서 제외. 몸통/신발/장갑 등 비고정 슬롯 후보:
COIL = "Rarity: UNIQUE\nLightning Coil\nDesert Brigandine\nSockets: B-B-B-B-B-B\nImplicits: 0\nAdds 1 to 30 Lightning Damage to Attacks\n120% increased Armour and Evasion\n+80 to maximum Life\n-60% to Lightning Resistance\n50% of Physical Damage from Hits taken as Lightning Damage"
KAOM = "Rarity: UNIQUE\nReplica Kaom's Heart\nGlorious Plate\nImplicits: 0\nHas no Sockets\n40% increased Lightning Damage\n+500 to maximum Mana"
CLOAK = "Rarity: UNIQUE\nCloak of Defiance\nLacquered Garb\nSockets: B-B-B-B-B-B\nImplicits: 0\n400% increased Evasion and Energy Shield\n+150 to maximum Mana\nRegenerate 1% of Mana per second\nMind Over Matter"
FCLOAK = CLOAK.replace("400% increased Evasion and Energy Shield", "Gain 20% of Maximum Mana as Extra Maximum Energy Shield").replace("Cloak of Defiance", "Foulborn Cloak of Defiance", 1)
LINKGLOVES = "Rarity: RARE\nLink Gloves\nSorcerer Gloves\nElder Item\nHunter Item\nSockets: B-B-B-B\nSocketed Gems are Supported by Level 20 Faster Attacks Support\nSocketed Gems are Supported by Level 20 Faster Projectiles Support\n+30% to Lightning Resistance"
RALA = "Rarity: UNIQUE\nRalakesh's Impatience\nRiveted Boots\n+20% to Cold Resistance\n+20% to Chaos Resistance\n20% increased Movement Speed\n-1 to Maximum Power Charges\nCount as having maximum number of Power Charges\nCorrupted Blood cannot be inflicted on you"
body = lambda raw: {"op": "item", "slot": "Body Armour", "raw": raw}
cs += [
  {"name": "몸통 Lightning Coil", "ops": [body(COIL)]},
  {"name": "몸통 Cloak of Defiance", "ops": [body(CLOAK)]},
  {"name": "몸통 Cloak of Defiance + MoM 키스톤 반납 + 마나 재배분", "ops": [body(CLOAK), {"op": "node-", "name": "Mind Over Matter"}, {"op": "fill"}]},
  {"name": "몸통 Foulborn Cloak(마나→ES) + MoM 반납 + 재배분", "ops": [body(FCLOAK), {"op": "node-", "name": "Mind Over Matter"}, {"op": "fill"}]},
  {"name": "몸통 Replica Kaom + 링크장갑(주스킬 장갑으로)", "ops": [body(KAOM), {"op": "item", "slot": "Gloves", "raw": LINKGLOVES}, {"op": "regroup", "group": "Main", "slot": "Gloves", "keep": 4}]},
  {"name": "신발 Ralakesh", "ops": [{"op": "item", "slot": "Boots", "raw": RALA}]},
  {"name": "Healthy Mind 제거", "ops": [{"op": "jewel", "match": "Healthy Mind", "raw": ""}]},
  {"name": "Spellslinger+Tornado 켬", "ops": [{"op": "addgroup", "label": "Spellslinger", "gems": ["Spellslinger", "Tornado"]}]},
]
res = par(cs)
base = next(r for r in res if r["name"] == "BASE")["m"]
OUT = ROOT / "research/opt"
json.dump(res, open(OUT / f"{TAG}_stage2.json", "w"), ensure_ascii=False)
(OUT / f"{TAG}_stage2.md").write_text(f"# {TAG} 2차 (후보 {len(cs)-1})\n\n" + table(res, base, top=60) + "\n\n## 실패(적용 안 됨)\n" + "\n".join(r["name"] for r in res if not r["ok"]) + "\n", encoding="utf-8")
print(len(cs) - 1, "done")

# 탐욕 조합: 기준보다 점수가 오른 후보를 점수 순으로 하나씩 더해 보고, 오르면 유지
from opt import score
good = sorted([r for r in res if r["name"] != "BASE" and r["ok"] and score(r["m"]) > score(base) + 1e-4], key=lambda r: score(r["m"]), reverse=True)
byname = {c["name"]: c for c in cs}
ops, cur = [], next(r for r in res if r["name"] == "BASE")
log = []
for g in good:
    trial = evaluate(BASE, [{"name": g["name"], "ops": ops + byname[g["name"]]["ops"]}])[0]
    if score(trial["m"]) > score(cur["m"]) + 1e-4:
        ops += byname[g["name"]]["ops"]; cur = trial; log.append(f"+ {g['name']}: DPS {trial['m']['DPS']:,.0f} EHP {trial['m']['EHP']:,.0f}")
final = evaluate(BASE, [{"name": "FINAL", "ops": ops, "save": str(pathlib.Path(sys.argv[3]).resolve())}])[0] if len(sys.argv) > 3 else cur
print("\n".join(log)); print("FINAL", final["m"])
json.dump({"ops": ops, "log": log, "final": final}, open(OUT / f"{TAG}_stage2_combined.json", "w"), ensure_ascii=False, indent=1)
