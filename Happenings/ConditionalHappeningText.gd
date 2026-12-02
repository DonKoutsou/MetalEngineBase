@tool
extends HappeningText

class_name ConditionalHappeningStage

@export var Conditions : Array[HappeningTextCondition]

func ShouldShow(world_root : Node) -> bool:
	for c in Conditions:
		if (!c.Check(world_root)):
			return false
	return true
