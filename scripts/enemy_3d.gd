extends Node3D

const MODEL_YAW_OFFSET := PI / 2.0

var _model: Node3D
var _anim: AnimationPlayer


func set_model(model_path: String, model_scale: float) -> void:
	if _model:
		_model.queue_free()
	_model = load(model_path).instantiate()
	add_child(_model)
	_model.scale = Vector3.ONE * model_scale
	_anim = _model.get_node("AnimationPlayer")
	_anim.play("Idle")


func set_moving(is_moving: bool) -> void:
	if _anim == null:
		return
	var target := "Run" if is_moving else "Idle"
	if _anim.current_animation != target:
		_anim.play(target)


func set_facing(angle_2d: float) -> void:
	if _model:
		_model.rotation.y = MODEL_YAW_OFFSET - angle_2d
