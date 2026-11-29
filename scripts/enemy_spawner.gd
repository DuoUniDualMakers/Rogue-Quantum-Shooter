extends Node2D

@export var enemy_scenes: Array = []
@export var spawn_weights: Array[float] = []


@export var spawn_interval: float = 2.5
@export var min_spawn_distance: float = 500.0
@export var max_spawn_distance: float = 700.0
@export var max_enemies: int = 20

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()

	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.timeout.connect(spawn_enemy)

	add_child(timer)
	timer.start()
	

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
