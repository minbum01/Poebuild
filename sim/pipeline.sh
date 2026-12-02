#!/usr/bin/env bash
# 전체 재최적화: 후보생성 -> 보조젬/도유 -> 조합 -> 칸별 타락(교체, 단일/이중) -> 노드파워 트리교환 -> 점검
set -e
B=$1; T=$2; OUT=$3
cd "$(dirname "$0")/.."
audit() { (cd ../pob/src && luajit ../../Poebuild/sim/audit.lua "../../Poebuild/$1" 2>/dev/null | grep "@@AUDIT@@"); }
(cd ../pob/src && luajit ../../Poebuild/sim/gen_candidates.lua "../../Poebuild/$B" 2>/dev/null | grep -o '@@CAND@@.*' | cut -c9- > "../../Poebuild/experiments/cand_$T.json")
python3 sim/optimize_b.py "$B" "$T" supports anoints corrupted
LOCK_GEMS="${LOCK_GEMS:-}" python3 sim/combine_b.py "$B" "$T" "builds/_${T}_c.xml"; audit "builds/_${T}_c.xml"
python3 sim/corrupt_search.py "builds/_${T}_c.xml" "experiments/cand_$T.json" "builds/_${T}_k.xml"; audit "builds/_${T}_k.xml"
python3 sim/np_exchange.py "builds/_${T}_k.xml" "$OUT" 10; audit "$OUT"
