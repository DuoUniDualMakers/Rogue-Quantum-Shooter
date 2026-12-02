extends Node


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F7:
				_give_weapon(Weapons.SHOTGUN)
			KEY_F6:
				_give_weapon(Weapons.PISTOL)


func _give_weapon(weapon: Dictionary) -> void:
	var player := get_tree().get_first_node_in_group(&"player")
	if not Weapons.owned.has(weapon):
		Weapons.add_weapon(weapon)
		if player != null and player.has_method("add_weapon"):
			player.add_weapon(weapon)
	Weapons.equipped = weapon
	if player != null and player.has_method("set_active_gun"):
		player.set_active_gun(Weapons.owned.find(weapon))
