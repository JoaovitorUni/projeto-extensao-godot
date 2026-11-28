extends Node2D
class_name ShooterTower

@export var data: ShooterTowerData

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var attack_cooldown_component: CooldownComponent = %AttackCooldownComponent
@onready var health_component: HealthComponent = %HealthComponent
@onready var hurtbox_component: HurtboxComponent = %HurtboxComponent
@onready var lane_detector_component: LaneDetectorComponent = %LaneDetectorComponent
@onready var projectile_launcher_component: ProjectileLauncherComponent = %ProjectileLauncherComponent

var current_health: float

func _ready() -> void:
	assert(data != null, 'Não foi possível carregar o recurso. Verifique se a propriedade "Data" foi informada.')

	attack_cooldown_component.set_cooldown(data.shoot_cooldown)

	health_component.initialize(data.max_health)
	health_component.died.connect(_on_died)

	hurtbox_component.health_component = health_component
	hurtbox_component.faction = GameLayers.Faction.TOWER

	projectile_launcher_component.projectile_scene = data.projectile_scene

	lane_detector_component.target_detected.connect(func(): attack_cooldown_component.start(true))
	lane_detector_component.target_lost.connect(_on_target_lost)

	attack_cooldown_component.cooldown_finished.connect(_on_attack_ready)

	anim_player.play("idle_anim")

func _on_attack_ready() -> void:
	if not health_component.is_dead:
		anim_player.play("fire_anim")
		anim_player.queue("idle_anim")

func _on_target_lost() -> void:
	attack_cooldown_component.stop()
	if not health_component.is_dead:
		anim_player.play("idle_anim")

func _attack_callback() -> void:
	if not health_component.is_dead:
		projectile_launcher_component.launch()

func _on_died() -> void:
	hurtbox_component.set_deferred("monitorable", false)
	hurtbox_component.set_deferred("monitoring", false)
	GameEvents.tower_died.emit(self)
	queue_free()
