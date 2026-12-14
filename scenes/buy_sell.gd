extends Control

class_name buy_sell

static var trade_sound: AudioStreamPlayer

static func set_quantity_text_field_and_total_cost() -> void:
	buy_sell_ui.quantity_text_field.text = str(stats.buy_sell_incr)
	stats.total_cost = stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx]
	buy_sell_ui.set_total_cost_label()

static func decr() -> void:
	if stats.buy_sell_incr > 0:
		stats.buy_sell_incr -= 1
		set_quantity_text_field_and_total_cost()

static func __set(toggled_on: bool) -> void:
	if not toggled_on:
		stats.buy_sell_incr = int(buy_sell_ui.quantity_text_field.text)
		if stats.buy_sell_incr < 0:
			stats.buy_sell_incr = 0
		elif stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx] > stats.cash and stats.curr_action == globals.Action.BUY:
			@warning_ignore('integer_division')
			stats.buy_sell_incr = stats.cash / globals.stock_prices[stats.curr_stock_idx]
		elif stats.buy_sell_incr > stats.num_stocks_owned[stats.curr_stock_idx] and stats.curr_action == globals.Action.SELL:
			stats.buy_sell_incr = stats.num_stocks_owned[stats.curr_stock_idx]
		set_quantity_text_field_and_total_cost()

static func incr() -> void:
	stats.buy_sell_incr += 1
	if stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx] > stats.cash and stats.curr_action == globals.Action.BUY:
		@warning_ignore('integer_division')
		stats.buy_sell_incr = stats.cash / globals.stock_prices[stats.curr_stock_idx]
	elif stats.buy_sell_incr > stats.num_stocks_owned[stats.curr_stock_idx] and stats.curr_action == globals.Action.SELL:
		stats.buy_sell_incr = stats.num_stocks_owned[stats.curr_stock_idx]
	set_quantity_text_field_and_total_cost()

static func reset() -> void:
	stats.buy_sell_incr = 0
	set_quantity_text_field_and_total_cost()

static func _max() -> void:
	if stats.curr_action == globals.Action.BUY:
		@warning_ignore('integer_division')
		stats.buy_sell_incr = stats.cash / globals.stock_prices[stats.curr_stock_idx]
	else:
		stats.buy_sell_incr = stats.num_stocks_owned[stats.curr_stock_idx]
	set_quantity_text_field_and_total_cost()

static func confirm() -> void:
	if stats.curr_stock_idx < 0 or stats.buy_sell_incr <= 0:
		return
	if stats.curr_action == globals.Action.SELL and stats.buy_sell_incr > stats.num_stocks_owned[stats.curr_stock_idx]:
		return
	if stats.curr_action == globals.Action.BUY and stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx] <= stats.cash:
		stats.cash -= stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx]
		stats.num_stocks_owned[stats.curr_stock_idx] += stats.buy_sell_incr
		stats.amount_invested[stats.curr_stock_idx] += stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx]
		trade_sound.play()
		signals.buy_sell_to_main()
	elif stats.curr_action == globals.Action.SELL:
		stats.cash += stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx]
		var remaining_cost: int = int(stats.amount_invested[stats.curr_stock_idx] * (1 - float(stats.buy_sell_incr) / stats.num_stocks_owned[stats.curr_stock_idx]))
		var sold_cost: int = stats.amount_invested[stats.curr_stock_idx] - remaining_cost
		stats.day_sold_cost[stats.curr_stock_idx] += sold_cost
		stats.day_realized_profit[stats.curr_stock_idx] += stats.buy_sell_incr * globals.stock_prices[stats.curr_stock_idx] - sold_cost
		stats.amount_invested[stats.curr_stock_idx] = remaining_cost
		stats.num_stocks_owned[stats.curr_stock_idx] -= stats.buy_sell_incr
		trade_sound.play()
		signals.buy_sell_to_main()

static func init(_trade_sound: AudioStreamPlayer) -> void:
	trade_sound = _trade_sound
