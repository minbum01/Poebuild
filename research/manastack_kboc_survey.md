# 마나 스택 & Kinetic Blast of Clustering(KBoC) 빌드 조사 (3.28–3.30)

조사일: 2026-12-02. 대상: PoE1 3.28 Mirage / 3.29 Allflame / 3.30 Covens of Umbra.
표기: **[확인]** = 저장된 원문·PoB 코드·PoB 계산에 그대로 있음 (파일 경로 명시), **[추론]** = 원문에 없는 내 해석.
기존 조사(`research/similar_builds.md`, `research/web/INDEX.md` 상단)와 겹치는 출처는 다시 받지 않았고, 기존 빌드는 숫자 재계산·마나 출처 분해만 추가했다.

## 0. 먼저 알아야 할 것 (숫자 읽는 법)

- 모든 DPS/EHP는 `python3 sim/pob.py calc <xml> --tree keep --json` 결과 (로컬 PoB, 작성자가 저장한 트리 버전 그대로). 페이지에 적힌 수치와 다를 수 있음 (설정·버전 차이).
- **CombinedDPS = KBoC 폭발 1회분이 대상 1명을 때리는 DPS**. PoB의 KBoC 정의에는 "Projectile"/"Explosions" 파트만 있고 겹침(같은 대상에 폭발 여러 발)을 곱하는 계수가 없다 [확인: `/home/user/pob/src/Data/Skills/act_int.lua` `skills["KineticBlastAltX"]` parts = Projectile / Explosions, 겹침 관련 stat 없음].
- **FullDPS는 작성자가 젬 count로 "겹침 가정"을 넣은 값**. 예: Allie `stat="4x Kinetic Blast of Clustering"`, Lokati `3x` + `6x … (Mirage)`, Piousqd 1124 `10x` + `30x (Mirage)` [확인: 각 `research/builds/*.xml`의 `<FullDPSSkill>`]. "(Mirage)"는 3.28 리그 메커닉 사본이 더해진 값 → **3.30에선 FullDPS를 그대로 믿으면 안 됨** [추론: Mirage는 3.28 리그 메커닉].
- 따라서 "DPS 1억 목표"는 **1x(CombinedDPS) 기준인지, 겹침 N배 기준인지 먼저 정해야 함** [추론].
- 로컬 PoB 파서 한계 2개 [확인]:
  1. 3.28 이후 Foulborn Choir of the Storm 문구 `"Mana is increased by 1% per 4% Overcapped Lightning Resistance"` 를 **파싱 못 함** (parseMod → nil). 옛 문구 `"Mana is increased by 50% of Overcapped Lightning Resistance"` 만 인식 [확인: `Modules/ModParser.lua:6059`, 직접 parseMod 테스트].
  2. Mind of the Council `"Lose 3% of Mana when you use an Attack Skill"` 은 PoB가 계산에 반영 안 함 (기존 `sim/report.py` 주석 "PoB 미반영 → 직접계산") [확인].

## 1. 빌드 표

