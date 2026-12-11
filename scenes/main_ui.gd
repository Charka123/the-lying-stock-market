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

static func hide(hide_navigation: bool) -> void:
	price_label.visible = false
	value_owned_label.visible = false
	rows.visible = false
	navigation.visible = not hide_navigation

static func show() -> void:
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
