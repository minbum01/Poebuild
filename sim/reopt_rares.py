#!/usr/bin/env python3
"""주어진 빌드에서 반지2+장갑 희귀 옵션 재최적화(rare_builder) 후 적용. python3 sim/reopt_rares.py in.xml out.xml"""
import sys, json, subprocess, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate
ROOT = pathlib.Path(__file__).resolve().parent.parent; POB = ROOT.parent / "pob/src"
src, out = sys.argv[1], sys.argv[2]
SPEC = [("Ring 1", "Amethyst Ring", "ring,default,ring_basilisk,ring_elder", "Hunter,Elder"),
        ("Ring 2", "Amethyst Ring", "ring,default,ring_basilisk,ring_elder", "Hunter,Elder"),
        ("Gloves", "Sorcerer Gloves", "gloves,int_armour,armour,default,gloves_basilisk,gloves_elder", "Hunter,Elder")]
cur = src
for slot, base, tags, infl in SPEC:
    r = subprocess.run(["luajit", str(ROOT / "sim/rare_builder.lua"), str(pathlib.Path(cur).resolve()), slot, base, tags, infl], cwd=POB, capture_output=True, text=True, errors="replace")
    d = json.loads(next(l for l in r.stdout.splitlines() if l.startswith("@@RARE@@"))[8:])
    raw = "\n".join(["Rarity: RARE", f"Opt {slot}", base, *[f"{i} Item" for i in infl.split(",")], f"Implicits: {len(d['implicits'])}", *d["implicits"], *d["chosen"], "Corrupted"])
    nxt = str(ROOT / f"builds/_ro_{slot.replace(' ', '_')}.xml")
    m = evaluate(cur, [{"name": slot, "ops": [{"op": "item", "slot": slot, "raw": raw}], "save": nxt}])[0]["m"]
    print(f"{slot}: {' | '.join(d['chosen'])}\n   -> DPS {m['DPS']:,.0f} EHP {m['EHP']:,.0f} 누수 {m['leak']}/{m['leakMin']}", flush=True)
    cur = nxt
import shutil; shutil.copy(cur, out)
