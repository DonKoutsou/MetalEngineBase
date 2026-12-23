class_name RadialLayout
extends Control

@export var ship_radius: float = 100.0
@export var separation: float = 8.0
@export var step_size: float = 2.0
@export var angular_step: float = 0.5
@export var max_iterations: int = 500
@export var center_offset: Vector2 = Vector2.ZERO

var original_positions: Dictionary = {}
var update : bool = false

var rad : float
#func _ready() -> void:
	#cam.zoom = Vector2(0.5, 0.5)
	#await get_tree().process_frame

	#capture_original_positions()
	#arrange()
func _physics_process(_delta: float) -> void:
	if (update):
		if (arrange()):
			update = false
		else:
			rad = max(get_child(0).scale.x * 200, rad + step_size * get_child(0).scale.x)

func get_center() -> Vector2:
	return Vector2.ZERO

func capture_original_positions() -> void:
	original_positions.clear()

	for child in get_children():
		if child is Control:
			original_positions[child] = (
				child.position + child.size * 0.5
				- get_center()
			)

func arrange() -> bool:
	#reset_size()
	#rad = ship_radius
	var panels: Array[Control] = []
	var angles: Array[float] = []

	var center := get_center()

	# Collect panels and their preferred angles.
	for child in get_children():
		if not child is Control or not child.visible:
			continue

		if not original_positions.has(child):
			original_positions[child] = (
				child.position + child.size * 0.5
				- center
			)

		var offset: Vector2 = original_positions[child]

		panels.append(child)
		angles.append(
			offset.angle()
			if not offset.is_zero_approx()
			else -PI * 0.5
		)

	var step := deg_to_rad(maxf(angular_step, 0.01))
	var resolved := false

	# Iteratively spread overlapping panels.
	for iteration in range(max_iterations):
		var has_collision := false

		for i in range(panels.size()):
			for j in range(i + 1, panels.size()):

				var rect_a := _get_panel_rect(
					panels[i], angles[i]
				)

				var rect_b := _get_panel_rect(
					panels[j], angles[j]
				)

				if not rect_a.grow(separation * panels[i].scale.x).intersects(rect_b):
					continue

				has_collision = true

				var difference := angle_difference(
					angles[i], angles[j]
				)

				var direction := (
					1.0 if difference >= 0.0 else -1.0
				)

				angles[i] -= step * direction
				angles[j] += step * direction

		if not has_collision:
			resolved = true
			break

	# Apply the final positions.
	for i in range(panels.size()):
		panels[i].position = _get_panel_rect(
			panels[i], angles[i]
		).position

	return resolved

func _get_panel_rect(panel: Control,angle: float) -> Rect2:

	var panel_center = (get_center() + Vector2.from_angle(angle) * max(panel.scale.x * 200, rad))

	return Rect2(panel_center - ((panel.size) * 0.5), panel.size * panel.scale)


func ZoomChanged(change : float) -> void:
	size = Vector2.ZERO
	position = Vector2.ZERO
	rad = max(ship_radius, rad - change)

func _on_child_entered_tree(node: Node) -> void:
	#call_deferred("ResetSize")
	original_positions[node] = (node.position)
	set_deferred("update", true)
	#update = true
	rad = ship_radius

func _on_child_exiting_tree(node: Node) -> void:
	#call_deferred("ResetSize")
	original_positions.erase(node)
	set_deferred("update", true)
	rad = ship_radius
