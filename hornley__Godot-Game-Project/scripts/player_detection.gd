extends Area2D

@export var detection_radius: int

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
var parent_node: Node

func _ready() -> void:
	parent_node = get_parent()
	parent_node.connect("property_changed", get_radius)

func get_radius(value: int):
	detection_radius = value
	if collision_shape != null:
		collision_shape.shape.radius = detection_radius


func _on_body_entered(body: Node2D) -> void:
	parent_node.set_following_player(body)
	parent_node.set_state(Constants.FOLLOWING_PLAYER)


func _on_body_exited(body: Node2D) -> void:
	parent_node.set_following_player(null)
	parent_node.set_state(Constants.IDLE)
