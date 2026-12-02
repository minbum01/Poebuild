# Invert the Rules Support — U4N guide + Path of Building calc order

- Source URLs: https://www.u4n.com/news/poe-invert-the-rules-support-exceptional-gem-build-328.html (curl) ; local PoB source /home/user/pob/src/Modules/CalcOffence.lua (lines ~498-511, ~3613-3640)
- Fetch date: 2026-12-02
- Title: PoE Invert the Rules Support Exceptional Gem Build 3.28 - U4N (third-party guide, author 'Emma Thomson'; not official)

## U4N verbatim
>  Tag: Exceptional, Support. Level: (1-3). Cost & Reservation Multiplier: 140%.
>  Requires Level (72-76), (114-120) Int.
>  Supports any skill that hits enemies.
>  Hits from Supported Skills have (35-41)% chance to treat Enemy Monster Elemental Resistance values as inverted
>  Additional Effects From Quality: Supported Skills deal (0-10)% increased Elemental Damage
>  This is a Support Gem. It does not grant a bonus to your character, but to skills in sockets connected to it. Place into an item socket connected to a socket containing the Skill Gem you wish to augment. Right click to remove from a socket.
>  Invert the Rules Support Gem
>  Build Guide
>  Resistance Inversion: When a hit inverts enemy resistance, a monster with 50% resistance is treated as having -50% resistance.
>  Strategic Advantage: This makes high-resistance enemies (like those with "Adaptive Resistance" or from map modifiers) actually more vulnerable to your damage, rather than more tanky.
>  Interaction with Penetration: Inversion is calculated before penetration is applied.

## PoB implementation (verbatim code excerpts)
```lua
	local function calcResistForType(damageType, cfg)
		local resist = enemyDB:Override(cfg, damageType.."Resist")
		local maxResist = calcEnemyMaxResist(damageType)
		if not resist then
			if env.modDB:Flag(nil, "Enemy"..damageType.."ResistEqualToYours") then
				resist = env.player.output[damageType.."Resist"]
			elseif env.partyMembers.modDB:Flag(nil, "Enemy"..damageType.."ResistEqualToYours") then
				resist = env.partyMembers.output[damageType.."Resist"]
			else
				resist = enemyDB:Sum("BASE", cfg, damageType.."Resist", isElemental[damageType] and "ElementalResist" or nil) * m_max(calcLib.mod(enemyDB, cfg, damageType.."Resist", isElemental[damageType] and "ElementalResist" or nil), 0)
			end
		end
		return m_max(m_min(resist, maxResist), data.misc.ResistFloor)
	end
...
						-- Include the matching element-specific resistance inversion chance when calculating hit damage.
						local invertChanceEle = m_max(m_min(skillModList:Sum("CHANCE", cfg, "HitsInvertEleResChance", "HitsInvert"..damageType.."ResChance"), 1), 0)
						local invertChanceChaos = m_max(m_min(skillModList:Sum("CHANCE", cfg, "HitsInvertChaosResChance"), 1), 0)
						local invertChance = (isElemental[damageType] and invertChanceEle) or (damageType == "Chaos" and invertChanceChaos) or 0
						-- An inverted negative resistance is still capped by the enemy's maximum resistance
						local invertedResist = invertChance > 0 and m_min(-resist, 100) or -resist
						sourceRes = env.modDB:Flag(nil, "Enemy"..sourceRes.."ResistEqualToYours") and "Your "..sourceRes.." Resistance" or (env.partyMembers.modDB:Flag(nil, "Enemy"..sourceRes.."ResistEqualToYours") and "Party Member "..sourceRes.." Resistance" or sourceRes)
						if skillFlags.projectile then
							takenInc = takenInc + enemyDB:Sum("INC", nil, "ProjectileDamageTaken")
						end
						if skillFlags.projectile and skillFlags.attack then
							takenInc = takenInc + enemyDB:Sum("INC", nil, "ProjectileAttackDamageTaken")
						end
						if skillFlags.trap or skillFlags.mine then
							takenInc = takenInc + enemyDB:Sum("INC", nil, "TrapMineDamageTaken")
						end
						local effMult = (1 + takenInc / 100) * takenMore
						local useResChance = useThisResist(damageType)
						local useRes = useResChance > 0
						local effectiveResist = resist
						if skillModList:Flag(cfg, isElemental[damageType] and "CannotElePenIgnore" or nil) then
							effectiveResist = invertChance > 0 and (resist * (1 - invertChance) + invertedResist * invertChance) or resist
							effMult = effMult * (1 - effectiveResist / 100)
						elseif useRes then
							if invertChance > 0 then
								effectiveResist = ((resist - pen) * (1 - invertChance) + (invertedResist - pen) * invertChance) * useResChance
							else
								effectiveResist = (resist - pen) * useResChance
```

Reading of the code: enemy resist = base + all enemy resist mods (curses, exposure, etc. are BASE mods on the enemy) clamped to [ResistFloor, maxResist]; THEN inverted = min(-resist, 100); THEN penetration is subtracted from both branches; final = weighted by invert chance.
