extends Node

@onready var rng: = RandomNumberGenerator.new()

@rpc("authority", "call_local", "reliable")
func set_rng(new_rng: RandomNumberGenerator):
	self.rng = new_rng

func roll(d: int) -> int:
	if d < 0:
		return rng.randi_range(d, -1)
	return rng.randi_range(1, d)
