extends Control

class_name signals

static func main_to_buy_sell(action: globals.Action, i: int) -> void:
	globals.tree.paused = true
	
	stats.curr_action = action
	stats.curr_stock_idx = i
	stats.buy_sell_incr = stats.num_stocks_owned[i] if action == globals.Action.SELL else 0
	
	main_ui._hide(true)
	buy_sell_ui.show()

static func buy_sell_to_main() -> void:
	globals.tree.paused = false
	
	stats.curr_stock_idx = -1
	
	main_ui._show()
	buy_sell_ui.hide()

static func main_to_news() -> void:
	main_ui._hide(false)
	news_ui.show()

static func news_to_main() -> void:
	news_ui.hide()
	main_ui._show()

# Using code to initialize signals rather than initializing them in the signals tab for less tediousness.
static func init(stock_list: Control) -> void:
	for i: int in range(globals.NUM_STOCKS):
		main_ui.buy_buttons[i].pressed.connect(Callable(stock_list.get_node('Signals'), 'main_to_buy_sell').bind(globals.Action.BUY, i))
		main_ui.sell_buttons[i].pressed.connect(Callable(stock_list.get_node('Signals'), 'main_to_buy_sell').bind(globals.Action.SELL, i))
	
	buy_sell_ui.decr_button.pressed.connect(Callable(stock_list.get_node('Buy_Sell'), 'decr'))
	buy_sell_ui.quantity_text_field.editing_toggled.connect(Callable(stock_list.get_node('Buy_Sell'), '__set'))
	buy_sell_ui.incr_button.pressed.connect(Callable(stock_list.get_node('Buy_Sell'), 'incr'))
	
	buy_sell_ui.reset_button.pressed.connect(Callable(stock_list.get_node('Buy_Sell'), 'reset'))
	buy_sell_ui.max_button.pressed.connect(Callable(stock_list.get_node('Buy_Sell'), '_max'))
	
	buy_sell_ui.buy_sell_button.pressed.connect(Callable(stock_list.get_node('Buy_Sell'), 'confirm'))
	buy_sell_ui.cancel_button.pressed.connect(Callable(stock_list.get_node('Signals'), 'buy_sell_to_main'))
	
	main_ui.news_button.pressed.connect(Callable(stock_list.get_node('Signals'), 'main_to_news'))
	main_ui.market_button.pressed.connect(Callable(stock_list.get_node('Signals'), 'news_to_main'))
	
	breaking_news_ui.close_button.pressed.connect(Callable(stock_list.get_node('BreakingNewsUI'), '_hide'))
	
	main_ui.menu_button.pressed.connect(Callable(stock_list.get_node('MainUI'), 'open_session_menu'))
	main_ui.session_menu.popup_hide.connect(Callable(stock_list.get_node('MainUI'), 'close_session_menu'))
	main_ui.session_save_button.pressed.connect(Callable(stock_list.get_node('MainUI'), 'save_session'))
	main_ui.session_exit_button.pressed.connect(Callable(stock_list.get_node('MainUI'), 'exit_to_start'))
	main_ui.session_resume_button.pressed.connect(stock_list.get_node('SessionMenu').hide)
