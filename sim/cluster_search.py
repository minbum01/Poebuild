#!/usr/bin/env python3
"""대형 클러스터(주얼홈 2) 실제 장착 → notable 선별 → 상위 notable 조합 + 홈에 금단 짝 장착 → PoB 평가."""
import sys, json, pathlib, itertools, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, score
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = sys.argv[1]
L = json.load(open(sys.argv[2] if len(sys.argv) > 2 else ROOT / "research/opt/np_fix1.json"))
b0 = evaluate(BASE, [{"name": "b", "ops": []}])[0]["m"]
VAL = {str(x["id"]): -(x.get("CombinedDPS_path", 0) / b0["DPS"] + x.get("TotalEHP_path", 0) / b0["EHP"]) for x in L if x["alloc"]}
TR = {"op": "trim", "protect": ["Chaos Inoculation", "Elemental Overload", "Overcharge", "Instability", "Infused", "Divine Flesh"], "values": VAL}
TYPES = {
  "Lightning": ("Added Small Passive Skills grant: 12% increased Lightning Damage", ["Corrosive Elements", "Disorienting Display", "Doryani's Lesson", "Inspired Oppression", "Overshock", "Paralysis", "Prismatic Heart", "Sadist", "Scintillating Idea", "Storm Drinker", "Stormrider", "Thunderstruck", "Widespread Destruction"]),
  "Wand": ("Added Small Passive Skills grant: Wand Attacks deal 12% increased Damage with Hits and Ailments", ["Calamitous", "Devastator", "Drive the Destruction", "Explosive Force", "Feed the Fury", "Fuel the Fight", "Heavy Hitter", "Martial Prowess", "Opportunistic Fusilade", "Smite the Weak", "Storm's Hand", "Vicious Skewering"]),
  "Shield": ("Added Small Passive Skills grant: 12% increased Attack Damage while holding a Shield", ["Advance Guard", "Gladiator's Fortitude", "Precise Retaliation", "Prodigious Defence", "Riot Queller", "Strike Leader", "Veteran Defender"]),
}
def large(enchant, notables, n=8):
    lines = ["Rarity: RARE", "Opt Cluster", "Large Cluster Jewel", "Implicits: 3", f"{{crafted}}Adds {n} Passive Skills", "{crafted}2 Added Passive Skills are Jewel Sockets", "{crafted}" + enchant]
    lines += [f"1 Added Passive Skill is {x}" for x in notables]
    return "\n".join(lines)
FL = lambda n: f"Rarity: UNIQUE\nForbidden Flame\nCrimson Jewel\nLimited to: 1\nRequires Class Templar\nAllocates {n} if you have the matching modifier on Forbidden Flesh"
FS = lambda n: f"Rarity: UNIQUE\nForbidden Flesh\nCobalt Jewel\nLimited to: 1\nRequires Class Templar\nAllocates {n} if you have the matching modifier on Forbidden Flame"
par = lambda cs: sum(cf.ThreadPoolExecutor(4).map(lambda p: evaluate(BASE, p), [cs[i::4] for i in range(4)]), [])
# 1) notable 선별 (홈 비움)
cs = [{"name": f"{t}|{nt}", "ops": [{"op": "cluster", "large": large(e, [nt]), "smalls": []}, TR]} for t, (e, nts) in TYPES.items() for nt in nts]
res = par(cs)
rank = {}
for r in sorted(res, key=lambda r: score(r["m"]), reverse=True):
    t, nt = r["name"].split("|"); rank.setdefault(t, []).append((nt, r["m"]))
for t in rank: print(t, [(n, round(m["DPS"]), round(m["EHP"])) for n, m in rank[t][:4]], flush=True)
# 2) 유형별 상위 3 notable 조합 + 금단 짝
cs = [{"name": "기준", "ops": []}]
for t, (e, _) in TYPES.items():
    top3 = [n for n, _ in rank[t][:3]]
    for k in (2, 3):
        nts = top3[:k]
        cs.append({"name": f"{t} {nts} 홈비움", "ops": [{"op": "cluster", "large": large(e, nts), "smalls": []}, TR]})
        for fb in ("Bastion of Hope", "Augury of Penitence", "Unwavering Faith"):
            cs.append({"name": f"{t} {nts} + 금단 {fb}", "ops": [{"op": "cluster", "large": large(e, nts), "smalls": [FL(fb), FS(fb)]}, TR],
                       "save": str(ROOT / f"builds/_cl_{t}_{k}_{fb[:4]}.xml")})
res2 = par(cs)
for r in sorted(res2, key=lambda r: score(r["m"]), reverse=True):
    m = r["m"]; print(f"{r['name'][:70]:70s} ok={r['ok']} DPS {m['DPS']:>10,.0f} EHP {m['EHP']:>8,.0f} 누수 {m['leak']:.1f}/{m['leakMin']:.1f} Net {m['Net']:+.0f} 점수 {score(m):.3f}", flush=True)
json.dump(res2, open(ROOT / "research/opt/cluster_search.json", "w"), ensure_ascii=False)
