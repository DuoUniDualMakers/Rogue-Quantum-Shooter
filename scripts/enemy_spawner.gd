extends Node2D

@export var enemy_scenes: Array = []
@export var spawn_weights: Array[float] = []


@export var spawn_interval: float = 2.5
@export var min_spawn_distance: float = 500.0
@export var max_spawn_distance: float = 700.0
@export var max_enemies: int = 20

const LEVEL_SCALING := 1.35  # spawn pressure multiplier per level
const BOSS_DEATH_SOUND := "res://assets/sfx/bossdead.wav"

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()

	# Scale difficulty with the current level
	var pressure: float = pow(LEVEL_SCALING, float(LevelMain.level_index))
	spawn_interval = maxf(0.4, spawn_interval / pressure)
	max_enemies = max_enemies + LevelMain.level_index * 5

	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.timeout.connect(spawn_enemy)

	add_child(timer)
	timer.start()

	# slow, tanky, big boss at 1:52 (112s)

	var boss_timer := Timer.new()
	boss_timer.one_shot = true
	boss_timer.wait_time = 8
	boss_timer.timeout.connect(_spawn_boss)
	add_child(boss_timer)
	boss_timer.start()


func spawn_enemy() -> void:

	# Find the player
	var player = get_tree().get_first_node_in_group("player")

	if player == null:
		return

	var scene := _pick_scene()
	if scene == null:
		return

	# Check enemy limit
	if get_tree().get_nodes_in_group("enemies").size() >= max_enemies:
		return

	# Pick a random direction
	var angle := rng.randf_range(0.0, TAU)

	# Pick a random distance
	var distance := rng.randf_range(
		min_spawn_distance,
		max_spawn_distance
	)

	# Calculate spawn position
	var spawn_position = player.global_position + Vector2.RIGHT.rotated(angle) * distance

	# Create enemy instance
	var enemy = scene.instantiate()

	get_tree().current_scene.add_child(enemy)

	enemy.global_position = spawn_position

	if spawn_position.distance_to(player.global_position) < 300.0:
		enemy.queue_free()
		return

	# Tell enemy who to chase
	enemy.set_target(player)


func _spawn_boss() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if enemy_scenes.is_empty():
		return

	# Adjust index if EnemyBasic is not first in enemy_scenes
	var scene: PackedScene = enemy_scenes[0]
	var boss = scene.instantiate()

	# Override stats BEFORE add_child so _ready() uses them
	boss.speed = 40.0
	boss.max_health = 1000.0
	boss.model_scale = 2.2
	boss.xp_value = 250.0
	boss.attack_range = 80.0
	boss.attack_cooldown = 2.5
	var normal_scale: float = boss.model_scale
	boss.model_scale = 2.2
	# Bigger render frame + camera pulled back by the same factor, so the big model isn't clipped
	var boss_viewport := boss.get_node("EnemyViewport") as SubViewport
	boss_viewport.size *= 4
	var boss_camera := boss.get_node("EnemyViewport/Camera3D") as Camera3D
	boss_camera.position *= 4
	var boss_hitbox := boss.get_node("CollisionShape2D") as CollisionShape2D
	boss_hitbox.scale = Vector2.ONE * (boss.model_scale / normal_scale) * 2

	get_tree().current_scene.add_child(boss)

	var angle := rng.randf_range(0.0, TAU)
	var distance := rng.randf_range(min_spawn_distance, max_spawn_distance)
	boss.global_position = player.global_position + Vector2.RIGHT.rotated(angle) * distance
	boss.set_target(player)
	boss.died.connect(_on_boss_died, CONNECT_ONE_SHOT)


func _on_boss_died() -> void:
	# Played from the spawner, because the boss node is freed right after it dies
	var death_fx := AudioStreamPlayer.new()
	death_fx.stream = load(BOSS_DEATH_SOUND)
	death_fx.volume_db = 1.8
	death_fx.bus = "Master"
	add_child(death_fx)
	death_fx.finished.connect(death_fx.queue_free)
	death_fx.play()


func _pick_scene() -> PackedScene:
	if enemy_scenes.is_empty():
		return null
	if spawn_weights.size() != enemy_scenes.size():
		return enemy_scenes[rng.randi_range(0, enemy_scenes.size() - 1)]
	var total := 0.0
	for weight in spawn_weights:
		total += weight
	var roll := rng.randf() * total
	for i in enemy_scenes.size():
		roll -= spawn_weights[i]
		if roll <= 0.0:
			return enemy_scenes[i]
	return enemy_scenes[enemy_scenes.size() - 1]
