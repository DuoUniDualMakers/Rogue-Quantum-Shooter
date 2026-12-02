
class_name PowerUps
extends RefCounted

# Roguelike level-up boosts: the card definitions, what the player picked this run, and the
# stat helpers that player.gd reads. Picks are static, so they survive the scene reloads
# between levels (same trick as LevelMain.level_index). Call reset() when a new run starts.

const CARDS_PER_LEVEL := 3

# Strength of one stack. If you change these, update the card texts in CARDS too.
const RATE_STEP := 0.2        # +20% fire rate
const DAMAGE_STEP := 0.25     # +25% damage
const PELLET_STEP := 2        # +2 shotgun pellets
const SPEED_STEP := 0.1       # +10% move speed
const LUCK_STEP := 0.1        # +0.1 luck
const XP_GAIN_STEP := 0.25    # +25% xp from orbs
const X_GATE_CHARGES := 1

const GOLD := Color(1.0, 0.9, 0.4, 1.0)
const RED := Color(1.0, 0.45, 0.4, 1.0)
const CYAN := Color(0.35, 0.85, 1.0, 1.0)
const GREEN := Color(0.35, 1.0, 0.62, 1.0)

# id: unique name, also used by the stat helpers below (<weapon>_rate / _damage / _pellets).
# stacks: how many times the card can be taken.
# shotgun, k90, avp: only offered once that weapon is owned.
# unlock: gives the weapon itself.
const CARDS := [
	{
		"id": "pistol_rate", "tag": "PISTOL", "title": "RAPID FIRE",
		"desc": "Pistol fires 20% faster", "color": GOLD, "stacks": 5,
	},
	{
		"id": "pistol_damage", "tag": "PISTOL", "title": "HOLLOW POINT",
		"desc": "Pistol bullets hit 25% harder", "color": GOLD, "stacks": 5,
	},

	# Shotgun cards
	{
		"id": "shotgun_get", "tag": "SHOTGUN", "title": "SHOTGUN",
		"desc": "Unlock the shotgun. Press Q to swap weapons", "color": RED, "stacks": 1,
		"unlock": true,
	},
	{
		"id": "shotgun_rate", "tag": "SHOTGUN", "title": "PUMP ACTION",
		"desc": "Shotgun fires 20% faster", "color": RED, "stacks": 5, "shotgun": true,
	},
	{
		"id": "shotgun_pellets", "tag": "SHOTGUN", "title": "WIDE LOAD",
		"desc": "+2 pellets per shot", "color": RED, "stacks": 5, "shotgun": true,
	},
	{
		"id": "shotgun_damage", "tag": "SHOTGUN", "title": "BUCKSHOT",
		"desc": "Every pellet hits 25% harder", "color": RED, "stacks": 5, "shotgun": true,
	},

	# K90 cards
	{
		"id": "k90_get", "tag": "K90", "title": "K90",
		"desc": "Unlock the K90. Press Q to swap weapons", "color": CYAN, "stacks": 1,
		"unlock": true,
	},
	{
		"id": "k90_rate", "tag": "K90", "title": "OVERDRIVE",
		"desc": "K90 fires 20% faster", "color": CYAN, "stacks": 5, "k90": true,
	},
	{
		"id": "k90_damage", "tag": "K90", "title": "ARMOR PIERCING",
		"desc": "K90 bullets hit 25% harder", "color": CYAN, "stacks": 5, "k90": true,
	},

	# AVP cards
	{
		"id": "avp_get", "tag": "AVP", "title": "AVP",
		"desc": "Unlock the AVP. Press Q to swap weapons", "color": GOLD, "stacks": 1,
		"unlock": true,
	},
	{
		"id": "avp_rate", "tag": "AVP", "title": "QUICK CHAMBER",
		"desc": "AVP fires 20% faster", "color": GOLD, "stacks": 5, "avp": true,
	},
	{
		"id": "avp_damage", "tag": "AVP", "title": "DEADLY PRECISION",
		"desc": "AVP bullets hit 25% harder", "color": GOLD, "stacks": 5, "avp": true,
	},

	# Player upgrades
	{
		"id": "speed", "tag": "BODY", "title": "SWIFT STEP",
		"desc": "Move 10% faster", "color": CYAN, "stacks": 5,
	},
	{
		"id": "luck", "tag": "QUANTUM", "title": "LUCKY CHARM",
		"desc": "+0.1 luck. Enemy hits are less likely to kill you", "color": GREEN, "stacks": 4,
	},
	{
		"id": "xp", "tag": "GROWTH", "title": "XP SURGE",
		"desc": "Orbs give 25% more XP", "color": GREEN, "stacks": 4,
	},
	{
		"id": "x_gate", "tag": "QUANTUM", "title": "X GATE CHARGE",
		"desc": "+1 X Gate charges", "color": GREEN, "stacks": 15,
	},
]

