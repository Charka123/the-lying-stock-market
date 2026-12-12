extends Control

const UISound = preload("res://scenes/ui_sound.gd")
const NEWS_SOUND = preload("res://assets/gamesound2.mp3")
const CLICK_SOUND = preload("res://assets/gamesound3.mp3")

# Guided tutorial with Stock A trading and a scripted market reaction.
const QUANTITY_PATH = "Trade/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns/Inset2/Quantity"
const CONFIRM_PATH = "Trade/Rows/BuySellColumns/Inset2/BuySellCancel/Inset/BuySell"
const TOTAL_PATH = "Trade/Rows/BuySellColumns/Inset/QuantityRows/Inset/TotalCost"
const QUANTITY_COLUMNS = "Trade/Rows/BuySellColumns/Inset/QuantityRows/Inset2/QuantityColumns"
const RESET_MAX = "Trade/Rows/BuySellColumns/Inset/QuantityRows/Inset3/ResetMax"
const REACTION_SECONDS: int = 5
var trade_quantity: int = 0

const WELCOME_STEPS: Array[Dictionary] = [
	{"text": "Hey! I'm Artie. Welcome to the stock market! Your goal is simple: buy shares at a lower price and sell them at a higher price.", "target": ""},
	{"text": "Up here is your liquid cash: the money you can spend on shares. You're starting with $10,000.00.", "target": "Header/Money/Cash"},
	{"text": "Below that is the value of your shares. You don't own any yet, so your asset value is $0.00. This changes as you buy shares and their prices move.", "target": "Header/Money/Assets"},
	{"text": "We'll practice with two stocks: Tutorial Stock A and Tutorial Stock B. Both start at $10.00.", "target": "Rows"}, 
	{"text": "News can push prices up or down. But there's a catch: some stories are lies.", "target": ""},
	{"text": "In this market, true news has its expected effect. False news does the opposite. Let's try it.", "target": ""},
]

var welcome_step: int = 0
var welcome_finished: bool = false
var news_started: bool = false
var news_dialogue_step: int = 0
var news_open: bool = false
var buy_instruction_open: bool = false
var trade_open: bool = false
var selling: bool = false
var trade_step: int = 0
var cash: int = 1000000
var active_stock: int = 0
var stock_shares: Array[int] = [0, 0]
var stock_invested: Array[int] = [0, 0]
var stock_prices: Array[int] = [1000, 1000]
var shares: int:
	get: return stock_shares[active_stock]
	set(value): stock_shares[active_stock] = value
var invested: int:
	get: return stock_invested[active_stock]
	set(value): stock_invested[active_stock] = value
var price: int:
	get: return stock_prices[active_stock]
	set(value): stock_prices[active_stock] = value
var review_ready: bool = false
var realized_profit: Array[int] = [0, 0]
var total_purchase_cost: Array[int] = [0, 0]
var review_step: int = 0

const REVIEW_DIALOGUE: Array[String] = [
	"The tutorial day is over! Here's your summary: liquid cash, the value of any shares you still own, and your net worth. Each stock's result shows the profit or loss from shares you've sold.",
	"At the end of each day, you'll find out which stories were true and which were false. Stock A rose because its good news was true. Stock B rose because its bad news was false.",
	"True bad news and false good news signal a fall. If you own the affected stock, consider selling. If you don't, keeping your cash can be a good decision too.",
	"That's the basics! Read the story, judge whether you believe it, and decide how much you're willing to risk. You won't always catch the exact bottom or top, but selling for more than you paid earns a profit.",
	"You've seen how the rules work. Ready to put your judgment to the test? Choose New Session to begin, or Exit to return to the start screen.",
]
var reaction_started: bool = false
var sell_lesson_ready: bool = false
var sell_instruction_open: bool = false
var sell_lesson_complete: bool = false
var second_news_ready: bool = false
var post_sale_delay: Tween
var reaction: Tween
var news_delay: Tween

const SECOND_NEWS_DIALOGUE: Array[String] = [
	"This one sounds alarming! But for this example, I'll let you in on something: it's fake. Capital letters and exclamation marks can be suspicious, but they aren't proof. Pay attention to the claim and who published it.",
	"Remember our rule: false news has the opposite effect. This headline says something bad happened to Stock B. Since it's false, its price will rise instead. Close the news, then buy a few shares of Stock B before the reaction.",
]