| # | 출처 (작성자, 패치) | 스킬 | 어센던시 | 최대 마나 (PoB) | DPS Combined / Full (PoB) | TotalEHP (PoB) | 핵심 아이템 | 링크 | 로컬 파일 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Piousqd 컴필레이션 "1221" (3.27) **원본** | KBoC + Spellslinger Tornado | Hierophant (CI, ES) | **30,825** | 53.2M / 159.4M (3x 가정+12x Mirage) | 189,698 | 듀얼 Grace of the Goddess, Indigon, **Foulborn Choir of the Storm(옛 50% 문구)**, Mageblood | https://pobb.in/DBqbUYLLcY2_ | builds/piousqd_kboc_hiero_ci_1221.* |
| 1a | 〃 작성자 커스텀 "#POB fix"(561% inc Mana, +105% LR, −579 ES) 제거 | | | 18,616 | 30.1M / 90.3M | 122,908 | | | builds/piousqd_*.variant_*.xml (README: builds/piousqd_variants_README.txt) |
| 1b | 〃 fix 제거 + Choir 현행치(1%/4% = 25%로 치환) | | | **13,079** | **20.5M** / 61.5M | **91,896** | | | builds/piousqd_*.variant_*.xml (README: builds/piousqd_variants_README.txt) |
| 2 | Piousqd "1213" 번저항 듀얼 GoG (3.27) 원본 | KBoC + Spellslinger Tornado | Hierophant (CI) | 27,166 | 50.3M / 156.4M (3x+12x Mirage) | 150,817 | 듀얼 GoG, Foulborn Choir(옛 문구), Indigon | https://pobb.in/eWmgyGwCQxFo | builds/piousqd_kboc_hiero_ci_1213_lightres_dualgog.* |
| 2a | 〃 "#POB fix"(470% inc Mana 등) 제거 | | | 16,719 | 29.0M / 91.5M | 102,183 | | | builds/piousqd_*.variant_*.xml (README: builds/piousqd_variants_README.txt) |
| 2b | 〃 fix 제거 + Choir 현행치(25% 치환) | | | 12,127 | 20.7M / 66.3M | 79,325 | | | builds/piousqd_*.variant_*.xml (README: builds/piousqd_variants_README.txt) |
| 3 | Piousqd "1124" Int 스택 (3.27) | KBoC | Hierophant (CI) | 10,331 | 11.8M / 117.5M (10x+30x Mirage 가정) | 74,235 | Eyes of the Greatwolf, Indigon, 실드 | https://pobb.in/WzCcHi7Y8UGP | builds/piousqd_kboc_hiero_ci_1124_intstack.* |
| 4 | **Allie "Mana Stacking Wander" (3.28)** | KBoC (Returning, Greater Fork, Vicious Proj, DoFL, Inc Crit Dmg) + Spellslinger Tornado | Hierophant (CI, ES 22.6k) | **11,664** (페이지 9,419) | 9.2M / 36.8M (4x 가정) | **512,916** | Kinetic Wand(+139 mana, 94% spell dmg), Eyes of the Greatwolf (Allocates Tranquility, "(40-60)% increased maximum Mana" 암묵 2배 = 120%), Atziri's Reflection, Lethal Pride, Impossible Escape(Acrobatics), Unnatural Instinct, 2× Watcher's Eye, Sublime Vision, Kalandra's + Helical Ring | https://pobb.in/RjSOOkPuyCkM | builds/allie_kboc_manastack_wander_hiero_328.* ; web/poebuilds_allie_…md |
| 5 | **SebK "Mana Stack Charlatan Frostmage" (3.29)** | Shock Nova of Procession + Frostmage + Invert the Rules | Hierophant (CI) | **18,237** | **134.5M** / — (페이지 "128M Hit DPS") | 141,139 | **The Golden Charlatan ("+1 to maximum Mana per 2 Intelligence")**, Indigon, Healthy Mind, 5× 소형 클러스터 "6% increased maximum Mana", Headhunter, Bound By Destiny, Watcher's Eye(Clarity ES) | https://pobb.in/HbzcA91xoUbG | builds/sebk_manastack_frostmage_329.* |
| 6 | Uberjager "KBoC Mana Guardian, Uber Sirus" (3.29) — PoB 없음(poe.ninja만) | KBoC (Returning, PC on Crit, Inc Crit Dmg, DoFL, Greater Fork) + Tornado | Guardian (CI+Ghost Reaver+Ghost Dance) | 13,631 (페이지) | 2.7M Hit (페이지) | 206,885 (페이지) | **Foulborn Cloak of Defiance ("Gain 20% of Maximum Mana as Extra Maximum Energy Shield")**, Whispers of Infinity, Shavronne's Revelation, Zana's Ingenuity, Memory Vault(vestigial) | https://www.poebuilds.cc/poe1/build/1zDC1e9I218 | web/poebuilds_uberjager_kboc_mana_guardian_329.md |
| 7 | mas0ny1 "Mana Stack Rage Vortex" (3.28) | Rage Vortex of Berserking + **Invert the Rules** | Hierophant (life+MoM) | 9,942 | 58.6M / 58.8M | 76,126 | **Foulborn Mind of the Council**, Paradoxica, Manastorm, Sol Wrap | https://pobb.in/Yto0vKfgD7Cq | builds/mas0ny1_manastack_ragevortex_hiero_328.* |
| 8 | mas0ny1 KBoC Inquisitor (3.29) | KBoC + Spellslinger Tornado | Inquisitor (CI) | 8,006 | 4.9M / 4.9M | 51,706 | Grace of the Goddess, Indigon, Storm Locket | https://pobb.in/oEXj5hRfhFIt | builds/mas0ny1_kboc_inquisitor_fanaticism_329.* |
| 9 | Lokati KBoC Necro (3.28) | KBoC + Tornado + VD | Necromancer (CI) | 4,631 | 7.5M / 22.7M (3x+6x Mirage) | 246,241 | Prophecy Wand(레어), Whispers of Infinity, Titanium Spirit Shield | https://pobb.in/daO1-0izdWZu | builds/lokati_kboc_necro_328.* |
| 10 | Lokati KBoC Gladiator (3.28) | KBoC | Gladiator (CI) | 4,432 | 2.9M / 8.7M | (계산 안 됨) | Foulborn The Surrender | https://pobb.in/DT2RYBVL0DqD | builds/lokati_kboc_gladiator_328.* |
| 11 | DapperDD KBoC Reliquarian (3.29) | KBoC + PC on Crit | Reliquarian (CI) | 5,206 | 5.4M / — | 62,127 | Pain Chant(Kinetic Wand), The Unblinking Eye, Whispers of Infinity | https://pobb.in/FFVQ5s4IZTgS | builds/dapperdd_kboc_scion_329.* |
| 12 | TimEnjoysGnocchis KBoC (3.30) | KBoC + Tornado + VD/Cascade | Necromancer (CI) | 4,946 | 3.8M / — | 402,519 | Blight Bane(Kinetic Wand), Aegis Aurora, Crown of the Inward Eye, Whispers | https://pobb.in/mKBO1UbFLlKF | builds/timenjoysgnocchis_kboc_330.* |
| 13 | lifewithoutpants KBoC Necro (3.30) | KBoC (Fork) | Necromancer (CI) | 6,539 | 2.1M / 2.1M | 76,254 | Kinetic Wand, Whispers | https://pobb.in/CsD-RQ1tO9tX | builds/lifewithoutpants_kboc_necro_330.* |
| 14 | Kingy x KBoC Necro (3.29) | KBoC | Necromancer (CI) | 4,753 | 1.9M / — | 343,967 | Dragon Gnarl(Kinetic Wand), Crown of the Inward Eye | https://pobb.in/nJCQ4tg_sqZP | builds/kingyx_kboc_necro_329.* |
| 15 | Raychich KBoC breach 200% rarity (3.28) | KBoC | Necromancer (CI) | 4,734 | 1.8M / — | (계산 안 됨) | Vortex Weaver(Kinetic Wand) | https://pobb.in/6Fm3RG5U_fFE | builds/raychich_kboc_breach_328.* |
| 16 | K2Gaming Kinetic Bolt/Blast Occultist (3.29) | Kinetic **Bolt** (KBoC는 꺼둠) | Occultist (CI) | 5,839 | 80.6M / 80.9M | 546,103 | Demon Scratch(Kinetic Wand), Crown of the Inward Eye, Whispers | https://pobb.in/25Z2i0mLUbXQ | builds/k2gaming_kinetic_occultist_329.* |
| 17 | DapperDD Archmage Shock Nova (3.28) | Shock Nova of Procession | Hierophant (life+MoM) | 7,682 | 39.3M | 477,075 | Mindspiral, Marylene's Fallacy | https://pobb.in/rl89qktsF_uk | builds/dapperdd_shocknova_archmage_hiero_328.* |
| 18 | DapperDD Archmage Crackling Lance (3.30) | Crackling Lance | Hierophant (life+MoM) | 6,966 | 45.1M | 206,927 | Mindspiral, Profane Wand | https://pobb.in/NwvZ7eWTSqqJ | builds/dapperdd_cracklinglance_archmage_hiero_330.* |
| 19 | Conner Mjolner Archmage (3.28) | (저장 상태: BLoO) | Hierophant | 8,654 | 1.3M | 81,950 | Foulborn Mjolner, Mindspiral, The Ivory Tower | https://pobb.in/2IlgEgPLfNXo | builds/conner_mjolner_archmage_hiero_328.* |
| 20 | (저예산·초반 세트 — 참고용) Primo HCSSF ×2, Ben_PoE, Kingdom Twelve, BuffaloBaron, ds lily, Big Ducks | KBoC / Shock Nova / Spark | Hiero/Necro | 3.0–7.5k | 0.02–1.5M (BuffaloBaron Full 148M은 설정상 main skill 미선택) | 25k–987k | — | INDEX.md 참조 | builds/primo_*, ben_*, kingdomtwelve_*, buffalobaron_*, dslily_*, bigducks_* |
| 21 | Scorpius 3.28 KBoC (기존) | KBoC + **Invert the Rules** | Hierophant (CI+GR+IW) | 8,808 | 3.5M (페이지) | 98,253 (페이지) | GoG, Indigon | (기존) | web/poebuilds_scorpius_kboc_hierophant_328.md |

