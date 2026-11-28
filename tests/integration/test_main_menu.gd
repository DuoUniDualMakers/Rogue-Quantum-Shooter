extends GutTest

const MainMenuScene := preload("res://scenes/ui/main_menu.tscn")

var _menu


func before_each() -> void:
	_menu = add_child_autofree(MainMenuScene.instantiate())


func test_menu_buttons_exist() -> void:
	assert_not_null(_menu.get_node("MainPanel/PlayButton"))
	assert_not_null(_menu.get_node("MainPanel/TutorialButton"))
	assert_not_null(_menu.get_node("MainPanel/SettingsButton"))
	assert_not_null(_menu.get_node("MainPanel/ExitButton"))


func test_starts_with_main_panel() -> void:
	assert_true(_menu.get_node("MainPanel").visible)
	assert_false(_menu.get_node("TutorialPanel").visible)
	assert_false(_menu.get_node("SettingsPanel").visible)


func test_show_panel_switches_panels() -> void:
	_menu.show_panel("tutorial")
	assert_true(_menu.get_node("TutorialPanel").visible)
	assert_false(_menu.get_node("MainPanel").visible)

	_menu.show_panel("settings")
	assert_true(_menu.get_node("SettingsPanel").visible)
	assert_false(_menu.get_node("TutorialPanel").visible)

	_menu.show_panel("main")
	assert_true(_menu.get_node("MainPanel").visible)
	assert_false(_menu.get_node("SettingsPanel").visible)


func test_settings_controls_exist() -> void:
	assert_not_null(_menu.get_node("SettingsPanel/Content/VolumeRow/VolumeSlider"))
	assert_not_null(_menu.get_node("SettingsPanel/Content/ResolutionRow/ResolutionOption"))
	assert_not_null(_menu.get_node("SettingsPanel/Content/FullscreenCheck"))
	assert_not_null(_menu.get_node("SettingsPanel/Content/AutoFireCheck"))