func _news_dialogue() -> Array[String]:
	return SECOND_NEWS_DIALOGUE if active_stock == 1 else FIRST_NEWS_DIALOGUE

const FIRST_NEWS_DIALOGUE: Array[String] = [
	"This first story is true. Good news should push Stock A's price up.",
	"The market hasn't reacted yet. Click the highlighted × button to close the news, and I'll show you where to buy Stock A.",
]

func _ready() -> void:
	# Connect audio before actions so final dialogue buttons can change scenes.
	for control: Node in $Welcome/Bubble/Content/Controls.get_children():
		if control is Button:
			control.pressed.connect(_play_dialogue_click)
	$Rows/Stock1/Inset/Columns/Buy.focus_mode = Control.FOCUS_ALL
	$Rows/Stock1/Inset/Columns/Sell.focus_mode = Control.FOCUS_ALL
	$Welcome/Bubble/Content/Controls/Next.pressed.connect(_next_step)
	$Welcome/Bubble/Content/Controls/Back.pressed.connect(_previous_step)
	$FirstNews/VBoxContainer/HBoxContainer/Button.pressed.connect(_close_first_news)
	$Rows/Stock2/Inset/Columns/Buy.focus_mode = Control.FOCUS_ALL
	$Rows/Stock2/Inset/Columns/Sell.focus_mode = Control.FOCUS_ALL
	$Rows/Stock2/Inset/Columns/Buy.pressed.connect(_open_stock_trade.bind(false, 1))
	$Rows/Stock2/Inset/Columns/Sell.pressed.connect(_open_stock_trade.bind(true, 1))
	$Rows/Stock1/Inset/Columns/Buy.pressed.connect(_open_stock_trade.bind(false, 0))
	$Rows/Stock1/Inset/Columns/Sell.pressed.connect(_open_stock_trade.bind(true, 0))
	get_node(QUANTITY_PATH).text_changed.connect(_quantity_text_changed)
	get_node(QUANTITY_PATH).focus_exited.connect(_commit_quantity)
	get_node(QUANTITY_COLUMNS + "/Inset/-").pressed.connect(_adjust_quantity.bind(-1))
	get_node(QUANTITY_COLUMNS + "/Inset3/+").pressed.connect(_adjust_quantity.bind(1))
	get_node(RESET_MAX + "/Inset/Reset").pressed.connect(_set_quantity.bind(0))
	get_node(RESET_MAX + "/Inset2/Max").pressed.connect(_max_quantity)
	$Trade/Rows/BuySellColumns/Inset2/BuySellCancel/Inset2/Cancel.pressed.connect(_cancel_trade)
	get_node(CONFIRM_PATH).pressed.connect(_confirm_trade)
	$Welcome/Bubble/Content/Controls/NewSession.pressed.connect(_start_new_session)
	$Welcome/Bubble/Content/Controls/Exit.pressed.connect(_on_back_pressed)
	resized.connect(_update_spotlight)
	_show_step()
	_update_spotlight.call_deferred()

func _show_step() -> void:
	$Welcome/Bubble/Content/Speech.text = WELCOME_STEPS[welcome_step].text
	$Welcome/Bubble/Content/Controls/Progress.text = "%d / %d" % [welcome_step + 1, WELCOME_STEPS.size()]
	$Welcome/Bubble/Content/Controls/Back.disabled = welcome_step == 0
	$Welcome/Bubble/Content/Controls/Next.text = "Got it" if welcome_step == WELCOME_STEPS.size() - 1 else "Next"
	$Welcome/Bubble/Content/Controls/Next.grab_focus()
	_update_spotlight()

func _next_step() -> void:
	if review_ready:
		review_step = mini(review_step + 1, REVIEW_DIALOGUE.size() - 1)
		_show_review_dialogue()
		return
	if trade_open:
		trade_step = 1
		_show_trade_dialogue()
		return
	if sell_instruction_open:
		# The next action is the highlighted Sell button, not another dialogue page.
		return
	if buy_instruction_open:
		buy_instruction_open = false
		$Welcome.hide()
		$MenuButton.grab_focus()
		return
	if news_open:
		if news_dialogue_step < _news_dialogue().size() - 1:
			news_dialogue_step += 1
			_show_news_dialogue()
		return
	if welcome_finished:
		return
	if welcome_step < WELCOME_STEPS.size() - 1:
		welcome_step += 1
		_show_step()
	else:
		welcome_finished = true
		$Welcome.hide()
		$MenuButton.grab_focus()
		_start_news_delay()

