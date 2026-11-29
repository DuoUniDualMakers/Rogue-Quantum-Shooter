class_name EnemyShooter
extends EnemyBasic

const BULLET_SCENE := preload("res://scenes/enemies/enemy_bullet.tscn")
const KEEP_DISTANCE := 350.0
const FAR_DISTANCE := 550.0

@export var fire_cooldown := 2.0


func _update_state() -> void:
	if not is_instance_valid(_target):
		_state = State.IDLE
		return

	var distance := global_position.distance_to(_target.global_position)
	if distance <= FAR_DISTANCE:
		_state = State.ATTACK
	else:
		_state = State.CHASE


func _act() -> void:
	if not is_instance_valid(_target):
		velocity = Vector2.ZERO
		return

	var distance := global_position.distance_to(_target.global_position)
	var direction := global_position.direction_to(_target.global_position)
	match _state:
		State.ATTACK:
			if distance < KEEP_DISTANCE:
				velocity = -direction * speed
			else:
				velocity = Vector2.ZERO
			_attack()
		State.CHASE:
			velocity = direction * speed
		_:
			velocity = Vector2.ZERO


func _attack() -> void:
	if _cooldown > 0.0:
		return
	_cooldown = fire_cooldown
	var bullet = BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.setup(global_position, global_position.direction_to(_target.global_position))


func _update_visual() -> void:
	var visual = $EnemyViewport/Enemy3D
	visual.set_moving(velocity != Vector2.ZERO)
	if is_instance_valid(_target):
		visual.set_facing((_target.global_position - global_position).angle())
