# GameManager.gd
extends Node
const Player = preload("res://player.gd")  # Make sure this points to your player script
const CombatEnemy = preload("res://enemy.gd")
 
var player: Player = null  # This is what main.gd needs
var enemy: CombatEnemy

enum GameState { CHARACTER_CREATION, MAIN_UI }
enum Turn { PLAYER, ENEMY }

var current_state: GameState = GameState.CHARACTER_CREATION
var player_data: Dictionary = {}  # Stores finalized character info
var current_turn: Turn = Turn.PLAYER

func _ready():
	load_scene("res://charactercreation.tscn")
	player = GameManager.player
	enemy = Enemy.new()
	add_child(enemy)
	
	enemy.enemy_defeated.connect(_on_enemy_defeated)
	
	take_turn()

func set_state(new_state: GameState) -> void:
	current_state = new_state
	print("Game state changed to:", current_state)

func load_scene(scene_path: String) -> void:
	var scene = load(scene_path).instantiate()
	get_tree().root.call_deferred("add_child", scene)
	
	# Optional: remove old scene (for scene transition cleanup)
	for child in get_tree().root.get_children():
		if child != scene and child != self:
			child.queue_free()

func begin_gameplay(player_info: Dictionary) -> void:
	player = Player.new()
	player.player_name = player_info["name"]
	player.set_traits(player_info["traits"])
	player_data = player_info  # still keep this if you're using it anywhere else
	set_state(GameState.MAIN_UI)
	load_scene("res://main.tscn")

func take_turn():
	if current_turn == Turn.PLAYER:
		# Wait for player input (hooked to button in UI)
		pass
	else:
		enemy.attack_player(player)
		current_turn = Turn.PLAYER
		take_turn()
		
func player_attack():
	if current_turn != Turn.PLAYER:
		return

	var damage = randi_range(player.get_melee_min(), player.get_melee_max())
	enemy.take_damage(damage)

	current_turn = Turn.ENEMY
	take_turn()
	
func _on_enemy_defeated():
	print("Enemy defeated!")
	# TODO: Reward EXP or loot here