func _previous_step() -> void:
	if review_ready:
		review_step = maxi(0, review_step - 1)
		_show_review_dialogue()
		return
	if trade_open:
		trade_step = 0
		_show_trade_dialogue()
		return
	if buy_instruction_open or (welcome_finished and not news_open):
		return
	if news_open:
		news_dialogue_step = maxi(0, news_dialogue_step - 1)
		_show_news_dialogue()
		return
	welcome_step = maxi(0, welcome_step - 1)
	_show_step()

func _start_news_delay() -> void:
	if news_started:
		return
	news_started = true
	var progress: ProgressBar = $Header/DayIndicator/Progress
	progress.value = 0.0
	news_delay = create_tween()
	for tick: int in range(1, 6):
		news_delay.tween_interval(1.0)
		news_delay.tween_callback(_set_progress_fraction.bind(0.2 * tick / 5.0))
	news_delay.tween_callback(_show_first_news)

func _show_first_news() -> void:
	UISound.play(get_tree(), NEWS_SOUND)
	news_open = true
	news_dialogue_step = 0
	$NewsBackdrop.show()
	$FirstNews.show()
	$Welcome.show()
	$Welcome/Dim.hide()
	$Welcome/Highlight.hide()
	$MenuButton.disabled = true
	_show_news_dialogue()

func _show_news_dialogue() -> void:
	$Welcome/Bubble/Content/Speech.text = _news_dialogue()[news_dialogue_step]
	$Welcome/Bubble/Content/Controls/Progress.text = "%d / %d" % [news_dialogue_step + 1, _news_dialogue().size()]
	$Welcome/Bubble/Content/Controls/Back.disabled = news_dialogue_step == 0
	var close_prompt: bool = news_dialogue_step == _news_dialogue().size() - 1
	$Welcome/Bubble/Content/Controls/Next.visible = not close_prompt
	$Welcome/Dim.visible = close_prompt and active_stock == 0
	$NewsBackdrop.visible = not close_prompt or active_stock == 1
	_update_spotlight()
	_update_spotlight.call_deferred()
	if close_prompt:
		$FirstNews/VBoxContainer/HBoxContainer/Button.grab_focus()
	else:
		$Welcome/Bubble/Content/Controls/Next.grab_focus()

func _close_first_news() -> void:
	if not news_open:
		return
	_play_dialogue_click()
	news_open = false
	if active_stock == 1:
		_close_second_news()
		return
	buy_instruction_open = true
	$Rows/Stock1/Inset/Columns/Buy.disabled = false
	$FirstNews.hide()
	$NewsBackdrop.hide()
	$Welcome.show()
	$Welcome/Dim.show()
	$MenuButton.disabled = false
	$Welcome/Bubble/Content/Speech.text = "Use Buy on Tutorial Stock A to purchase a few shares. This story is true and positive, so buying before the price rises is our opportunity. You can choose how many shares to buy, and the game pauses while you enter your order."
	$Welcome/Bubble/Content/Controls/Progress.text = "Buy Stock A"
	$Welcome/Bubble/Content/Controls/Back.disabled = true
	$Welcome/Bubble/Content/Controls/Next.visible = true
	$Welcome/Bubble/Content/Controls/Next.text = "Got it"
	$Welcome/Bubble/Content/Controls/Next.grab_focus()
	_update_spotlight()
	_update_spotlight.call_deferred()

