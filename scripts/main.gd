class_name LevelMain

extends Node2D

const GATE_SCENE := preload("res://scenes/gate.tscn")
const WIN_SOUND := preload("res://assets/music/lolbeat.wav")
const HADAMARD_SOUND := preload("res://assets/sfx/hadamard.wav")
const COLLAPSE_AVERTED := preload("res://assets/sfx/collapse-averted.wav")
const COLLAPSED := preload("res://assets/sfx/collapsed.wav")

const CROSSHAIR_SIZE := 24
const CROSSHAIR_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const CROSSHAIR_INNER := 4.0
const CROSSHAIR_OUTER := 10.0
const CROSSHAIR_THICK := 2.0
const CROSSHAIR_GLOW_SCALE := 1.8
const CROSSHAIR_GLOW_ALPHA := 0.6
const CROSSHAIR_HUE_SPEED := 0.0006

static var level_index: int = 0

@onready var _player = $Player
@onready var _hud: Hud = $HUD

@onready var _timer = $EndOfLevelTimer
@onready var _tilemap = $LevelRoot/TopTileMapLayer

@onready var _level_root: Node2D = $LevelRoot
@onready var _canvas_tint: CanvasModulate = $CanvasModulate

var _level_completing := false
var _awaiting_restart := false

var _crosshair_core: Sprite2D
var _crosshair_glow: Sprite2D

var _shake_strength: float = 0.0
var _shake_time: float = 0.0
var _shake_total: float = 0.0
var _shake_rng := RandomNumberGenerator.new()

const LEVEL_TINTS := [
	Color(1.0, 1.0, 1.0),      # level 0 — untouched
	Color(1.0, 0.45, 1.0),     # level 1 — purple-magenta
	Color(1.0, 0.30, 0.85),    # level 2 — red-purple
	Color(0.85, 0.20, 0.65),   # level 3 — dark magenta
]

func _ready() -> void:
	_shake_rng.randomize()
	_player.quantum_state_changed.connect(_hud.show_state)
	_player.quantum_state_changed.connect(_on_quantum_state_changed)
	_player.died.connect(_on_player_died)
	_hud.show_state(_player.quantum_state())

	_timer.timeout.connect(_on_timer_timeout)
	_timer.start()
	_apply_level_theme()
	_hud.show_level_index(LevelMain.level_index)
	_run_level_setup.call_deferred()
	
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	_spawn_crosshair()

func _spawn_crosshair() -> void:
	var tex := _make_crosshair_texture()

	_crosshair_glow = Sprite2D.new()
	_crosshair_glow.texture = tex
	_crosshair_glow.scale = Vector2.ONE * CROSSHAIR_GLOW_SCALE
	_crosshair_glow.z_index = 100
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_crosshair_glow.material = mat
	add_child(_crosshair_glow)

	_crosshair_core = Sprite2D.new()
	_crosshair_core.texture = tex
	_crosshair_core.z_index = 101
	add_child(_crosshair_core)

func _apply_level_theme() -> void:
	var tint: Color = LEVEL_TINTS[mini(LevelMain.level_index, LEVEL_TINTS.size() - 1)]
	_level_root.modulate = tint
	_canvas_tint.color = tint.lerp(Color.WHITE, 0.4)

func _on_player_died() -> void:
	_player.set_physics_process(false)
	_hud.show_game_over()
	_awaiting_restart = true


func _on_quantum_state_changed(state: QuantumState.State) -> void:
	if _level_completing:
		return
	if state == QuantumState.State.ALIVE:
		_player.set_physics_process(true)
		_hud.hide_game_over()
		_awaiting_restart = false


func _on_timer_timeout() -> void:
	# Find player's grid cell
	var facing := Vector2(_player.facing_direction)
	var gate_offset := 225.0
	var gate_pos: Vector2 = _player.global_position + facing * gate_offset

	# Clear the gate cell and its 3x3 neighborhood
	var gate_cell: Vector2i = _tilemap.local_to_map(gate_pos)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			_tilemap.erase_cell(gate_cell + Vector2i(dx, dy))

	var gate: ExitGate = GATE_SCENE.instantiate()
	add_child(gate)
	gate.global_position = gate_pos


	gate.player_entered.connect(_on_gate_entered)

	_hud.show_escape_label()


