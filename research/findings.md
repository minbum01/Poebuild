# 확인 사항 정리 (PoB 3.30 데이터 기준, 2026-12-02)

표기: [확인]=원문/코드로 확인, [PoB 한계]=PoB가 모델링 못함, [추론]=근거 부족, 검증 필요.

## 아이템 원문 차이 (요청서와 다른 점)
- [확인] Foulborn Mind of the Council: **"(20-30)% increased maximum Mana"가 빠지고** "30% of Physical Damage is taken from Mana before Life"가 들어감.
  출처 `pob/src/Data/ModFoulbornMap.jsonc` → `"MaximumManaUnique___2": "MutatedUniqueHelmetInt11PhysicalDamageRemovedFromManaBeforeLife"`
- [확인] Foulborn The Aylardex: "+(30-50) to maximum Life" 대신 **"Eldritch Battery"** → EB 키스톤 포인트 절약.
  출처 같은 파일 `"IncreasedLifeUnique__15": "MutatedUniqueAmluet24EldritchBattery"`
- [확인] Grace of the Goddess는 "물리를 원소 추가피해로"가 아니라 "Gain (10-50)% of Physical Damage as Extra Fire/Cold/Lightning Damage" (3개 각각). 출처 `Data/Uniques/wand.lua`
- [확인] Bound by Destiny는 2개/4개/6개 조건 옵션이 **각 1개씩**. 원소→카오스("(5-10)% of Elemental Damage taken as Chaos Damage if 4 Hunter Items are Equipped")와
  물리→번개("... if 4 Crusader Items ...")는 둘 다 4개 칸이라 **동시 불가**. 출처 `Data/Uniques/Special/BoundByDestiny.lua`, `Generated.lua:411-490`
- [확인] Divine Flesh 원문: "All Damage taken bypasses Energy Shield / 50% of Elemental Damage taken as Chaos Damage / +5% to maximum Chaos Resistance" (`Data/TimelessJewelData/LegionPassives.lua`)
- [확인] Nightgrip 3.30: "Gain Added Chaos Damage equal to 10% of Ward", "75% of Damage taken bypasses Ward" (`Data/Uniques/gloves.lua`)
- [확인] Ralakesh's Impatience 3.30판: "-1 to Maximum Power Charges" + "Count as having maximum number of Power Charges" (`Data/Uniques/boots.lua` `{version:4}`)
- [확인] Lightning Coil 흔적: "25% of Physical Damage from Hits taken as Lightning Damage" (`Data/ModItemExclusive.lua` DivergentPhysicalDamageTakenAsLightningPercentUniqueBodyStrDex2)

## 마나로 받기(MoM) 공급원 전수 검색 결과 (`sim/lookup.py grep "taken from Mana before Life"`)
MoM 40, Divine Guidance 10, Watcher's Eye Clarity 6-10, Aylardex 충전당 1,
**[정정 2026-12-02] 가중치 0 = 3.30 획득 불가 추정:** 투구 타락 3-5 (`ModCorrupted.lua` weightVal {0,0}), Shaper/Elevated 몸통 5-15 (`ModExplicit.lua:1962,3813` body_armour_shaper weight 0, 삭제된 반사 옵션들과 같이 0), Exarch 몸통 5-14 (weight 0). Focus 조건 11-22 (버튼 필요 → 제외),
Animal Charm "of the Hierophant" 1-3 [추론: 착용 위치 미확인], 트리 8%는 Ascendant 전용(템플러 불가).

## 메커니즘
- [확인/PoB] MoM 합계는 **100%에서 잘림**: `m_min(shared + typed, 100)` (`Modules/CalcDefence.lua:253,2380,2421`). PoB에선 100% 초과 여유분이 수치로 안 보임 → 충전 최소치 등 **최악 시나리오를 따로 계산**해야 함.
- [확인] 생명력 1에서 MoM<100%면 남은 비율이 생명력으로 → 최대 피격 수십. (coil_A: 물리 95% → 최대 피격 62)
- [PoB 한계] 피해 전환(taken as) 합이 100% 초과해도 **정규화 안 함** (`CalcDefence.lua:1878-1897`). 게임은 [추론] 비례 축소. PoB 결과는 보수적(피해를 더 크게 봄).
- [PoB 한계] "Lose 3% of Mana when you use an Attack Skill" → PoB가 **해석 못함**(UNPARSED). 보고서에서 3%×최대마나×공속으로 별도 계산.
  보호막이 아니라 마나에서 빠지는지 = **미확인** (poewiki 차단). 
