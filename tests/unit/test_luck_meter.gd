extends GutTest

const MARGIN := 0.0001

var _meter: LuckMeter


func before_each() -> void:
	_meter = LuckMeter.new()


func test_starts_empty() -> void:
	assert_almost_eq(_meter.angle, 0.0, MARGIN)
	assert_almost_eq(_meter.ratio(), 0.0, MARGIN)


func test_kill_adds_base_reward() -> void:
	_meter.add_kill(500.0, 5.0)

	assert_almost_eq(_meter.angle, LuckMeter.KILL_REWARD, MARGIN)


func test_close_kill_gives_bonus() -> void:
	_meter.add_kill(50.0, 5.0)

	assert_almost_eq(_meter.angle, LuckMeter.KILL_REWARD * (1.0 + LuckMeter.CLOSE_BONUS), MARGIN)


func test_quick_kill_gives_bonus() -> void:
	_meter.add_kill(500.0, 1.0)

	assert_almost_eq(_meter.angle, LuckMeter.KILL_REWARD * (1.0 + LuckMeter.QUICK_BONUS), MARGIN)


func test_close_and_quick_kill_bonuses_stack() -> void:
	_meter.add_kill(50.0, 1.0)

	assert_almost_eq(
		_meter.angle,
		LuckMeter.KILL_REWARD * (1.0 + LuckMeter.CLOSE_BONUS + LuckMeter.QUICK_BONUS),
		MARGIN
	)


func test_reaching_pi_triggers_flip_and_resets() -> void:
	watch_signals(_meter)

	_meter.add(LuckMeter.MAX_ANGLE)

	assert_signal_emitted(_meter, "filled")
	assert_almost_eq(_meter.angle, 0.0, MARGIN)


func test_ratio_tracks_angle() -> void:
	_meter.add(1.0)

	assert_almost_eq(_meter.ratio(), 1.0 / PI, MARGIN)


func test_no_decay_within_grace_period() -> void:
	_meter.add(1.0)
	_meter.decay(1.0)

	assert_almost_eq(_meter.angle, 1.0, MARGIN)


func test_decay_after_grace_period() -> void:
	_meter.add(1.0)
	_meter.decay(3.0)

	assert_almost_eq(_meter.angle, 1.0 - 3.0 * LuckMeter.DECAY_RATE, MARGIN)


func test_kill_resets_grace_period() -> void:
	_meter.add(1.0)
	_meter.add_kill(500.0, 5.0)
	_meter.decay(1.0)

	assert_almost_eq(_meter.angle, 1.0 + LuckMeter.KILL_REWARD, MARGIN)


func test_decay_stops_at_zero() -> void:
	_meter.add(0.05)
	_meter.decay(10.0)

	assert_almost_eq(_meter.angle, 0.0, MARGIN)


func test_reset_clears_angle() -> void:
	_meter.add(1.5)
	_meter.reset()

	assert_almost_eq(_meter.angle, 0.0, MARGIN)
	assert_almost_eq(_meter.ratio(), 0.0, MARGIN)
