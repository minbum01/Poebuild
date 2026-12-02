# Web search snippets & access log (not a single page)

- Source: WebSearch (mode standard) results, 2026-12-02; plus HTTP status checks from this network
- Title: Search notes and blocked sites
- These are search-engine summaries, NOT fetched page text — treat as leads, not confirmed facts.

## Access results from this network (2026-12-02)
| Site | Result |
|---|---|
| pathofexile.com forum | curl 403; WebFetch OK (summarised) |
| poe.ninja (builds, /poe1/builds) | 403 (curl and WebFetch) — no poe.ninja data collected |
| mobalytics.gg | 403 (WebFetch) |
| pobarchives.com | 403 (curl and WebFetch) |
| poewiki.net | 403 / Anubis bot-protection "Access Denied" |
| pathofexile.fandom.com | 403 |
| poedb.tw | 200 (curl) |
| pobb.in /raw | 200 (curl) |
| patchbot.io | 200 (curl) |
| poebuilds.cc | 200 (curl) |
| odealo.com | WebFetch OK |

## Leads from search snippets (unverified)
- pobarchives "[PoE 3.30] Kinetic Blast Hierophant Manastack Early league Legion farm" by SelfDestruct, ~24.5K EHP, budget; URL https://pobarchives.com/build/dmcNBKm8 (403, not fetched; page header reportedly tagged 3.29 Allflame).
- Other 3.30 Hierophant pobarchives listings: Freezing Pulse (24M DPS, 45.3K EHP), Storm Burst, Hexblast of Contradiction, Ice Spear, Lightning Tendrils.
- mobalytics "live 3 28 kinetic blast of clustering" (Scorpius) — same build as poebuilds_scorpius_kboc_hierophant_328.md; snippet: GoG "pretty mandatory, but if you cannot afford it then get a wand with Crit chance, Crit multi, Atk Speed, Max mana, Spell Dmg"; Vaal Clarity for mana efficiency; Returning Projectiles top-end, Vicious Projectiles cheaper.
- mobalytics "bigducks spark archmage heirophant" (3.27/3.28): "uses Mana to scale defenses through Mind Over Matter and offenses through Archmage Support".
- mobalytics "mana stacker hierophant comprehensive leaguestart guide" (animeprincess, 3.28): Archmage leveling -> Widowhail crit Spark endgame.
- poebuilds.cc: "Kinetic Blast of Clustering Hierophant Day 2 Update | Wand Craft & Runegraft | 3.27" (https://www.poebuilds.cc/poe1/build/soFLY1_dBqo), "KBoC Hierophant FINAL Update | BLOCK Version" (https://www.poebuilds.cc/poe1/build/CnvpRBFsKLA) — Palsteron videos (not fetched).
- poebuilds.cc "The Aylardex 70% MoM Hierophant Build Explained" (https://www.poebuilds.cc/poe1/build/AWwg988ynAE) — fetched-checked: it is CaptainLance9's old 3.9 Creeping Frost/Vortex build (too old to be useful; only confirms 70% MoM via Aylardex era).
- 3781559 snippet: "This unique Helmet grants 30% Lightning and Physical MoM enabling 100% MoM in League (Keepers), as non-legacy sources of MoM amount to 70%."
- 3781559 snippet (Volatile Vaal Orb): Foulborn MotC "before life" mods can be raised to "30~37% of Lightning Damage is taken from Mana before Life", meaning fewer power charges needed.
- pobarchives snippet: "the point of getting 100% mind over matter is the ability to take both chaos inoculation ... and divine flesh for 50% ele to chaos conversion at the same time. Normally this wouldn't be possible because you have 1 life from CI and damage bypasses energy shield from divine flesh." Another: MoM breakdown "40% keystone, 21% body armour, 11% Aylardex, 10% Hierophant, 10% watch's eye, 5% helmet, 3% TWWT"; "biggest weakness is the lack of physical mitigation".
- Forum 3317015 comments: Power Siphon of the Archmage "really bad added damage effectiveness from added lightning damage other than the base gem"; some recommend regular Power Siphon for crit builds.
- 3.30 = "Covens of Umbra" league (Fates/Viscera/Wickerman mechanic; scarabs removed). 3.29 = Allflame (per poebuilds.cc / guide credits).

## Update 2026-12-02 (second pass, mana-stack / KBoC survey)
- reddit (old.reddit.com / www.reddit.com search.json): 403 — no reddit data.
- poewiki.net: still Anubis "Access Denied" via WebFetch; poedb pages mirror the "Community Wiki" text (used instead).
- poebuilds.cc listing filters work via curl: `/poe1?skill=<Skill+Name>&league=covens|allflame|mirage` (exact transfigured names like "Kinetic Blast of Clustering" return 0 cards — use base name "Kinetic Blast"), and `/poe1/<class>/<ascendancy>?league=…`.
- Lead not fetched: pobarchives "[PoE 3.30] Kinetic Blast Hierophant Manastack" (SelfDestruct, ~24.5K EHP) https://pobarchives.com/build/dmcNBKm8 (403); mobalytics/poe-vault guides not fetched.
- Lead (search snippet only): poebuilds.cc "[POE 3.27] Res/Mana stack Kinetic Blast of Clustering Hierophant: Week 1 Overview" https://www.poebuilds.cc/poe1/build/37Oq_ZluqD8 (SebK, 3.27 — not fetched; Piousqd 3.27 compilation already covers the 3.27 res-stack variant).
