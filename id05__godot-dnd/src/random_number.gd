class_name RandomNumber
extends Resource

@export var base: int

@export var dices: Array[Dice] :
	set(new_dices):
		dices = new_dices
		force_update()

##minimum and maximum pair
@warning_ignore("shadowed_global_identifier")
var range: Array[int] = []:
	get:
		if range.is_empty():
			@warning_ignore("shadowed_global_identifier")
			var min: int = base
			@warning_ignore("shadowed_global_identifier")
			var max: int = base
			for dice in dices:
				min += dice.amount if dice.d > 0 else dice.amount * dice.d
				max += dice.amount * dice.d if dice.d > 0 else -dice.amount
			range = [min, max]
		return range

var dirty: bool = true
var number: int = 0 :
	get:
		if dirty:
			number = base
			for dice in dices:
				number += dice.rolled
			dirty = false
		return number


func get_log() -> String:
	var string: String = str(base) if base != 0 else ""
	for dice in dices:
			string += dice.roll_log
	return string

func _to_string():
	#TODO: translation
	var string: String = str(base)
	for dice in dices:
		string += str(dice)
	return string


func reroll():
	for dice in dices:
		dice.rolled = 0
	number = 0
	changed.emit()

func force_update():
	dirty = true
	changed.emit()

