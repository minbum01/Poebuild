Piousqd 3.27 KBoC PoB variants (made 2026-12-02 for research/manastack_kboc_survey.md)
- *.variant_nofix.xml        : original XML with the author's custom-mod block "#POB fix" (e.g. "561% Increased Maximum Mana", "+105% to Lightning Resistance", "-579 to Maximum Energy Shield") removed.
- *.variant_nofix_choir25.xml: additionally replaces "Mana is increased by 50% of Overcapped Lightning Resistance" (3.27 Foulborn Choir of the Storm wording)
                               with "Mana is increased by 25% of Overcapped Lightning Resistance" to emulate the 3.28.0 change
                               ("Mana is increased by 1% per 4% Overcapped Lightning Resistance"), because local PoB's ModParser cannot parse the new wording.
Calc: python3 sim/pob.py calc <xml> --tree keep --json
  1221 nofix         : Mana 18616, CombinedDPS 30.1M, FullDPS 90.3M, TotalEHP 122908
  1221 nofix_choir25 : Mana 13079, CombinedDPS 20.5M, FullDPS 61.5M, TotalEHP 91896
  1213 nofix         : Mana 16719, CombinedDPS 29.0M, FullDPS 91.5M, TotalEHP 102183
  1213 nofix_choir25 : Mana 12127, CombinedDPS 20.7M, FullDPS 66.3M, TotalEHP 79325
