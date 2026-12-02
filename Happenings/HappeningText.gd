@tool
extends Resource

class_name HappeningText

@export var Text : String :
	set(value):
		Text = value
		emit_changed()
		
@export_file("*.png") var Pic : String:
	set(value):
		Pic = value
		emit_changed()

@export var Conditions : Array[HappeningTextCondition]

func ShouldShow(world_root : Node) -> bool:
	for c in Conditions:
		if (!c.Check(world_root)):
			return false
	return true
