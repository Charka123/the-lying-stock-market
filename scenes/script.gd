extends Control

const UISound = preload("res://scenes/ui_sound.gd")
const NEWS_SOUND = preload("res://assets/gamesound2.mp3")
const CLICK_SOUND = preload("res://assets/gamesound3.mp3")

const SessionSave = preload("res://scenes/session_save.gd")

var is_news: bool = false

var sources: Array[String] = [
	'Source\nA', 'Source\nB', 'Source\nA', 'Source\nC'
]

var news_messages: Array[String] = [
	'Movie Theaters Sues for Copyright\nInfringement Over Insufficient\nLicensing Fees',
	'Health Officials Investigate\nRestaurants Over Contaminated\nMeat Allegations',
	'Government Cracks Down on\nTeen Social Media Use\nwith New Restrictions',
	'SCIENTISTS FOUND THAT RAISING\nGAS PRICES ARE CAUSING WARS!\nNOT THE OTHER WAY AROUND!!!!'
]

# Current action taken
var curr_action: Action

# List of the 10 stock price labels.
var stock_price_labels: Array[Label]

# List of labels displaying how much money you own in each of the 10 stocks in
# cents.
var owned_stock_value_labels: Array[Label]

# List of labels displaying the change in value of stocks you owned since
# purchasing them.
var delta_owned_stock_value_labels: Array[Label]

# List of buy buttons.
var buy_buttons: Array[Button]

# List of sell buttons.
var sell_buttons: Array[Button]

# Number of stocks.
const NUM_STOCKS: int = 10

# Action enum for buying or selling
enum Action {BUY, SELL}

# Index of the current stock currently being bought or sold. If no stock is
# currently being bought or sold, this value shall equal -1.
var lock_idx: int = -1

# List of the 10 stock names.
var stock_names: Array[String] = [
	'Helix Energy', 'Robert\'s Materials', 'Clearmax', 'Ben\'s Diner',
	'Fall', 'Absolute Cinema', 'LBC', 'Jakarta', 'Z', 'GoFi'
]

# List of number of stocks owned.
var num_stocks_owned: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

# List of the 10 stock prices in cents.
var stock_prices: Array[int] = [
	10000, 10000, 10000, 10000, 10000,
	10000, 10000, 10000, 10000, 10000
]

var amount_invested: Array[int] = [
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
]

# Number of shares to buy or sell.
var buy_sell_incr: int = 0

# Bias for influencing how a stock increases or decreases based on news.
var bias: Array[float] = [
	0.0, 0.0, 0.0, 0.0, 0.0,
	0.0, 0.0, 0.0, 0.0, 0.0
]

var money: int = 1000000

var total_asset_value: int = 0

var net_worth: int = 1000000

# Opening prices remain fixed throughout the current day.
var day_open_prices: Array[int] = []
var daily_amount_labels: Array[Label] = []
var daily_percent_labels: Array[Label] = []

func init_node_refs() -> void:
	day_open_prices.assign(stock_prices)
	for row: Node in $Rows.get_children():
		var columns: Node = row.get_node("Inset/Columns")
		stock_price_labels.append(columns.get_node("Price"))
		owned_stock_value_labels.append(columns.get_node("ValueOwned"))
		delta_owned_stock_value_labels.append(columns.get_node("Change"))
		buy_buttons.append(columns.get_node("Buy"))
		sell_buttons.append(columns.get_node("Sell"))
		daily_amount_labels.append(columns.get_node("DailyChange/Amount"))
		daily_percent_labels.append(columns.get_node("DailyChange/Percent"))

func update_daily_change(i: int) -> void:
	var delta: int = stock_prices[i] - day_open_prices[i]
	var percent: float = 100.0 * delta / day_open_prices[i] if day_open_prices[i] > 0 else 0.0
	var color: Color = Color(0.83, 0.86, 0.89, 1)
	var glyph: String = "—"
	var sign_prefix: String = ""
	if delta > 0:
		color = Color(0.35, 0.85, 0.55, 1)
		glyph = "▲"
		sign_prefix = "+"
	elif delta < 0:
		color = Color(1, 0.4, 0.4, 1)
		glyph = "▼"
	daily_amount_labels[i].text = "%s %s%s" % [glyph, sign_prefix, cents_to_str(delta, true)]
	daily_percent_labels[i].text = "%s%.2f%%" % [sign_prefix, percent]
	for label: Label in [stock_price_labels[i], daily_amount_labels[i], daily_percent_labels[i]]:
		label.add_theme_color_override("font_color", color)

