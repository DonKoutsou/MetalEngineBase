@tool
extends Control
class_name Inventory_Box

@export var Butto : Button
@export var txt : Label
@export var AmmountLabel : Label
@export var DamagedTexture : TextureRect
@export var ConditionBar : ProgressBar
@export var TemporaryRepairBar : ProgressBar

var box : Inventory_Box_Res
var allowDissable : bool = true

signal ItemSelected(Box : Inventory_Box_Res)

func Initialise(boxRes : Inventory_Box_Res):
	box = boxRes
	box.AmmChanged.connect(UpdateAmm)
	box.ItemChanged.connect(_UpdateItemIcon)
	DamagedTexture.visible = false
	ConditionBar.visible = false
	TemporaryRepairBar.visible = false
	if (box._ContentAmmout > 0):
		_UpdateItemIcon(box._ContainedItem)
		UpdateAmm(box._ContentAmmout)
		if (box._ContainedItem is ShipPart):
			_UpdateItemCondition(box._ContainedItem)

func InitialiseBattleStats(shipPartStats : BattleShipPartStats) -> void:
	_UpdateItemIcon(shipPartStats.OriginalPart)
	_UpdateItemConditionValue(shipPartStats.GetPartConditionNormalised(), shipPartStats.TempRepairs)
	Butto.disabled = true
	Butto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_UpdateAmmountLabel(1)

func _ready() -> void:
	if (Engine.is_editor_hint()):
		return
	UISoundMan.GetInstance().AddSelf(Butto)
	if (!allowDissable):
		Enable()

func _exit_tree() -> void:
	if (Engine.is_editor_hint()):
		return
	UISoundMan.GetInstance().RemoveSelf(Butto)

func UpdateAmm(newAmm : int) -> void:
	
	if (newAmm <= 0):
		#$ItemButton/HBoxContainer.hide()
		if (allowDissable):
			Butto.disabled = true
			Butto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		#$ItemButton/HBoxContainer.show()
		if (allowDissable):
			Butto.mouse_filter = Control.MOUSE_FILTER_PASS
			Butto.disabled = false
		
	_UpdateAmmountLabel(newAmm)

func UpdateAmmNoDissable(newAmm : int) -> void:
	_UpdateAmmountLabel(newAmm)

func _UpdateAmmountLabel(newAmm : int) -> void:
	AmmountLabel.text = var_to_str(newAmm)
	$ItemButton/VBoxContainer/HBoxContainer/PanelContainer.visible = newAmm > 1

func Enable() -> void:
	Butto.disabled = false
	Butto.mouse_filter = Control.MOUSE_FILTER_PASS

func _UpdateItemCondition(it : ShipPart) -> void:
	var condition = it.GetPartConditionNormalised()
	#DamagedTexture.visible = condition != 1
	ConditionBar.visible = !is_equal_approx(condition, 1)
	ConditionBar.value = condition
	if (condition == 0):
		modulate = Color(1,0,0)
	else:
		modulate = Color(1,1,1)

func _UpdateItemConditionValue(value : float, tempRerpair : float) -> void:
	#DamagedTexture.visible = value != 1
	ConditionBar.visible = value != 1
	ConditionBar.value = value
	TemporaryRepairBar.visible = value != 1
	TemporaryRepairBar.value = min(1.0, value + tempRerpair)
	
	if (value + tempRerpair == 0):
		modulate = Color(1.0, 0.29, 0.29, 1.0)
	else:
		modulate = Color(1,1,1)

func _UpdateItemIcon(it : Item) -> void:
	if (it):
		txt.text = it.GetItemName()
		Butto.disabled = false
	else:
		txt.text = ""

func CustomText(t : String) -> void:
	txt.text = t

func _On_Item_Pressed() -> void:
	ItemSelected.emit(box)
