extends GutTest

const PlayerScene := preload("res://scenes/player.tscn")

var _player


func before_each() -> void:
	_player = add_child_autofree(PlayerScene.instantiate())


func _enter_plus() -> void:
	_player._quantum.apply_gate(QuantumState.Gate.H)
	_player._quantum.apply_gate(QuantumState.Gate.Z)


func test_no_luck_gain_outside_plus_state() -> void:
	_player.on_enemy_killed(_player.global_position + Vector2(10, 0))

	assert_almost_eq(_player._luck.angle, 0.0, 0.0001)


func test_luck_gains_only_in_plus_state() -> void:
	_enter_plus()

	_player.on_enemy_killed(_player.global_position + Vector2(10, 0))

	assert_gt(_player._luck.angle, 0.0)


func test_luck_resets_when_entering_plus() -> void:
	_enter_plus()
	await wait_physics_frames(2)
	_player.on_enemy_killed(_player.global_position + Vector2(10, 0))
	assert_gt(_player._luck.angle, 0.0)

	_player._quantum.apply_gate(QuantumState.Gate.Z)
	await wait_physics_frames(2)
	_player._quantum.apply_gate(QuantumState.Gate.Z)
	await wait_physics_frames(2)

	assert_almost_eq(_player._luck.angle, 0.0, 0.0001)
