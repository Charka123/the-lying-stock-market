extends Node

class_name scene_manager

enum SceneName {START, TUTORIAL, MAIN}

static var scenes: Dictionary[SceneName, Node] = {}
static var current_scene: Node = null
static var container: Control = null

static func initialize(scene_container: Control) -> void:
	container = scene_container

static func register_scene(scene_name: SceneName, scene: Control) -> void:
	if scenes.has(scene_name):
		return
	
	scenes[scene_name] = scene
	
	container.add_child(scene)
	
	scene.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	
	scene.hide()
	scene.process_mode = Node.PROCESS_MODE_DISABLED

static func switch_scene(scene_name: SceneName) -> void:
	if not scenes.has(scene_name):
		push_error('Scene not registered: %d' % scene_name)
		return
	
	if current_scene:
		current_scene.hide()
		current_scene.process_mode = Node.PROCESS_MODE_DISABLED
	
	current_scene = scenes[scene_name]
	
	current_scene.show()
	current_scene.process_mode = Node.PROCESS_MODE_INHERIT
