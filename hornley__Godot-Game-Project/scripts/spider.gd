extends CharacterBody2D

var speed = 100  # move speed in pixels/sec
@onready var animated_sprite: AnimatedSprite2D = $Marker2D/AnimatedSprite2D

func _physics_process(delta: float) -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if direction.x == 0 and direction.y == 0:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("run")
	
	velocity = direction * speed

	move_and_slide()
