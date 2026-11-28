extends GutTest

const PlayerScene := preload("res://scenes/player.tscn")
const XpOrbScene := preload("res://scenes/xp_orb.tscn")

var _player
var _orb


func before_each() -> void:
	_player = add_child_autofree(PlayerScene.instantiate())
	_player.global_position = Vector2.ZERO
	_orb = add_child_autofree(XpOrbScene.instantiate())
	_orb.global_position = Vector2(100, 0)


func test_orb_carries_value() -> void:
	assert_eq(_orb.xp_value, 10.0)


func test_orb_moves_toward_player_in_range() -> void:
	var start: float = _orb.global_position.distance_to(_player.global_position)

	await wait_physics_frames(10)

	var end: float = _orb.global_position.distance_to(_player.global_position)
	assert_lt(end, start)


func test_pickup_grants_xp() -> void:
	_orb.global_position = _player.global_position

	await wait_physics_frames(2)

	assert_almost_eq(_player.xp, 10.0, 0.0001)