func _on_gate_entered() -> void:
	if _level_completing:
		return
	_level_completing = true
	_player.invulnerable = true
	_player.set_deferred("collision_layer", 0)
	_player.set_deferred("collision_mask", 0)
	_hud.hide_escape_label()
	_player.set_physics_process(false)
	_hud.show_hadamard_apply()
	
	var hadamard_fx := AudioStreamPlayer.new()
	hadamard_fx.stream = HADAMARD_SOUND
	hadamard_fx.volume_db = 1.8
	hadamard_fx.bus = "Master"
	add_child(hadamard_fx)
	hadamard_fx.play()
	
	add_shake(22.0, 0.4)
	await get_tree().create_timer(2).timeout

	var before: QuantumState.State = _player.quantum_state()
	_player.apply_gate(QuantumState.Gate.H)
	var after: QuantumState.State = _player.quantum_state()
	add_shake(22.0, 1)

	_hud.show_hadamard_result(before, after)

	if after == QuantumState.State.DEAD:
		_hud.show_game_over()
		
		var collapsed := AudioStreamPlayer.new()
		collapsed.stream = COLLAPSED
		collapsed.volume_db = 1.8
		collapsed.bus = "Master"
		add_child(collapsed)
		collapsed.play()
		
		_awaiting_restart = true
		add_shake(120.0, 2)
		return

	var collapse_averted_fx := AudioStreamPlayer.new()
	collapse_averted_fx.stream = COLLAPSE_AVERTED
	collapse_averted_fx.volume_db = 1.8
	collapse_averted_fx.bus = "Master"
	add_child(collapse_averted_fx)
	collapse_averted_fx.play()

	var music := AudioStreamPlayer.new()
	music.stream = WIN_SOUND
	music.volume_db = -4.0
	music.bus = "Master"
	add_child(music)
	music.play()

	LevelMain.level_index += 1
	await get_tree().create_timer(4.2).timeout
	get_tree().reload_current_scene()
	
func _process(delta: float) -> void:
	# Only update the HUD if the timer is actually running
	if not _timer.is_stopped():
		_hud.update_timer_display(_timer.time_left)
	if _crosshair_core:
		var pos := get_local_mouse_position()
		_crosshair_core.position = pos
		_crosshair_glow.position = pos
		var hue: float = fmod(Time.get_ticks_msec() * CROSSHAIR_HUE_SPEED, 1.0)
		var c := Color.from_hsv(hue, 1.0, 1.0)
		_crosshair_core.modulate = c
		_crosshair_glow.modulate = Color(c.r, c.g, c.b, CROSSHAIR_GLOW_ALPHA)
	_update_shake(delta)


func add_shake(strength: float, duration: float) -> void:
	_shake_strength = strength
	_shake_total = duration
	_shake_time = duration


func _update_shake(delta: float) -> void:
	if _shake_time <= 0.0:
		_apply_camera_offset(Vector2.ZERO)
		return
	_shake_time -= delta
	var ratio := clampf(_shake_time / _shake_total, 0.0, 1.0)
	var amp := _shake_strength * ratio
	var offset := Vector2(
		_shake_rng.randf_range(-amp, amp),
		_shake_rng.randf_range(-amp, amp)
	)
	_apply_camera_offset(offset)


func _apply_camera_offset(offset: Vector2) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		cam.offset = offset
	else:
		get_viewport().canvas_transform.origin = offset


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F4:
				_cut_timer(30.0)
			KEY_R:
				if _awaiting_restart:
					get_tree().reload_current_scene()

func _cut_timer(seconds: float) -> void:
	if _timer.is_stopped():
		return
	var remaining: float = _timer.time_left - seconds
	remaining = maxf(0.01, remaining)
	_timer.start(remaining)

func _run_level_setup() -> void:
	_scramble_level()
	_replace_special_tiles()

