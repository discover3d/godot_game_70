extends Panel

@onready var hp_label = $HP
@onready var exp_label = $EXP
@onready var ap_label = $AP
@onready var hp_bar = $HPBar
@onready var exp_bar = $ExpBar
@onready var info_label = $Info

func update_stats(data: Dictionary) -> void:
	print("DEBUG: update_stats called with:", data.keys())

	hp_label.text = "HP: %d/%d" % [data["hp"], data["max_hp"]]
	hp_bar.value = float(data["hp"]) / float(data["max_hp"]) * 100.0
	exp_label.text = "XP: %d/%d" % [data["exp"], data["next_exp"]]
	exp_bar.value = float(data["exp"]) / float(data["next_exp"]) * 100.0
	ap_label.text = "AP: %d" % data["ap"]
	info_label.text = "[b]%s[/b] - Level %d" % [data["name"], data["level"]]
