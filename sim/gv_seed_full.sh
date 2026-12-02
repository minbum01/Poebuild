#!/usr/bin/env bash
# 시드 변경 후 노드파워 트리교환까지 완료해서 비교
cd "$(dirname "$0")/.."
for S in 483 4428 7376; do
python3 - "$S" <<'PY'
import sys; sys.path.insert(0,'sim')
from opt import evaluate
s=sys.argv[1]
GV=f"Rarity: UNIQUE\nGlorious Vanity\nTimeless Jewel\nVariant: Doryani (Corrupted Soul)\nVariant: Xibaqua (Divine Flesh)\nVariant: Zerphi (Eternal Youth) (Pre 3.11.0)\nVariant: Mazcotl (Immortal Ambition)\nSelected Variant: 2\nLimited to: 1 Historic\nRadius: Large\nBathed in the blood of {s} sacrificed in the name of Xibaqua\nPassives in radius are Conquered by the Vaal\nHistoric"
evaluate('builds/mom_fix1.xml',[{"name":s,"ops":[{"op":"jewel","match":"Glorious Vanity","raw":GV}],"save":f"/home/user/Poebuild/builds/_gvs_{s}.xml"}])
PY
python3 sim/np_exchange.py "builds/_gvs_$S.xml" "builds/_gvs_${S}_x.xml" 12 > "research/opt/gvs_${S}.log" 2>&1
done
python3 - <<'PY'
import sys; sys.path.insert(0,'sim')
from opt import evaluate, score
for f in ['builds/mom_fix1.xml']+[f'builds/_gvs_{s}_x.xml' for s in (483,4428,7376)]:
    m=evaluate(f,[{"name":"x","ops":[]}])[0]['m']; print(f"RESULT {f:28s} DPS {m['DPS']:>10,.0f} EHP {m['EHP']:>8,.0f} 마나 {m['Mana']:,.0f} 누수 {m['leak']}/{m['leakMin']} Net {m['Net']:+.0f} 점수 {score(m):.3f}")
PY
