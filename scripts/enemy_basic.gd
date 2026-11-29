class_name EnemyBasic
extends CharacterBody2D

const XP_ORB := preload("res://scenes/xp_orb.tscn")

signal hit_player
signal died

enum State { IDLE, CHASE, ATTACK }

@export var speed: float = 120.0
@export var detection_range: float = 600.0
@export var attack_range: float = 40.0
@export var attack_cooldown: float = 1.5
@export var luck: float = 0.0
@export var max_health: float = 100.0
@export var xp_value: float = 10.0
@export var model_path := "res://assets/3d/quaternius/characters/Zombie_Male.gltf"
@export var model_scale := 0.67

var _state := State.IDLE
var _target: Node2D
var _cooldown := 0.0
var _health: float


func _ready() -> void:
	_health = max_health
	_target = get_tree().get_first_node_in_group(&"player")
	add_to_group("enemies")
	$EnemyViewport/Enemy3D.set_model(model_path, model_scale)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	_update_state()
	_act()
	move_and_slide()
	_update_visual()


func _update_visual() -> void:
	var visual = $EnemyViewport/Enemy3D
	visual.set_moving(velocity != Vector2.ZERO)
	if velocity != Vector2.ZERO:
		visual.set_facing(velocity.angle())


func state() -> State:
	return _state


func set_target(node: Node2D) -> void:
	_target = node


func take_damage(amount: float) -> void:
	_health -= amount
	if _health <= 0.0:
		died.emit()
		var player := get_tree().get_first_node_in_group(&"player")
		if player != null and player.has_method("on_enemy_killed"):
			player.on_enemy_killed(global_position)
		var orb := XP_ORB.instantiate()
		orb.xp_value = xp_value
		get_tree().current_scene.add_child(orb)
		orb.global_position = global_position
		orb.scatter()
		queue_free()


func _update_state() -> void:
	if not is_instance_valid(_target):
		_state = State.IDLE
		return

	var distance := global_position.distance_to(_target.global_position)
	if distance <= attack_range:
		_state = State.ATTACK
	elif distance <= detection_range:
		_state = State.CHASE
	else:
		_state = State.IDLE


func _act() -> void:
	match _state:
		State.CHASE:
			velocity = global_position.direction_to(_target.global_position) * speed
		State.ATTACK:
			velocity = Vector2.ZERO
			_attack()
		State.IDLE:
			velocity = Vector2.ZERO


func _attack() -> void:
	if _cooldown > 0.0:
		return
	_cooldown = attack_cooldown
	if _target.has_method("take_hit"):
		_target.take_hit(luck)
	hit_player.emit()
