# pso12 트리 가지 효율 (2026-12-02)
- 효과 0 노드 13개 = 전부 이동(연결) 노드. 단독 제거 불가 (경로 포함 손실 9~143%).
- 목표 37개만 남기고 최단경로 재연결: 117→116 포인트 (1 절약), 오히려 DPS/EHP 하락 → 경로 자체는 비효율 아님.
- 가지 단위(목표 notable + 딸린 경로) 포인트당 손실 최저: Harrier(5pt, 1.12), Reflexes(12pt, 1.14), Constitution(28pt, 1.45), Sentinel(21pt, 1.54)
- 안 찍은 노드 포인트당 이득 최고: Mystic Bulwark 1.58, 마나 소형 1.55, HM 반경 Life 1.54, Wandslinger 1.51
- 결론: Harrier+Reflexes(17pt) 해제 후 재배분 시도 → branch_swap.log
(점수 단위: log10(DPS)+log10(EHP) 변화 x100 / 포인트)
