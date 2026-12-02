#!/usr/bin/env python3
"""여러 빌드의 피해 흐름/회복/딜 비교표.  python3 sim/report.py builds/a.xml builds/b.xml [-- key=val ...]"""
import json, os, pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
POB_SRC = pathlib.Path(os.environ.get("POB_DIR", ROOT.parent / "pob")) / "src"
args = sys.argv[1:]; cfg = []
if "--" in args: i = args.index("--"); cfg = args[i + 1:]; args = args[:i]
def run(x):
    r = subprocess.run(["luajit", str(ROOT / "sim/defense_report.lua"), str(pathlib.Path(x).resolve()), *cfg],
                       cwd=POB_SRC, capture_output=True, text=True, errors="replace")
    line = next(l for l in r.stdout.splitlines() if l.startswith("@@REPORT@@"))
    return json.loads(line[10:])
reps = {pathlib.Path(x).stem: run(x) for x in args}
names = list(reps)
def row(label, f): print(f"| {label} | " + " | ".join(f(reps[n]) for n in names) + " |")
print("| 항목 | " + " | ".join(names) + " |"); print("|---" * (len(names) + 1) + "|")
row("최대 마나 / 비예약", lambda r: f"{r['pool']['Mana']:.0f} / {r['pool']['ManaUnreserved']:.0f}")
row("공통 마나흡수율", lambda r: f"{r['pool']['sharedMoM']:.0f}%")
row("권능 충전 (최소)", lambda r: f"{r['pool']['PowerCharges']} ({r['pool']['PowerChargesMin']})")
for t in ["Physical", "Lightning", "Fire", "Cold", "Chaos"]:
    row(f"{t} 100 피격 → 마나/생명/면역", lambda r, t=t: "{:.1f} / **{:.1f}** / {:.0f}".format(r['types'][t]['toMana'], r['types'][t]['toLife'], r['types'][t]['ignored']))
    row(f"{t} 최대 피격 (PoB)", lambda r, t=t: "∞" if r['types'][t]['maxHit'] in (None, float('inf')) else f"{r['types'][t]['maxHit']:,.0f}")
row("마나 재생/초", lambda r: f"{r['recovery']['ManaRegen']:.0f}")
row("피해 회수(Recoup) 마나", lambda r: f"{r['recovery']['ManaRecoupPct']:.0f}%")
row("공격 시 마나 손실/초 (3%×공속, PoB 미반영 → 직접계산)", lambda r: f"{0.03 * r['pool']['Mana'] * r['offence']['Speed']:.0f}")
row("마나 흡수/초 (PoB)", lambda r: f"{r['recovery']['ManaLeech']:.0f}")
row("**마나 순수지/초** = 재생+흡수 - 공격손실", lambda r: f"{r['recovery']['ManaRegen'] + r['recovery']['ManaLeech'] - 0.03 * r['pool']['Mana'] * r['offence']['Speed']:+.0f}")
row("스킬 비용(ES로 지불, EB)", lambda r: f"{r['recovery']['ManaCost']:.0f}")
row("Combined DPS", lambda r: f"{r['offence']['CombinedDPS']:,.0f}")
row("치명타 확률 / 공속", lambda r: f"{r['offence']['CritChance']:.1f}% / {r['offence']['Speed']:.2f}")
