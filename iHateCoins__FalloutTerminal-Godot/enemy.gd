extends Node
class_name CombatEnemy

signal enemy_defeated

var display_name: String = "Raider"
var hp: int = 20
var max_hp: int = 20
var damage: int = 5

func is_alive() -> bool:
	return hp > 0

func take_damage(amount: int) -> void:
	hp = max(0, hp - amount)
	if hp == 0:
		emit_signal("enemy_defeated")

func attack_player(player: Player) -> void:
	player.take_damage(damage)
