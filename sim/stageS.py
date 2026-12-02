#!/usr/bin/env python3
"""장비/주얼 마나 원천 후보 단일 평가 + 탐욕 조합. (고정 장비 제외)"""
import json, sys, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, table, score
from uniq import raw as U
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE, TAG, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
par = lambda cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])
H = "Hunter Item\n"
ring_rare = lambda n, extra="": f"Rarity: RARE\nT1 Ring {n}\nAmethyst Ring\nCrusader Item\n{H}Implicits: 1\n+1 to Maximum Power Charges\n+78 to maximum Mana\n+55 to Intelligence\n+45% to Fire Resistance\n+45% to Cold Resistance\n+45% to Lightning Resistance{extra}\nCorrupted"
SHAV = U("Shavronne's Revelation", "Hunter")
_SHAV = f"Rarity: UNIQUE\nShavronne's Revelation\nMoonstone Ring\n{H}Implicits: 1\n+25 to maximum Energy Shield\n+75 to Intelligence\nRight ring slot: You cannot Regenerate Mana\nRight ring slot: Regenerate 6% of Energy Shield per second\nRight ring slot: +250 to maximum Mana\nLeft ring slot: You cannot Recharge or Regenerate Energy Shield\nLeft ring slot: Regenerate 40 Mana per Second\n10% increased Cast Speed"
DREAM = U("Dream Fragments", "Hunter")
_DREAM = f"Rarity: UNIQUE\nDream Fragments\nSapphire Ring\n{H}Implicits: 1\n+20% to Cold Resistance\n+30% to Cold Resistance\n20% increased maximum Mana\n40% increased Mana Regeneration Rate\nCannot be Frozen"
PRAXIS = U("Praxis", "Hunter")
_PRAXIS = f"Rarity: UNIQUE\nPraxis\nPaua Ring\n{H}Implicits: 1\n+30 to maximum Mana\n+60 to maximum Mana\nRegenerate 6 Mana per second\n-8 to Total Mana Cost of Skills\n8% of Damage taken Recouped as Mana"
AUX = U("Auxium")
_AUX = "Rarity: UNIQUE\nAuxium\nChain Belt\nImplicits: 1\n+15 to maximum Energy Shield\n+55 to maximum Mana\n+50 to Intelligence\n0.2% of Attack Damage Leeched as Mana per Power Charge\n20% increased Damage per Power Charge"
COIL = U("Lightning Coil", "Hunter")
_COIL = f"Rarity: UNIQUE\nLightning Coil\nDesert Brigandine\n{H}Sockets: B-B-B-B-B-B\nImplicits: 0\nAdds 1 to 30 Lightning Damage to Attacks\n120% increased Armour and Evasion\n+80 to maximum Life\n-60% to Lightning Resistance\n50% of Physical Damage from Hits taken as Lightning Damage"
CLOAK = U("Cloak of Defiance", "Hunter")
_CLOAK = f"Rarity: UNIQUE\nCloak of Defiance\nLacquered Garb\n{H}Sockets: B-B-B-B-B-B\nImplicits: 0\n400% increased Evasion and Energy Shield\n+150 to maximum Mana\nRegenerate 1% of Mana per second\nMind Over Matter"
SHROUD = U("Shroud of the Lightless")
_SHROUD = "Rarity: UNIQUE\nShroud of the Lightless\nCarnal Armour\nSockets: B-B-B-B-B-A A\nImplicits: 1\n+25 to maximum Mana\nSocketed Gems are Supported by Level 20 Elemental Penetration\nHas 2 Abyssal Sockets\n15% increased maximum Mana\n3% increased Maximum Mana per Abyss Jewel affecting you\n200% increased Energy Shield"
RJEWEL = "Rarity: RARE\nMana Jewel\nCobalt Jewel\n10% increased maximum Mana\n12% increased Attack Speed with Wands\n18% increased Critical Strike Multiplier"
I = lambda slot, raw: {"op": "item", "slot": slot, "raw": raw}
cs = [{"name": "BASE", "ops": []},
  {"name": "반지2 Shavronne(오른쪽)", "ops": [I("Ring 2", SHAV)]},
  {"name": "반지1 Dream Fragments", "ops": [I("Ring 1", DREAM)]},
  {"name": "반지2 Dream Fragments", "ops": [I("Ring 2", DREAM)]},
  {"name": "반지1 Praxis", "ops": [I("Ring 1", PRAXIS)]},
  {"name": "허리띠 Auxium(Mageblood 대신)", "ops": [I("Belt", AUX)]},
  {"name": "몸통 Lightning Coil(H)", "ops": [I("Body Armour", COIL)]},
  {"name": "몸통 Cloak(H)+MoM반납+재배분", "ops": [I("Body Armour", CLOAK), {"op": "node-", "name": "Mind Over Matter"}, {"op": "fill"}]},
  {"name": "몸통 Shroud of the Lightless", "ops": [I("Body Armour", SHROUD)]},
] + [{"name": f"희귀 주얼(10% 마나) x{k}", "ops": [{"op": "jewel", "auto": True, "raw": RJEWEL} for _ in range(k)]} for k in (1, 2, 3)]
TRIM = {"op": "trim", "protect": ["Chaos Inoculation", "Mind Over Matter", "Eternal Youth"]}
for c in cs:
    if c["name"] != "BASE": c["ops"] = c["ops"] + [TRIM]
res = par(cs)
base = next(r for r in res if r["name"] == "BASE")["m"]
(ROOT / f"research/opt/{TAG}_S.md").write_text(f"# {TAG} 장비/주얼 마나 원천\n\n" + table(res, base, top=40) + "\n\n실패:\n" + "\n".join(f"- {r['name']}: {r.get('err','')[:120]}" for r in res if not r["ok"]) + "\n", encoding="utf-8")
by = {c["name"]: c for c in cs}
good = sorted([r for r in res if r["name"] != "BASE" and r["ok"] and score(r["m"]) > score(base) + 1e-4], key=lambda r: score(r["m"]), reverse=True)
ops, cur, log, used = [], next(r for r in res if r["name"] == "BASE"), [], set()
for g in good:
    slot = by[g["name"]]["ops"][0].get("slot")
    if slot and slot in used: continue
    t = evaluate(BASE, [{"name": g["name"], "ops": ops + by[g["name"]]["ops"]}])[0]
    if score(t["m"]) > score(cur["m"]) + 1e-4:
        ops += by[g["name"]]["ops"]; cur = t; used.add(slot); log.append(f"+ {g['name']}: DPS {t['m']['DPS']:,.0f} EHP {t['m']['EHP']:,.0f}")
fin = evaluate(BASE, [{"name": "FINAL", "ops": ops, "save": str(pathlib.Path(OUT).resolve())}])[0]
print(table(res, base, top=15)); print("\n".join(log)); print("FINAL", fin["m"])
json.dump({"ops": ops, "log": log, "final": fin}, open(ROOT / f"research/opt/{TAG}_S.json", "w"), ensure_ascii=False, indent=1)
