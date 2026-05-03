class_name Resists
extends Resource

##dictionary of pairs "type": int (resist_in_%)
@export var composition: Dictionary

func apply(damage: Damage) -> Damage:
	var output: Damage = damage.duplicate()
	for type in damage.composition:
		if composition.has(type):
			var mult: float = 1.0 - (composition[type] / 100.0)
			for dice in output.composition[type].dices:
				dice.d = ceili(dice.d * mult)
	return output
