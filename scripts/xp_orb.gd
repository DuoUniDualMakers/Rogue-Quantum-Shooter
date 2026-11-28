class_name XpOrb
extends Area2D

const MAGNET_RANGE := 150.0
const MAGNET_ACCEL := 1400.0
const POP_SPEED := 220.0
const DRAG := 320.0

@export var xp_value := 10.0

var _velocity := Vector2.ZERO
var _target: Node2D


func _ready() -> void:
	add_to_group("xp_orbs")
	body_entered.connect(_on_body_entered)
	_target = get_tree().get_first_node_in_group(&"player")


func scatter() -> void:
	_velocity = Vector2.RIGHT.rotated(randf_range(0.0, TAU)) * randf_range(POP_SPEED * 0.5, POP_SPEED)


func _physics_process(delta: float) -> void:
	if is_instance_valid(_target):
		var to_player := _target.global_position - global_position
		var distance := to_player.length()
		if distance <= MAGNET_RANGE and distance > 0.001:
			var strength := 1.0 - distance / MAGNET_RANGE + 0.35
			_velocity += to_player.normalized() * MAGNET_ACCEL * strength * delta
	_velocity = _velocity.move_toward(Vector2.ZERO, DRAG * delta)
	global_position += _velocity * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_xp"):
		body.collect_xp(xp_value)
		queue_free()
