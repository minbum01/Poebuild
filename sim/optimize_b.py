#!/usr/bin/env python3
"""B안 1차 탐색 (한 번에 하나씩 효과 측정). 결과: research/opt/*.md / *.json
고정(MoM 100% 필수): CI, MoM, Divine Guidance, Watcher's Eye Clarity, Aylardex+충전원, Ralakesh, Indigon(타락 MoM), 희귀몸통(Shaper/Exarch MoM)
나머지 전부 후보로 평가."""
import json, re, sys, pathlib, concurrent.futures as cf
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from opt import evaluate, table, score
ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = sys.argv[1]; TAG = sys.argv[2]
cand = json.load(open(ROOT / f"experiments/cand_{TAG}.json"))
OUT = ROOT / "research/opt"; OUT.mkdir(parents=True, exist_ok=True)

IRRELEVANT = re.compile(r"minion|totem|trap|mine|bow|sword|axe|mace|claw|dagger|staff|two hand|melee|shield|block|bleed|poison|ignite|brand|warcry|golem|zombie|spectre|skeleton|herald|curse|aura effect|life regen|maximum life|life recovery|leech|flask charges|stun", re.I)
# 도유는 텍스트 검색으로 1차 필터 (전수 대입 금지)
anoints = [a for a in cand["anoints"] if not IRRELEVANT.search(a["text"])
           and re.search(r"mana|damage|critical|projectile|wand|attack|power charge|reserv|intelligence|elemental|lightning|cold|fire|penetrat|energy shield", a["text"], re.I)]
stages = {
  "supports": [{"name": f"+{g}", "ops": [{"op": "gem", "group": "Main", "index": 7, "name": g}]} for g in cand["supports"]],
  "anoints": [{"name": f"도유 {a['name']}", "ops": [{"op": "anoint", "line": f"Allocates {a['name']}"}]} for a in anoints],
  "corrupted": [{"name": f"{slot}: {t.replace(chr(10), ' / ')}", "ops": [{"op": "implicit", "slot": slot, "line": l} for l in t.split("\n")]}
                for slot, ts in cand["corrupted"].items() if slot != "Ring 2" for t in ts],
  "toggles": [{"name": f"{g} 끔", "ops": [{"op": "toggle", "group": g, "enabled": False}]} for g in ("Precision",)] + [{"name": "Spellslinger+Tornado 켬", "ops": [{"op": "addgroup", "label": "Spellslinger", "gems": ["Spellslinger", "Tornado"]}]}],
}
def run(name):
    cs = [{"name": "BASE", "ops": []}] + stages[name]
    n = 4; parts = [cs[i::n] for i in range(n)]
    with cf.ThreadPoolExecutor(n) as ex: res = sum(ex.map(lambda p: evaluate(BASE, p), parts), [])
    base = next(r for r in res if r["name"] == "BASE")["m"]
    json.dump(res, open(OUT / f"{TAG}_{name}.json", "w"), ensure_ascii=False)
    (OUT / f"{TAG}_{name}.md").write_text(f"# {TAG} {name} (후보 {len(cs)-1}개, 기준 대비, 누수>0 탈락)\n\n" + table(res, base, top=40) + "\n", encoding="utf-8")
    print(name, "done", len(cs) - 1, flush=True)
for s in (sys.argv[3:] or stages): run(s)
