extends Node
class_name Player

signal stats_updated  # Emitted whenever the player's stats change, so the UI can update

# --- BASE STATS ---
var player_name: String = "Vault Dweller"
var level: int = 1
var player_exp: int = 0
var next_level_exp: int = 100

# --- TRAITS (SPECIAL) ---
# These are set at character creation and used to calculate all derived stats
var traits := {
	"Strength": 5,
	"Perception": 5,
	"Endurance": 5,
	"Charisma": 5,
	"Intelligence": 5,
	"Agility": 5,
	"Luck": 5,
}

# --- DERIVED STATS ---
# These default values are placeholders — they are overwritten by `calculate_derived_stats()`
# Keeping them initialized ensures safe access before traits are set (e.g., in editor or test mode)
var hp: int = 100
var max_hp: int = 100
var ap: int = 5
var dodge_chance: float = 10.0
var ranged_hit_chance: float = 20.0
var melee_hit_chance: float = 60.0
var melee_damage_multi: float = 1.0
var crit_chance: float = 5.0
var expm: float = 1.0
var current_weight: int = 50
var max_weight: int = 100

# --- EQUIPMENT ---
# Simple weapon placeholder for now; eventually might be a proper object or resource
var weapon := {
	"name": "Rusty Pipe",
	"damage": 5
}

# Called during character creation to apply the finalized trait values
func set_traits(new_traits: Dictionary) -> void:
	for key in new_traits:
		if traits.has(key):
			traits[key] = new_traits[key]
	calculate_derived_stats()

# Calculates all derived stats based on SPECIAL traits
# This should be called after traits are set or after a level-up
func calculate_derived_stats():
	max_hp = 50 + (traits["Endurance"] * 5)
	hp = min(hp, max_hp)  # Prevent HP from exceeding new max if Endurance goes down

	ap = 5 + int(traits["Agility"] / 2)
	dodge_chance = traits["Agility"] * 1.5
	ranged_hit_chance = traits["Perception"] * 2.0
	melee_hit_chance = traits["Strength"] * 2.5
	melee_damage_multi = 1.0 + (traits["Strength"] / 10.0)
	crit_chance = traits["Luck"] * 1.5
	expm = 1.0 + (traits["Intelligence"] / 100.0)
	max_weight = 50 + (traits["Strength"] * 5)
	current_weight = 0  # Eventually this should be based on inventory contents

	emit_signal("stats_updated")

# Returns current melee damage range based on strength
func get_melee_min():
	return int(3 * melee_damage_multi)

func get_melee_max():
	return int(5 * melee_damage_multi)

# Adds EXP and handles level-up logic
func gain_exp(amount: int):
	player_exp += amount
	while player_exp >= next_level_exp:
		player_exp -= next_level_exp
		level_up()
	emit_signal("stats_updated")

# Handles level-up stat changes and scaling
func level_up():
	level += 1
	next_level_exp = int(next_level_exp * 1.5)
	traits["Luck"] += 1  # Passive reward for leveling — adjust this rule later if needed
	calculate_derived_stats()

# Reduces HP by a specified amount
func take_damage(amount: int):
	hp = max(0, hp - amount)
	emit_signal("stats_updated")

# Restores HP by a specified amount
func heal(amount: int):
	hp = min(max_hp, hp + amount)
	emit_signal("stats_updated")
