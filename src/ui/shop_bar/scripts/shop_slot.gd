extends TextureButton
class_name ShopSlot

const AFFORDABLE_MODULATE := Color.WHITE

@export var unaffordable_modulate: Color = Color(0.5, 0.5, 0.5, 1.0)

@onready var cost_label: Label = $CostLabel

var tower_data: TowerData

func setup(data: TowerData) -> void:
	tower_data = data
	self.name = "ShopSlot_%s" % tower_data.name

	custom_minimum_size = Vector2(48, 32)

	_update_visuals()

func update_affordability(current_currency: int) -> void:
	if not tower_data:
		return
	var can_afford := current_currency >= tower_data.cost
	modulate = AFFORDABLE_MODULATE if can_afford else unaffordable_modulate

func _ready() -> void:
	self.button_down.connect(_on_button_down)

func _update_visuals() -> void:
	if not tower_data: return
	cost_label.text = str(tower_data.cost)
	if tower_data.slot_texture:
		texture_normal = tower_data.slot_texture

func _on_button_down() -> void:
	GameEvents.tower_purchase_requested.emit(tower_data)
