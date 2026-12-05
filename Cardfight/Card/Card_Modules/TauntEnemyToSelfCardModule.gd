extends OffensiveCardModule
class_name TauntEnemyToSelfModule

@export var TauntDuration : int = 2

func NeedsTargetSelect() -> bool:
	return true

func GetDesc(Tier : int, _targetOverride : String = "") -> String:
	return "Taunt target to self for {0} turns".format([GetTauntDuration(Tier)])
	
static func CanBeInPassive() -> bool:
	return true

func GetBattleDesc(_User : BattleShipStats, Tier : int, _targetOverride : String = "") -> String:
	return GetDesc(Tier, _targetOverride)
	
func GetTauntDuration(Tier : int) -> int:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return roundi(TauntDuration + (TierUpgrade * Tier))
	return roundi(TauntDuration * max((TierUpgrade * Tier), 1))

func Handle(_Performer : BattleShipStats, Action : CardStats, Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
		
	var TargetViz : Array[Node]
	
	var Callables : Array[Callable]

	var TauntDurration = GetTauntDuration(Action.Tier)
	
	for g in Targets:
		if (g == null):
			continue
		TargetViz.append(g.ShipViz.ShipIcon)
		Callables.append(g.SetMandatoryTarget.bind(_Performer, TauntDurration))
			
	var Data = DeffensiveAnimationData.new()
	Data.Mod = self
	Data.Targets = TargetViz
	Data.Callables = Callables
	return Data