func _update_spotlight() -> void:
	if not is_node_ready():
		return
	if review_ready:
		$Welcome/Highlight.hide()
		$Welcome/Dim.hide()
		return
	var target_path: String = ""
	if active_stock == 1:
		target_path = ""
	elif trade_open:
		target_path = QUANTITY_COLUMNS if trade_step == 0 else CONFIRM_PATH
	elif news_open:
		if news_dialogue_step == _news_dialogue().size() - 1:
			target_path = "FirstNews/VBoxContainer/HBoxContainer/Button"
	elif sell_instruction_open:
		target_path = "Rows/Stock1/Inset/Columns/Sell"
	elif sell_lesson_complete and not second_news_ready:
		target_path = "Header/Money/Cash"
	elif buy_instruction_open:
		target_path = "Rows/Stock1/Inset/Columns/Buy"
	elif not welcome_finished:
		target_path = WELCOME_STEPS[welcome_step].target
	var material: ShaderMaterial = $Welcome/Dim.material
	material.set_shader_parameter("highlight_enabled", not target_path.is_empty())
	$Welcome/Highlight.visible = not target_path.is_empty()
	if target_path.is_empty():
		return
	var target: Control = get_node(target_path)
	var rect: Rect2 = target.get_global_rect().grow(6.0)
	$Welcome/Highlight.position = rect.position
	$Welcome/Highlight.size = rect.size
	material.set_shader_parameter("highlight_rect", Vector4(rect.position.x / size.x, rect.position.y / size.y, rect.end.x / size.x, rect.end.y / size.y))

func _money(cents: int) -> String:
	var magnitude: int = absi(cents)
	var dollars: String = str(int(magnitude / 100))
	var grouped: String = ""
	for i: int in range(dollars.length()):
		if i > 0 and (dollars.length() - i) % 3 == 0:
			grouped += ","
		grouped += dollars[i]
	return "%s$%s.%02d" % ["-" if cents < 0 else "", grouped, magnitude % 100]

func _open_stock_trade(is_sell: bool, stock: int) -> void:
	if stock != active_stock:
		return
	_open_trade(is_sell)

func _open_trade(is_sell: bool) -> void:
	if review_ready or news_open or trade_open or not news_started or sell_lesson_complete or (is_sell and (shares == 0 or not sell_lesson_ready)):
		return
	trade_open = true
	selling = is_sell
	trade_step = 0
	buy_instruction_open = false
	sell_instruction_open = false
	if reaction != null and reaction.is_running():
		reaction.pause()
	$Rows.hide()
	$Navigation.hide()
	$Trade.show()
	$Trade/Rows/StockName.text = "Tutorial Stock %s (Category %s)" % [_stock_letter(), _stock_letter()]
	$Trade/Rows/OwnedPrice/OwnedPriceColumns/Owned.text = "Owned: %d" % shares
	$Trade/Rows/OwnedPrice/OwnedPriceColumns/Price.text = "Price: %.2f" % (price / 100.0)
	get_node(CONFIRM_PATH).text = "Sell" if selling else "Buy"
	var style: StyleBox = $Rows/Stock1/Inset/Columns/Sell.get_theme_stylebox("normal") if selling else $Rows/Stock1/Inset/Columns/Buy.get_theme_stylebox("normal")
	for state: String in ["normal", "hover", "pressed"]:
		get_node(CONFIRM_PATH).add_theme_stylebox_override(state, style)
	_set_quantity(shares if selling else 0)
	if active_stock == 1:
		$Welcome.hide()
	else:
		_show_trade_dialogue()

func _show_trade_dialogue() -> void:
	$Welcome.show()
	$Welcome/Dim.show()
	var speech: String
	if trade_step == 0:
		speech = ("You own %d shares of Stock A. Sell starts with all of them selected. Use −, +, or type a smaller quantity if you prefer. Reset clears the quantity and Max selects all your shares again." % shares) if selling else "Each share of Stock A costs %s. Use − and + or type a quantity. Choose at least one share, or use Max to select the most you can afford. Your cash is %s. Take your time: the market is paused here." % [_money(price), _money(cash)]
	else:
		speech = "Check the total above the quantity: that is the cash you will receive. Click the highlighted Sell button to confirm. You bought at $10.00 and are selling at $20.00, so you earn $10.00 per share sold." if selling else "Check the total, then click Buy to confirm. Your cash will decrease and you'll own those shares. After your first purchase, watch Stock A respond to the good news!"
	$Welcome/Bubble/Content/Speech.text = speech
	$Welcome/Bubble/Content/Controls/Progress.text = "Trading • %d / 2" % (trade_step + 1)
	$Welcome/Bubble/Content/Controls/Back.disabled = trade_step == 0
	$Welcome/Bubble/Content/Controls/Next.visible = trade_step == 0
	$Welcome/Bubble/Content/Controls/Next.text = "Next"
	_update_spotlight.call_deferred()

