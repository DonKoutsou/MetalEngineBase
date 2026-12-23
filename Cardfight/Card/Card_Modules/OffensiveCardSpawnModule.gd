extends CardModule
class_name OffensiveCardSpawnModule

@export var CardToSpawn : CardStats

func GetDesc(_Tier : int, _targetOverride : String = "") -> String:
	return "Draw a {0} from the deck".format([CardToSpawn.GetCardName()])

func NeedsTargetSelect() -> bool:
	return false

static func CanBeInPassive() -> bool:
	return true

func Handle(_Performer : BattleShipStats, Action : CardStats, _Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
	return null
