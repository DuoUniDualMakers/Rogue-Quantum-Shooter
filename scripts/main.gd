extends Node2D

const GATE_SCENE := preload("res://scenes/gate.tscn")

@onready var _player = $Player
@onready var _hud: Hud = $HUD

@onready var _timer = $EndOfLevelTimer
@onready var _tilemap = $LevelRoot/TopTileMapLayer

func _ready() -> void:
	_player.quantum_state_changed.connect(_hud.show_state)
	_player.quantum_state_changed.connect(_on_quantum_state_changed)
	_player.died.connect(_on_player_died)
	_hud.show_state(_player.quantum_state())

	_timer.timeout.connect(_on_timer_timeout)
	_timer.start()

func _on_player_died() -> void:
	_player.set_physics_process(false)
	_hud.show_game_over()


func _on_quantum_state_changed(state: QuantumState.State) -> void:
	if state == QuantumState.State.ALIVE:
		_player.set_physics_process(true)
		_hud.hide_game_over()


func _on_timer_timeout() -> void:
	# Find player's grid cell
	var player_cell = _tilemap.local_to_map(_player.global_position)
	var spawn_cell = player_cell + _player.facing_direction

	var gate: ExitGate = GATE_SCENE.instantiate()
	add_child(gate)
	gate.global_position = _tilemap.to_global(_tilemap.map_to_local(spawn_cell))
	gate.player_entered.connect(_on_gate_entered)

	_hud.show_escape_label()


func _on_gate_entered() -> void:
	_hud.show_level_complete()
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	
func _process(_delta: float) -> void:
	# Only update the HUD if the timer is actually running
	if not _timer.is_stopped():
		_hud.update_timer_display(_timer.time_left)
