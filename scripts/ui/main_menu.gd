extends Control

const RESOLUTIONS := [Vector2i(1152, 648), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)]
const MENU_MUSIC := preload("res://assets/music/looool.wav")

@onready var _main_panel: Control = $MainPanel
@onready var _settings_panel: Control = $SettingsPanel
@onready var _play_button: Button = $MainPanel/PlayButton
@onready var _volume_slider: HSlider = $SettingsPanel/Content/VolumeRow/VolumeSlider
@onready var _resolution_option: OptionButton = $SettingsPanel/Content/ResolutionRow/ResolutionOption
@onready var _skin_option: OptionButton = $SettingsPanel/Content/SkinRow/SkinOption
@onready var _fullscreen_check: CheckBox = $SettingsPanel/Content/FullscreenCheck
@onready var _auto_fire_check: CheckBox = $SettingsPanel/Content/AutoFireCheck

var _menu_music: AudioStreamPlayer


func _ready() -> void:
	$MainPanel/PlayButton.pressed.connect(_on_play_pressed)
	$MainPanel/TutorialButton.pressed.connect(_on_tutorial_pressed)
	$MainPanel/SettingsButton.pressed.connect(show_panel.bind("settings"))
	$MainPanel/ExitButton.pressed.connect(_on_exit_pressed)
	$SettingsPanel/Content/SettingsBack.pressed.connect(show_panel.bind("main"))

	for res in RESOLUTIONS:
		_resolution_option.add_item("%d x %d" % [res.x, res.y])
	_resolution_option.select(RESOLUTIONS.find(Settings.resolution))

	var skin_names: Array = Settings.SKINS.keys()
	for skin_name in skin_names:
		_skin_option.add_item(skin_name)
	_skin_option.select(skin_names.find(_current_skin_name()))

	_volume_slider.value = Settings.master_volume
	_fullscreen_check.button_pressed = Settings.fullscreen
	_auto_fire_check.button_pressed = Settings.auto_fire

	_volume_slider.value_changed.connect(_on_volume_changed)
	_resolution_option.item_selected.connect(_on_resolution_selected)
	_skin_option.item_selected.connect(_on_skin_selected)
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	_auto_fire_check.toggled.connect(_on_auto_fire_toggled)

	show_panel("main")

	_menu_music = AudioStreamPlayer.new()
	var stream: AudioStreamWAV = MENU_MUSIC.duplicate()
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_menu_music.stream = stream
	_menu_music.volume_db = -8.0
	_menu_music.bus = "Master"
	add_child(_menu_music)
	_menu_music.play()

	_play_button.grab_focus()


func show_panel(panel_name: String) -> void:
	_main_panel.visible = panel_name == "main"
	_settings_panel.visible = panel_name == "settings"


func _on_play_pressed() -> void:
	LevelMain.level_index = 0
	RunData.reset()
	PowerUps.reset()
	LevelMain.level_index = 0
	Weapons.equipped = Weapons.PISTOL
	Weapons.owned = [Weapons.PISTOL]
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_tutorial_pressed() -> void:
	LevelMain.level_index = 0
	Weapons.equipped = Weapons.PISTOL
	Weapons.owned = [Weapons.PISTOL]
	get_tree().change_scene_to_file("res://scenes/levels/tutorial_level.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_volume_changed(value: float) -> void:
	Settings.master_volume = value
	Settings.apply()
	Settings.save_settings()


func _on_resolution_selected(index: int) -> void:
	Settings.resolution = RESOLUTIONS[index]
	Settings.apply()
	Settings.save_settings()


func _current_skin_name() -> String:
	for skin_name in Settings.SKINS:
		if Settings.SKINS[skin_name] == Settings.selected_skin:
			return skin_name
	return ""


func _on_skin_selected(index: int) -> void:
	Settings.selected_skin = Settings.SKINS.values()[index]
	Settings.save_settings()


func _on_fullscreen_toggled(toggled: bool) -> void:
	Settings.fullscreen = toggled
	Settings.apply()
	Settings.save_settings()


func _on_auto_fire_toggled(toggled: bool) -> void:
	Settings.auto_fire = toggled
	Settings.save_settings()
