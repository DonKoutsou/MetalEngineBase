extends RefCounted

class_name BattleShipPartStats

var Upgrades : Array[ShipPartUpgrade]
var OriginalPart : ShipPart

## Normalised value from 0 to 1
var TempRepairs : float = 0.0
var TempRepairTurns : int = 0

func GetPartCurrentValue(stat : STAT_CONST.STATS) -> float:
	for g in Upgrades:
		if (g.UpgradeName == stat):
			if (!STAT_CONST.IsStatConditionAffected(g.UpgradeName)):
				return g.UpgradeAmmount - g.PenaltyAmmount
			else:
				if (stat == STAT_CONST.STATS.HULL):
					return g.CurrentValue - g.PenaltyAmmount
				else:
					return (g.CurrentValue + (g.UpgradeAmmount * TempRepairs)) - g.PenaltyAmmount
	return 0

func GetPartMaxValue(stat : STAT_CONST.STATS) -> float:
	for g in Upgrades:
		if (g.UpgradeName == stat):
			return g.UpgradeAmmount - g.PenaltyAmmount
	return 0

func ApplyTempRepairs(amm : float, turns : int) -> void:
	var remainingCondition = GetPartConditionNormalised()
	TempRepairs = min(1.0 - remainingCondition, TempRepairs + amm)
	TempRepairTurns = max(TempRepairTurns, turns)

func TurnPassed() -> bool:
	var expired : bool = false
	if (TempRepairTurns == 1):
		TempRepairs = 0.0
		expired = true
	TempRepairTurns = max(0, TempRepairTurns - 1)
	return expired

func GetPartStat(stat : STAT_CONST.STATS) -> ShipPartUpgrade:
	for g in Upgrades:
		if (g.UpgradeName == stat):
			return g
	return null

func GetPartMaxCondition() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.UpgradeAmmount
	return 0

func GetPartCondition() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.CurrentValue
	return 0

func GetPartConditionNormalised() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.CurrentValue / g.UpgradeAmmount
	return 0

##Returns true if part is detroyed
func Damage(amm : float) -> bool:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			#var remainingAmm = max(0, amm - TempRepairs)
			#TempRepairs = max(0, TempRepairs - amm)
			g.CurrentValue = max(0, g.CurrentValue - amm)
			break
	
	var newCondition = GetPartConditionNormalised()
	for g in Upgrades:
		
		g.Condition = newCondition
		g.CurrentValue = min(g.CurrentValue, g.UpgradeAmmount * newCondition)
	
	return newCondition == 0

func GetCopy() -> BattleShipPartStats:
	var newStats : BattleShipPartStats = BattleShipPartStats.new()
	for g in Upgrades:
		newStats.Upgrades.append(g.duplicate())
	newStats.OriginalPart = OriginalPart
	return newStats

func ApplyDamage() -> void:
	OriginalPart.ApplyBattleStats(Upgrades)	
	