func _quantity_limit() -> int:
	return shares if selling else int(cash / price)

func _set_quantity(value: int) -> void:
	trade_quantity = clampi(value, 0, _quantity_limit())
	get_node(QUANTITY_PATH).text = str(trade_quantity)
	_update_trade_total()

func _quantity_text_changed(text: String) -> void:
	trade_quantity = clampi(int(text), 0, _quantity_limit())
	_update_trade_total()

func _commit_quantity() -> void:
	_set_quantity(int(get_node(QUANTITY_PATH).text))

func _adjust_quantity(amount: int) -> void:
	_commit_quantity()
	_set_quantity(trade_quantity + amount)

func _update_trade_total() -> void:
	get_node(TOTAL_PATH).text = "(%s)" % _money(trade_quantity * price)
	get_node(CONFIRM_PATH).disabled = trade_quantity < 1

func _max_quantity() -> void:
	_set_quantity(_quantity_limit())

func _cancel_trade() -> void:
	_close_trade()
	if sell_lesson_ready and not sell_lesson_complete:
		_show_sell_instruction()
	else:
		$Welcome.hide()

func _close_trade() -> void:
	trade_open = false
	$Trade.hide()
	$Rows.show()
	$Navigation.show()
	if reaction != null and reaction.is_valid():
		reaction.play()

func _confirm_trade() -> void:
	_commit_quantity()
	var quantity: int = trade_quantity
	if quantity <= 0 or (selling and quantity > shares) or (not selling and quantity * price > cash):
		return
	var total: int = quantity * price
	var sold_cost: int = 0
	if selling:
		var remaining_cost: int = roundi(invested * float(shares - quantity) / shares)
		sold_cost = invested - remaining_cost
		invested = remaining_cost
		realized_profit[active_stock] += total - sold_cost
		shares -= quantity
		cash += total
	else:
		shares += quantity
		cash -= total
		invested += total
		total_purchase_cost[active_stock] += total
	$TradeSound.play()
	_close_trade()
	_refresh_portfolio()
	$Welcome.hide()
	if selling and not sell_lesson_complete:
		_complete_sell_lesson(quantity, total, total - sold_cost)
	elif not selling and not reaction_started:
		_start_reaction()

func _refresh_portfolio() -> void:
	var assets: int = stock_shares[0] * stock_prices[0] + stock_shares[1] * stock_prices[1]
	$Header/Money/Cash/Balance.text = _money(cash)
	$Header/Money/Assets/Balance.text = _money(assets)
	$Header/Money/NetWorth/Balance.text = _money(cash + assets)
	for i: int in range(2):
		var held: int = stock_shares[i]
		var cost: int = stock_invested[i]
		var current_price: int = stock_prices[i]
		var columns: Node = get_node("Rows/Stock%d/Inset/Columns" % (i + 1))
		columns.get_node("Price").text = "%.2f" % (current_price / 100.0)
		columns.get_node("ValueOwned").text = "%.2f (%d)" % [held * current_price / 100.0, held]
		var profit: int = held * current_price - cost
		var percent: float = 100.0 * profit / cost if cost > 0 else 0.0
		columns.get_node("Change").text = "%s (%.2f%%)" % [_money(profit), percent]
		var profit_color := Color(1, 1, 1)
		if profit < 0:
			profit_color = Color(1, 0, 0)
		elif profit > 0:
			profit_color = Color(0, 0.75, 0)
		columns.get_node("Change").add_theme_color_override("font_color", profit_color)
		var delta: int = current_price - 1000
		columns.get_node("DailyChange/Amount").text = "▲ +%s" % _money(delta) if delta > 0 else "— $0.00"
		columns.get_node("DailyChange/Percent").text = "+%.2f%%" % (delta / 10.0) if delta > 0 else "0.00%"
		for path: String in ["Price", "DailyChange/Amount", "DailyChange/Percent"]:
			columns.get_node(path).add_theme_color_override("font_color", Color(0.35, 0.85, 0.55, 1) if delta > 0 else Color(0.83, 0.86, 0.89, 1))
		columns.get_node("Sell").disabled = held == 0 or i != active_stock or not sell_lesson_ready or sell_lesson_complete or news_open
		columns.get_node("Buy").disabled = cash < current_price or i != active_stock or sell_lesson_ready or sell_lesson_complete or news_open

