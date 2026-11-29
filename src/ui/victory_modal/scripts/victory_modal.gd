extends Control
class_name VictoryModal

@onready var _modal_panel: PanelContainer = %ModalPanel


func _ready() -> void:
	assert(_modal_panel != null, "VictoryModal: %ModalPanel não encontrado na cena.")

	hide()
	GameEvents.level_victory.connect(_on_level_victory)


func _on_level_victory() -> void:
	if visible:
		return

	show()
	get_tree().paused = true
	_play_open_animation()


func _play_open_animation() -> void:
	_modal_panel.pivot_offset = _modal_panel.size * 0.5
	_modal_panel.scale = Vector2(0.85, 0.85)
	modulate.a = 0.0

	var tween := create_tween().bind_node(self).set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_modal_panel, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
