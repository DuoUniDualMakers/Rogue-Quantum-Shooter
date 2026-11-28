extends Node3D

const GUN_ORBIT_RADIUS := 1.1
const GUN_HEIGHT := 0.75
const GUN_SCALE := 0.14
const GUN_YAW := -PI / 2.0
const MODEL_SCALE := 0.67
const MODEL_YAW_OFFSET := PI / 2.0

@onready var _gun_pivot: Node3D = $GunPivot

var _model: Node3D
var _anim: AnimationPlayer
var _gun: Node3D


func set_skin(model_path: String) -> void:
	if _model:
		_model.queue_free()
	_model = load(model_path).instantiate()
	add_child(_model)
	_model.scale = Vector3.ONE * MODEL_SCALE
	_anim = _model.get_node("AnimationPlayer")
	_anim.play("Idle")


func set_gun(gun_path: String) -> void:
	if _gun:
		_gun.queue_free()
	_gun = load(gun_path).instantiate()
	_gun_pivot.add_child(_gun)
	_gun.position = Vector3(0, GUN_HEIGHT, GUN_ORBIT_RADIUS)
	_gun.rotation.y = GUN_YAW
	_gun.scale = Vector3.ONE * GUN_SCALE
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.19, 0.22)
	mat.metallic = 0.7
	mat.roughness = 0.35
	_apply_gun_material(_gun, mat)


func _apply_gun_material(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		node.material_override = mat
	for child in node.get_children():
		_apply_gun_material(child, mat)


func set_moving(is_moving: bool) -> void:
	if _anim == null:
		return
	var target := "Run" if is_moving else "Idle"
	if _anim.current_animation != target:
		_anim.play(target)


func set_facing(angle_2d: float) -> void:
	if _model:
		_model.rotation.y = MODEL_YAW_OFFSET - angle_2d


func set_gun_angle(angle_2d: float) -> void:
	_gun_pivot.rotation.y = MODEL_YAW_OFFSET - angle_2d