- [확인/PoB] Invert the Rules: PoB는 저주·노출이 반영된 적 저항을 반전 → 그 다음 관통 적용 (`Modules/CalcOffence.lua:3613-3640`). 게임 원문 확인은 미완.
- [확인/PoB] 흔적(Vestige)은 획득처(Source) 표시 고유에 불가 → **Replica Kaom's Heart(Heist)에 Lightning Coil 흔적 불가** (`Modules/AddImplicitPopup.lua` "the source field should mean that the item comes from a specific mechanic, which usually means it is not in the core drop pool"). 게임 원문 확인 미완.
- [확인] 장갑 "Socketed Gems are Supported by" 옵션은 **Shaper/Elder 장갑만** (공격용: Elder의 Faster Attacks / Faster Projectiles / Additional Accuracy). → 링크 장갑은 Elder+Hunter 이중 영향력.
- [확인] Glorious Vanity 홈: 홈 36634 반경엔 MoM이 있어 MoM이 Divine Flesh로 **덮어써짐 → 금지**. 홈 33631(반경 내 키스톤 Eternal Youth뿐, 경로 8)이 최적.

## 시뮬레이션 결과 요약 → research/results.md

## 추가 확인 (2026-12-02, max3~4 단계)
- [PoB] 노출(Exposure) 장갑: Invert the Rules 링크에서는 손해. PoB 순서 = 저주·노출 적용 저항 → 반전 → 관통 (`Modules/CalcOffence.lua:3613-3640`). 노출로 저항을 낮추면 반전 값이 줄어듦. 실측: Eater "Inflict Lightning Exposure on Hit, applying -16%" 장갑 → DPS -7%, EHP -11%.
- [PoB] Watcher's Eye 3줄(Clarity MoM + Precision 공속 15% + Precision 공격피해 60%) → DPS +7.8%.
- [확인] Hunter 4개 구성(max4): 반지 2 + 장갑 + 몸통 Cloak(H). Ralakesh 는 비영향.
- 클러스터(SebK식) 손해: research/opt/cluster_test.md

## 정정 (2026-12-02): 타락 고정옵션 누적 버그
- optimize_b/combine_b 가 타락을 '추가'로 처리 → pso3~pso9 에 고정옵션 3~4줄·중복(예: 투구 "+1 to Maximum Power Charges" x3) 누적. 게임상 불가(이중 타락 최대 2, 타락은 고정옵션 교체).
- 정리 후 권능 충전 12→8, MoM 72→68%(물리 98%, 누수 2%) → 트리 Overcharge/Instability/Infused 로 충전 10 → 물리 100% 회복 (pso11).
- Aylardex 제거 시: 공통 MoM 60%(40+10+10), 물리/번개 90% → 10% 부족. 대체 공급원 없음(3.30 가중치 0) → Aylardex 필수.

## Grand Spectrum + Ralakesh 흔적 (사용자 아이디어, 2026-12-02)
- [확인] Grand Spectrum (Cobalt) 현재 변형 "+1 to Minimum Power Charges per Grand Spectrum", "Limited to: 3" (`Data/Uniques/jewel.lua`). PoB 계산: 3개 → 최소 +9 (개수만큼 곱해짐).
- [확인] Ralakesh 흔적 "+3 to Minimum Power Charges" (`ModItemExclusive.lua:8608`, DivergentMinimumPowerChargesUnique__1). 흔적은 일반 드롭 고유에만.
- 결과: Rainbowstride(Hunter)+흔적 + GS×2(희귀 마나주얼 자리 + 새 홈) → 최소 15 ≥ 최대 11, Ralakesh(-1) 불필요 → 충전 11, 물리 MoM 101%. DPS 1.85M→1.73M, EHP 123k→136k, 점수 11.360→11.372.
- Grand Spectrum 색 조합 비교(pso13g 기준): Cobalt×2 유지가 최선(점수 11.372). 3.30 현재 판엔 마나/ES 없음(마나는 Pre 3.10). 3번째 GS는 홈 비용으로 EHP 136k→121k. Cobalt+Viridian(2개)은 최소 9 → 충전 최소 시 누수 1%.
- GS 1 Cobalt(최소권능) + 2 Viridian(원소피해 15%/GS) + 반지·장갑 재최적화 → DPS 1.92M EHP 126k 점수 11.383 (pso13h). 최소 충전 10=최대 미만이지만 10에서 물리 100%라 누수 0.
- 최소 격분: GS Viridian 격분판 1개(+3) → 격분 3(최대). 방패/목걸이 '+1 min frenzy' 타락을 막기확률로 교체 → DPS 1.86M EHP 141k 점수 11.418 (pso13i). 최소 인내는 Conviction(+4)으로 이미 최대 4라 무효.

