extends Node

var current_level := 1
var gameplay_scene := "res://scenes/gameplay.tscn"

func start_level(id: int) -> void:
	current_level = clampi(id, 1, 20)
	get_tree().change_scene_to_file(gameplay_scene)

func open_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
