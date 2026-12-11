extends Control

# This preview deliberately has no simulation or trading logic.
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
