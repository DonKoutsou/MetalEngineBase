extends HappeningTextCondition

class_name HappeningTextCharacterCondition

@export var NeededCharacter : Captain

##TODO Find better solution other than comparing portraits
func Check(world_root : Node) -> bool:
	for g : MapShip in world_root.get_tree().get_nodes_in_group("PlayerShips"):
		if (NeededCharacter.CaptainPortrait == g.Cpt.CaptainPortrait):
			return true
	return false