func _set_reaction_price(value: float) -> void:
	price = roundi(value)
	_refresh_portfolio()

func _start_reaction() -> void:
	reaction_started = true
	reaction = create_tween()
	for tick: int in range(1, REACTION_SECONDS + 1):
		reaction.tween_interval(1.0)
		reaction.tween_callback(_reaction_tick.bind(tick))
	reaction.tween_callback(_reaction_finished)

func _reaction_tick(tick: int) -> void:
	_set_reaction_price(1000.0 + 1000.0 * tick / REACTION_SECONDS)
	var start: float = 0.75 if active_stock == 1 else 0.2
	var amount: float = 0.25 if active_stock == 1 else 0.3
	_set_progress_fraction(start + amount * tick / REACTION_SECONDS)

func _reaction_finished() -> void:
	price = 2000
	sell_lesson_ready = true
	_refresh_portfolio()
	_show_sell_instruction()

func _show_sell_instruction() -> void:
	sell_instruction_open = true
	buy_instruction_open = false
	$Welcome.show()
	$Welcome/Dim.visible = active_stock == 0
	if active_stock == 1:
		$Welcome/Highlight.hide()
	$Welcome/Bubble/Content/Speech.text = "Stock A has risen to $20.00! Your shares are now worth more than you paid. Selling turns that value into cash. Click the highlighted Sell button on Stock A to collect your profit."
	$Welcome/Bubble/Content/Controls/Progress.text = "Sell Stock A"
	$Welcome/Bubble/Content/Controls/Back.disabled = true
	$Welcome/Bubble/Content/Controls/Next.visible = false
	if active_stock == 1:
		$Welcome/Bubble/Content/Speech.text = "Stock B has risen to $20.00! The bad headline was false, so the price rose instead of falling. Sell some or all of your Stock B shares to collect your profit."
		$Welcome/Bubble/Content/Controls/Progress.text = "Sell Stock B"
	get_node("Rows/Stock%d/Inset/Columns/Sell" % (active_stock + 1)).grab_focus()
	_update_spotlight.call_deferred()

func _set_progress_fraction(fraction: float) -> void:
	var progress: ProgressBar = $Header/DayIndicator/Progress
	progress.value = progress.max_value * fraction

func _complete_sell_lesson(quantity: int, proceeds: int, profit: int) -> void:
	if active_stock == 1:
		sell_lesson_complete = true
		sell_instruction_open = false
		review_ready = true
		_refresh_portfolio()
		_show_day_summary()
		return
	sell_lesson_complete = true
	sell_instruction_open = false
	_refresh_portfolio()
	$Welcome.show()
	$Welcome/Dim.show()
	$Welcome/Bubble/Content/Speech.text = "Nice! You sold %d shares for %s, earning %s in profit. That money is now part of your liquid cash. Let's wait a moment for the next story." % [quantity, _money(proceeds), _money(profit)]
	$Welcome/Bubble/Content/Controls/Progress.text = "Sale complete"
	$Welcome/Bubble/Content/Controls/Back.disabled = true
	$Welcome/Bubble/Content/Controls/Next.visible = false
	_update_spotlight.call_deferred()
	_set_progress_fraction(0.5)
	post_sale_delay = create_tween()
	for tick: int in range(1, 6):
		post_sale_delay.tween_interval(1.0)
		post_sale_delay.tween_callback(_set_progress_fraction.bind(0.5 + 0.25 * tick / 5.0))
	post_sale_delay.tween_callback(_finish_post_sale_wait)

func _finish_post_sale_wait() -> void:
	second_news_ready = true
	active_stock = 1
	reaction_started = false
	sell_lesson_ready = false
	sell_lesson_complete = false
	sell_instruction_open = false
	buy_instruction_open = false
	$FirstNews/VBoxContainer/HBoxContainer2/MarginContainer2/Label.text = "THIS IS BAD NEWS AND AFFECTS TUTORIAL STOCK B!!!"
	_refresh_portfolio()
	_show_first_news()

