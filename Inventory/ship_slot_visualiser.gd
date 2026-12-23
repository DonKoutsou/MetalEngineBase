extends SubViewportContainer

class_name ShipSlotVisualiser

@export var cam : Camera2D
@export var shipTex : TextureRect
@export var BoxScene : PackedScene
@export var boxParent : Control

var WeaponSlotLocations : PackedVector2Array
var FuelTankLocations : PackedVector2Array
var EngineLocations : PackedVector2Array
var SensorLocations : PackedVector2Array
var FortificationLocations : PackedVector2Array

var boxes : Array[Inventory_Box]
var lines : Dictionary[Line2D, Vector2]

func _exit_tree() -> void:
	boxes.clear()

func _ready() -> void:
	mouse_entered.connect(_on_ship_slot_visualiser_mouse_entered)
	mouse_exited.connect(_on_ship_slot_visualiser_mouse_exited)
	boxParent.size = Vector2.ZERO
	boxParent.position = Vector2.ZERO
	cam.zoom = Vector2(0.1, 0.1)
	
func _process(_delta: float) -> void:
	#boxParent.position = (-shipTex.size / 2.0) * Vector2(5,5)
	#boxParent.size = shipTex.size * Vector2(5,5)
	for g in lines:
		#g.width = 1.0 / cam.zoom.x
		g.set_point_position(1 ,g.to_local(lines[g]))

func ZoomUpdated() -> void:
	for g in lines:
		g.width = 1 /  get_global_transform_with_canvas().get_scale().x
		#g.set_point_position(1 ,g.to_local(lines[g]))
	for g in boxes:
		g.pivot_offset_ratio = Vector2(0.5,0.5)
		g.scale = Vector2(0.7,0.7) / cam.zoom.x
	boxParent.update = true
	

var mouseIn : bool = false

func _on_ship_slot_visualiser_mouse_entered() -> void:
	mouseIn = true


func _on_ship_slot_visualiser_mouse_exited() -> void:
	mouseIn = false

func SetBoxesSelectable() -> void:
	for g in boxes:
		g.Enable()

func SetData(cpt : Captain) -> void:
	var data : HullData = load(cpt.hullData)
	var t : Texture2D = load(data.hullTexture)
	
	var mat : ShaderMaterial = shipTex.material
	mat.set_shader_parameter("palette_texture", load(data.hull_Pallete))
	mat.set_shader_parameter("palette_index", cpt.col)
	
	shipTex.texture = t
	shipTex.size = t.get_size()
	shipTex.position = (-t.get_size() / 2.0) * Vector2(5,5)
	boxParent.ship_radius = t.get_size().length() * 2
	#boxParent.position = (-shipTex.size / 2.0) * Vector2(5,5)
	
	for g in boxes:
		g.queue_free()
	boxes.clear()
	lines.clear()
	
	WeaponSlotLocations = data.WeaponSlotLocations.duplicate()
	FuelTankLocations = data.FuelTankLocations.duplicate()
	EngineLocations = data.EngineLocations.duplicate()
	SensorLocations = data.SensorLocations.duplicate()
	FortificationLocations = data.FortificationLocations.duplicate()

func ConfigureSlotsFromBattleStats(stats : BattleShipStats) -> void:
	var data : HullData = load(stats.hullData)
	var t : Texture2D = load(data.hullTexture)
	
	var mat : ShaderMaterial = shipTex.material
	mat.set_shader_parameter("palette_texture", load(data.hull_Pallete))
	mat.set_shader_parameter("palette_index", stats.col)
	
	shipTex.texture = t
	shipTex.size = t.get_size()
	shipTex.position = (-t.get_size() / 2.0) * Vector2(5,5)
	boxParent.ship_radius = t.get_size().length() * 2
	#boxParent.position = (-shipTex.size / 2.0) * Vector2(5,5)
	
	for g in boxes:
		g.queue_free()
	boxes.clear()
	lines.clear()
	
	WeaponSlotLocations = data.WeaponSlotLocations.duplicate()
	FuelTankLocations = data.FuelTankLocations.duplicate()
	EngineLocations = data.EngineLocations.duplicate()
	SensorLocations = data.SensorLocations.duplicate()
	FortificationLocations = data.FortificationLocations.duplicate()
	
	for g in stats.shipParts:
		var box = AddSlot(g.OriginalPart.PartType, false)
		box.InitialiseBattleStats(g)

