extends GutTest

const TEST_PATH := "user://test_settings.cfg"


func after_each() -> void:
	DirAccess.remove_absolute(TEST_PATH)


func test_apply_does_not_error() -> void:
	Settings.apply()
	assert_true(true)


func test_save_load_round_trip() -> void:
	Settings.master_volume = 0.42
	Settings.fullscreen = true
	Settings.resolution = Vector2i(1600, 900)
	Settings.auto_fire = true
	Settings.save_settings(TEST_PATH)

	Settings.master_volume = 0.0
	Settings.fullscreen = false
	Settings.resolution = Vector2i(1152, 648)
	Settings.auto_fire = false
	Settings.load_settings(TEST_PATH)

	assert_almost_eq(Settings.master_volume, 0.42, 0.0001)
	assert_true(Settings.fullscreen)
	assert_eq(Settings.resolution, Vector2i(1600, 900))
	assert_true(Settings.auto_fire)


func test_load_missing_file_keeps_values() -> void:
	var volume := Settings.master_volume
	Settings.load_settings("user://does_not_exist.cfg")

	assert_almost_eq(Settings.master_volume, volume, 0.0001)
