class_name RunData
extends RefCounted

static var xp: float = 0.0
static var level: int = 1
static var xp_needed: float = 25.0
static var x_gate_charges: int = 5

static func reset() -> void:
	xp = 0.0
	level = 1
	xp_needed = 25.0
	x_gate_charges = 5
