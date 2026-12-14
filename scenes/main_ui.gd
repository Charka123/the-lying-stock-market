extends Control

class_name main_ui

static var price_label: Label
static var value_owned_label: Label

static var progress_bar: ProgressBar

static var cash_label: Label
static var assets_label: Label
static var net_worth_label: Label

static var rows: VBoxContainer

static var stock_price_labels: Array[Label]
static var daily_amount_labels: Array[Label]
static var daily_percent_labels: Array[Label]

static var stock_owned_labels: Array[Label]
static var total_amount_labels: Array[Label]
static var total_percent_labels: Array[Label]

static var buy_buttons: Array[Button]
static var sell_buttons: Array[Button]

static var navigation: VBoxContainer

static var market_button: Button
static var news_button: Button

static var menu_button: Button

static var session_menu: PopupPanel
static var session_save_button: Button
static var session_exit_button: Button
static var session_resume_button: Button
static var session_status_label: Label

static func init(stock_list: Control) -> void:
	price_label = stock_list.get_node('Background/Price')
	value_owned_label = stock_list.get_node('Background/ValueOwned')
	
	progress_bar = stock_list.get_node('Header/DayIndicator/Progress')
	
	cash_label = stock_list.get_node('Header/Money/Cash/Balance')
	assets_label = stock_list.get_node('Header/Money/Assets/Balance')
	net_worth_label = stock_list.get_node('Header/Money/NetWorth/Balance')
	
	rows = stock_list.get_node('Rows')
	
	for row: Node in rows.get_children():
		var columns: Node = row.get_node('Inset/Columns')
		
		stock_price_labels.append(columns.get_node('Price'))
		daily_amount_labels.append(columns.get_node('DailyChange/Amount'))
		daily_percent_labels.append(columns.get_node('DailyChange/Percent'))
		
		stock_owned_labels.append(columns.get_node('Owned'))
		total_amount_labels.append(columns.get_node('TotalChange/Amount'))
		total_percent_labels.append(columns.get_node('TotalChange/Percent'))
		
		buy_buttons.append(columns.get_node('Buy'))
		sell_buttons.append(columns.get_node('Sell'))
	
	navigation = stock_list.get_node('Navigation')
	
	market_button = navigation.get_node('Market')
	news_button = navigation.get_node('News')
	
	menu_button = stock_list.get_node('MenuButton')
	
	session_menu = stock_list.get_node('SessionMenu')
	session_save_button = session_menu.get_node('Options/Save')
	session_exit_button = session_menu.get_node('Options/Exit')
	session_resume_button = session_menu.get_node('Options/Resume')
	session_status_label = session_menu.get_node('Options/Status')

static func _hide(hide_navigation: bool) -> void:
	price_label.visible = false
	value_owned_label.visible = false
	rows.visible = false
	navigation.visible = not hide_navigation

static func _show() -> void:
	price_label.visible = true
	value_owned_label.visible = true
	rows.visible = true
	navigation.visible = true

static func update() -> void:
	for i: int in range(globals.NUM_STOCKS):
		stock_price_labels[i].text = format.cents_to_str(globals.stock_prices[i], true)
		var color: Color = Color(0.83, 0.86, 0.89, 1)
		var glyph: String = '—'
		if globals.daily_change_amounts[i] > 0:
			color = Color(0.35, 0.85, 0.55, 1)
			glyph = '▲'
		elif globals.daily_change_amounts[i] < 0:
			color = Color(1, 0.4, 0.4, 1)
			glyph = '▼'
		daily_amount_labels[i].text = '%s %s' % [glyph, format.cents_to_str(globals.daily_change_amounts[i], true)]
		daily_percent_labels[i].text = '%.2f%%' % globals.daily_change_percentages[i]
		for label: Label in [stock_price_labels[i], daily_amount_labels[i], daily_percent_labels[i]]:
			label.add_theme_color_override('font_color', color)
		
		stock_owned_labels[i].text = '%s (%s)' % [format.cents_to_str(stats.value_stocks_owned[i], true), stats.num_stocks_owned[i]]
		color = Color(0.83, 0.86, 0.89, 1)
		glyph = '—'
		if stats.total_change_amounts[i] > 0:
			color = Color(0.35, 0.85, 0.55, 1)
			glyph = '▲'
		elif stats.total_change_amounts[i] < 0:
			color = Color(1, 0.4, 0.4, 1)
			glyph = '▼'
		total_amount_labels[i].text = '%s %s' % [glyph, format.cents_to_str(stats.total_change_amounts[i], true)]
		total_percent_labels[i].text = "%.2f%%" % stats.total_change_percentages[i]
		for label: Label in [stock_owned_labels[i], total_amount_labels[i], total_percent_labels[i]]:
			label.add_theme_color_override('font_color', color)
			
	cash_label.text = format.cents_to_str(stats.cash, true)
	assets_label.text = format.cents_to_str(stats.total_asset_value, true)
	net_worth_label.text = format.cents_to_str(stats.cash + stats.total_asset_value, true)

static func open_session_menu() -> void:
	if stats.curr_stock_idx != -1 or breaking_news_ui.root.visible:
		return
	session_menu.popup_centered()
	session_status_label.text = ""
	globals.tree.paused = true

static func close_session_menu() -> void:
	globals.tree.paused = stats.curr_stock_idx != -1 or breaking_news_ui.root.visible

static func hide_session_menu() -> void:
	session_menu.hide()
	close_session_menu()

static func save_session() -> void:
	var state: Dictionary = {
		"version": 1, "money": stats.cash, "progress": progress_bar.value,
		"stock_prices": globals.stock_prices, "num_stocks_owned": stats.num_stocks_owned,
		"amount_invested": stats.amount_invested, "bias": globals.bias,
		"day_open_prices": globals.day_open_prices, "is_news": stats.is_news,
	}
	var error: Error = session_save.write(state)
	session_status_label.text = "Session saved." if error == OK else "Could not save session. Please try again."

static func exit_to_start() -> void:
	session_menu.hide()
	globals.tree.paused = false
	scene_manager.switch_scene(scene_manager.SceneName.START)

static func restore_session(state: Dictionary) -> void:
	globals.stock_prices.assign(state.stock_prices)
	stats.num_stocks_owned.assign(state.num_stocks_owned)
	stats.amount_invested.assign(state.amount_invested)
	globals.bias.assign(state.bias)
	globals.day_open_prices.assign(state.day_open_prices)
	stats.cash = int(state.money)
	progress_bar.value = state.progress
	stats.set_stock_prices(false)
	if state.get("is_news", false):
		signals.main_to_news()
