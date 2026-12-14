extends Control

@onready var scene_container: Control = $SceneContainer

func _ready() -> void:
	scene_manager.initialize(scene_container)
	
	var start = preload('res://scenes/start_screen.tscn').instantiate()
	var tutorial = preload('res://scenes/tutorial.tscn').instantiate()
	var main = preload('res://scenes/stock_list.tscn').instantiate()
	
	scene_manager.register_scene(scene_manager.SceneName.START, start)
	scene_manager.register_scene(scene_manager.SceneName.TUTORIAL, tutorial)
	scene_manager.register_scene(scene_manager.SceneName.MAIN, main)
	
	scene_manager.switch_scene(scene_manager.SceneName.START)
