extends CharacterBody2D

signal property_changed(new_value)

@export var wander_radius: int = 80 : set = set_wander_radius
@export var wander_time = 1
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

const SPEED: Vector2 =  Vector2(-60, -60)
var target_position: Vector2
var time_since_last_change: float = 0.0
var state = Constants.IDLE
var following_player: Node2D = null

func set_wander_radius(value: int) -> void:
	if wander_radius != value:
		wander_radius = value
		emit_signal("property_changed", wander_radius)

func _ready():
	target_position = position
	emit_signal("property_changed", wander_radius)

func _process(delta: float) -> void:
	time_since_last_change += delta
	
	if time_since_last_change >= wander_time and state != Constants.FOLLOWING_PLAYER:
		change_direction()
		time_since_last_change = 0.0
		state = Constants.WANDERING
		
	if state == Constants.IDLE:
		animated_sprite.play("idle")
	elif state == Constants.WANDERING or state == Constants.FOLLOWING_PLAYER:
		animated_sprite.play("moving")
		
	if following_player:
		target_position = following_player.position
		
	var direction = (position - target_position).normalized()
	velocity = direction * SPEED * delta
	
	look_at(global_position + velocity)

func _physics_process(delta: float) -> void:
	if move_and_collide(velocity) and state == Constants.WANDERING:
		time_since_last_change = wander_time - 1
		state = Constants.IDLE
	
	
func change_direction() -> void:
	# Generate a random point within the patrol radius
	var random_offset = Vector2(randf_range(-wander_radius, wander_radius), randf_range(-wander_radius, wander_radius))
	target_position = position + random_offset

	# Clamp the target position to ensure it stays within the patrol radius
	if (target_position - position).length() > wander_radius:
		target_position = position + (target_position - position).normalized() * wander_radius

func follow_player(player: Node2D) -> void:
	target_position = player.position

func set_state(new_state: String):
	state = new_state

func set_following_player(player: Node2D):
	following_player = player
