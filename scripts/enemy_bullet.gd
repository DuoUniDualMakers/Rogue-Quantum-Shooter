extends Area2D

@export var speed := 350.0
@export var lifetime := 2.5

var _direction := Vector2.RIGHT
var _time := 0.0


func _ready() -> void:
	add_to_group("enemy_bullets")
	body_entered.connect(_on_body_entered)


func setup(start_position: Vector2, shot_direction: Vector2) -> void:
	global_position = start_position
	_direction = shot_direction.normalized()
	rotation = _direction.angle()


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= lifetime:
		queue_free()
		return
	global_position += _direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		if body.has_method("take_hit"):
			body.take_hit()
		queue_free()
	elif body is TileMapLayer or body is StaticBody2D:
		queue_free()
