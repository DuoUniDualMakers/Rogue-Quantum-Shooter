extends GutTest

const PlayerScene := preload("res://scenes/player.tscn")
const ShooterScene := preload("res://scenes/enemies/enemy_shooter.tscn")
const BulletScene := preload("res://scenes/enemies/enemy_bullet.tscn")

var _player
var _shooter


func before_each() -> void:
	_player = add_child_autofree(PlayerScene.instantiate())
	_player.global_position = Vector2.ZERO
	_shooter = add_child_autofree(ShooterScene.instantiate())
	_shooter.global_position = Vector2(450, 0)
	_shooter.fire_cooldown = 0.1


func test_shooter_fires_projectiles() -> void:
	await wait_physics_frames(10)

	assert_gt(get_tree().get_nodes_in_group("enemy_bullets").size(), 0)


func test_shooter_keeps_distance_when_too_close() -> void:
	_shooter.global_position = Vector2(150, 0)
	var before := _shooter.global_position.distance_to(_player.global_position)

	await wait_physics_frames(30)

	assert_gt(_shooter.global_position.distance_to(_player.global_position), before)


func test_bullet_damages_player() -> void:
	var bullet = add_child_autofree(BulletScene.instantiate())
	bullet.setup(Vector2.ZERO, Vector2.RIGHT)

	await wait_physics_frames(3)

	assert_eq(_player.quantum_state(), QuantumState.State.MINUS)
