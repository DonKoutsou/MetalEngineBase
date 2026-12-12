extends CardModule
class_name BlockCardTypeModule

@export var type : CardStats.CardType
@export var BlockDuration : int = 2

func NeedsTargetSelect() -> bool:
	return true

func GetDesc(Tier : int, _targetOverride : String = "") -> String:
	return "Block target from using [color=#{0}]{1}[/color] cards for {2} turns".format([ColorManager.GetColorForCardType(type).to_html(),CardStats.CardType.keys()[type] ,GetBlockDuration(Tier)])
	
static func CanBeInPassive() -> bool:
	return true

func GetBattleDesc(_User : BattleShipStats, Tier : int, _targetOverride : String = "") -> String:
	return GetDesc(Tier, _targetOverride)
	
func GetBlockDuration(Tier : int) -> int:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return roundi(BlockDuration + (TierUpgrade * Tier))
	return roundi(BlockDuration * max((TierUpgrade * Tier), 1))

func Handle(_Performer : BattleShipStats, Action : CardStats, Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
		
	var TargetViz : Array[Node]
	
	var Callables : Array[Callable]

	var BlockDurration = GetBlockDuration(Action.Tier)
	
	for g in Targets:
		if (g == null):
			continue
		TargetViz.append(g.ShipViz.ShipIcon)
		Callables.append(g.SetBlockedCardType.bind(type, Action, BlockDurration))
			
	var Data = DeffensiveAnimationData.new()
	Data.Mod = self
	Data.Targets = TargetViz
	Data.Callables = Callables
	return Data