func _scramble_level() -> void:
	if LevelMain.level_index == 0:
		return
	
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	
	var bounds: Rect2i = _tilemap.get_used_rect()
	
	# Preserve the outer boundary so the player can't walk off the map
	var border_cells := {}
	for x in range(bounds.position.x, bounds.end.x):
		border_cells[Vector2i(x, bounds.position.y)] = true
		border_cells[Vector2i(x, bounds.end.y - 1)] = true
	for y in range(bounds.position.y, bounds.end.y):
		border_cells[Vector2i(bounds.position.x, y)] = true
		border_cells[Vector2i(bounds.end.x - 1, y)] = true
	
	# Collect interior cells (excluding the border ring)
	var interior_cells: Array[Vector2i] = []
	for x in range(bounds.position.x, bounds.end.x):
		for y in range(bounds.position.y, bounds.end.y):
			var c := Vector2i(x, y)
			if not border_cells.has(c):
				interior_cells.append(c)
	
	# Snapshot every cell's tile data — src == -1 means "empty"
	var data: Array = []
	for c in interior_cells:
		data.append({
			"src": _tilemap.get_cell_source_id(c),
			"atlas": _tilemap.get_cell_atlas_coords(c),
			"alt": _tilemap.get_cell_alternative_tile(c),
		})
	
	# Fisher-Yates shuffle
	for i in range(data.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = data[i]; data[i] = data[j]; data[j] = tmp
	
	# Write back — collision rides along with each tile automatically
	for i in interior_cells.size():
		var c = interior_cells[i]
		var d = data[i]
		if d.src == -1:
			_tilemap.erase_cell(c)
		else:
			_tilemap.set_cell(c, d.src, d.atlas, d.alt)
	
	# Carve a safe zone around the player spawn
	var spawn: Vector2i = _tilemap.local_to_map(_player.global_position)
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			_tilemap.erase_cell(spawn + Vector2i(dx, dy))

func _replace_special_tiles() -> void:
	if LevelMain.level_index == 0:
		return
	
	var targets: Array[Vector2i] = [
		Vector2i(18, 7), Vector2i(18, 6),
		Vector2i(19, 7), Vector2i(19, 6),
	]
	var replacement := Vector2i(20, 4)
	var spawn_count_per_match := 1       # multiplier — how many (20,4) per deleted tile
	var spawn_count_min := 15            # always spawn at least this many
	
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	
	# Snapshot every match
	var matches: Array[Vector2i] = []
	var fallback_src := -1
	for c in _tilemap.get_used_cells():
		if targets.has(_tilemap.get_cell_atlas_coords(c)):
			matches.append(c)
			if fallback_src == -1:
				fallback_src = _tilemap.get_cell_source_id(c)
	
	# Prefer (20,4)'s own source if it exists; else reuse the deleted tile's source
	var replacement_src := fallback_src
	for c in _tilemap.get_used_cells():
		if _tilemap.get_cell_atlas_coords(c) == replacement:
			replacement_src = _tilemap.get_cell_source_id(c)
			break
	
	# Step 1 — DELETE every match (positions become fully empty)
	for c in matches:
		_tilemap.erase_cell(c)
	
	# Step 2 — gather every empty interior cell for scattering
	var bounds: Rect2i = _tilemap.get_used_rect()
	var spawn: Vector2i = _tilemap.local_to_map(_player.global_position)
	var empties: Array[Vector2i] = []
	for x in range(bounds.position.x + 1, bounds.end.x - 1):
		for y in range(bounds.position.y + 1, bounds.end.y - 1):
			var c := Vector2i(x, y)
			if c.distance_to(spawn) <= 3.0:
				continue
			var src: int = _tilemap.get_cell_source_id(c)
			if src == -1:
				empties.append(c)
				continue
			var td: TileData = _tilemap.get_cell_tile_data(c)
			if td != null and td.get_collision_polygons_count(0) == 0:
				empties.append(c)
	
	# Step 3 — scatter (20,4) across the whole map
	var to_place := maxi(spawn_count_min, matches.size() * spawn_count_per_match)
	to_place = mini(to_place, empties.size())
	
	for i in to_place:
		if empties.is_empty():
			break
		var pick := empties[rng.randi_range(0, empties.size() - 1)]
		empties.erase(pick)
		_tilemap.set_cell(pick, replacement_src, replacement, 0)

func _make_crosshair_texture() -> ImageTexture:
	var img := Image.create(CROSSHAIR_SIZE, CROSSHAIR_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := CROSSHAIR_SIZE / 2.0
	var t := CROSSHAIR_THICK * 0.5
	for y in CROSSHAIR_SIZE:
		for x in CROSSHAIR_SIZE:
			var dx := absf(x + 0.5 - c)
			var dy := absf(y + 0.5 - c)
			var on_h := dy <= t and dx >= CROSSHAIR_INNER and dx <= CROSSHAIR_OUTER
			var on_v := dx <= t and dy >= CROSSHAIR_INNER and dy <= CROSSHAIR_OUTER
			if on_h or on_v:
				img.set_pixel(x, y, CROSSHAIR_COLOR)
	return ImageTexture.create_from_image(img)
	
func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_viewport().canvas_transform = Transform2D.IDENTITY
