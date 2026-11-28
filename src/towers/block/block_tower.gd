extends Node2D
class_name BlockTower

@export var data: TowerData

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var health_component: HealthComponent = %HealthComponent
@onready var hurtbox_component: HurtboxComponent = %HurtboxComponent

func _ready() -> void:
	assert(data != null, 'Não foi possível carregar o recurso. Verifique se a propriedade "Data" foi informada.')

	health_component.initialize(data.max_health)
	health_component.died.connect(_on_died)

	hurtbox_component.health_component = health_component
	hurtbox_component.faction = GameLayers.Faction.TOWER

	anim_player.play("idle_anim")

func _on_died() -> void:
	hurtbox_component.set_deferred("monitorable", false)
	hurtbox_component.set_deferred("monitoring", false)
	GameEvents.tower_died.emit(self)
	queue_free()
