#!/usr/bin/env python3
"""3.30 PoB 데이터 전체에서 '마나를 키우는/마나로 바꾸는/마나 비례' 원천을 전부 목록화 -> research/mana_catalog.md
분류: FLAT(+마나), INC(% 증가), MORE/전환(X를 마나로), INT(지능), PER(마나 비례 딜/효과), SUSTAIN(재생/흡수/회수/플라스크)."""
import re, pathlib, collections
D = pathlib.Path(__file__).resolve().parent.parent.parent / "pob/src/Data"
CATS = [
  ("MORE/전환", r"more maximum Mana|Mana is increased|Transformed to apply to Mana|as Extra Maximum Mana|maximum Mana per \d+|Mana per \d+ |to Maximum Mana per|Mana for each|apply to Mana|also apply to Mana|grant[s]? Mana"),
  ("FLAT", r"\+\(?[\d\-\.]+\)? to maximum Mana"),
  ("INC", r"increased maximum Mana|reduced maximum Mana"),
  ("INT", r"to Intelligence|increased Intelligence|Strength and Intelligence|Dexterity and Intelligence|all Attributes|increased Attributes"),
  ("PER(마나 비례)", r"of (your )?maximum Mana|per \d+ (maximum |Unreserved )?Mana|Arcane Might|of Mana as"),
  ("SUSTAIN", r"Mana Regenerat|Leeched as Mana|Mana Leech|Recouped as Mana|Recover .*Mana|Mana Recovery|Mana Flask|Mana on Hit|Mana per Enemy|Mana on Kill|Instant.*Leech"),
  ("RESERVE", r"Reservation Efficiency|Mana Reservation|no Reservation|reserve"),
]
src = {"트리/노드": list((D.parent / "TreeData/3_30").glob("tree.lua")), "고유": list((D / "Uniques").rglob("*.lua")),
       "옵션(희귀/주얼/클러스터/타락/인챈트/제작)": [p for p in D.glob("Mod*.lua") if p.name not in ("ModCache.lua",)] + list(D.glob("Enchantment*.lua")),
       "기타(판테온/정수/그래프트/타투)": [D / f for f in ("Pantheons.lua", "Essence.lua", "TattooPassives.lua", "ModGraft.lua", "Crucible.lua") if (D / f).exists()]}
out = collections.defaultdict(lambda: collections.defaultdict(set))
for group, files in src.items():
    for f in files:
        txt = f.read_text(encoding="utf-8", errors="replace")
        if group == "고유":
            for blk in re.findall(r"\[\[(.*?)\]\]", txt, re.S):
                L = blk.strip().splitlines(); name = L[0] if L else "?"
                for l in L[1:]:
                    l2 = re.sub(r"\{[^}]*\}", "", l)
                    for cat, pat in CATS:
                        if re.search(pat, l2, re.I) and "Life" not in l2.split("Mana")[0][-12:]:
                            out[cat][group].add(f"{name} :: {l2.strip()}"); break
        else:
            for m in re.finditer(r'"([^"\n]{6,200})"', txt):
                s = m.group(1)
                if "Mana" not in s and "Intelligence" not in s and "Arcane Might" not in s and "Attributes" not in s: continue
                for cat, pat in CATS:
                    if re.search(pat, s, re.I):
                        out[cat][group].add(f"{f.name} :: {s}"); break
lines = ["# 3.30 마나 원천 전수 목록 (PoB 데이터 자동 추출)", "", "생성: sim/mana_catalog.py. 각 줄 = 파일 :: 원문. 가중치(획득 가능 여부)는 탐색 단계에서 별도 확인.", ""]
for cat, _ in CATS:
    tot = sum(len(v) for v in out[cat].values())
    lines.append(f"## {cat} ({tot})")
    for group, items in out[cat].items():
        lines.append(f"### {group} ({len(items)})")
        lines += [f"- {x}" for x in sorted(items)]
    lines.append("")
p = pathlib.Path(__file__).resolve().parent.parent / "research/mana_catalog.md"
p.write_text("\n".join(lines), encoding="utf-8")
for cat, _ in CATS: print(cat, {g: len(v) for g, v in out[cat].items()})
