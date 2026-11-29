extends GutTest

const TutorialScene := preload("res://scenes/levels/tutorial_level.tscn")

var _level: TutorialLevel
var _player


func before_each() -> void:
	_level = add_child_autofree(TutorialScene.instantiate())
	_player = _level.get_node("Player")


func _step() -> int:
	return _level._step


func _prompt() -> String:
	return _level.get_node("HUD/TutorialPanel/TutorialPrompt").text


func test_starts_at_move_step_with_prompt() -> void:
	assert_eq(_step(), TutorialLevel.Step.MOVE)
	assert_string_contains(_prompt(), "MOVE")


func test_move_step_completes_after_distance() -> void:
	_player.global_position += Vector2(500, 0)
	await wait_frames(2)

	assert_eq(_step(), TutorialLevel.Step.SHOOT)
	assert_string_contains(_prompt(), "SHOOT")


func test_shoot_step_spawns_three_dummies() -> void:
	_level._enter_step(TutorialLevel.Step.SHOOT)

	assert_eq(get_tree().get_nodes_in_group("enemies").size(), 3)


func test_shoot_step_completes_after_kills() -> void:
	_level._enter_step(TutorialLevel.Step.SHOOT)
	_level._on_dummy_killed()
	_level._on_dummy_killed()
	_level._on_dummy_killed()
	await wait_frames(2)

	assert_eq(_step(), TutorialLevel.Step.ANOMALY)


func test_anomaly_step_applies_h_gate() -> void:
	_level._enter_step(TutorialLevel.Step.ANOMALY)

	assert_eq(_player.quantum_state(), QuantumState.State.MINUS)


func test_luck_step_applies_z_gate_and_completes_on_flip() -> void:
	_level._enter_step(TutorialLevel.Step.ANOMALY)
	_level._enter_step(TutorialLevel.Step.LUCK)

	assert_eq(_player.quantum_state(), QuantumState.State.PLUS)

	_player.luck_filled.emit()

	assert_eq(_step(), TutorialLevel.Step.ESCAPE)
	assert_string_contains(_prompt(), "GATE")


func test_luck_step_force_advances_after_fallback_kills() -> void:
	_level._enter_step(TutorialLevel.Step.ANOMALY)
	_level._enter_step(TutorialLevel.Step.LUCK)

	for i in TutorialLevel.LUCK_FALLBACK_KILLS:
		_level._on_dummy_killed()
	await wait_frames(2)

	assert_eq(_step(), TutorialLevel.Step.ESCAPE)


func test_escape_step_opens_door_to_gate_room() -> void:
	_level._enter_step(TutorialLevel.Step.ESCAPE)

	assert_true(_level.get_node("Lab/Door").is_queued_for_deletion())
	assert_eq(get_tree().get_nodes_in_group("gates").size(), 1)


func test_dummies_never_damage_the_player() -> void:
	_level._enter_step(TutorialLevel.Step.SHOOT)
	var dummy = get_tree().get_nodes_in_group("enemies")[0]
	_player.global_position = dummy.global_position
	await wait_frames(3)

	assert_eq(_player.quantum_state(), QuantumState.State.ALIVE)
