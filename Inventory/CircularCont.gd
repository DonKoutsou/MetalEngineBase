@tool
class_name CircularContainer
extends Container

@export_range(0.0, 2048.0, 1.0, "or_greater")
var radius: float = 100.0:
	set(value):
		radius = maxf(value, 0.0)
		_refresh()

@export_range(0.0, 256.0, 1.0, "or_greater")
var separation: float = 8.0:
	set(value):
		separation = maxf(value, 0.0)
		_refresh()

@export_range(-360.0, 360.0, 1.0)
var start_angle: float = -90.0:
	set(value):
		start_angle = value
		_refresh()

@export var clockwise: bool = true:
	set(value):
		clockwise = value
		_refresh()

signal Changed

func _refresh() -> void:
	update_minimum_size()
	queue_sort()


func _get_controls() -> Array[Control]:
	var controls: Array[Control] = []

	for child in get_children():
		if child is Control and child.visible \
				and not child.is_set_as_top_level():
			controls.append(child)

	return controls


func _get_effective_radius(
		controls: Array[Control]) -> float:

	var count := controls.size()

	if count <= 1:
		return radius

	var max_diagonal := 0.0

	for child in controls:
		var diagonal := child.get_combined_minimum_size().length()
		max_diagonal = maxf(max_diagonal, diagonal)

	var min_distance := max_diagonal + separation
	var min_radius := min_distance / (2.0 * sin(PI / count))

	return maxf(radius, min_radius)


func _get_minimum_size() -> Vector2:
	var controls := _get_controls()

	if controls.is_empty():
		return Vector2.ZERO

	var effective_radius := _get_effective_radius(controls)
	var max_child_size := Vector2.ZERO

	for child in controls:
		max_child_size = max_child_size.max(
			child.get_combined_minimum_size()
		)

	return Vector2.ONE * effective_radius * 2.0 \
		+ max_child_size


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_arrange_children()


func _arrange_children() -> void:
	position = Vector2.ZERO
	var controls := _get_controls()
	var count := controls.size()

	if count == 0:
		return

	var center := Vector2.ZERO
	var effective_radius := _get_effective_radius(controls)
	var angle_step := TAU / count
	var direction := 1.0 if clockwise else -1.0

	for i in range(count):
		var child := controls[i]

		var angle := deg_to_rad(start_angle) \
			+ i * angle_step * direction

		var child_size := child.get_combined_minimum_size()

		var child_center := center \
			+ Vector2.from_angle(angle) * effective_radius

		fit_child_in_rect(
			child,
			Rect2(
				child_center - child_size * 0.5,
				child_size
			)
		)
	Changed.emit()