## 정정 (2026-12-02): 젬 레벨 오류
- 최적화 도구의 젬 추가 기본값이 레벨 20 → 각성 젬/특수 젬이 최대치 초과로 계산됨: Awakened Enhance 20(실제 최대 4), Invert the Rules 15(3), Awakened Elemental Focus 20(5), Awakened EDwA 20(5).
- pso13i 정정: DPS 1,863,447 → 969,149 (EHP 140,568 동일). 이전 DPS 보고 전부 과대.
- 수정: gem op 에 naturalMaxLevel 상한, fixgems op 추가. 보조젬 탐색 재실행.

## 감전 / Elemental Focus (2026-12-02)
- [확인] PoB "Is the enemy Shocked?" 체크만으로는 피해 증가 없음. "Effect of Shock" 수치를 넣어야 적용 (`Modules/ConfigOptions.lua:1973-1979`).
- [확인] 감전 효과 공식: 50 × (번개 타격 / 적 상태이상 기준치)^0.4 × 효과배율, 최대 50% (`Modules/CalcOffence.lua:5384-5404`). Pinnacle(적 레벨 84) 기준치 ≈ 6,349,995.
- 우리 빌드(번개 평균타격 ≈ 6.7만): 감전 ≈ 8%, 타격당 감전 확률 52%.
- Elemental Focus "Supported Skills cannot inflict Elemental Ailments" → 감전 0. 실측: EF 969,149 vs Damage on Full Life + 감전 8% 986,621.
- 수정: opt.lua 모든 평가에서 감전 효과 자동 계산(autoShock).

## 금단(Forbidden Flame/Flesh) 시험 (2026-12-02, 기준 _fix0s_k)
- [확인] PoB 적용 조건: 두 주얼 모두 "Requires Class Templar" 필요 (`Classes/Item.lua:681`, `Modules/CalcSetup.lua:1442-1450`). 문구: "Allocates <노드> if you have the matching modifier on Forbidden Flesh/Flame".
- 새 홈 2개: 전 후보 손해(경로비용으로 DPS -18%). Bastion of Hope EHP 168k, Augury of Penitence DPS 1.39M.
- GS(원소피해·격분) 자리 대체: 최소 권능 8 → 충전 최소 시 누수 2% → 탈락. Bastion of Hope 는 EHP 179k(+24%).
- 결론: 주얼 홈이 MoM 유지/마나에 묶여 현재 자리 없음. 최소 권능 +2 를 다른 곳에서 확보하면 재검토.

## Glorious Vanity 시드 검색 + Impossible Escape (2026-12-02, 사용자 아이디어)
- 도구: sim/gv_seed_search.lua — PoB LUT(`data.readLUT`) 조회로 시드 100~8000 전체(7,901개) 반경 노드 변화 점수화, 24초. (PoB "Find Timeless Jewel" 와 같은 방식)
- 상위: seed 483 (Ritual of Memory 마나 +19/22/21%), 4428, 7376, 3954 등. "Ritual of Memory: (17-23)% increased maximum Mana / (15-22)% increased Mana Regeneration Rate"
- Impossible Escape(Eternal Youth) 반경 Small(960): 후보 마나 notable 대부분 1000~2100 거리 → 반경 밖. IE 효과 작음. → Thread of Hope 검토 필요.
- 현재 트리는 seed 1000 에 맞춰짐(예: Thaumaturgical Protection 은 seed 1000 의 정복 노드) → 시드 교체 시 트리 재최적화 필요. gv_seed_full.sh 로 비교 중.
- 트리 전체 GV 검색(gv_global_search.lua): 어느 홈이든 좋은 시드면 Ritual of Memory(~22% 최대마나) 5개 안팎. 하지만 홈 이동/경로 비용으로 손해(gv_move).
- Thread of Hope 기하 검색(toh_search.lua): 고리(띠)가 좁아 목표 7개 중 최대 3개만 덮음. 시드 4428+ToH(26725, Massive) → 점수 11.153 < 기준 11.364. 시드 변경 시 현재 정복 노드(Thaumaturgical Protection 등) 손실이 큼.
- 시드 재최적화 비교: 1000(현재) 11.364 / 483 11.365(DPS 1.45M, EHP 159k, 마나 9,090) / 4428 11.354 / 7376 11.342 → 사실상 동점.

