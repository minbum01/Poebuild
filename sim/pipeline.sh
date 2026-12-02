#!/usr/bin/env bash
# 전체 재최적화 파이프라인: 후보생성 -> 보조젬/타락/도유 -> 조합 -> 노드파워 트리교환
set -e
B=$1; T=$2; OUT=$3
cd "$(dirname "$0")/.."
(cd ../pob/src && luajit ../../Poebuild/sim/gen_candidates.lua "../../Poebuild/$B" 2>/dev/null | grep -o '@@CAND@@.*' | cut -c9- > "../../Poebuild/experiments/cand_$T.json")
python3 sim/optimize_b.py "$B" "$T" supports corrupted anoints
python3 sim/combine_b.py "$B" "$T" "builds/_${T}_c.xml"
python3 sim/np_exchange.py "builds/_${T}_c.xml" "$OUT" 10
