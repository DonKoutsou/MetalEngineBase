@tool
extends Container

class_name FanCardHandContainer

@export var max_rotation_degrees: float = 45.0  # Maximum rotation in degrees
@export var max_cards: int = 10  # Maximum number of cards in the container
		
var Offset : float = 0

var Blocked = false

func _ready() -> void:
	mouse_entered.connect(Toggle.bind(true))
	mouse_exited.connect(Toggle.bind(false))

func Toggle(t : bool) -> void:
	if (Blocked):
		return
	if (t):
		Offset = 0
	else:
		Offset = 150
	_sort_children()

var Tweens : Array[Tween]

func Merge(t : bool) -> void:
	var tw = create_tween()
	tw.set_parallel(true)
	tw.set_ease(Tween.EASE_OUT)
	tw.set_trans(Tween.TRANS_BACK)
	if (t):
		tw.tween_property(self, "size", Vector2(360, size.y), 0.25)
		tw.tween_property(self, "max_rotation_degrees", 0, 0.25)
		tw.tween_property(self, "position", Vector2(328.0, position.y), 0.25)
	else:
		tw.tween_property(self, "size", Vector2(740.0, size.y), 0.25)
		tw.tween_property(self, "max_rotation_degrees", 15.0, 0.25)
		tw.tween_property(self, "position", Vector2(138.0, position.y), 0.25)

func _sort_children():
	
	# Gather only visible Control children
	var visible_children : Array[Control] = []
	for child in get_children():
		if child is Control and child.visible:
			visible_children.append(child)
	
	for g in Tweens:
		g.kill()
	Tweens.clear()
	
	if (position.y != 492 + Offset):
		var tw = create_tween()
		tw.set_ease(Tween.EASE_OUT)
		tw.set_trans(Tween.TRANS_BACK)
		tw.tween_property(self, "position", Vector2(position.x, 492 + Offset), 0.25)
		Tweens.append(tw)
	
	var child_count: int = visible_children.size()
	if child_count == 0:
		return
	
	var card_width: float = visible_children[0].size.x  # Use rect_size for correct width
	var max_width: float = size.x - 200

	# Determine total required width for all cards
	var total_width: float = card_width * child_count
	
	# Calculate overlap if cards don't fit
	var overlap: float = 0.0
	if total_width > max_width:
		overlap = (total_width - max_width) / (max(1, child_count - 1))

	var step: float = card_width - overlap
	var start_x: float = 100 + (max_width - (card_width * child_count - (overlap * (max(1, child_count - 1))))) / 2.0

	# Calculate effective rotation
	var scale_factor: float = total_width / max_width
	var effective_rotation: float = max_rotation_degrees * (scale_factor - 1) # Increase rotation as the container gets smaller
	effective_rotation = clamp(effective_rotation, 0, max_rotation_degrees)

	# Assign positions and rotations to visible children
	for i in range(child_count):
		var g : Control = visible_children[i]
		
		 # Calculate rotation - handle single card special case
		var rotation_amount: float
		if child_count == 1:
			rotation_amount = 0.0  # No rotation for single card
		else:
			rotation_amount = -effective_rotation + (i / float(child_count - 1)) * (2 * effective_rotation)
		
		var HaldChildVal : float = child_count as float / 2 
		
		var new_pos: Vector2 = Vector2(start_x + i * step, -((HaldChildVal - abs(i + 0.5 - HaldChildVal)) * 20) * (effective_rotation + abs(rotation_amount)) / 20)

		if Engine.is_editor_hint():
			if (g.position != new_pos):
				g.position = new_pos
			if (g.rotation_degrees != rotation_amount):
				g.rotation_degrees = rotation_amount
		else:
			if (g.position != new_pos or g.rotation_degrees != rotation_amount):
				var tween = get_tree().create_tween()
				tween.set_ease(Tween.EASE_OUT)
				tween.set_trans(Tween.TRANS_BACK)
				tween.tween_property(g, "position", new_pos, 0.25)
				tween.set_parallel()
				tween.tween_property(g, "rotation_degrees", rotation_amount, 0.25)
				g.tree_exited.connect(tween.kill)
				tween.finished.connect(Remove.bind(tween))
				Tweens.append(tween)

func Remove(tw : Tween) -> void:
	Tweens.erase(tw)

func _notification(what):
	if what == NOTIFICATION_SORT_CHILDREN:
		_sort_children()