func open_session_menu() -> void:
	if lock_idx != -1 or $BreakingNews.visible:
		return
	$SessionMenu.popup_centered()
	$SessionMenu/Options/Status.text = ""
	get_tree().paused = true

func close_session_menu() -> void:
	get_tree().paused = lock_idx != -1 or $BreakingNews.visible

func save_session() -> void:
	var state: Dictionary = {
		"version": 1, "money": money, "progress": get_progress(),
		"stock_prices": stock_prices, "num_stocks_owned": num_stocks_owned,
		"amount_invested": amount_invested, "bias": bias,
		"day_open_prices": day_open_prices, "is_news": is_news,
	}
	var error: Error = SessionSave.write(state)
	$SessionMenu/Options/Status.text = "Session saved." if error == OK else "Could not save session. Please try again."

func exit_to_start() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")

func restore_session(state: Dictionary) -> void:
	stock_prices.assign(state.stock_prices)
	num_stocks_owned.assign(state.num_stocks_owned)
	amount_invested.assign(state.amount_invested)
	bias.assign(state.bias)
	day_open_prices.assign(state.day_open_prices)
	money = int(state.money)
	$Header/DayIndicator/Progress.value = state.progress
	set_stock_prices(false)
	if state.get("is_news", false):
		news()

func set_total_cost() -> void:
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset/TotalCost'.text = '(%s)' % cents_to_str(buy_sell_incr * stock_prices[lock_idx], true)

func set_buy_sell_incr(toggled_on: bool) -> void:
	if not toggled_on:
		var buy_sell_incr_line_edit: LineEdit = $'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'
		buy_sell_incr = int(buy_sell_incr_line_edit.text)
		if buy_sell_incr < 0:
			buy_sell_incr = 0
		elif buy_sell_incr * stock_prices[lock_idx] > money and curr_action == Action.BUY:
			buy_sell_incr = money / stock_prices[lock_idx]
		elif buy_sell_incr > num_stocks_owned[lock_idx] and curr_action == Action.SELL:
			buy_sell_incr = num_stocks_owned[lock_idx]
		buy_sell_incr_line_edit.text = str(buy_sell_incr)
		set_total_cost()

func buy_sell(action: Action, i: int) -> void:
	if $BreakingNews.visible:
		return
	curr_action = action
	lock_idx = i
	get_tree().paused = true
	$'Background/Price'.visible = false
	$'Background/ValueOwned'.visible = false
	$'Rows'.visible = false
	$'Navigation'.visible = false
	$'BuySell'.visible = true
	$'BuySell/Rows/StockName'.text = stock_names[i]
	$'BuySell/Rows/OwnedPrice/OwnedPriceColumns/Owned'.text = 'Owned: %d' % num_stocks_owned[i]
	$'BuySell/Rows/OwnedPrice/OwnedPriceColumns/Price'.text = 'Price: %s' % cents_to_str(stock_prices[i], false)
	var buy_sell_button: Button = $'BuySell/Rows/BuySellColumns/Inset2/BuySellCancel/Inset/BuySell'
	if action == Action.BUY:
		buy_sell_button.text = 'Buy'
	else:
		buy_sell_button.text = 'Sell'
	var action_style: StyleBox = buy_buttons[i].get_theme_stylebox("normal") if action == Action.BUY else sell_buttons[i].get_theme_stylebox("normal")
	for state: String in ["normal", "hover", "pressed"]:
		buy_sell_button.add_theme_stylebox_override(state, action_style)
	buy_sell_incr = num_stocks_owned[i] if action == Action.SELL else 0
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = str(buy_sell_incr)
	set_total_cost()

