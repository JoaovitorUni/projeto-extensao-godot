extends Node2D
class_name BasicEnemy

@export var data: EnemyData

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var health_component: HealthComponent = %HealthComponent
@onready var movement_component: LinearMovementComponent = %LinearMovementComponent
@onready var attack_component: AttackComponent = %AttackComponent
@onready var hurtbox_component: HurtboxComponent = %HurtboxComponent

func _ready() -> void:
	assert(data != null, "Não foi possível carregar o recurso. Verifique se a propriedade 'data' (EnemyData) foi informada.")

	health_component.initialize(data.max_health)
	health_component.died.connect(_on_died)

	hurtbox_component.health_component = health_component
	hurtbox_component.faction = GameLayers.Faction.ENEMY

	movement_component.target_node = self
	movement_component.speed = data.move_speed
	movement_component.set_direction(LinearMovementComponent.LEFT)

	attack_component.configure(data.attack_power, data.attack_interval)
	attack_component.set_attack_range(data.attack_range)
	attack_component.faction = GameLayers.Faction.ENEMY
	attack_component.target_acquired.connect(_on_target_acquired)
	attack_component.target_lost.connect(_on_target_lost)

	GameEvents.enemy_spawned.emit(self)	
	anim_player.play("walk_anim")

func _on_target_acquired() -> void:
	movement_component.pause()
	anim_player.play("attack_anim")
	print("a")

func _on_target_lost() -> void:
	movement_component.resume()
	anim_player.play("walk_anim")

func _on_died() -> void:
	hurtbox_component.set_deferred("monitorable", false)
	hurtbox_component.set_deferred("monitoring", false)

	GameEvents.enemy_died.emit(self)
	queue_free()
