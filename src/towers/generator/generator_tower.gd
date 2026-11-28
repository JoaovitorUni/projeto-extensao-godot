extends Node2D
class_name GeneratorTower

@export var data: GeneratorTowerData

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var cooldown_component: CooldownComponent = $CooldownComponent
@onready var currency_generator: CurrencyGeneratorComponent = $CurrencyGeneratorComponent

func _ready() -> void:
	assert(data != null, 'GeneratorTower: a propriedade "data" não foi informada.')

	currency_generator.setup(data.currency_value)
	cooldown_component.set_cooldown(data.generation_interval)

	cooldown_component.cooldown_finished.connect(_on_cooldown_finished)
	anim_player.animation_finished.connect(_on_animation_finished)

	anim_player.play("idle_anim")
	cooldown_component.start()

func _on_cooldown_finished() -> void:
	anim_player.play("generate_anim")

func _generate_callback() -> void:
	currency_generator.generate_currency()

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "generate_anim":
		anim_player.play("idle_anim")
