class_name LuckMeter
extends RefCounted

signal changed(angle: float)
signal filled

const EPSILON := 0.000001
const MAX_ANGLE := PI

const KILL_REWARD := 0.35
const CLOSE_RANGE := 180.0
const CLOSE_BONUS := 0.5
const QUICK_KILL_TIME := 2.0
const QUICK_BONUS := 0.25
const DECAY_DELAY := 2.0
const DECAY_RATE := 0.1

var angle := 0.0

var _idle_time := 0.0


func ratio() -> float:
	return angle / MAX_ANGLE


func reset() -> void:
	angle = 0.0
	_idle_time = 0.0
	changed.emit(angle)


func add(amount: float) -> void:
	_idle_time = 0.0
	angle = minf(angle + maxf(amount, 0.0), MAX_ANGLE)
	if angle >= MAX_ANGLE - EPSILON:
		angle = 0.0
		changed.emit(angle)
		filled.emit()
		return
	changed.emit(angle)


func add_kill(distance: float, time_since_last_kill: float) -> float:
	var reward := KILL_REWARD
	if distance <= CLOSE_RANGE:
		reward += KILL_REWARD * CLOSE_BONUS
	if time_since_last_kill <= QUICK_KILL_TIME:
		reward += KILL_REWARD * QUICK_BONUS
	add(reward)
	return reward


func decay(delta: float) -> void:
	_idle_time += delta
	if _idle_time <= DECAY_DELAY or angle <= 0.0:
		return
	angle = maxf(0.0, angle - DECAY_RATE * delta)
	changed.emit(angle)
