class_name ExitGate
extends Node2D

signal player_entered

const ARROW_OFFSET := Vector2(0, -70)
const ARROW_HIDE_DISTANCE := 120.0

@onready var _arrow: Node2D = $Arrow
@onready var _glow: TextureRect = $Glow

var _player: Node2D


func _ready() -> void:
	add_to_group("gates")
	_player = get_tree().get_first_node_in_group(&"player")
	_arrow.visible = _player != null


func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		_arrow.visible = false
		return
	_arrow.global_position = _player.global_position + ARROW_OFFSET
	_arrow.rotation = (global_position - _arrow.global_position).angle()
	_arrow.visible = global_position.distance_to(_player.global_position) > ARROW_HIDE_DISTANCE
	_glow.modulate.a = 0.3 + 0.12 * (sin(Time.get_ticks_msec() * 0.003) * 0.5 + 0.5)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		player_entered.emit()
