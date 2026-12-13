# Web notes 2026-12-12 (similar builds)
- mobalytics "[1.0] Impale Daggers Infiltrator" https://mobalytics.gg/poe-2/builds/waggle-impale-daggers-infiltrator — HTTP 403, not readable (title only from search).
- mobalytics "Screamheart's Shadow/Daggers League Starter for 1.0" — HTTP 403.
- IGGM "Path of Exile 2 1.0 New Shadow Build Combines Poison and Impale" (Dec 05, 2026) https://www.iggm.com/news/poe-2-1-0-poison-impale-shadow-build-skills-combos
  partial read via fetch agent: Ethereal Knives applies Impale (stealth -> cone); Shrapnel/Cluster Trap; Whispers of the Damned + Echoing Cry; Herald of Plague;
  caveats: "excels more at clearing groups of enemies than it does in single-target boss encounters"; stealth timing "requires precise timing". No Maligaro content.
- Web search summary: Maligaro's Extraction "likely the burst button for bosses and rares"; apply Impales with Ethereal Knives/Cluster Trap, extract with Blade Vortex or Maligaro's Extraction (pre-launch guides).

## Poison stack limit (2026-12-12)
- poe2wiki.net/wiki/Poison: HTTP 403 (not saved). Web search summary: "Poison can stack and has a default stack limit of 1; this can be increased through various stats or modifiers"; Mobalytics poison guide lists Escalating Poison, Stacking Toxins, Building Toxins. poe2wiki Poisonous: "only the highest damage instance(s) of poisons up to your stack limit will deal damage".
  URLs: https://www.poe2wiki.net/wiki/Poisons , https://www.poe2wiki.net/wiki/Poisonous , https://mobalytics.gg/poe-2/guides/poison
- poe2db cross-check (saved): us_Poison.md:292 Stacking Toxins "Targets can be affected by +1 of your Poisons at the same time"; :327 Overwhelming Toxicity "Double the number of your Poisons ..."; us_Escalating_Poison.md:13.

## Ascendancy point timing (2026-12-12, web search summary; mostly Early Access-era sources, 1.0 not confirmed)
- First Trial (Trial of the Sekhemas, Act 2; or Trial of Chaos, Act 3) -> 2 points. Second trial -> 2 more (sources conflict). Up to 8 via higher-level trials (keys).
  https://maxroll.gg/poe2/getting-started/trials-of-ascendancy , https://mobalytics.gg/poe-2/guides/how-to-ascend , https://www.pcgamer.com/games/rpg/path-of-exile-2-ascendancy-trial-of-the-sekhemas

## Maligaro's Extraction poison report (2026-12-12)
- User in-game report: "말리가로 추출 하면 독이 안쌓여" (poison does not stack after Maligaro's Extraction).
- Data (poe2db, saved): "Blades Extracted from Poisoned targets Poison on Hit, with 500% more Magnitude" (infiltrator_skills/us_Maligaros_Extraction.md:42-43). No other poison stat on the skill.
- Web search: no bug reports found; poe2k gem page repeats the same text. https://poe2k.com/db/gems/skills/maligaros-extraction

## Spectral blades (2026-12-12)
- Web search: no source explicitly defines "Spectral blades" for Maligaro's Extraction. poecaddy Blade Vortex page mentions spectral blades gain chaos. https://poecaddy.com/gems/blade-vortex ; Ethereal Knives stealth applies Spectral Impales (egamersworld Shadow overview) https://egamersworld.com/blog/path-of-exile-2-shadow-class-overview-everything-r-IXHaY7NFq4
- Local data: Blade Vortex (us_Blade_Vortex.md:59-63,79-87) has the same "Enhanced Blades" block as Maligaro blades, hidden stats: "blade vortex spectral blades gain damage % as chaos [50]", "blade vortex poisoned blades have poison effect +% final [500]", "blade vortex damage +% final per additional impale extracted [100]".

## 2026-12-13 — 추출된 꿰뚫기 피해가 그 명중의 독/출혈 강도에 들어가는가
- 로컬 원문: Impale.md:492 "the Impale's stored damage is added to the Pre-mitigation damage of the Hit as unscalable Physical damage" + us_Poison.md:10 "20% of the Pre-mitigation Physical and Chaos damage of the Hit". 직접 "독 강도에 포함" 문장은 없음.
- note.com/corin0724/n/nbcf20eb3d81e (PoE2日記238, 2026-11-27, Alice07): "串刺しを取り出したときにさらに状態異常(例えば出血)を付与すると強い" — 추출 시 상태이상을 걸면 강하다(포함된다는 전제). 인게임 테스트 언급 없음(이론). 계산 결과는 이미지라 읽지 못함.
- mobalytics impale 가이드: 403. poe2wiki: 403(이전). reddit 테스트 글: 검색으로 찾지 못함.
- 결론: [미확인]. 인게임 테스트 필요.
