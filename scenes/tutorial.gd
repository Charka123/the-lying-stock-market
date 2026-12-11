extends Control

# Welcome only: prices and trading remain static.
const WELCOME_STEPS: Array[Dictionary] = [
	{"text": "Hey! I'm Artie. Welcome to the stock market! Your goal is simple: buy shares at a lower price and sell them at a higher price.", "target": ""},
	{"text": "Up here is your liquid cash: the money you can spend on shares. You're starting with $10,000.00.", "target": "Header/Money/Cash"},
	{"text": "Below that is the value of your shares. You don't own any yet, so your asset value is $0.00. This changes as you buy shares and their prices move.", "target": "Header/Money/Assets"},
	{"text": "We'll practice with two stocks: Tutorial Stock A and Tutorial Stock B. Both start at $10.00. That's our introduction for now!", "target": "Rows"},
]

var welcome_step: int = 0
var welcome_finished: bool = false

func _ready() -> void:
	$Welcome/Bubble/Content/Controls/Next.pressed.connect(_next_step)
	$Welcome/Bubble/Content/Controls/Back.pressed.connect(_previous_step)
	resized.connect(_update_spotlight)
	_show_step()
	_update_spotlight.call_deferred()

func _show_step() -> void:
	$Welcome/Bubble/Content/Speech.text = WELCOME_STEPS[welcome_step].text
	$Welcome/Bubble/Content/Controls/Progress.text = "%d / %d" % [welcome_step + 1, WELCOME_STEPS.size()]
	$Welcome/Bubble/Content/Controls/Back.disabled = welcome_step == 0
	$Welcome/Bubble/Content/Controls/Next.text = "Got it" if welcome_step == WELCOME_STEPS.size() - 1 else "Next"
	$Welcome/Bubble/Content/Controls/Next.grab_focus()
	_update_spotlight()

func _next_step() -> void:
	if welcome_step < WELCOME_STEPS.size() - 1:
		welcome_step += 1
		_show_step()
	else:
		welcome_finished = true
		$Welcome.hide()
		$MenuButton.grab_focus()

func _previous_step() -> void:
	welcome_step = maxi(0, welcome_step - 1)
	_show_step()

func _update_spotlight() -> void:
	if not is_node_ready() or welcome_finished:
		return
	var target_path: String = WELCOME_STEPS[welcome_step].target
	var material: ShaderMaterial = $Welcome/Dim.material
	material.set_shader_parameter("highlight_enabled", not target_path.is_empty())
	$Welcome/Highlight.visible = not target_path.is_empty()
	if target_path.is_empty():
		return
	var target: Control = get_node(target_path)
	var rect: Rect2 = target.get_global_rect().grow(6.0)
	$Welcome/Highlight.position = rect.position
	$Welcome/Highlight.size = rect.size
	material.set_shader_parameter("highlight_rect", Vector4(rect.position.x / size.x, rect.position.y / size.y, rect.end.x / size.x, rect.end.y / size.y))

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
