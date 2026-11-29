extends Node2D
class_name GeneratorTower

@export var data: GeneratorTowerData

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var cooldown_component: CooldownComponent = $CooldownComponent
@onready var currency_generator: CurrencyGeneratorComponent = $CurrencyGeneratorComponent
@onready var health_component: HealthComponent = %HealthComponent
@onready var hurtbox_component: HurtboxComponent = %HurtboxComponent

func _ready() -> void:
	assert(data != null, 'GeneratorTower: a propriedade "data" não foi informada.')

	currency_generator.setup(data.currency_value)
	cooldown_component.set_cooldown(data.generation_interval)
	health_component.initialize(data.max_health)

	hurtbox_component.health_component = health_component
	hurtbox_component.faction = GameLayers.Faction.TOWER

	anim_player.animation_finished.connect(_on_animation_finished)
	cooldown_component.cooldown_finished.connect(_on_cooldown_finished)
	health_component.died.connect(_on_died)

	anim_player.play("idle_anim")
	cooldown_component.start()

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "generate_anim":
		anim_player.play("idle_anim")

func _on_cooldown_finished() -> void:
	anim_player.play("generate_anim")

func _generate_callback() -> void:
	currency_generator.generate_currency()

func _on_died() -> void:
	hurtbox_component.set_deferred("monitorable", false)
	hurtbox_component.set_deferred("monitoring", false)
	GameEvents.tower_died.emit(self)
	queue_free()
