extends Node

const PISTOL := {
	"name": "Pistol",
	"texture": preload("res://assets/images/gun/pistol.png"),
	"mesh": "res://assets/3d/quaternius/guns/Pistol.fbx",
	"fire_rate": 0.15,
	"damage": 10.0,
	"yaw": 0.0,
	"scale_mult": 1.0,
}

const SHOTGUN := {
	"name": "Shotgun",
	"texture": preload("res://assets/images/gun/shotgun.png"),
	"mesh": "res://assets/3d/quaternius/guns/Shotgun.fbx",
	"fire_rate": 0.8,
	"damage": 40.0,
	"yaw": -PI / 2.0,
	"scale_mult": 3.0,
}

var equipped: Dictionary = PISTOL
var owned: Array = [PISTOL]


func add_weapon(weapon: Dictionary) -> void:
	if not owned.has(weapon):
		owned.append(weapon)
