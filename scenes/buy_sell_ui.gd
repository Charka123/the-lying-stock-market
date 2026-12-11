class_name buy_sell_ui

static var root: PanelContainer

static var stock_name_label: Label

static var owned_label: Label
static var price_label: Label

static var total_cost_label: Label

static var decr_button: Button
static var quantity_text_field: LineEdit
static var incr_button: Button

static var reset_button: Button
static var max_button: Button

static var buy_sell_button: Button
static var cancel_button: Button

static func init(_root: PanelContainer) -> void:
	root = _root
	
	stock_name_label = root.get_node('Rows/StockName')
	
	owned_label = root.get_node('Rows/OwnedPrice/OwnedPriceColumns/Owned')
	price_label = root.get_node('Rows/OwnedPrice/OwnedPriceColumns/Price')
	
	total_cost_label = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset/TotalCost')
	
	decr_button = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset/-')
	quantity_text_field = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity')
	incr_button = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset3/+')
	
	reset_button = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset3/ResetMax/Inset/Reset')
	max_button = root.get_node('Rows/BuySellColumns/Inset/QuantityRows/Inset3/ResetMax/Inset2/Max')
	
	buy_sell_button = root.get_node('Rows/BuySellColumns/Inset2/BuySellCancel/Inset/BuySell')
	cancel_button = root.get_node('Rows/BuySellColumns/Inset2/BuySellCancel/Inset2/Cancel')

static func hide() -> void:
	root.visible = false

static func show() -> void:
	root.visible = true
	
	stock_name_label.text = globals.stock_names[stats.curr_stock_idx]
	owned_label.text = 'Owned: %d' % stats.num_stocks_owned[stats.curr_stock_idx]
	price_label.text = 'Price: %s' % format.cents_to_str(globals.stock_prices[stats.curr_stock_idx], false)
	buy_sell.set_quantity_text_field_and_total_cost()
	buy_sell_button.text = 'Buy' if stats.curr_action == globals.Action.BUY else 'Sell'
	
	var action_style: StyleBox = main_ui.buy_buttons[0].get_theme_stylebox('normal') if stats.curr_action == globals.Action.BUY else main_ui.sell_buttons[0].get_theme_stylebox('normal')
	for state: String in ['normal', 'hover', 'pressed']:
		buy_sell_ui.buy_sell_button.add_theme_stylebox_override(state, action_style)

static func set_total_cost_label() -> void:
	total_cost_label.text = '%s' % format.cents_to_str(stats.total_cost, true)
