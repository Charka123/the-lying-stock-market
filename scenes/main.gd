extends Control

class_name main

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Keep the trade controls responsive while the simulation timer is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	globals.init(get_tree())
	main_ui.init($'..')
	buy_sell_ui.init($'../BuySell')
	news_ui.init($'../News')
	breaking_news_ui.init($'..')
	signals.init($'..')
	
	while(true):
		await globals.tree.create_timer(1.0, false).timeout
		if not main_ui.progress_bar.value >= main_ui.progress_bar.max_value:
			main_ui.progress_bar.value += 1.0
			stats.set_stock_prices()
			main_ui.update()
			bias_timer.update()
			
			if main_ui.progress_bar.value == globals.NEWS_TIMES[0]:
				breaking_news_ui._show(0)
				news_ui.update(0)
				bias_timer.execute(0)
			if main_ui.progress_bar.value == globals.NEWS_TIMES[1]:
				breaking_news_ui._show(1)
				news_ui.update(1)
				bias_timer.execute(1)
			if main_ui.progress_bar.value == globals.NEWS_TIMES[2]:
				breaking_news_ui._show(2)
				news_ui.update(2)
				bias_timer.execute(2)
			if main_ui.progress_bar.value == globals.NEWS_TIMES[3]:
				breaking_news_ui._show(3)
				news_ui.update(3)
				bias_timer.execute(3)