요약:
- **최대 마나 1만~3만급은 Piousqd(옛 Foulborn Choir 50% 문구 + 작성자 보정), SebK(Golden Charlatan), Uberjager, Allie** 4개뿐 [확인: 위 표]. Choir가 3.28에 절반으로 너프된 걸 반영하면 Piousqd 1221은 1.3만 수준 [확인: 재계산 1b, 단 25% 치환은 내 에뮬레이션].
- **KBoC 1x(CombinedDPS) 최고는 Piousqd 1221 원본 53M / 1213 원본 50M**, 작성자 보정 제거+Choir 현행치 반영 시 둘 다 약 20.5–20.7M. 3.28–3.30 KBoC 빌드 중 1x로 1억을 넘는 PoB는 **없음** [확인: 표]. 1억을 넘는 건 SebK(스펠, 134M)·K2Gaming(Kinetic Bolt 80M, 1억 미만) 정도.
- EHP 10만 이상 + KBoC: Allie(51만, ES 22.6k), Lokati Necro(24.6만), Piousqd(12–19만) [확인].

## 2. KBoC 고DPS 빌드 공통 구조 (B)

- **무기**: Grace of the Goddess(Prophecy Wand) 또는 레어 Kinetic/Prophecy Wand [확인: 표 #1,2,8,9]. GoG 원문: "Gain (10—50)% of Physical Damage as Extra Fire Damage" ×3원소, "(300—350)% increased Physical Damage", "(36—40)% increased Spell Damage" [확인: web/poedb_mana_stacking_items_notables.md]. 레어 Kinetic Wand 예: "+139 to maximum Mana", "94% increased Spell Damage", "37% increased Critical Strike Chance" [확인: Allie summary].
- **서포트 6링크 거의 고정**: KBoC + Returning Projectiles + Greater Fork(또는 Awakened Vicious Projectiles) + Sacred Wisps + Increased Critical Damage + Damage on Full Life [확인: 표 #1,4,8,9,11,12,14]. **Elemental Overload를 쓰는 PoB는 0개, 전부 크리(70–100%)** [확인: 각 summary의 CritChance]. Invert the Rules는 Scorpius(KBoC)·SebK·mas0ny1 Rage Vortex에서만 [확인].
- **Arcane Might**: KBoC 원문 "150% Arcane Might" / "(Arcane Might causes Increases and Reductions to Spell Damage to also apply to Attack Damage at that percentage of their value)" (3.29에 200%→150%) [확인: web/poedb_kinetic_blast_of_clustering.md]. → Indigon "(20—25)% increased Spell Damage for each 200 total Mana you have Spent Recently, up to 2000%" 가 KBoC에 1.5배로 붙음 [추론: 문구 결합]. Piousqd PoB는 `multiplierManaSpentRecently = 15000` 으로 설정 [확인: XML].
- **Spellslinger + Tornado**: 거의 모든 KBoC PoB가 Spellslinger→Tornado(+ Squalling Tulgraft) [확인]. 역할은 Tornado의 지속 피해보다 **Tornado가 몹을 묶어/KBoC Returning과 함께 겹침 유도**라는 게 가이드 설명 (검색 요약: "casting it with spellslung Tornado and returning projectiles creates a massive AoE of explosions that actually overlap nicely on single target") [확인: web/search_notes… 검색 스니펫 수준 — 원문 미확보].
- **EHP 구성**: 3.28–3.30 KBoC는 전부 **CI + ES** (Necro는 Whispers of Infinity "Skills Cost Energy Shield instead of Mana or Life") [확인]. 마나를 HP로 쓰는(100% MoM) KBoC PoB는 **못 찾음** — Uberjager가 Foulborn Cloak of Defiance(MoM 40%)로 가장 근접 [확인: web/poebuilds_uberjager…md].

## 3. 마나 스택 소스 전체 목록 (원문 그대로)

출처: `research/web/poedb_mana_stacking_items_notables.md` (poedb), `research/web/poedb_vestigial_uniques.md`, 로컬 PoB 3.30 트리 데이터, 각 빌드 `*.summary.txt`. PoB 분해 수치는 `research/builds/*.mana_sources.txt`.

### 3-1. 실제 빌드에서 마나가 어디서 나오나 (PoB modDB 분해) [확인]
| 빌드 | 마나 | BASE 합 | INC 합 | 큰 항목 |
|---|---|---|---|---|
| SebK | 18,237 | 3,454 | 428% | Int 2210 → 1105, **Golden Charlatan 1105**, 클러스터 소형 "Tree:Mana" 152%, Divine Guidance 30%, Forethought 30%, Healthy Mind 20% + "Tree:Life" 24%(→마나 변환) |
| Allie | 11,664 | 2,592 | 350% | Int 1105, **Eyes of the Greatwolf 120%**, Arcane Will/Divine Guidance 30% |
| Piousqd 1221 | 30,825 | 1,990 | 1,449% | **Foulborn Choir 631%(옛 문구)** + **커스텀 561%** |
| mas0ny1 RV | 9,942 | 1,769 | 462% | 클러스터 84% 등 (Int 327뿐) |
| zorker PSotA | 9,273 | 1,683 | 451% | 트리 % 위주 |
| askuller7 100% MoM | 8,406 | 1,589 | 429% | Scintillating Idea 40%, Stubborn Student 30% |
MORE 배율 소스는 어느 빌드에도 없음 [확인]. → 마나 = (BASE) × (1 + INC). **BASE를 키우는 수단(Int→마나 2배, Golden Charlatan, 플랫 마나)과 큰 INC 덩어리(Greatwolf 120%, Choir)가 1만 돌파의 열쇠** [추론].

### 3-2. 고유 아이템 (poedb 원문)
- **The Golden Charlatan** (Lion Sword): "+1 to maximum Mana per 2 Intelligence" / "+200 Intelligence Requirement" / "Critical Strikes with this Weapon do not deal extra Damage"
- **Eyes of the Greatwolf** (Greatwolf Talisman): "Implicit Modifier magnitudes are doubled" — Allie 예: 암묵 "(40-60)% increased maximum Mana" → 120% [확인: Allie summary/분해]
- **Indigon**: "(6—10)% increased maximum Mana" / "(50—60)% increased Cost of Skills for each 200 total Mana Spent Recently" / "(20—25)% increased Spell Damage for each 200 total Mana you have Spent Recently, up to 2000%"
- **Foulborn Choir of the Storm**: "Mana is increased by 1% per 4 % Overcapped Lightning Resistance" (3.28.0: "previously 50% of Overcapped Lightning Resistance, or in other words 1% per 2%"); 일반판 "(10—20)% increased maximum Mana", "-30% to Lightning Resistance"
- **Healthy Mind** (Cobalt): "(15—20)% increased maximum Mana" / "Increases and Reductions to Life in Radius are Transformed to apply to Mana at 200% of their value"
- **Mindspiral**: "+(100—120) to maximum Mana" / "Gain (10—15)% of Maximum Mana as Extra Maximum Energy Shield" / "(10—20)% of Damage taken Recouped as Mana" / "Cannot Leech Mana"
- **Omeyocan**: "(15—20)% increased maximum Mana" / "20% increased Evasion Rating per 500 Maximum Mana" / "You have Onslaught while not on Low Mana" / "Lose 7% of Mana per Second"
- **Dream Fragments**: "20% increased maximum Mana" / "50% increased Mana Regeneration Rate"
- **Shavronne's Revelation**: "Right ring slot: +250 to maximum Mana" / "Right ring slot: You cannot Regenerate Mana" / "Left ring slot: Regenerate 40 Mana per Second" / "Left ring slot: +250 to maximum Energy Shield"
- **Replica Kaom's Heart**: "+500 to maximum Mana" / "(30—40)% increased Lightning Damage" / "Has no Sockets"
- **Cloak of Defiance**: "+(100—150) to maximum Mana" / "Regenerate 1% of Mana per second" / "Mind Over Matter"; Foulborn("mutated") 실물: "Gain 20% of Maximum Mana as Extra Maximum Energy Shield" [확인: Uberjager 페이지]
- **Memory Vault**: "+(150—200) to maximum Mana" / "(30—40)% increased Mana Regeneration Rate" / "1% increased Armour per 50 Reserved Mana"
- **Mind of the Council**: "Attack Skills have Added Lightning Damage equal to 6% of maximum Mana" / "Lose 3% of Mana when you use an Attack Skill" (기존 web/poedb_key_uniques.md)
- **Whispers of Infinity** (KBoC 네크로 단골): "(5—10) to (20—25) Added Attack Chaos Damage per 100 Maximum Mana" / "(40—60)% reduced maximum Mana" / "Skills Cost Energy Shield instead of Mana or Life"
- **Crown of the Inward Eye**: "(9 — 21) % increased maximum Life, Mana and Global Energy Shield" + "Transfiguration of Mind" = "Increases and Reductions to Maximum Mana also apply to Damage at 30% of their value"
- **Kinetic Wand(베이스)**: 암묵 "Cannot roll Caster Modifiers"; 레어 예 "+139 to maximum Mana"
- 이름만 주신 "Sol Gyre", "Demon Grip": poedb 404 → 고유 아이템 아님(레어 이름으로 추정) [확인: 404]. "Doppelgänger Guise"는 마나 옵션 없음 [확인].
- **Arcane Cloak**(젬): "Spends (45 — 64) % of current Mana" / "Buff grants Added Lightning Damage equal to 10 % of Mana Spent by this Skill's effect" / "75 % of Damage from Hits is taken from Buff before your Life or Energy Shield"

### 3-3. 주얼
- **Unnatural Instinct**: "Allocated Small Passive Skills in Radius grant nothing" / "Grants all bonuses of Unallocated Small Passive Skills in Radius" (Allie 사용)
- **Impossible Escape**: 키스톤 주변 노드를 연결 없이 찍음 — Allie는 "Passive Skills in radius of Acrobatics can be allocated without being connected to your tree" [확인: Allie summary]
- **Thread of Hope**: "Passive Skills in Radius can be Allocated without being connected to your tree" / "(-20—-10)% to all Elemental Resistances"
- **Megalomaniac**: "Adds 4 Passive Skills" / "[Three random notable modifiers]" (클러스터 노터블을 고를 수 있음)
- **Split Personality**: "This Jewel's Socket has 25% increased effect per Allocated Passive Skill between it and your Class' starting location" (Allie 실물: "+5 to maximum Mana" 계열 → PoB 45 마나)
- **Watcher's Eye** (실물): "(4-6)% increased maximum Mana", "Gain (6-10)% of Maximum Mana as Extra Maximum Energy Shield while affected by Clarity"
- **Timeless**: Elegant Hubris(Eternal) "30 % increased maximum Mana"; Glorious Vanity(Vaal) "(4 — 6) % increased maximum Mana", "(17 — 23) % increased maximum Mana"; Militant Faith "3 % increased Mana Cost Efficiency per 10 Devotion Mana", "Gain 5 % of Maximum Mana as Extra Maximum Energy Shield while you have at least 150 Devotion"; Lethal Pride/Brutal Restraint는 마나 직접 옵션 없음(Allie는 Lethal Pride 사용 — 다른 목적) [확인: poedb grep]
- **클러스터 소형 패시브 (SebK 실물)**: "Added Small Passive Skills grant: 6% increased maximum Mana" + "Added Small Passive Skills also grant: +10 to Intelligence / +10 to Maximum Mana" + "Added Small Passive Skills have 35% increased Effect"
- **클러스터 마나 노터블 (PoB 트리 데이터)**: Openness "+30 to maximum Mana / 20% increased maximum Mana / 15% increased Mana Cost Efficiency"; Scintillating Idea "20% increased maximum Mana / Damage Penetrates 5% Lightning Resistance"; Daring Ideas "18% increased maximum Mana / 0.4% of Attack Damage Leeched as Mana / 25% increased Cost Efficiency of Attacks"; Eldritch Inspiration "16% increased maximum Mana"; Mindfulness / Clarity of Purpose / Liquid Inspiration / Stubborn Student "15% increased maximum Mana"; Improvisor "10% increased maximum Mana / Gain 3 Mana per Enemy Hit with Attacks"; Genius "8% increased maximum Mana / 5% increased Intelligence"; Wizardry "8% increased maximum Mana / +2% to maximum Lightning Resistance"

### 3-4. 트리 노터블·어센던시 (PoB 3.30 트리 원문)
- Hierophant **Divine Guidance** "30% increased maximum Mana / 10% of Damage is taken from Mana before Life / Transfiguration of Mind"; **Sanctuary of Thought** "Gain 20% of Maximum Mana as Extra Maximum Energy Shield / 1% increased Area of Effect per 50 Unreserved Maximum Mana, up to 100% / Regenerate 1% of Mana per second"
- 메인 트리: Arcane Will "30% increased maximum Mana / Regenerate 5 Mana per second / +10 to Intelligence"; Forethought "30% increased maximum Mana / 10% increased Mana Cost of Skills"; Righteous Decree "22% increased maximum Mana / 12% increased Mana Cost Efficiency"; Prodigal Perfection "20% increased maximum Mana / 2% increased Spell Damage per 100 Maximum Mana, up to 40%"; Mind Drinker "20% … / Recover 2% of Mana on Kill"; Deep Thoughts "20% … / +20 to Intelligence"; Dynamo "18% increased maximum Mana"; Insightfulness "16% increased maximum Mana / 16% increased Mana Cost Efficiency"; Arcane Capacitor "15% increased maximum Mana"; Utmost Intellect "+40 to Intelligence / 8% increased Intelligence"
- Inquisitor: 마나 직접 노드 없음; **Inevitable Judgement** "Critical Strikes ignore Enemy Monster Elemental Resistances" [확인]. Elementalist: Mastermind of Discord "Regenerate 1% of Mana per second if you've inflicted Exposure Recently" 외 최대마나 노드 없음 [확인].

## 4. 메커니즘 답변 (C)

### (1) KBoC 폭발 여러 개가 같은 적(보스)을 맞힐 수 있나? → **예, 가능. 단 조준·벽 의존, 그리고 PoB는 1발만 계산** 
- [확인] KBoC 원문: "Fires a projectile from a Wand that causes a series of area explosions in a secondary radius around its point of impact, each damaging enemies." / "Kinetic Blast creates 3 additional explosions" / "Modifiers to number of Projectiles instead apply to the number of Explosions" (web/poedb_kinetic_blast_of_clustering.md)
- [확인] Kinetic Blast 커뮤니티 위키(poedb 미러): "Note that only one projectile per attack can contact any enemy at a time. While it is possible to cause the explosions to overlap on a single target from multiple projectiles careful targeting is required. Positioning an enemy in front of a wall or obstacle is one of the most reliable ways to make sure the areas overlap" / "more area of effect will increase coverage but not increase the chance of multiple explosions hitting a single target." (web/poedb_kinetic_blast_base_overlap.md — 기본 KB 기준 문서)
- [확인] 3.0.0: "Kinetic Blast can no longer deal explosion damage to the target it hit with its initial projectiles." / 3.4.0: "Explosion placement has been reworked. They are now divided across 4 equal arcs (like pizza slices). … single-target damage in tight spaces is now lower." (같은 파일 — 기본 KB 패치노트; KBoC에도 같은 규칙인지는 KBoC 페이지에 언급 없음 → KBoC 적용 여부 [추론])
- [확인] 플레이어 체감: "Have a high proj count & aim at a wall so you ACTUALLY get overlap." (web/forum_kboc_feedback_3499377.md)
- [확인] 빌드 작성자들의 가정치: 3x (Lokati, Piousqd 1213/1221), 4x (Allie), 10x (Piousqd 1124) — PoB 젬 count로 입력.
- [추론] 보스는 몸집이 커서 "벽 앞" 효과 없이도 2–4발 겹침이 현실적 기대치. Returning Projectiles(돌아올 때 Pierce→각 적마다 폭발 재생성)로 같은 공격이 두 번 터지는 효과도 있음. 우리 계산엔 **3x를 기본, 1x를 최악**으로 두는 게 작성자 관행과 일치.

### (2) Eldritch Battery 하에서 "Lose 3% of Mana when you use an Attack Skill" 은 마나를 깎나(ES가 아니라)? → **마나를 직접 깎는다 [추론, 근거 강함]**
- [확인] EB 키스톤 원문: "Spend Energy Shield before Mana for Skill Mana Costs" / "Energy Shield protects Mana instead of Life" (web/poedb_eldritch_battery_mana_loss.md) — ES가 대신 내는 건 **"Skill Mana Costs"** 와 **피해(protects)** 뿐.
- [확인] 포럼(Bug Reports 3811740): "Mana burn is not damage, it is loss." / "Mana Burn is also not a cost, so Eldritch Battery has no effect here either." / "Damage causes you to lose a resource, but not every loss of a resource is considered damage."
- [확인, 상충] poedb 미러 위키 EB 문단: "Any reductions to mana (e.g. skill costs) will instead reduce energy shield by the same amount." — 예시가 skill cost뿐이라 "loss"까지 포함하는지 불명확.
- [확인] 검색 스니펫(원문 미확보): 위키에 "Apep's Rage will still cause mana loss" 언급.
- 결론 [추론]: MotC의 "Lose 3%"는 비용도 피해도 아닌 "loss" → EB가 막지 않음 → **100% MoM 빌드에서 공격 1회마다 마나 HP풀 3%(볼라틸 4%)가 사라짐**. PoB는 이걸 모델링하지 않음 [확인]. 인게임 확인 권장.

### (3) Invert the Rules 순서 vs 저주/노출/관통 → **(저주·노출 적용된 저항) → 반전 → 관통** 
- [확인] 젬 원문: "Hits from Supported Skills have (35—41)% chance to treat Enemy Monster Elemental Resistance values as inverted" / "Cost & Reservation Multiplier: 140%" (web/poedb_gems_support_trigger.md)
- [확인] U4N(제3자 가이드): "a monster with 50% resistance is treated as having -50% resistance." / "Interaction with Penetration: Inversion is calculated before penetration is applied." (web/invert_the_rules_order_u4n_pob.md)
- [확인] PoB 코드: `calcResistForType`이 적 저항 + 모든 적 저항 감소(저주·노출은 적 modDB BASE)를 합산·상하한 처리 → `invertedResist = m_min(-resist, 100)` → `(invertedResist - pen)` (CalcOffence.lua 498–511, 3613–3640)
- 따라서 [추론, PoB 기준]: 보스 50% − Conductivity/노출 등으로 **0% 미만이 되면 반전이 오히려 손해** (예: −19% → +19%). 저주/노출을 많이 쓰면 Invert는 빼야 하고, Invert를 쓰면 저주·노출은 "0%까지만" 깎고 나머지는 관통으로 가는 게 이득. 확률형(35–41%)이라 기대값으로 계산됨. 또 KBoC 기본 피해는 **물리** → 원소로 바뀌는 부분(GoG extra, MotC 번개, Arcane Cloak 번개)에만 효과 [추론].
- 참고: Inquisitor "Inevitable Judgement: Critical Strikes ignore Enemy Monster Elemental Resistances" 는 반전과 별개 [확인 원문].

### (4) Replica Kaom's Heart에 vestige(Vestigial 암묵) 가능? → **원문으로 확정 불가. "출발 재료(source)"로는 확인, "결과물"로는 근거 없음**
- [확인] 3.29.0: "Enshrouded items can be transformed to another Unique of the same item class, with a Vestigial implicit modifier derived from the Enshrouded item." (web/poedb_vestigial_uniques.md)
- [확인] poedb Vestigial 목록: "Replica Kaom's Heart Body Armours +500 to maximum Mana" → vestigial "**+150 to maximum Mana**" — 즉 RKH를 갈아 넣으면 **다른 바디**가 "+150 to maximum Mana" 암묵을 받음.
- [확인] Variant Rarity: "The higher the Variant Rarity on an Enshrouded item, the more likely the Vestigial item will be a rarer Unique item. Variant Rarity is capped at 3."
- [추론] 결과물 풀에 Replica(헤이스트 전용 드랍)가 포함되는지 언급한 출처 없음. RKH 자체가 결과물이 되어 다른 바디의 vestigial(예: Ivory Tower "50 % of Chaos Damage is taken from Mana before Life", Cloak of Defiance "Regenerate 1 % of Mana per second", Shav "50 % of Chaos Damage taken does not bypass Energy Shield")을 받는 건 **미확인 → 설계에 넣지 말 것**.
- 대안 [확인 원문]: 바디 vestigial 중 마나 관련 = "+150 to maximum Mana"(RKH 출신), "Regenerate 1 % of Mana per second"(Cloak of Defiance 출신); 헬멧 vestigial = MotC "Attack Skills have Added Lightning Damage equal to 3 % of maximum Mana", Mindspiral "Gain 10 % of Maximum Mana as Extra Maximum Energy Shield".

## 5. 우리 빌드(CI 100% MoM Hierophant, KBoC/Power Siphon, 목표 DPS 1억·EHP 10만)에 접목할 것 — 영향 큰 순

1. **DPS 목표 정의부터 고정: "1x CombinedDPS"와 "3x 겹침"을 분리 표기.** 근거: PoB는 폭발 1발만 계산, 작성자들은 3–4x(+Mirage)를 FullDPS에 넣음 [확인 §0,§4-1]. 3x 가정이면 1x 33M이 곧 1억. 현존 KBoC 최고 1x가 20–53M이므로 **1x 1억은 전례 없음** [확인 표] → 목표를 "1x 3,300만+ / 3x 1억"으로 잡는 게 현실적 [추론].
2. **마나 BASE 키우기 = Int→마나 + 플랫.** SebK·Allie 모두 Int 2,210 → 마나 1,105 [확인]. **The Golden Charlatan "+1 to maximum Mana per 2 Intelligence"** 는 Int 2,210에서 +1,105 BASE(= 마나 INC 428% 기준 약 +5.8k) [확인: SebK 분해; 곱은 추론]. 단 **검이라 KBoC("Requires Wands")와 손이 충돌** — 완드+검 듀얼일 때 KBoC 사용 가능/마나 옵션만 취할 수 있는지는 미검증 → PoB/인게임 테스트 필요 [추론].
3. **큰 INC 덩어리: Eyes of the Greatwolf(마나 암묵 2배 → 120%)** 가 Allie 마나의 핵심 [확인]. 아뮬렛 후보: Greatwolf(120% + Allocates 노터블) vs Foulborn Choir(현행 1%/4% 과충전 번저항 — 너프 후 Piousqd 1221 마나 30.8k→13.1k 수준으로 떨어짐 [확인: 재계산 1b]). **Choir 기반 3.27 PoB 수치는 믿지 말 것**, 그리고 **로컬 PoB가 새 Choir 문구를 파싱 못 하므로 sim에선 "25% of Overcapped" 로 치환해 써야 함** [확인].
4. **MotC "Lose 3% of Mana when you use an Attack Skill" 은 EB로 못 막음 [추론 §4-2]** → KBoC 공속 3–5/s × 3% = 초당 마나풀 9–15% 소실. 100% MoM에서 이건 EHP를 상시 깎는다. 대응: (a) MotC 대신 Foulborn Cloak of Defiance("Gain 20% of Maximum Mana as Extra Maximum Energy Shield" + MoM)·Divine Guidance·Watcher's Eye로 MoM 채우기 검토, (b) 유지 시 마나 재생/회수(Mindspiral "Recouped as Mana", Sanctuary of Thought 1%/s, Cloak of Defiance 1%/s)로 상쇄량 계산, (c) `sim/report.py`의 "공격 시 마나 손실/초" 행을 의사결정에 반영 [추론].
5. **Invert the Rules는 저주·노출과 같이 쓰지 말 것** (PoB 순서상 음수 저항이 양수로 뒤집힘) [확인 코드 / 추론 적용]. KBoC는 물리 기반이라 효과는 원소 전환분에 한정. 대신 관통(Lightning Penetration, Scintillating Idea "Damage Penetrates 5% Lightning Resistance")·Inquisitor식 무시는 반전 후에도 순수 이득 [확인 원문/추론].
6. **6링크 표준안 채택**: KBoC + Returning Projectiles + Greater Fork/Awakened Vicious Projectiles + Sacred Wisps(GoG면 +1) + Increased Critical Damage + Damage on Full Life(CI면 상시 Full Life) — 3.28–3.30 상위 KBoC 전부 이 구성, EO는 아무도 안 씀 [확인]. Spellslinger→Tornado는 겹침 유도용으로 유지 [확인/추론].
7. **Indigon + Arcane Might(150%)**: Indigon 스펠 피해(최대 2000%)가 KBoC에 1.5배 [추론 원문 결합]. 대가 "(50—60)% increased Cost of Skills for each 200 total Mana Spent Recently" — EB면 ES로 지불되므로 MoM 마나풀은 보존 [추론: EB 원문 "Spend Energy Shield before Mana for Skill Mana Costs"]. Piousqd·mas0ny1·SebK가 실사용 [확인].
8. **마나→ES 변환으로 EB 비용풀 확보**: Sanctuary of Thought 20%, Mindspiral 10–15%, Foulborn Cloak of Defiance 20%, Watcher's Eye(Clarity) 6–10%, Militant Faith 5% [확인 원문]. 마나 2만이면 합 50% → ES 1만 = Indigon 비용 버퍼 [추론].
9. **주얼 효율**: Unnatural Instinct(마나·Int 소형 노드 몰린 구역), Impossible Escape, Healthy Mind("Life in Radius … to Mana at 200%"), 소형 클러스터 "6% increased maximum Mana"+35% effect ×4–5 (SebK) [확인]. Megalomaniac로 Openness(20%+30)·Scintillating Idea(20%+관통) 조합 가능 [확인 원문/추론].
10. **Vestigial 바디 "+150 to maximum Mana"** (RKH를 재료로) 는 가능하지만 효과 작음; RKH 자체에 vestigial 붙이는 설계는 근거 없음 → 보류 [확인/추론 §4-4].
11. **Whispers of Infinity는 쓰지 말 것**: "(40—60)% reduced maximum Mana" — KBoC 네크로(ES 빌드)용이지 마나 스택·MoM엔 역효과 [확인 원문/추론].

## 6. 접근 한계
- reddit(.json 포함), poe.ninja, pobarchives, mobalytics, poewiki = 403 → 데이터 없음 (web/search_notes_and_blocked_sites.md).
- 3.30 KBoC 마나스택 Hierophant(SelfDestruct, pobarchives dmcNBKm8)는 링크만 확보, PoB 미확보.
- poebuilds.cc 카드에 연결된 pobb는 리그 시작 시점 세트인 경우가 많아(Primo, Kingdom Twelve, Big Ducks 등) DPS가 낮게 나옴 — 표 #20은 참고만.
- Allie PoB는 페이지(마나 9,419, Int 1,857)와 저장 PoB(마나 11,664, Int 2,210)가 다름 — PoB 쪽이 다른 시점/설정 [확인].
