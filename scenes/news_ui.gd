class_name news_ui

static var root: VBoxContainer

static var panels: Array[PanelContainer]

static var source_labels: Array[Label]
static var message_labels: Array[Label]

static func init(_root: VBoxContainer) -> void:
	root = _root
	source_labels.clear()
	message_labels.clear()
	
	panels.assign(root.get_children())
	
	for i: int in range(globals.NUM_NEWS_PANELS):
		source_labels.append(panels[i].get_node('HBoxContainer/MarginContainer/Label'))
		message_labels.append(panels[i].get_node('HBoxContainer/Label'))

static func hide() -> void:
	root.visible = false
	
	stats.is_news = false

static func show() -> void:
	root.visible = true
	
	for i: int in range(globals.NUM_NEWS_PANELS):
		panels[i].visible = main_ui.progress_bar.value >= globals.NEWS_TIMES[i]
	
	stats.is_news = true

static func update(i: int) -> void:
	match globals.news[i][0]:
		globals.Source.A:
			source_labels[i].text = 'Source\nA'
		globals.Source.B:
			source_labels[i].text = 'Source\nB'
		globals.Source.C:
			source_labels[i].text = 'Source\nC'
		globals.Source.D:
			source_labels[i].text = 'Source\nD'
		globals.Source.E:
			source_labels[i].text = 'Source\nE'
	
	message_labels[i].text = globals.news[i][1]

static func reset_day() -> void:
	for panel: PanelContainer in panels:
		panel.hide()
	for label: Label in source_labels + message_labels:
		label.text = ""
