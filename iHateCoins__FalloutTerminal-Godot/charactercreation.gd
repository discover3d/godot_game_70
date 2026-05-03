extends Control
const MAIN_SCENE := preload("res://main.tscn")
const Player = preload("res://player.gd")

var player
var special_stats := {}

@onready var name_input = $CenterContainer/VBoxContainer/nameinput
@onready var continue_button = $CenterContainer2/continue
@onready var points_label = $GridContainer/PointsRemaining

const TOTAL_POINTS := 40

@onready var spin_boxes := {
	"Strength": $GridContainer/StrengthLabel/strspin,
	"Perception": $GridContainer/PerceptionLabel/perspin,
	"Endurance": $GridContainer/EnduranceLabel/endspin,
	"Charisma": $GridContainer/CharismaLabel/chaspin,
	"Intelligence": $GridContainer/IntelligenceLabel/intspin,
	"Agility": $GridContainer/AgilityLabel/agispin,
	"Luck": $GridContainer/LuckLabel/lckspin
}

func _ready():
	for spin in spin_boxes.values():
		spin.min_value = 1
		spin.max_value = 10
		spin.step = 1
		spin.value_changed.connect(_on_stat_changed)
	_on_stat_changed()
	continue_button.pressed.connect(_on_continue_pressed)

func _on_stat_changed(_val = 0):
	var used = 0
	for spin in spin_boxes.values():
		used += spin.value
	var remaining = TOTAL_POINTS - used
	points_label.text = "Points Remaining: %d" % remaining
	continue_button.disabled = remaining != 0

func _on_continue_pressed():
	var name = name_input.text
	var traits = {}
	for stat_name in spin_boxes.keys():
		traits[stat_name] = spin_boxes[stat_name].value

	special_stats = traits
	finish_character_creation(name)

func finish_character_creation(name):
	player = Player.new()
	player.player_name = name
	player.set_traits(special_stats)
	_on_begin_pressed()

func _on_begin_pressed():
	var finalized_data = {
		"name": name_input.text,
		"traits": special_stats
	}
	GameManager.begin_gameplay(finalized_data)
