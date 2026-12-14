extends Control

const SessionSave = preload("res://scenes/session_save.gd")

func _ready() -> void:
	get_tree().paused = true
	$Buttons/NewSession.grab_focus()
	$Buttons/Load.disabled = SessionSave.read().is_empty()
	$Buttons/Load.tooltip_text = "No saved session available" if $Buttons/Load.disabled else "Resume saved session"
	$Buttons/Load.pressed.connect(_on_load_pressed)

func _on_new_session_pressed() -> void:
	get_tree().paused = false
	scene_manager.switch_scene(scene_manager.SceneName.MAIN)

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_load_pressed() -> void:
	var state: Dictionary = SessionSave.read()
	if state.is_empty():
		$Buttons/Load.disabled = true
		return
	get_tree().set_meta("session_to_load", state)
	get_tree().paused = false
	scene_manager.switch_scene(scene_manager.SceneName.MAIN)

func _on_tutorial_pressed() -> void:
	get_tree().paused = false
	scene_manager.switch_scene(scene_manager.SceneName.TUTORIAL)
