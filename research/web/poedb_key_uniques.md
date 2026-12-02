# Key unique items for the CI mana-tank Hierophant (poedb)

- Source URLs (all fetched 2026-12-02 with curl, HTML stripped; text verbatim, line breaks joined):
  - https://poedb.tw/us/Mind_of_the_Council
  - https://poedb.tw/us/The_Aylardex
  - https://poedb.tw/us/Font_of_Thunder
  - https://poedb.tw/us/Grace_of_the_Goddess
  - https://poedb.tw/us/Lightning_Coil
  - https://poedb.tw/us/Kaoms_Heart
  - https://poedb.tw/us/Replica_Kaoms_Heart
- Title: PoEDB unique item pages
- How to read "Foulborn Uniques" on poedb: the block lists the mod that is REMOVED followed by the mod that REPLACES it (confirmed by comparing with the Foulborn items inside the decoded PoBs in ../builds/*.summary.txt).

## Mind of the Council — Harlequin Mask
Quality: +20%  Evasion Rating: (621-799)  Energy Shield: (186-250)  Requires Level 57, 64 Dex, 64 Int
> (230—260)% increased Evasion and Energy Shield
> +(15—20) to maximum Energy Shield
> (20—30)% increased maximum Mana
> 10% chance to Shock
> +20% chance to be Shocked
> 30% of Lightning Damage is taken from Mana before Life
> Attack Skills have Added Lightning Damage equal to 6% of maximum Mana
> Lose 3% of Mana when you use an Attack Skill
Flavour: "You think we do not know. We know all that you think."
Foulborn: removes "(20—30)% increased maximum Mana", adds "30% of Physical Damage is taken from Mana before Life".
Vestigial: "Attack Skills have Added Lightning Damage equal to 6% of maximum Mana" / "... 3% of maximum Mana".

Example rolled Foulborn MotC from Askuller7 PoB (../builds/askuller7_bloo_crit_100mom_keepers.summary.txt): "+1 to Maximum Power Charges" (corrupt implicit) | "30% of Lightning Damage is taken from Mana before Life" | "Attack Skills have Added Lightning Damage equal to 6% of maximum Mana" | "Lose 3% of Mana when you use an Attack Skill" | "30% of Physical Damage is taken from Mana before Life" | Corrupted.
Volatile-Vaal'd version from CaptainLance PoB: "37% of Lightning Damage is taken from Mana before Life" | "Lose 4% of Mana when you use an Attack Skill" | "35% of Physical Damage is taken from Mana before Life".

## The Aylardex — Agate Amulet
Requires Level 32
> +(16—24) to Strength and Intelligence
> +(30—50) to maximum Life
> +(50—70) to maximum Mana
> +1 to Maximum Power Charges
> 10% increased Mana Regeneration Rate per Power Charge
> (80—100)% increased Power Charge Duration
> 1% of Damage is taken from Mana before Life per Power Charge
> 40% reduced Critical Strike Chance per Power Charge
Flavour: "Shackled fires dance about; Might within from force without."
Foulborn: removes "+(30—50) to maximum Life", adds "Eldritch Battery (Spend Energy Shield before Mana for Skill Mana Costs. Energy Shield protects Mana instead of Life. 50% less Energy Shield Recharge Rate)".
Version 2.5.0: added "80-100% increased Power Charge Duration".

## Font of Thunder — Mirrored Spiked Shield
Chance to Block: 26%  Evasion (906-1252)  ES (185-252)  Movement Speed -3%  Requires Level 66, 85 Dex, 85 Int
> +5% chance to Suppress Spell Damage
> (400—500)% increased Evasion and Energy Shield
> (25—40)% increased Mana Regeneration Rate
> +50% chance to be Shocked
> 40% of Cold Damage taken as Lightning Damage
> 40% of Fire Damage taken as Lightning Damage
Flavour: "The lightning fears not the flame." Limit: Heist-specific.

## Grace of the Goddess — Prophecy Wand
Physical Damage (125-140) to (230-259)  Crit 8.7%  APS 1.5  Requires Level 68, 245 Int.  Drop: Uber The Maven.
> (36—40)% increased Spell Damage
> (300—350)% increased Physical Damage
> Gain (10—50)% of Physical Damage as Extra Fire Damage
> Gain (10—50)% of Physical Damage as Extra Cold Damage
> Gain (10—50)% of Physical Damage as Extra Lightning Damage
> +1 to maximum number of Sacred Wisps
> +1 to number of Sacred Wisps Summoned
Version 3.26.0: "now grants 10-50% of Physical Damage as Extra Lightning, Cold and Fire Damage (previously 10-30%)".
(Note: no "+maximum Mana" on GoG; with Spellslinger the wand's damage feeds "Added Spell Damage equal to X% of Damage of Equipped Wand".)

## Lightning Coil — Desert Brigandine
> Adds 1 to (20—30) Lightning Damage to Attacks
> (90—120)% increased Armour and Evasion
> +(60—80) to maximum Life
> -60% to Lightning Resistance
> 50% of Physical Damage from Hits taken as Lightning Damage
Foulborn: removes "+(60—80) to maximum Life", adds "50% of Chaos Damage taken as Lightning Damage".
Vestigial: 50% / 25% Physical from Hits taken as Lightning.

## Kaom's Heart — Glorious Plate
> Has no Sockets
> +1000 to maximum Life
(3.25.0: back to +1000 life, lost fire damage mod.) Irrelevant for CI.

## Replica Kaom's Heart — Glorious Plate
> Has no Sockets
> (30—40)% increased Lightning Damage
> +500 to maximum Mana
Flavour: "Useless for our purposes, but perhaps we can sell Prototype #5 to an archmage to fund other experiments."
