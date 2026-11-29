extends Control
class_name DefeatModal

@onready var _modal_panel: PanelContainer = %ModalPanel
@onready var _restart_button: Button = %RestartButton


func _ready() -> void:
	assert(_modal_panel != null, "DefeatModal: %ModalPanel não encontrado na cena.")
	assert(_restart_button != null, "DefeatModal: %RestartButton não encontrado na cena.")

	hide()
	GameEvents.level_defeat.connect(_on_level_defeat)
	_restart_button.pressed.connect(_on_restart_pressed)


func _on_level_defeat() -> void:
	if visible:
		return

	show()
	get_tree().paused = true
	_play_open_animation()
	_restart_button.grab_focus()


func _play_open_animation() -> void:
	_modal_panel.pivot_offset = _modal_panel.size * 0.5
	_modal_panel.scale = Vector2(0.85, 0.85)
	modulate.a = 0.0

	var tween := create_tween().bind_node(self).set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_modal_panel, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	var error := get_tree().reload_current_scene()
	if error != OK:
		push_error("DefeatModal: Falha ao reiniciar o level (código %d)." % error)