static var taken := {}


static func reset() -> void:
	taken.clear()


static func count(id: String) -> int:
	return int(taken.get(id, 0))


# Random cards the player can still take right now.
static func roll(amount: int = CARDS_PER_LEVEL) -> Array:
	var pool: Array = []
	for card in CARDS:
		if _is_available(card):
			pool.append(card)
	pool.shuffle()
	var picks: Array = []
	for i in mini(amount, pool.size()):
		picks.append(pool[i])
	return picks


static func take(id: String, player: Node) -> void:
	var card: Dictionary = {}
	for c in CARDS:
		if c.id == id:
			card = c
			break

	if card.is_empty() or not _is_available(card):
		return

	taken[id] = count(id) + 1

	# Weapon unlocks
	if id == "shotgun_get":
		_unlock_weapon(Weapons.SHOTGUN, player)

	elif id == "k90_get":
		_unlock_weapon(Weapons.K90, player)

	elif id == "avp_get":
		_unlock_weapon(Weapons.AVP, player)

	# X Gate charges
	if id == "x_gate":
		if player != null and player.has_method("add_x_gate_charges"):
			player.add_x_gate_charges(X_GATE_CHARGES)


# Add a weapon to the player's inventory and equip it.
static func _unlock_weapon(weapon: Dictionary, player: Node) -> void:
	Weapons.add_weapon(weapon)
	Weapons.equipped = weapon

	if player != null and player.has_method("add_weapon"):
		player.add_weapon(weapon)
		player.set_active_gun(Weapons.owned.find(weapon))


# --- Stat helpers used by player.gd ---

static func fire_rate(weapon: Dictionary) -> float:
	var base: float = weapon.fire_rate
	return base / (1.0 + RATE_STEP * count(_key(weapon) + "_rate"))


static func pellets(weapon: Dictionary) -> int:
	return int(weapon.get("pellets", 1)) + PELLET_STEP * count(_key(weapon) + "_pellets")


# Damage of ONE pellet. The weapon's "damage" is split over its base pellets, so extra pellets add damage.
static func pellet_damage(weapon: Dictionary) -> float:
	var per_pellet: float = float(weapon.damage) / float(weapon.get("pellets", 1))
	return per_pellet * (1.0 + DAMAGE_STEP * count(_key(weapon) + "_damage"))


static func speed_mult() -> float:
	return 1.0 + SPEED_STEP * count("speed")


static func luck_bonus() -> float:
	return LUCK_STEP * count("luck")


static func xp_mult() -> float:
	return 1.0 + XP_GAIN_STEP * count("xp")


static func _key(weapon: Dictionary) -> String:
	return str(weapon.get("name", "")).to_lower()


static func _is_available(card: Dictionary) -> bool:
	if count(card.id) >= card.stacks:
		return false

	var has_shotgun: bool = Weapons.owned.has(Weapons.SHOTGUN)
	var has_k90: bool = Weapons.owned.has(Weapons.K90)
	var has_avp: bool = Weapons.owned.has(Weapons.AVP)

	if card.id == "shotgun_get":
		return not has_shotgun
	if card.id == "k90_get":
		return not has_k90
	if card.id == "avp_get":
		return not has_avp

	if card.get("shotgun", false):
		return has_shotgun
	if card.get("k90", false):
		return has_k90
	if card.get("avp", false):
		return has_avp

	return true