func decr_buy_sell_incr() -> void:
	if buy_sell_incr > 0:
		buy_sell_incr -= 1
		$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = str(buy_sell_incr)
		set_total_cost()

func incr_buy_sell_incr() -> void:
	buy_sell_incr += 1
	if buy_sell_incr * stock_prices[lock_idx] > money and curr_action == Action.BUY:
		buy_sell_incr = money / stock_prices[lock_idx]
	elif buy_sell_incr > num_stocks_owned[lock_idx] and curr_action == Action.SELL:
		buy_sell_incr = num_stocks_owned[lock_idx]
	set_total_cost()
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = str(buy_sell_incr)

func reset_buy_sell_incr() -> void:
	buy_sell_incr = 0
	set_total_cost()
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = '0'

func max_buy_sell_incr() -> void:
	if curr_action == Action.BUY:
		buy_sell_incr = money / stock_prices[lock_idx]
		$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = str(buy_sell_incr)
	else:
		buy_sell_incr = num_stocks_owned[lock_idx]
		$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity'.text = str(buy_sell_incr)
	set_total_cost()

func exit_buy_sell() -> void:
	get_tree().paused = false
	lock_idx = -1
	$'Background/Price'.visible = true
	$'Background/ValueOwned'.visible = true
	$'Rows'.visible = true
	$'Navigation'.visible = true
	$'BuySell'.visible = false

func confirm_buy_sell() -> void:
	if lock_idx < 0 or buy_sell_incr <= 0:
		return
	if curr_action == Action.SELL and buy_sell_incr > num_stocks_owned[lock_idx]:
		return
	if curr_action == Action.BUY and buy_sell_incr * stock_prices[lock_idx] <= money:
		money -= buy_sell_incr * stock_prices[lock_idx]
		num_stocks_owned[lock_idx] += buy_sell_incr
		amount_invested[lock_idx] += buy_sell_incr * stock_prices[lock_idx]
		$TradeSound.play()
		exit_buy_sell()
	elif curr_action == Action.SELL:
		money += buy_sell_incr * stock_prices[lock_idx]
		amount_invested[lock_idx] = int(amount_invested[lock_idx] * (1 - float(buy_sell_incr) / num_stocks_owned[lock_idx]))
		num_stocks_owned[lock_idx] -= buy_sell_incr
		$TradeSound.play()
		exit_buy_sell()

func news() -> void:
	is_news = true
	render_news()
	$'Background/Price'.visible = false
	$'Background/ValueOwned'.visible = false
	$'Rows'.visible = false
	$'News'.visible = true

func market() -> void:
	is_news = false
	render_news()
	$'Background/Price'.visible = true
	$'Background/ValueOwned'.visible = true
	$'Rows'.visible = true
	$'News'.visible = false

func show_news_popup() -> void:
	UISound.play(get_tree(), NEWS_SOUND)
	$BreakingNews.show()
	$NewsBackdrop.show()
	get_tree().paused = true
	for button: Button in buy_buttons + sell_buttons:
		button.disabled = true
	$Rows.process_mode = Node.PROCESS_MODE_DISABLED
	$Navigation.process_mode = Node.PROCESS_MODE_DISABLED
	$BreakingNews/VBoxContainer/HBoxContainer/Button.grab_focus()

func close_news() -> void:
	if $BreakingNews.visible:
		UISound.play(get_tree(), CLICK_SOUND)
	$BreakingNews.hide()
	$NewsBackdrop.hide()
	for button: Button in buy_buttons + sell_buttons:
		button.disabled = false
	$Rows.process_mode = Node.PROCESS_MODE_INHERIT
	$Navigation.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().paused = lock_idx != -1

