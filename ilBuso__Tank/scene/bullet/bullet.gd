extends Area2D

@export var bullet_speed: float

func _physics_process(delta):
	position += transform.x * bullet_speed * delta

func _on_area_entered(area):
	if(area.is_in_group("tank")):
		area.queue_free()
	else:
		queue_free()
