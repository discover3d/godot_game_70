class_name Dice
extends Resource

@export_range(1, 100) var amount: int
@export var d: int = 10
##if positive - it's advatage,
##if negative - it's disadvantage
@export_range(-1, 1) var advantage: int

var roll_log: String
var rolled: int = -1 :
	get:
		if rolled == -1:
			roll()
		return rolled

func _to_string():
	if d < 0:
		return " - " + str(amount) + "d" + str(abs(d))
	return " + " + str(amount) + "d" + str(d)

func roll():
	roll_log = ""
	rolled = 0
	for i in range(amount):
		roll_log += " + " if d > 0 else " - "
		if advantage == 0:
			var n = rng.roll(d)
			roll_log += str(abs(n))
			rolled += n
		elif advantage > 0:
			var n1 = rng.roll(d)
			var n2 = rng.roll(d)
			var s1 = ">" + str(abs(n1)) + "<" if n1 > n2 else str(abs(n1))
			var s2 = ">" + str(abs(n2)) + "<" if n2 > n1 else str(abs(n2))
			roll_log += "(" + s1 + "|" + s2 + ")"
			rolled += max(n1, n2)
		else:
			var n1 = rng.roll(d)
			var n2 = rng.roll(d)
			var s1 = ">" + str(abs(n1)) + "<" if n1 < n2 else str(abs(n1))
			var s2 = ">" + str(abs(n2)) + "<" if n2 < n1 else str(abs(n2))
			roll_log += "(" + s1 + "|" + s2 + ")"
			rolled += min(n1, n2)
	print(roll_log)
