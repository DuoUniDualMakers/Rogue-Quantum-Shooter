extends Node

const PISTOL := {
	"name": "Pistol",
	"texture": preload("res://assets/images/gun/pistol.png"),
	"mesh": "res://assets/3d/quaternius/guns/Pistol.fbx",
	"fire_rate": 0.15,
	"damage": 10.0,
}

var equipped: Dictionary = PISTOL
