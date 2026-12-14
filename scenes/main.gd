extends Control

class_name main

static func news_message(i: int) -> void:
	breaking_news_ui._show(i)
	news_ui.update(i)
	bias_timer.execute(i)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Keep the trade controls responsive while the simulation timer is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	globals.init(get_tree())
	main_ui.init($'.')
	buy_sell_ui.init($'BuySell')
	buy_sell.init($TradeSound)
	news_ui.init($'News')
	breaking_news_ui.init($'.')
	signals.init($'.')
	
	if get_tree().has_meta("session_to_load"):
		var state: Dictionary = get_tree().get_meta("session_to_load")
		get_tree().remove_meta("session_to_load")
		main_ui.restore_session(state)
	
	while true:
		await globals.tree.create_timer(1.0, false).timeout
		if not main_ui.progress_bar.value >= main_ui.progress_bar.max_value:
			main_ui.progress_bar.value += 1.0
			stats.set_stock_prices()
			main_ui.update()
			bias_timer.update()
			
			for i: int in range(globals.NEWS_TIMES.size()):
				if main_ui.progress_bar.value == globals.NEWS_TIMES[i]:
					news_message(i)
