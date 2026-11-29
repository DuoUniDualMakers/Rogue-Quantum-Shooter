extends GutTest

const FastScene := preload("res://scenes/enemies/enemy_fast.tscn")
const BasicScene := preload("res://scenes/enemies/enemy_basic.tscn")


func test_fast_is_quicker_and_frailer_than_basic() -> void:
	var fast = add_child_autofree(FastScene.instantiate())
	var basic = add_child_autofree(BasicScene.instantiate())

	assert_gt(fast.speed, basic.speed)
	assert_lt(fast.max_health, basic.max_health)
	assert_lt(fast.model_scale, basic.model_scale)
