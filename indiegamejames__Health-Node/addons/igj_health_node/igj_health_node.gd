@tool
extends EditorPlugin

func _enter_tree():
	add_custom_type("Health", "Node", preload("res://addons/igj_health_node/igj_health.gd"), preload("res://addons/igj_health_node/igj_health_node.png"))

func _exit_tree():
	remove_custom_type("Health")
