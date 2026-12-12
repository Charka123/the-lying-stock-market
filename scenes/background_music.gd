extends AudioStreamPlayer

func _ready() -> void:
	# Keep the music playing through trading, news and pause menus.
	process_mode = Node.PROCESS_MODE_ALWAYS
	var music: AudioStreamMP3 = preload("res://assets/bgm.mp3").duplicate()
	music.loop = true
	stream = music
	play()