func AddSlot(slotType : ShipPart.ShipPartType, keepBoxActive : bool) -> Inventory_Box:
	var slotLoc : Vector2
	var t : String = ""
	if (slotType == ShipPart.ShipPartType.ENGINE):
		if (EngineLocations.size() > 0):
			slotLoc = EngineLocations[0]
			EngineLocations.remove_at(0)
		t = "ENGINE SLOT"
	if (slotType == ShipPart.ShipPartType.WEAPON):
		if (WeaponSlotLocations.size() > 0):
			slotLoc = WeaponSlotLocations[0]
			WeaponSlotLocations.remove_at(0)
		t = "WEAPON SLOT"
	if (slotType == ShipPart.ShipPartType.FUEL_TANK):
		if (FuelTankLocations.size() > 0):
			slotLoc = FuelTankLocations[0]
			FuelTankLocations.remove_at(0)
		t = "FUEL TANK SLOT"
	if (slotType == ShipPart.ShipPartType.SENSOR):
		if (SensorLocations.size() > 0):
			slotLoc = SensorLocations[0]
			SensorLocations.remove_at(0)
		t = "SENSOR SLOT"
	if (slotType == ShipPart.ShipPartType.SHIELD):
		if (FortificationLocations.size() > 0):
			slotLoc = FortificationLocations[0]
			FortificationLocations.remove_at(0)
		t = "SHIELD SLOT"
		
	var box : Inventory_Box = BoxScene.instantiate()
	
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.CustomText(t)
	#box.z_index = 1
	if (keepBoxActive):
		box.allowDissable = false
	var pos = (shipTex.position + (slotLoc * shipTex.scale))
	box.position = pos
	box.size = Vector2(200, 80)
	box.pivot_offset_ratio = Vector2(0.5,0.5)
	box.scale = Vector2(0.7,0.7) / cam.zoom.x
	#box.position -= Vector2(200, 80) / 2.0
	boxParent.add_child(box)
	boxes.append(box)
	
	var l : Line2D = Line2D.new()
	l.default_color = ColorManager.GetCurrentColor()
	box.add_child(l)
	l.position += Vector2(200, 80) / 2.0
	l.show_behind_parent = true
	l.width = 2.0
	l.add_point(Vector2.ZERO)
	l.add_point(l.to_local(pos))
	lines[l] = pos
	#box.draw.connect(UpdateLinePos.bind(l, pos))
	#l.z_index = -1
	return box

func UpdateLinePos(l : Line2D, pos : Vector2) -> void:
	l.set_point_position(1, l.to_local(pos))

func _input(event: InputEvent) -> void:
	if (!mouseIn):
		return
		
	if (event.is_action_pressed("ZoomIn")):
		var newZoom = clamp(cam.zoom * Vector2(1 + 0.25, 1 + 0.25), Vector2(0.1, 0.1), Vector2(0.5,0.5))
		if (newZoom != cam.zoom):
			cam.zoom = newZoom
			boxParent.ZoomChanged(500)
			ZoomUpdated()
		
	if (event.is_action_pressed("ZoomOut")):
		var newZoom = clamp(cam.zoom * Vector2(1 - 0.25, 1 - 0.25), Vector2(0.1, 0.1), Vector2(0.5,0.5))
		if (newZoom != cam.zoom):
			cam.zoom = newZoom
			#boxParent.ZoomChanged(-500)
			ZoomUpdated()
		
	if (event is InputEventMouseMotion):
		if (Input.is_action_pressed("Click")):
			#var extent = get_viewport_rect().size / 2 / cam.zoom.x
			
			var mi : Vector2 = Vector2(-250, -250).min((-shipTex.size * shipTex.scale) + get_viewport_rect().size / 2)
			var ma : Vector2 = Vector2(250, 250).max((shipTex.size * shipTex.scale) - get_viewport_rect().size / 2)

			var rel = event.relative / cam.zoom
			var newpos = Vector2(clamp(cam.position.x - rel.x, mi.x, ma.x) ,clamp(cam.position.y - rel.y, mi.y, ma.y) )
			
			if (newpos == cam.position):
				return
			cam.position = newpos
