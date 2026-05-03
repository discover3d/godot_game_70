extends Control

var player : Player = null
@onready var info_label = $"Main Horizontal Split/Left Panel/Player Details/NameLevel"

func _ready():
	player = GameManager.player
	if player:
		player.stats_updated.connect(update_ui)
		update_ui()

func set_player(p):
	player = p
	player.stats_updated.connect(update_ui)
	update_ui()

func update_ui():
	if player == null:
		return

	var details = $"Main Horizontal Split/Left Panel/Player Details"
	details.get_node("NameLevel").text = "%s - Level %d" % [player.player_name, player.level]
	details.get_node("HP").text = "HP: %d / %d" % [player.hp, player.max_hp]
	details.get_node("EXP").text = "EXP: %d / %d" % [player.player_exp, player.next_level_exp]
	details.get_node("AP").text = "AP: %d" % player.ap
	details.get_node("HPBar").value = player.hp
	details.get_node("HPBar").max_value = player.max_hp
	details.get_node("ExpBar").value = player.player_exp
	details.get_node("ExpBar").max_value = player.next_level_exp

	var box = details.get_node("derivedstatsbox")
	box.get_node("dodge").text = "Dodge Chance: %d%%" % player.dodge_chance
	box.get_node("rhit").text = "Ranged Hit Chance: %d%%" % player.ranged_hit_chance
	box.get_node("mhit").text = "Melee Hit Chance: %d%%" % player.melee_hit_chance
	box.get_node("mdam").text = "Melee Damage: %d-%d" % [player.get_melee_min(), player.get_melee_max()]
	box.get_node("crit").text = "Critical Chance: %d%%" % player.crit_chance
	box.get_node("expm").text = "EXP Multiplier: x%.2f" % player.expm
	box.get_node("weight").text = "Carry Weight: %d / %d" % [player.current_weight, player.max_weight]
