extends Node

const SETTINGS_PATH := "user://settings.cfg"

const SKINS := {
	"Soldier": "Soldier_Male",
	"Ninja": "Ninja_Male",
	"Suit": "Suit_Male",
	"Cowboy": "Cowboy_Male",
}

var master_volume := 1.0
var fullscreen := false
var resolution := Vector2i(1152, 648)
var auto_fire := false
var selected_skin := "Soldier_Male"


func hero_model_path() -> String:
	return "res://assets/3d/quaternius/characters/%s.gltf" % selected_skin


func _ready() -> void:
	load_settings()
	apply()


func load_settings(path: String = SETTINGS_PATH) -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	master_volume = config.get_value("audio", "master_volume", master_volume)
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	resolution = config.get_value("display", "resolution", resolution)
	auto_fire = config.get_value("gameplay", "auto_fire", auto_fire)
	selected_skin = config.get_value("gameplay", "selected_skin", selected_skin)


func save_settings(path: String = SETTINGS_PATH) -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "resolution", resolution)
	config.set_value("gameplay", "auto_fire", auto_fire)
	config.set_value("gameplay", "selected_skin", selected_skin)
	config.save(path)


func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(resolution)
