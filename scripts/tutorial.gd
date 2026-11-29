class_name TutorialLevel
extends Node2D

enum Step { MOVE, SHOOT, ANOMALY, LUCK, ESCAPE, COMPLETE }

const DUMMY_SCENE := preload("res://scenes/enemies/enemy_basic.tscn")
const GATE_SCENE := preload("res://scenes/gate.tscn")
const MOVE_DISTANCE := 400.0
const SHOOT_DUMMIES := 3
const LUCK_DUMMIES := 8
const SHOOT_RANGE := 240.0
const LUCK_RANGE := 220.0
const ANOMALY_PAUSE := 8.0
const LUCK_FALLBACK_KILLS := 16
const GATE_POSITION := Vector2(710, 0)

const PROMPTS := {
	Step.MOVE: "TUTORIAL 1/5 - MOVE AROUND WITH WASD",
	Step.SHOOT: "TUTORIAL 2/5 - SHOOT THE TARGETS WITH MOUSE / SPACE",
	Step.ANOMALY: "TUTORIAL 3/5 - THE ANOMALY MARKED YOU: YOU ARE IN SUPERPOSITION |-> SAFE",
	Step.LUCK: "TUTORIAL 4/5 - YOU ARE |+> DOOMED:\nKILL TARGETS TO FILL LUCK - AT PI IT FLIPS YOU BACK TO |->",
	Step.ESCAPE: "TUTORIAL 5/5 - THE GATE IS OPEN - GET OUT!",
}

@onready var _player = $Player
@onready var _hud: Hud = $HUD
@onready var _door = $Lab/Door

var _step: int = Step.MOVE
var _moved := 0.0
var _last_pos := Vector2.ZERO
var _kills := 0
var _luck_kills := 0
var _pause := 0.0


func _ready() -> void:
	_player.quantum_state_changed.connect(_hud.show_state)
	_player.died.connect(_on_player_died)
	_player.luck_filled.connect(_on_luck_filled)
	_hud.show_state(_player.quantum_state())
	_hud.hide_timer()
	_hud.hide_inventory()
	_last_pos = _player.global_position
	_enter_step(Step.MOVE)


func _process(delta: float) -> void:
	match _step:
		Step.MOVE:
			_moved += _player.global_position.distance_to(_last_pos)
			_last_pos = _player.global_position
			if _moved >= MOVE_DISTANCE:
				_enter_step(Step.SHOOT)
		Step.SHOOT:
			if _kills >= SHOOT_DUMMIES:
				_enter_step(Step.ANOMALY)
		Step.ANOMALY:
			_pause -= delta
			if _pause <= 0.0:
				_enter_step(Step.LUCK)
		Step.LUCK:
			if _kills >= LUCK_DUMMIES:
				_kills = 0
				_spawn_dummies(LUCK_DUMMIES, LUCK_RANGE)
			if _luck_kills >= LUCK_FALLBACK_KILLS:
				_enter_step(Step.ESCAPE)


func _enter_step(step: int) -> void:
	_step = step
	match step:
		Step.MOVE:
			_hud.set_tutorial_prompt(PROMPTS[Step.MOVE])
		Step.SHOOT:
			_kills = 0
			_spawn_dummies(SHOOT_DUMMIES, SHOOT_RANGE)
			_hud.set_tutorial_prompt(PROMPTS[Step.SHOOT])
		Step.ANOMALY:
			_player.apply_gate(QuantumState.Gate.H)
			_hud.set_tutorial_prompt(PROMPTS[Step.ANOMALY])
			_pause = ANOMALY_PAUSE
		Step.LUCK:
			_player.apply_gate(QuantumState.Gate.Z)
			_kills = 0
			_luck_kills = 0
			_spawn_dummies(LUCK_DUMMIES, LUCK_RANGE)
			_hud.set_tutorial_prompt(PROMPTS[Step.LUCK])
		Step.ESCAPE:
			_open_gate_room()
			_hud.set_tutorial_prompt(PROMPTS[Step.ESCAPE])
		Step.COMPLETE:
			_hud.set_tutorial_prompt("")
			_hud.show_tutorial_complete()
			await get_tree().create_timer(2.0).timeout
			get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _spawn_dummies(count: int, radius: float) -> void:
	for i in count:
		var dummy = DUMMY_SCENE.instantiate()
		dummy.speed = 0.0
		dummy.detection_range = 0.0
		dummy.attack_range = -1.0
		dummy.attack_cooldown = 999999.0
		add_child(dummy)
		var angle := TAU * i / count + 0.4
		dummy.global_position = _player.global_position + Vector2.RIGHT.rotated(angle) * radius
		dummy.died.connect(_on_dummy_killed)


func _open_gate_room() -> void:
	_door.queue_free()
	var gate: ExitGate = GATE_SCENE.instantiate()
	add_child(gate)
	gate.global_position = GATE_POSITION
	gate.player_entered.connect(_on_gate_entered)
	_hud.show_escape_label()


func _on_gate_entered() -> void:
	_enter_step(Step.COMPLETE)


func _on_dummy_killed() -> void:
	_kills += 1
	_luck_kills += 1


func _on_luck_filled() -> void:
	if _step == Step.LUCK:
		_enter_step(Step.ESCAPE)


func _on_player_died() -> void:
	_player.set_physics_process(false)
	_hud.show_game_over()
