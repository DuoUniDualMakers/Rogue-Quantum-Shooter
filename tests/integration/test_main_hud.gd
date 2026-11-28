extends GutTest

const MainScene := preload("res://scenes/main.tscn")

var _main: Node2D
var _player
var _hud: Hud


func before_each() -> void:
	_main = add_child_autofree(MainScene.instantiate())
	_player = _main.get_node("Player")
	_hud = _main.get_node("HUD")


func test_hud_starts_with_alive_state() -> void:
	assert_string_contains(_hud.get_node("StateWidget/StateName").text, "ALIVE")


func test_hit_updates_hud() -> void:
	_player.take_hit()

	assert_string_contains(_hud.get_node("StateWidget/StateName").text, "SAFE")


func test_death_shows_game_over_and_stops_player() -> void:
	_player.died.emit()

	assert_true(_hud.get_node("GameOverLabel").visible)
	assert_false(_player.is_physics_processing())


func test_timer_shows_minutes_and_seconds() -> void:
	_hud.update_timer_display(125.0)

	assert_eq(_hud.get_node("TimerChip/TimerValue").text, "2:05")


func test_timer_turns_urgent_when_low() -> void:
	_hud.update_timer_display(5.0)

	assert_eq(_hud.get_node("TimerChip/TimerValue").text, "0:05")
	assert_true(_hud.get_node("TimerChip/TimerValue").has_theme_color_override("font_color"))


func test_xp_widgets_exist() -> void:
	assert_not_null(_hud.get_node("XpBar"))
	assert_not_null(_hud.get_node("XpLevelChip/XpLevelLabel"))


func test_update_xp_fills_bar_and_level_label() -> void:
	_hud.update_xp(5.0, 25.0, 3)

	assert_almost_eq(_hud.get_node("XpBar").value, 20.0, 0.0001)
	assert_eq(_hud.get_node("XpLevelChip/XpLevelLabel").text, "LV 3")


func test_luck_widget_only_visible_in_plus_state() -> void:
	assert_false(_hud.get_node("LuckWidget").visible)

	_hud.show_state(QuantumState.State.MINUS)
	assert_false(_hud.get_node("LuckWidget").visible)

	_hud.show_state(QuantumState.State.PLUS)
	assert_true(_hud.get_node("LuckWidget").visible)

	_hud.show_state(QuantumState.State.ALIVE)
	assert_false(_hud.get_node("LuckWidget").visible)


func test_inventory_slot_counts() -> void:
	assert_eq(_hud.get_node("InventoryWeapons/WeaponsGrid").get_child_count(), 6)
	assert_eq(_hud.get_node("InventoryItems/ItemsGrid").get_child_count(), 10)


func test_first_weapon_slot_has_pistol() -> void:
	assert_not_null(_hud.get_node("InventoryWeapons/WeaponsGrid/WeaponSlot1/PistolIcon"))
	assert_true(_hud.get_node("InventoryWeapons/WeaponsGrid/WeaponSlot2").get_child_count() == 0)


func test_weapon_pickup_fills_inventory_and_gun_slots() -> void:
	Weapons.add_weapon(Weapons.SHOTGUN)
	_player.hud = _hud
	_player.add_weapon(Weapons.SHOTGUN)

	assert_eq(_hud.get_node("InventoryWeapons/WeaponsGrid/WeaponSlot2").get_child_count(), 1)
	assert_eq(_player.hero_3d._guns.size(), 2)