## 정정 (2026-12-02): 도유 누적 버그
- 조합 단계 anoint op 가 기존 도유를 교체하지 않고 추가 → 목걸이에 "{crafted}Allocates ..." 5개 (Fusillade, Aspect of Stone, Elder Power, Arcing Blows, Soul Siphon). PoB 는 도유를 enchantModLines 로 저장 → audit 가 못 잡음.
- mom_fix1 (DPS 1.41M / EHP 164k) 무효. 도유 1개로 정리: Aspect of Stone → DPS 970k / EHP 156k (mom_fix2). pso 시리즈 등 이전 최선 수치 전부 과대.
- 수정: anoint op 가 enchantModLines 의 기존 Allocates 제거 후 1개 추가. audit 에 도유 개수 검사.

## 클러스터 + 금단 (2026-12-02, 기준 mom_fix3 DPS 970,692 / EHP 163,630 / 점수 11.201)
- 대형 클러스터(주얼홈 2) 실제 장착 + 홈에 Forbidden Flame/Flesh. 유형: 번개/완드/방패, notable 선별 후 상위 조합.
- 최선: 방패 대형 클러스터 ["Prodigious Defence","Strike Leader","Riot Queller"] + 금단 Bastion of Hope → DPS 814,028 / EHP 198,744 / 점수 11.209 (점검 통과, 부여 노드 확인: Bastion of Hope, Aspect of Stone 1개).
- DPS 우선이면: 번개 클러스터 [Scintillating Idea, Overshock, Storm Drinker] + Augury of Penitence → DPS 1,052,088 / EHP 131,877.

## 사용자 지정 고정 보조: Greater Fork + Returning Projectiles (2026-12-02)
- 주 링크 2·3번 칸 고정(LOCK_GEMS=2,3). [PoB 한계] PoB 는 추가 타격/폭발 겹침을 계산 못 함 → PoB DPS 는 실제보다 낮음.
- mom_cl1 에 적용 시 PoB DPS: PSotA 403,338 / KBoC 273,303 (EHP 198,744 동일).

## 참고 빌드(Allie 3.28 Hierophant 마나스택) 기법 이식 시험 (2026-12-02, 기준 mom_cl1_pso_fr: PoB DPS 403,338 / EHP 198,744)
- Allie 마나원: 지능 2,210 → 고정마나 +1,105, Eyes of the Greatwolf(목걸이 고정이라 불가), The Light of Meaning, Split Personality, Unnatural Instinct, Impossible Escape(Acrobatics), 대형 클러스터 3 + 금단(Radiant Faith), 희귀 Kinetic Wand(+139 마나).
- 결과(홈 자동=최저비용 배치): Kinetic Wand EHP +11%(점수 10.948 최고), Unnatural Instinct/Split Personality 소폭+, Light of Meaning 손해.
- 주얼은 배치 조건(거리/반경 내 노드)에 크게 좌우 → 주얼별 최적 홈 검색 필요(D2).
- 사용자 결정(2026-12-02): 주력 스킬은 KBoC 만. Power Siphon of the Archmage 제외.

## 목표 변경 후 치명타 경로 시험 (2026-12-02, 기준 _kb0_k: PoB DPS 359,953 / EHP 198,744 / 치명 20.9%)
- 묶음(EO 제거, ICD, Diamond, WE Precision 치명 2줄, 금단 Inevitable Judgement): DPS 397,122 / EHP 90,389 / 치명 38.7%.
- 마나 notable → 치명 notable 교체 시 치명 ≤ ~49%, 마나 감소로 DPS 하락 (일부 node- 실패로 무효, 경향만 참고).
- 결론: Aylardex("40% reduced Critical Strike Chance per Power Charge", MoM 위해 충전 10~11 필수) 로 치명 차단. 고정 장비(MotC/Aylardex/Font) 유지 시 PoB DPS 상한 ~0.4M (×3 겹침 ~1.2M) — 목표 2천만(×3 기준 PoB ~6.7M) 경로 없음. 사용자 결정 대기.
