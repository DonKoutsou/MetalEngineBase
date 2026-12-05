extends DeffenceCardModule
class_name DeBuffSelfModule

@export var StatToDeBuff : Stat
@export var DeBuffDuration : int
@export var DeBuffAmmount : float

func NeedsTargetSelect() -> bool:
	return false

func GetDesc(Tier : int, _targetOverride : String = "") -> String:
	var TextColor : String
	if (StatToDeBuff == Stat.FIREPOWER):
		TextColor = "color=#f35033"
	else : if (StatToDeBuff == Stat.SPEED):
		TextColor = "color=#308a4d"
	else : if (StatToDeBuff == Stat.DEFENCE):
		TextColor = "color=#7bb0b4"
	else : if (StatToDeBuff == Stat.WEIGHT):
		TextColor = "color=#828dff"
	return "Debuff User's \n[{3}] {0}[/color] by [color=#f35033]{1}%[/color] for {2} turns".format([Stat.keys()[StatToDeBuff], roundi(GetDebuffAmmount(Tier) * 100), GetDebuffDuration(Tier), TextColor])

static func CanBeInPassive() -> bool:
	return true

func GetBattleDesc(_User : BattleShipStats, Tier : int, _targetOverride : String = "") -> String:
	var TextColor : String
	if (StatToDeBuff == Stat.FIREPOWER):
		TextColor = "color=#f35033"
	else : if (StatToDeBuff == Stat.SPEED):
		TextColor = "color=#308a4d"
	else : if (StatToDeBuff == Stat.DEFENCE):
		TextColor = "color=#7bb0b4"
	else : if (StatToDeBuff == Stat.WEIGHT):
		TextColor = "color=#828dff"
		
	return "Debuff User's \n[{3}] {0}[/color] by [color=#f35033]{1}%[/color] for {2} turns".format([Stat.keys()[StatToDeBuff], roundi(GetDebuffAmmount(Tier) * 100), GetDebuffDuration(Tier), TextColor])

func GetDebuffDuration(Tier : int) -> int:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return roundi(DeBuffDuration + (TierUpgrade * Tier))
	return roundi(DeBuffDuration * max((TierUpgrade * Tier), 1))
	
func GetDebuffAmmount(Tier : int) -> float:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return snapped(DeBuffAmmount + (TierUpgrade * Tier), 0.1)
	return snapped(DeBuffAmmount *  max(pow(TierUpgrade, Tier), 1), 0.01)

func Handle(Performer : BattleShipStats, Action : CardStats, _Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
	var TargetViz : Array[Node]
	
	var Callables : Array[Callable]
	
	var DebuffAmmount = GetDebuffAmmount(Action.Tier)
	var DebuffDurration = GetDebuffDuration(Action.Tier)

	TargetViz.append(Performer.ShipViz.ShipIcon)

	if (StatToDeBuff == CardModule.Stat.FIREPOWER):
		Callables.append(Performer.DeBuffSpeed.bind(DebuffAmmount, DebuffDurration))
	else : if (StatToDeBuff == CardModule.Stat.SPEED):
		Callables.append(Performer.DeBuffSpeed.bind(DebuffAmmount, DebuffDurration))
	else : if (StatToDeBuff == CardModule.Stat.DEFENCE):
		Callables.append(Performer.DeBuffDefence.bind(DebuffAmmount, DebuffDurration))
			
	var Data = DeffensiveAnimationData.new()
	Data.Mod = self
	Data.Targets = TargetViz
	Data.Callables = Callables
	return Data