# Initializes button interactions
func init_buttons() -> void:
	# Buttons for each stock
	for i: int in range(NUM_STOCKS):
		buy_buttons[i].pressed.connect(
			Callable(self, 'buy_sell').bind(Action.BUY, i)
		)
		sell_buttons[i].pressed.connect(
			Callable(self, 'buy_sell').bind(Action.SELL, i)
		)
	
	# Other buttons
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset/-'.connect('button_down', Callable(self, 'decr_buy_sell_incr'))
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset3/+'.connect('button_down', Callable(self, 'incr_buy_sell_incr'))
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset3/ResetMax/Inset/Reset'.connect('button_down', Callable(self, 'reset_buy_sell_incr'))
	$'BuySell/Rows/BuySellColumns/Inset/QuantityRows/Inset3/ResetMax/Inset2/Max'.connect('button_down', Callable(self, 'max_buy_sell_incr'))
	$'BuySell/Rows/BuySellColumns/Inset2/BuySellCancel/Inset2/Cancel'.connect('button_down', Callable(self, 'exit_buy_sell'))
	$'BuySell/Rows/BuySellColumns/Inset2/BuySellCancel/Inset/BuySell'.connect('button_down', Callable(self, 'confirm_buy_sell'))
	$'Navigation/News'.connect('button_down', Callable(self, 'news'))
	$'Navigation/Market'.connect('button_down', Callable(self, 'market'))
	$'BreakingNews/VBoxContainer/HBoxContainer/Button'.connect('button_down', Callable(self, 'close_news'))

# Returns the progress bar value.
func get_progress() -> float:
	return $'Header/DayIndicator/Progress'.value

# Returns the progress bar max value.
func get_max_progress() -> float:
	return $'Header/DayIndicator/Progress'.max_value

# Returns true if the current day is completed; false otherwise.
func is_day_completed() -> bool:
	return get_progress() >= get_max_progress()

# Increments the progress bar by 1.
func incr_progress() -> void:
	$'Header/DayIndicator/Progress'.value += 1.0

# Converts number of cents into its monetary string. Works properly with commas
# if |Money| < $1,000,000,000.00.
func cents_to_str(total_cents: int, dollar_sign: bool) -> String:
	var s: String = ''
	
	# If cents is negative, add a negative sign to the beginning of the string
	# and make the amount positive.
	if total_cents < 0:
		s += '-'
		total_cents *= -1
	
	# If the dollar_sign parameter is true, add the dollar sign to the string.
	# It will come after the minus sign if it is present.
	if dollar_sign:
		s += '$'
	
	var millions: int = total_cents / 100_000_000
	var thousands: int = (total_cents % 100_000_000) / 100_000
	var dollars: int = (total_cents % 100_000) / 100
	var cents: int = total_cents % 100
	
	# |Money| >= $1,000,000.00
	if millions > 0:
		s += '%d,%03d,%03d.%02d' % [millions, thousands, dollars, cents]
	# $1,000.00 <= |Money| < $1,000,000.00
	elif thousands > 0:
		s += '%d,%03d.%02d' % [thousands, dollars, cents]
	# $1.00 <= |Money| < $1,000,000.00
	elif dollars > 0:
		s += '%d.%02d' % [dollars, cents]
	# |Money| < $1.00
	else:
		s += '0.%02d' % cents
	
	return s

func get_total_asset_value() -> int:
	var total: int = 0
	for i: int in range(NUM_STOCKS):
		total += stock_prices[i] * num_stocks_owned[i]
	return total

func get_net_worth() -> int:
	return money + total_asset_value

