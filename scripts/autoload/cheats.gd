extends Node


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F7:
				_give_weapon(Weapons.SHOTGUN)


func _give_weapon(weapon: Dictionary) -> void:
	if Weapons.owned.has(weapon):
		return
	Weapons.add_weapon(weapon)
	var player := get_tree().get_first_node_in_group(&"player")
	if player != null and player.has_method("add_weapon"):
		player.add_weapon(weapon)
