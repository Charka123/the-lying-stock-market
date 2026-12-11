extends Control

class_name breaking_news_ui

static var news_backdrop: ColorRect

static var root: PanelContainer

static var close_button: Button

static var source_label: Label
static var message_label: Label

static func init(stock_list: Control) -> void:
	news_backdrop = stock_list.get_node('NewsBackdrop')
	
	root = stock_list.get_node('BreakingNews')
	
	close_button = root.get_node('VBoxContainer/HBoxContainer/Button')
	
	source_label = root.get_node('VBoxContainer/HBoxContainer2/MarginContainer/Label')
	message_label = root.get_node('VBoxContainer/HBoxContainer2/MarginContainer2/Label')

static func _hide() -> void:
	root.hide()
	news_backdrop.hide()
	for button: Button in main_ui.buy_buttons + main_ui.sell_buttons:
		button.disabled = false
	main_ui.rows.process_mode = Node.PROCESS_MODE_INHERIT
	main_ui.navigation.process_mode = Node.PROCESS_MODE_INHERIT
	globals.tree.paused = stats.curr_stock_idx != -1

static func _show(i: int) -> void:
	root.show()
	news_backdrop.show()
	globals.tree.paused = true
	for button: Button in main_ui.buy_buttons + main_ui.sell_buttons:
		button.disabled = true
	main_ui.rows.process_mode = Node.PROCESS_MODE_DISABLED
	main_ui.navigation.process_mode = Node.PROCESS_MODE_DISABLED
	if news_ui.root.visible:
		news_ui.panels[i].visible = true
	set_source_label(i)
	set_message_label(i)
	close_button.grab_focus()

static func set_source_label(i: int) -> void:
	match globals.news[i][0]:
		globals.Source.A:
			source_label.text = 'Source\nA'
		globals.Source.B:
			source_label.text = 'Source\nB'
		globals.Source.C:
			source_label.text = 'Source\nC'
		globals.Source.D:
			source_label.text = 'Source\nD'
		globals.Source.E:
			source_label.text = 'Source\nE'

static func set_message_label(i: int) -> void:
	message_label.text = globals.news[i][1]
