extends Node

const PISTOL := {
	"name": "Pistol",
	"texture": preload("res://assets/images/gun/pistol.png"),
	"mesh": "res://assets/3d/quaternius/guns/Pistol.fbx",
	"fire_rate": 0.5,
	"damage": 10.0,
	"yaw": 0.0,
	"shake": 5.0,
	"scale_mult": 1.0,
}

const SHOTGUN := {
	"name": "Shotgun",
	"texture": preload("res://assets/images/gun/shotgun.png"),
	"mesh": "res://assets/3d/quaternius/guns/Shotgun.fbx",
	"fire_rate": 0.8,
	"damage": 40.0,
	"pellets": 8,
	"spread_deg": 20.0,
	"shake": 40.0,
	"sound": preload("res://assets/sfx/freesound_community-shotgun-03-38220.mp3"),
	"yaw": -PI / 2.0,
	"scale_mult": 3.0,
}

# BOOTLEG NAMING LESGOOOGO 'XD like the old times of playmarket games XD
const K90 := {
	"name": "K90",
	"texture": null,
	"mesh": "res://assets/3d/quaternius/guns/P90.fbx",
	"fire_rate": 0.1,
	"damage": 20.0,
	"yaw":  -PI / 2.0,
	"shake": 10.0,
	"scale_mult": 2.0,
}

const AVP := {
	"name": "AVP",
	"texture": null,
	"mesh": "res://assets/3d/quaternius/guns/SniperRifle.fbx",
	"yaw": -PI / 2.0,
	"fire_rate": 1,
	"damage": 100.0,
	"shake": 50.0,
	"scale_mult": 3.0,
}

var equipped: Dictionary = PISTOL
var owned: Array = [PISTOL]


func add_weapon(weapon: Dictionary) -> void:
	if not owned.has(weapon):
		owned.append(weapon)