func _stock_letter() -> String:
	return "B" if active_stock == 1 else "A"

func _close_second_news() -> void:
	$FirstNews.hide()
	$NewsBackdrop.hide()
	$MenuButton.disabled = false
	_refresh_portfolio()
	$Welcome.show()
	$Welcome/Dim.hide()
	$Welcome/Highlight.hide()
	buy_instruction_open = true
	$Welcome/Bubble/Content/Speech.text = "The bad news about Stock B is fake, so we expect its price to rise. Buy a few shares of Stock B before the market reacts. You've already learned how to place an order—this one is yours to make!"
	$Welcome/Bubble/Content/Controls/Progress.text = "Buy Stock B"
	$Welcome/Bubble/Content/Controls/Back.disabled = true
	$Welcome/Bubble/Content/Controls/Next.visible = true
	$Welcome/Bubble/Content/Controls/Next.text = "Got it"
	$Welcome/Bubble/Content/Controls/Next.grab_focus()

func _show_day_summary() -> void:
	# No simulation continues once the tutorial day is complete.
	for timeline: Tween in [reaction, news_delay, post_sale_delay]:
		if timeline != null and timeline.is_valid():
			timeline.kill()
	_set_progress_fraction(1.0)
	for path: String in ["Header", "Background/Price", "Background/ValueOwned", "Rows", "Navigation", "MenuButton", "Trade", "FirstNews", "NewsBackdrop"]:
		get_node(path).hide()
	var assets: int = stock_shares[0] * stock_prices[0] + stock_shares[1] * stock_prices[1]
	$DaySummary/Account/Content/Statistics/Cash.text = "Liquid cash  %s" % _money(cash)
	$DaySummary/Account/Content/Statistics/Assets.text = "Value of assets  %s" % _money(assets)
	$DaySummary/Account/Content/Statistics/NetWorth.text = "Net worth  %s" % _money(cash + assets)
	for i: int in range(2):
		var profit: int = realized_profit[i]
		var sold_cost: int = total_purchase_cost[i] - stock_invested[i]
		var percent: float = 100.0 * profit / sold_cost if sold_cost > 0 else 0.0
		var row: Node = get_node("DaySummary/Details/Stocks/Content/Stock%d" % (i + 1))
		row.get_node("ProfitLoss").text = "%s (%.2f%%)" % [_money(profit), percent]
		var color: Color = Color(0, 0.75, 0) if profit > 0 else Color(1, 0, 0) if profit < 0 else Color.WHITE
		row.get_node("ProfitLoss").add_theme_color_override("font_color", color)
	$DaySummary.show()
	review_step = 0
	_show_review_dialogue()

func _show_review_dialogue() -> void:
	$Welcome.show()
	$Welcome/Dim.hide()
	$Welcome/Highlight.hide()
	$Welcome/Bubble/Content/Speech.text = REVIEW_DIALOGUE[review_step]
	var final_step: bool = review_step == REVIEW_DIALOGUE.size() - 1
	$Welcome/Bubble/Content/Controls/Progress.text = "Review · %d / %d" % [review_step + 1, REVIEW_DIALOGUE.size()]
	$Welcome/Bubble/Content/Controls/Back.visible = not final_step
	$Welcome/Bubble/Content/Controls/Back.disabled = review_step == 0
	$Welcome/Bubble/Content/Controls/Next.visible = not final_step
	$Welcome/Bubble/Content/Controls/Next.text = "Next"
	$Welcome/Bubble/Content/Controls/NewSession.visible = final_step
	$Welcome/Bubble/Content/Controls/Exit.visible = final_step
	if final_step:
		$Welcome/Bubble/Content/Controls/NewSession.grab_focus()
	else:
		$Welcome/Bubble/Content/Controls/Next.grab_focus()

func _start_new_session() -> void:
	if get_tree().has_meta("session_to_load"):
		get_tree().remove_meta("session_to_load")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/stock_list.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")

func _play_dialogue_click() -> void:
	UISound.play(get_tree(), CLICK_SOUND)
