extends Control

@export_file("*.tscn") var next_scene_path: String = "res://src/levels/street/main.tscn"
@export var float_amplitude: float = 4.0
@export var float_duration: float = 0.8

@onready var _start_label: Label = %StartLabel

var _is_transitioning: bool = false


func _ready() -> void:
	assert(_start_label != null, "Main: %StartLabel não encontrado na cena.")
	assert(ResourceLoader.exists(next_scene_path), "Main: Cena de destino inválida: %s" % next_scene_path)
	_start_label_float_animation()


func _input(event: InputEvent) -> void:
	if _is_transitioning:
		return

	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_start_game()


func _start_label_float_animation() -> void:
	var tween := create_tween().bind_node(self).set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_start_label, "position:y", -float_amplitude, float_duration).as_relative()
	tween.tween_property(_start_label, "position:y", float_amplitude, float_duration).as_relative()


func _start_game() -> void:
	_is_transitioning = true
	var error := get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		_is_transitioning = false
		push_error("Main: Falha ao carregar a cena '%s' (código %d)." % [next_scene_path, error])
