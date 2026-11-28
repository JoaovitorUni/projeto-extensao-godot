extends Node2D
class_name CurrencyGeneratorComponent

@export var currency_scene: PackedScene

@onready var _spawn_area_node: Area2D = $GeneratorSpawnArea
@onready var _collision_shape_node: CollisionShape2D = $GeneratorSpawnArea/CollisionShape2D

var _currency_value: int = 0
var _is_initialized: bool = false

func _ready() -> void:
	assert(currency_scene != null, "CurrencyGeneratorComponent: 'currency_scene' não foi informada.")
	assert(_spawn_area_node != null and _collision_shape_node != null, "CurrencyGeneratorComponent: 'GeneratorSpawnArea' e 'CollisionShape2D' são obrigatórios.")

func setup(currency_value: int) -> void:
	assert(currency_value > 0, "CurrencyGeneratorComponent: 'currency_value' deve ser maior que zero.")
	_currency_value = currency_value
	_is_initialized = true

func generate_currency() -> void:
	assert(_is_initialized, "CurrencyGeneratorComponent: chame setup() antes de generate_currency().")
	GameEvents.currency_generated.emit(_currency_value)
	_spawn_collectable(_currency_value)

func _spawn_collectable(value: int) -> void:
	var currency_instance := currency_scene.instantiate() as Currency
	if owner:
		currency_instance.name = "Currency_%s" % owner.name

	GameLayers.add_child_overlay(currency_instance)

	var local_spawn_pos := _get_random_point_in_spawn_area()
	var target_global_pos := _spawn_area_node.to_global(local_spawn_pos)

	currency_instance.global_position = global_position
	currency_instance.set("fall_speed", 0.0)
	currency_instance.setup(global_position, target_global_pos.y)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(currency_instance, "global_position:x", target_global_pos.x, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var y_tween := create_tween().set_trans(Tween.TRANS_QUAD)
	var peak_y := minf(global_position.y, target_global_pos.y) - 20.0
	y_tween.tween_property(currency_instance, "global_position:y", peak_y, 0.25).set_ease(Tween.EASE_OUT)
	y_tween.tween_property(currency_instance, "global_position:y", target_global_pos.y, 0.25).set_ease(Tween.EASE_IN)

	var area := currency_instance.get_node_or_null("Area2D") as Area2D
	if area:
		area.set("value", value)

func _get_random_point_in_spawn_area() -> Vector2:
	var shape := _collision_shape_node.shape
	var center := _collision_shape_node.position

	if shape is CircleShape2D:
		var circle := shape as CircleShape2D
		var angle := randf() * TAU
		var r := sqrt(randf()) * circle.radius
		return center + Vector2(cos(angle), sin(angle)) * r

	var rect := shape.get_rect()
	var rx := randf_range(center.x + rect.position.x, center.x + rect.end.x)
	var ry := randf_range(center.y + rect.position.y, center.y + rect.end.y)
	return Vector2(rx, ry)
