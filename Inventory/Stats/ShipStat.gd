@tool
extends Resource
class_name ShipStat

@export var StatName : STAT_CONST.STATS
#@export var StatName : String
@export var StatBase : float
var StatShipPartBuff : Array[ShipPartUpgrade]
var StatShipPartPenalty : float
var CurrentValue : float

#------------------------------------------
func GetStatName() -> STAT_CONST.STATS:
	return StatName

#------------------------------------------
func GetBaseValue()-> float:
	return StatBase

#------------------------------------------
func GetShipPartBuff()-> float:
	return STAT_CONST.GetStatItemBuff(StatName, StatShipPartBuff)
	
#------------------------------------------
func GetShipPartPenalty() -> float:
	var penalty : float = 0
	for g in StatShipPartBuff:
		var partPenalty = g.PenaltyAmmount
		if (STAT_CONST.IsStatConditionAffected(g.UpgradeName)):
			partPenalty *= g.Condition
		penalty += partPenalty
	return penalty

#------------------------------------------
func GetShipPartDamage() -> float:
	var damage : float = 0
	
	for g in StatShipPartBuff:
		var partDamage = 0
		if (STAT_CONST.IsStatConditionAffected(g.UpgradeName)):
			partDamage = g.UpgradeAmmount - (g.UpgradeAmmount * g.Condition)
		damage += partDamage
	
	return damage

#------------------------------------------
func AddShipPartBuff(buff : ShipPartUpgrade) -> void:
	StatShipPartBuff.append(buff)

#------------------------------------------
func RemoveShipPartBuff(buff : ShipPartUpgrade) -> void:
	StatShipPartBuff.erase(buff)

#func AddShipPartPenalty(Amm : float) -> void:
	#StatShipPartPenalty += Amm

#------------------------------------------
func GetFinalValue()-> float:
	if (!STAT_CONST.ShouldStatStack(StatName)):
		return max(StatBase, STAT_CONST.GetStatItemBuff(StatName, StatShipPartBuff)) - GetShipPartPenalty()
	return StatBase + STAT_CONST.GetStatItemBuff(StatName, StatShipPartBuff) - GetShipPartPenalty()

#------------------------------------------
func GetCurrentValue(includeParts : bool)-> float:
	var current = CurrentValue
	if (includeParts):
		for g in StatShipPartBuff:
			if (!STAT_CONST.ShouldStatStack(StatName)):
				current = max(current, g.CurrentValue)
			else:
				current += g.CurrentValue
	return current

func GetPartCurrentValue() -> float:
	var current = 0
	for g in StatShipPartBuff:
		if (!STAT_CONST.ShouldStatStack(StatName)):
			current = max(current, g.CurrentValue)
		else:
			current += g.CurrentValue
	return current

#------------------------------------------
func RefilCurrentValue(RefAmmount : float, includeParts : bool) -> void:
	var maxValue = StatBase
	if (!includeParts):
		maxValue = GetFinalValue()
		
	var remainingRefill : float = RefAmmount
	var addToBase = min(maxValue - CurrentValue, remainingRefill)
	CurrentValue += addToBase
	remainingRefill -= addToBase
	if (remainingRefill == 0 or !includeParts):
		return
	for g in StatShipPartBuff:
		var ammToAdd = min(g.UpgradeAmmount - g.CurrentValue, remainingRefill)
		g.CurrentValue += ammToAdd
		remainingRefill -= ammToAdd

func SetStatCurrentValue(newValue : float, includeParts : bool) -> void:
	CurrentValue = min(newValue, StatBase)
	var remainingRefill : float = newValue - CurrentValue
	
	if (remainingRefill == 0 or !includeParts):
		return
	for g in StatShipPartBuff:
		var ammToAdd = min(g.UpgradeAmmount - g.CurrentValue, remainingRefill)
		g.CurrentValue += ammToAdd
		remainingRefill -= ammToAdd

#------------------------------------------
func ConsumeResource(Consumtion : float, includeParts : bool) -> void:
	var remainingToConsume : float = Consumtion
	
	var baseToConsume = min(CurrentValue, remainingToConsume)
	CurrentValue -= baseToConsume
	remainingToConsume -= baseToConsume
	
	if (remainingToConsume == 0 or !includeParts):
		return
	
	for g in StatShipPartBuff:
		var ammToConsume = min(g.CurrentValue, remainingToConsume)
		g.CurrentValue -= ammToConsume
		remainingToConsume -= ammToConsume
	
#------------------------------------------
func ForceMaxValue(includeParts : bool) -> void:
	if (includeParts):
		CurrentValue = GetBaseValue()
		
		for g in StatShipPartBuff:
			g.CurrentValue = g.UpgradeAmmount
	else:
		CurrentValue = GetFinalValue()
	
