extends Node3D

const GUN_ORBIT_RADIUS := 1.6
const GUN_HEIGHT := 0.75
const GUN_SCALE := 0.10
const GUN_YAW := -PI / 2.0
const MODEL_SCALE := 0.67
const MODEL_YAW_OFFSET := PI / 2.0

const GUN_SLOT_DEGREES := [0.0, 180.0, 30.0, 150.0, -30.0, 210.0]

var _model: Node3D
var _anim: AnimationPlayer
var _guns: Array = []


func set_skin(model_path: String) -> void:
	if _model:
		_model.queue_free()
	_model = load(model_path).instantiate()
	add_child(_model)
	_model.scale = Vector3.ONE * MODEL_SCALE
	_anim = _model.get_node("AnimationPlayer")
	_anim.play("Idle")


func add_gun(gun_path: String, slot_index: int, yaw: float = 0.0, scale_mult: float = 1.0) -> void:
	var slot := deg_to_rad(GUN_SLOT_DEGREES[slot_index])
	var pivot := Node3D.new()
	pivot.rotation.y = MODEL_YAW_OFFSET - slot
	add_child(pivot)
	var gun: Node3D = load(gun_path).instantiate()
	pivot.add_child(gun)
	gun.position = Vector3(0, GUN_HEIGHT, GUN_ORBIT_RADIUS)
	gun.rotation.y = GUN_YAW + yaw
	gun.scale = Vector3.ONE * GUN_SCALE * scale_mult
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.19, 0.22)
	mat.metallic = 0.7
	mat.roughness = 0.35
	_apply_gun_material(gun, mat)
	_guns.append({"node": gun, "slot": slot, "yaw": yaw})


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
	for g in _guns:
		g.node.rotation.y = GUN_YAW + g.yaw + wrapf(g.slot - angle_2d, -PI, PI)
