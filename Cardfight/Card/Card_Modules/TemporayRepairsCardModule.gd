extends DeffenceCardModule
class_name TemporaryRepairsModule

@export var RepairDuration : int
@export var RepairAmmount : float

static func CanBeInPassive() -> bool:
	return true

func NeedsTargetSelect() -> bool:
	return false

func GetDesc(Tier : int, _targetOverride : String = "") -> String:
	var t = "Temporary repair damaged parts by [color=#ffc315]{0}%[/color] for [color=#ffc315]{1}[/color] turns".format([GetRepairAmmount(Tier) * 100.0, GetRepairDuration(Tier)])
	t.replace(".0", "")
	return t
	
func GetRepairDuration(Tier : int) -> int:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return roundi(RepairDuration + (TierUpgrade * Tier))
	return roundi(RepairDuration * max((TierUpgrade * Tier), 1))
	
func GetRepairAmmount(Tier : int) -> float:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return RepairAmmount +(TierUpgrade * Tier)
	return RepairAmmount * max((TierUpgrade * Tier), 1)

func Handle(Performer : BattleShipStats, Action : CardStats, _Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
	var TargetViz : Array[Node]
	
	var Callables : Array[Callable]
	
	var repairAmm = GetRepairAmmount(Action.Tier)
	var repairDuration = GetRepairDuration(Action.Tier)
	
	TargetViz.append(Performer.ShipViz.ShipIcon)
	Callables.append(Performer.AddTemporaryRepairs.bind(repairAmm, repairDuration))
		

	var Data = DeffensiveAnimationData.new()
	Data.Mod = self
	Data.Targets = TargetViz
	Data.Callables = Callables
	return Data
