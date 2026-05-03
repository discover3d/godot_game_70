class_name Damage
extends RefCounted

##dictionary of pairs "type": RandomNumber
var composition: Dictionary


##gives pair min - max
func get_range() -> Array[int]:
	@warning_ignore("shadowed_global_identifier")
	var min: int = 0
	@warning_ignore("shadowed_global_identifier")
	var max: int = 0
	for type in composition:
		min += composition[type].range[0]
		max += composition[type].range[1]
	return [min, max]

##gives range of numbers and list of dices for each component
func _to_string():
	var string: = ""
	for type in composition:
		if Globals.damage_colors.has(type):
			var format_array = [Globals.damage_colors[type].to_html(), type, str(composition[type])]
			string += "[color=#{}]{}: {}[/color]\n".format(format_array, "{}") 
		else:
			string += type + ": " + str(composition[type]) + "\n"
	var minmax: = get_range()
	return str(minmax[0]) + " - " + str(minmax[1]) + "\n" + string

##gives elaborate list of rolls for each type with total number in the end
func roll_log() -> String:
	var string: = ""
	for type in composition:
		if Globals.damage_colors.has(type):
			var format_array = [Globals.damage_colors[type].to_html(), type, str(composition[type].number)]
			string += "[color=#{}]{}: {}[/color]\n".format(format_array, "{}") 
		else:
			string += type + ": " + str(composition[type].number) + "\n"
	string += "total: " + str(total()) + "\n"
	return string

func total() -> int:
	var acc: int = 0
	for type in composition:
		acc += composition[type].number
	return acc

func duplicate() -> Damage:
	var new_damage: Damage = Damage.new()
	for type in composition:
		new_damage.composition[type] = composition[type].duplicate(true)
	return new_damage
