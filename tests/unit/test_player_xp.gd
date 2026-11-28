extends GutTest

const PlayerScene := preload("res://scenes/player.tscn")

var _player


func before_each() -> void:
	_player = add_child_autofree(PlayerScene.instantiate())


func test_starts_at_level_one() -> void:
	assert_eq(_player.level, 1)


func test_collect_xp_accumulates() -> void:
	_player.collect_xp(10.0)

	assert_almost_eq(_player.xp, 10.0, 0.0001)


func test_level_up_resets_bar_and_increases_level() -> void:
	watch_signals(_player)

	_player.collect_xp(_player.xp_needed)

	assert_eq(_player.level, 2)
	assert_almost_eq(_player.xp, 0.0, 0.0001)
	assert_signal_emitted(_player, "levelled_up")


func test_xp_needed_grows_with_level() -> void:
	var first: float = _player.xp_needed
	_player.collect_xp(first)

	assert_gt(_player.xp_needed, first)
