extends RefCounted

class_name BattleShipPartStats

var Upgrades : Array[ShipPartUpgrade]
var OriginalPart : ShipPart

func GetPartMaxCondition() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.UpgradeAmmount
	return -1

func GetPartCondition() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.CurrentValue
	return -1

func GetPartConditionNormalised() -> float:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
			return g.CurrentValue / g.UpgradeAmmount
	return -1

##Returns true if part is detroyed
func Damage(amm : float) -> bool:
	for g in Upgrades:
		if (g.UpgradeName == STAT_CONST.STATS.HULL):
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
	
