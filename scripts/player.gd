extends CharacterBody2D

@onready var muzzle: Marker2D = $Gun/Muzzle
@onready var gun: Node2D = $Gun
@onready var hero_3d: Node3D = $HeroViewport/Hero3D
@onready var gun_sound: AudioStreamPlayer2D = $Gun/GunSound
@onready var bullet_particles: GPUParticles2D = $Gun/BulletParticles


const BULLET_PARTICLE = preload("uid://bcd2khv5ox1be")

const SPEED = 300.0
const GUN_ORBIT_RADIUS := 42.0
const GUN_SLOT_ANGLE := 0.0
const GUN_AIM_SNAP := 8.0

var last_direction: Vector2 = Vector2.DOWN
var is_shooting: bool = false

var facing_direction: Vector2i = Vector2i(0, 1) # Defaults to facing DOWN in grid coordinates


@export var bullet_scene: PackedScene
@export var entangle_bullet_scene: PackedScene
@export var fire_rate: float = 0.15
@export var bullet_spread: float = 5.0

@onready var hud: Hud = get_tree().current_scene.get_node("HUD")

var x_gate_charges: int = 5

var fire_timer: float = 0.0

signal quantum_state_changed(state: QuantumState.State)
signal died
signal xp_changed(xp: float, xp_needed: float)
signal levelled_up(level: int)
signal luck_filled

const XP_BASE := 25.0
const XP_STEP := 25.0

var xp := 0.0
var level := 1
var xp_needed := 25.0

var _rng := RandomNumberGenerator.new()
var _quantum: QuantumState
var _luck := LuckMeter.new()
var _time_since_kill := 0.0
var _gun_angle := 0.0
var _last_state: QuantumState.State = QuantumState.State.ALIVE


func _ready() -> void:
	_rng.randomize()
	_quantum = QuantumState.new(_rng)
	_luck.filled.connect(_on_luck_filled)
	fire_rate = Weapons.equipped.fire_rate
	hero_3d.set_skin(Settings.hero_model_path())
	hero_3d.add_gun(
		Weapons.equipped.mesh, 0,
		Weapons.equipped.get("yaw", 0.0), Weapons.equipped.get("scale_mult", 1.0))

func _physics_process(delta: float) -> void:
	
	fire_timer = maxf(0.0, fire_timer - delta)
	_time_since_kill += delta
	var current_state := _quantum.state()
	if current_state != _last_state:
		if current_state == QuantumState.State.PLUS:
			_luck.reset()
		_last_state = current_state
	if current_state == QuantumState.State.PLUS:
		_luck.decay(delta)
		if hud:
			hud.update_luck(_luck.angle)
	
	if (Input.is_action_pressed("shoot") or Settings.auto_fire) and fire_timer <= 0:
		shoot()
		fire_timer = fire_rate
	
	
	process_movement()
	process_animation()
	process_gun(delta)
	move_and_slide()

# ---------------------
# Movement & Animation
# ---------------------

func process_movement() -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("left", "right", "up", "down")
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		# code for facing direction
		if abs(direction.x) > abs(direction.y):
			facing_direction = Vector2i(sign(direction.x), 0)
		else:
			facing_direction = Vector2i(0, sign(direction.y))
	else:
		velocity = Vector2.ZERO
	
	

func process_animation() -> void:
	hero_3d.set_moving(velocity != Vector2.ZERO)
	if velocity != Vector2.ZERO:
		hero_3d.set_facing(velocity.angle())


func process_gun(delta: float) -> void:
	var mouse := get_global_mouse_position()
	_gun_angle = lerp_angle(_gun_angle, (mouse - global_position).angle(), minf(GUN_AIM_SNAP * delta, 1.0))
	gun.position = Vector2.RIGHT.rotated(GUN_SLOT_ANGLE) * GUN_ORBIT_RADIUS
	gun.rotation = (mouse - gun.global_position).angle()
	hero_3d.set_gun_angle(_gun_angle)
		
	

