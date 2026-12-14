extends RefCounted

class_name ui_sound

# Keep short UI sounds alive when a button changes scenes.
static func play(tree: SceneTree, stream: AudioStream) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
