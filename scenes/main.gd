extends Control

class_name main

var day_ended: bool = false
var tick_elapsed: float = 0.0

static func news_message(i: int) -> void:
	breaking_news_ui._show(i)
	news_ui.update(i)
	bias_timer.execute(i)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	globals.init(get_tree())
	main_ui.init(self)
	buy_sell_ui.init($BuySell)
	buy_sell.init($TradeSound)
	news_ui.init($News)
	breaking_news_ui.init(self)
	signals.init(self)
	$DayEnd/Options/Actions/Continue.pressed.connect(_continue_summary)
	$DayEnd/Options/Actions/Exit.pressed.connect(_exit_day_end)
	start_session()
	if get_tree().has_meta("session_to_load"):
		var state: Dictionary = get_tree().get_meta("session_to_load")
		get_tree().remove_meta("session_to_load")
		main_ui.restore_session(state)

func _process(delta: float) -> void:
	if not is_visible_in_tree() or process_mode == Node.PROCESS_MODE_DISABLED or get_tree().paused or day_ended:
		return
	var speed: float = 3.0 if Input.is_physical_key_pressed(KEY_B) else 1.0
	tick_elapsed += delta * speed
	while tick_elapsed >= 1.0:
		tick_elapsed -= 1.0
		advance_tick()
		if get_tree().paused or day_ended:
			break

func start_session() -> void:
	globals.init(get_tree())
	stats.reset_session()
	day_ended = false
	$DayEnd.hide()
	$BreakingNews.hide()
	$NewsBackdrop.hide()
	$BuySell.hide()
	$SessionMenu.hide()
	$Rows.process_mode = Node.PROCESS_MODE_INHERIT
	$Navigation.process_mode = Node.PROCESS_MODE_INHERIT
	for button: Button in main_ui.buy_buttons + main_ui.sell_buttons:
		button.disabled = false
	_start_day()

func _start_day() -> void:
	tick_elapsed = 0.0
	day_ended = false
	stats.day_realized_profit.fill(0)
	stats.day_sold_cost.fill(0)
	$Header.show()
	$MenuButton.show()
	main_ui.progress_bar.value = 0
	$Header/DayIndicator/Day.text = "Day %d" % globals.current_day
	globals.day_open_prices.assign(globals.stock_prices)
	globals.bias.fill(0.0)
	bias_timer.timer_1 = 0
	bias_timer.timer_2 = 0
	news_ui.hide()
	news_ui.reset_day()
	main_ui._show()
	stats.set_stock_prices(false)
	main_ui.update()

func advance_tick() -> void:
	if day_ended or get_tree().paused:
		return
	if main_ui.progress_bar.value >= main_ui.progress_bar.max_value:
		_end_day()
		return
	main_ui.progress_bar.value += 1.0
	stats.set_stock_prices()
	main_ui.update()
	bias_timer.update()
	for i: int in range(globals.NEWS_TIMES.size()):
		if main_ui.progress_bar.value == globals.NEWS_TIMES[i]:
			news_message(i)
			return
	if main_ui.progress_bar.value >= main_ui.progress_bar.max_value:
		_end_day()

func _end_day() -> void:
	day_ended = true
	globals.bias.fill(0.0)
	stats.set_stock_prices(false)
	main_ui.update()
	main_ui._hide(true)
	$Header.hide()
	$MenuButton.hide()
	$News.hide()
	var finished: bool = globals.current_day == globals.TOTAL_DAYS
	$DayEnd/Options/Title.text = "Session complete · Day 5 Summary" if finished else "Day %d · Summary" % globals.current_day
	$DayEnd/Options/Account/Content/Statistics/Cash.text = "Liquid cash  %s" % format.cents_to_str(stats.cash, true)
	$DayEnd/Options/Account/Content/Statistics/Assets.text = "Value of assets  %s" % format.cents_to_str(stats.total_asset_value, true)
	$DayEnd/Options/Account/Content/Statistics/NetWorth.text = "Net worth  %s" % format.cents_to_str(stats.cash + stats.total_asset_value, true)
	for i: int in range(globals.NUM_STOCKS):
		var row: Node = get_node("DayEnd/Options/Details/Stocks/Content/Stock%d" % (i + 1))
		var profit: int = stats.day_realized_profit[i]
		var cost: int = stats.day_sold_cost[i]
		var percent: float = 100.0 * profit / cost if cost > 0 else 0.0
		row.get_node("Name").text = globals.stock_names[i]
		row.get_node("ProfitLoss").text = "%s (%.2f%%)" % [format.cents_to_str(profit, true), percent]
		row.get_node("ProfitLoss").add_theme_color_override("font_color", Color(0, 0.75, 0) if profit > 0 else Color(1, 0, 0) if profit < 0 else Color.WHITE)
	for i: int in range(globals.NUM_NEWS_PANELS):
		var row: Node = get_node("DayEnd/Options/Details/News/Content/News%d" % (i + 1))
		var real: bool = globals.news[i][2] == globals.SourceType.TRUE
		row.get_node("Badge/Text").text = "REAL" if real else "FAKE"
		row.get_node("Badge").add_theme_stylebox_override("panel", $Rows/Stock1/Inset/Columns/Buy.get_theme_stylebox("normal") if real else $Rows/Stock1/Inset/Columns/Sell.get_theme_stylebox("normal"))
		row.get_node("Story").text = "Source %s · %s" % [char(65 + int(globals.news[i][0])), str(globals.news[i][1]).replace("\n", " ")]
	$DayEnd/Options/Actions/Continue.text = "New Session" if finished else "Continue to Day %d" % (globals.current_day + 1)
	$DayEnd.show()
	get_tree().paused = true
	$DayEnd/Options/Actions/Continue.grab_focus()

func _continue_summary() -> void:
	if not day_ended:
		return
	if globals.current_day == globals.TOTAL_DAYS:
		start_session()
		get_tree().paused = false
	else:
		_next_day()

func _next_day() -> void:
	if not day_ended or globals.current_day >= globals.TOTAL_DAYS:
		return
	$DayEnd.hide()
	globals.current_day += 1
	globals.generate_day_news()
	_start_day()
	get_tree().paused = false

func _exit_day_end() -> void:
	$DayEnd.hide()
	main_ui.exit_to_start()