# ---------------------
# Combat
# ---------------------


func shoot() -> void:
	print("Shoot called")
	
	var direction := (
		get_global_mouse_position() - muzzle.global_position
	).normalized()

	# Random bullet spread
	var spread := deg_to_rad(randf_range(-bullet_spread, bullet_spread))
	direction = direction.rotated(spread)

	var bullet = bullet_scene.instantiate()
	bullet.damage = Weapons.equipped.damage
	get_tree().current_scene.add_child(bullet)

	bullet.setup(muzzle.global_position, direction)

	gun_sound.play_shot()


func quantum_state() -> QuantumState.State:
	return _quantum.state()


func apply_gate(gate: QuantumState.Gate) -> void:
	_quantum.apply_gate(gate)
	quantum_state_changed.emit(_quantum.state())


func take_hit(luck: float = 0.0) -> QuantumState.State:
	var previous := _quantum.state()
	var total_luck := clampf(luck + _luck.ratio(), 0.0, 1.0)
	var state := _quantum.resolve_hit(total_luck, _rng.randf())
	quantum_state_changed.emit(state)
	if state == QuantumState.State.DEAD and previous != QuantumState.State.DEAD:
		died.emit()
	return state

# x gate application
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_X:
			apply_x_gate()
		if event.pressed and not event.echo and event.keycode == KEY_E:
			shoot_entangle()

func apply_x_gate() -> void:
	if x_gate_charges <= 0:
		print("No X Gate charges left!")
		return

	x_gate_charges -= 1
	hud.update_x_gate_charges(x_gate_charges)
	
	var previous := _quantum.state()
	_quantum.apply_gate(QuantumState.Gate.X)
	var current := _quantum.state()

	quantum_state_changed.emit(current)

	if current == QuantumState.State.DEAD and previous != QuantumState.State.DEAD:
		died.emit()
		
func shoot_entangle() -> void:
	if entangle_bullet_scene == null:
		return

	var direction := (
		get_global_mouse_position() - muzzle.global_position
	).normalized()

	var bullet = entangle_bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)

	bullet.setup(muzzle.global_position, direction)

	gun_sound.play_shot()
	
func entangle_collapse_to_dead() -> void:
	var previous := _quantum.state()

	_quantum.die()

	var current := _quantum.state()
	quantum_state_changed.emit(current)

	if previous != QuantumState.State.DEAD:
		died.emit()


func entangle_collapse_to_alive() -> void:
	_quantum.collapse_to_alive()

	var current := _quantum.state()
	quantum_state_changed.emit(current)


func on_enemy_killed(enemy_position: Vector2) -> void:
	var time_since := _time_since_kill
	_time_since_kill = 0.0
	if _quantum.state() != QuantumState.State.PLUS:
		return
	_luck.add_kill(global_position.distance_to(enemy_position), time_since)
	if hud:
		hud.update_luck(_luck.angle)


func add_weapon(weapon: Dictionary) -> void:
	hero_3d.add_gun(
		weapon.mesh, Weapons.owned.find(weapon),
		weapon.get("yaw", 0.0), weapon.get("scale_mult", 1.0))
	if hud:
		hud.add_weapon_icon(weapon.texture)


func collect_xp(amount: float) -> void:
	xp += amount
	while xp >= xp_needed:
		xp -= xp_needed
		level += 1
		xp_needed = XP_BASE + XP_STEP * (level - 1)
		levelled_up.emit(level)
		if hud:
			hud.show_level_up()
	xp_changed.emit(xp, xp_needed)
	if hud:
		hud.update_xp(xp, xp_needed, level)


func _on_luck_filled() -> void:
	luck_filled.emit()
	if _quantum.state() == QuantumState.State.PLUS:
		_quantum.apply_gate(QuantumState.Gate.Z)
		quantum_state_changed.emit(_quantum.state())
	if hud:
		hud.show_luck_flip()
	
	
	
	
