extends ScrollContainer
class_name ShopBar

const SHOP_SLOT_SCENE = preload("res://src/ui/shop_bar/shop_slot.tscn")

@export var selected_towers: Array[TowerData] = []

@onready var slots_container: VBoxContainer = $SlotsContainer

var _current_currency: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	GameEvents.currency_changed.connect(_on_currency_changed)
	render_shop()

func setup(towers: Array[TowerData], current_currency: int = 0) -> void:
	selected_towers = towers
	_current_currency = current_currency
	if is_node_ready():
		render_shop()

func render_shop() -> void:
	for child in slots_container.get_children():
		child.queue_free()
		
	for tower_data in selected_towers:
		if not tower_data: continue
		
		var slot_instance = SHOP_SLOT_SCENE.instantiate() as ShopSlot
		slots_container.add_child(slot_instance)
		slot_instance.setup(tower_data)
		slot_instance.update_affordability(_current_currency)

func _on_currency_changed(new_currency: int) -> void:
	_current_currency = new_currency
	_update_slots_affordability()

func _update_slots_affordability() -> void:
	for child in slots_container.get_children():
		if child is ShopSlot and not child.is_queued_for_deletion():
			child.update_affordability(_current_currency)
