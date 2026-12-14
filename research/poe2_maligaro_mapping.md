# PoE2 말리가로 빌드 — 매핑 속도 기제 정리 (2026-12-14)

출처 파일 (모두 poe2db 1.0, 저장본):
- 트리: research/web/poe2db_runes/maligaro_build/tree/us_passive_tree_nodes.md (줄 번호는 이 파일 기준), kr_passive_tree_nodes.md
- 고유: research/web/poe2db_runes/maligaro_build/items/us_Unique_item.md
- 주얼: research/web/poe2db_runes/maligaro_build/jewels/us_Emerald.md 외
- 보조젬: research/web/poe2db_runes/maligaro_build/supports/

## 문제 진단 [추론]
- 천상의 단도(매핑 스킬)는 독 확률이 없음 → 단도로 죽인 적은 미중독 → 역병의 전령("killing a Poisoned enemy spreads its Poison", us_Herald_of_Plague.md:15)이 작동 안 함.
- 단도의 꿰뚫기는 뽑을 스킬이 없으면 피해 0 (Impale.md:492). 매핑에선 대부분 낭비.

## 채용안
1. 단도에 독 확률: Plaguefinger(L1069) 또는 Snakebite(L1192) 장갑, Icefang Orbit 반지(L3015).
2. 단도 보조: Chain II("Chain +2 times / 50% less Hit damage after Chaining"), Pierce I(+100% surpassing pierce, 20% less), Ricochet I(75% terrain chain), Fork(30% less).
3. 트리: 질풍의 칼날 Blade Flurry(126), 연마한 본능 Honed Instincts(537), 정밀 포화 Precision Salvo(753), 아드레날린 분출 Adrenaline Rush(55), 가속 Acceleration(51), 흐릿함 Blur, 탈출 속도 Escape Velocity, 연 날리기 Kite Runner(599), 교차 타격 Cross Strike(251), 피를 빠는 독소 Leeching Toxins(614), 기교 사격 Trick Shot(1035), 좁은 영역 Close Confines(214).
4. 주얼(에메랄드): of Speed 1-2% 이동속도, of Alacrity 2-4% 공속, of Chaining, Venomous 독 강도.
5. 매핑 중 독사 이빨 금지: 괴사성 독은 퍼지지 않음.

## 정정
- 수리검(Shuriken)은 "도유 전용"이 아니라 메인 트리 특화(skill 37742)이며 도유도 가능 (us_passive_tree_nodes.md:886, us_Liquid_Emotions.md:1952).
- 첫 침(First Sting)은 unlockConstraint(oracle_poison5) → 오라클 전용 해금, 사용 불가 (us_passive_tree_nodes.md:427, us_First_Sting.md:54).

## 미확인
- 트리 경로 비용(셰도우 시작점에서 몇 포인트) 계산 안 함.
- 보조젬 칸 수, 각 보조의 실제 체감.
