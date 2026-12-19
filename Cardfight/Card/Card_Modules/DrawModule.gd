extends CardModule
class_name DrawCardModule

@export var DrawAmmount : int
@export var DiscardAmmount : int

func GetDesc(Tier : int, _targetOverride : String = "") -> String:

	if (DiscardAmmount > 0):
		return "Draw [color=#ffc315]{0}[/color], Discard [color=#ffc315]{1}[/color]".format([GetDrawAmmount(Tier), DiscardAmmount])
	return "Draw [color=#ffc315]{0}[/color]".format([GetDrawAmmount(Tier)])

func GetDrawAmmount(Tier : int) -> int:
	if (TierUpgradeMethod == DamageInfo.CalcuationMethod.ADD):
		return roundi(DrawAmmount + roundi((TierUpgrade * Tier)))
	return roundi(DrawAmmount * roundi(max((TierUpgrade * Tier), 1)))

static func CanBeInPassive() -> bool:
	return false

func NeedsTargetSelect() -> bool:
	return false

func Handle(Performer : BattleShipStats, Action : CardStats, _Targets : Array[BattleShipStats] = []) -> AnimationData:
	if (Action.Burned):
		return DeffensiveAnimationData.new()
	var drawAmm = GetDrawAmmount(Action.Tier)
	Performer.deck.DrawMulti(drawAmm, DiscardAmmount)
	return null