# Sets the stock prices for the current second.
func set_stock_prices(advance_prices: bool = true) -> void:
	for i: int in range(NUM_STOCKS):
		# Check if we are in the process of buying or selling a stock. If so,
		# do not change the price of the stock and loop to the next one.
		if i == lock_idx:
			continue
		
		# Random float between -0.01 and 0.01, both inclusive. This effectively
		# causes a maximum change of 1% (both positive and negative) each
		# second, except for when news incidents come in.
		var r: float = randf() * 0.02 - 0.01
		
		# Set the internal stock price data.
		if advance_prices:
			stock_prices[i] = int(
				stock_prices[i] * (1 + r + bias[i] / 100)
			)
		
		# Set the stock price data in the GUI.
		stock_price_labels[i].text = cents_to_str(stock_prices[i], false)
		update_daily_change(i)
		owned_stock_value_labels[i].text = "%s (%d)" % [cents_to_str(stock_prices[i] * num_stocks_owned[i], false), num_stocks_owned[i]]
		if amount_invested[i] != 0:
			delta_owned_stock_value_labels[i].text = "%s (%.2f%%)" % [cents_to_str(stock_prices[i] * num_stocks_owned[i] - amount_invested[i], true), 100 * (float(stock_prices[i]) * num_stocks_owned[i] / amount_invested[i] - 1)]
		else:
			delta_owned_stock_value_labels[i].text = "%s (%.2f%%)" % [cents_to_str(stock_prices[i] * num_stocks_owned[i] - amount_invested[i], true), 0.0]
		if stock_prices[i] * num_stocks_owned[i] - amount_invested[i] < 0:
			delta_owned_stock_value_labels[i].set('theme_override_colors/font_color', Color(1, 0, 0))
		elif stock_prices[i] * num_stocks_owned[i] - amount_invested[i] == 0:
			delta_owned_stock_value_labels[i].set('theme_override_colors/font_color', Color(1, 1, 1))
		else:
			delta_owned_stock_value_labels[i].set('theme_override_colors/font_color', Color(0, 0.75, 0))
		
	total_asset_value = get_total_asset_value()
	net_worth = get_net_worth()
	$Header/Money/Cash/Balance.text = cents_to_str(money, true)
	$Header/Money/Assets/Balance.text = cents_to_str(total_asset_value, true)
	$Header/Money/NetWorth/Balance.text = cents_to_str(net_worth, true)

func render_news() -> void:
	if is_news:
		var progress: ProgressBar = $'Header/DayIndicator/Progress'
		$'News/PanelContainer'.visible = progress.value >= 30
		$'News/PanelContainer2'.visible = progress.value >= 90
		$'News/PanelContainer3'.visible = progress.value >= 150
		$'News/PanelContainer4'.visible = progress.value >= 240
	else:
		$'News/PanelContainer'.visible = false
		$'News/PanelContainer2'.visible = false
		$'News/PanelContainer3'.visible = false
		$'News/PanelContainer4'.visible = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Keep the trade controls responsive while the simulation timer is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	init_node_refs()
	init_buttons()
	$MenuButton.pressed.connect(open_session_menu)
	$SessionMenu.popup_hide.connect(close_session_menu)
	$SessionMenu/Options/Save.pressed.connect(save_session)
	$SessionMenu/Options/Exit.pressed.connect(exit_to_start)
	$SessionMenu/Options/Resume.pressed.connect($SessionMenu.hide)
	if get_tree().has_meta("session_to_load"):
		var state: Dictionary = get_tree().get_meta("session_to_load")
		get_tree().remove_meta("session_to_load")
		restore_session(state)
	while(true):
		await get_tree().create_timer(1.0, false).timeout
		if not is_day_completed():
			incr_progress()
			set_stock_prices()
			render_news()
			if get_progress() == 30:
				show_news_popup()
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer/Label'.text = sources[0]
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer2/Label'.text = news_messages[0]
				bias = [0.5, 0.5, 0.5, 0.5, 0.5, -2.0, 0.5, 0.5, 0.5, 0.5]
			if get_progress() == 60:
				bias = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
			if get_progress() == 90:
				bias = [0.5, 0.5, 0.5, -2.0, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5]
				show_news_popup()
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer/Label'.text = sources[1]
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer2/Label'.text = news_messages[1]
			if get_progress() == 120:
				bias = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
			if get_progress() == 150:
				bias = [0.5, 0.5, 0.5, 0.5, -2.0, 0.5, -0.5, 0.5, -3.0, 0.5]
				show_news_popup()
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer/Label'.text = sources[2]
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer2/Label'.text = news_messages[2]
			if get_progress() == 195:
				bias = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
			if get_progress() == 240:
				show_news_popup()
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer/Label'.text = sources[3]
				$'BreakingNews/VBoxContainer/HBoxContainer2/MarginContainer2/Label'.text = news_messages[3]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
