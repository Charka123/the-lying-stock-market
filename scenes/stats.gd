# Player stats.

class_name stats

# Cash in cents.
static var cash: int = 1000000

# Realized results for the current day, retained after a position is sold.
static var day_realized_profit: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
static var day_sold_cost: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

# Total value of assets in cents.
static var total_asset_value: int = 0

# List of number of stocks owned.
static var num_stocks_owned: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
static var value_stocks_owned: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

# Amount of money invested in each stock in cents.
static var amount_invested: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

static var total_change_amounts: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
static var total_change_percentages: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

# Index of the current stock currently being bought or sold. If no stock is
# currently being bought or sold, this value shall equal -1.
static var curr_stock_idx: int = -1

# Buy/Sell
static var curr_action: globals.Action

# Number of shares to buy or sell.
static var buy_sell_incr: int = 0

# Total cost of buying/profit of selling specified amount of shares.
static var total_cost: int = 0

# True if player is on the news tab, false otherwise.
static var is_news: bool = false

static func get_total_asset_value() -> int:
	var total: int = 0
	for i: int in range(globals.NUM_STOCKS):
		total += value_stocks_owned[i]
	return total

# Sets the stock prices for the current second and updates affected statistics.
static func set_stock_prices(advance_prices: bool = true) -> void:
	for i: int in range(globals.NUM_STOCKS):
		# Random float between -0.01 and 0.01, both inclusive. This effectively
		# causes a maximum change of 1% (both positive and negative) each
		# second, except for when news incidents come in.
		var r: float = randf_range(-0.01, 0.01)
		
		if advance_prices:
			globals.stock_prices[i] = int(globals.stock_prices[i] * (1 + r + globals.bias[i] / 100))
		
		globals.daily_change_amounts[i] = globals.stock_prices[i] - globals.day_open_prices[i]
		globals.daily_change_percentages[i] = 100.0 * globals.daily_change_amounts[i] / globals.day_open_prices[i] if globals.day_open_prices[i] > 0 else 0.0
		
		value_stocks_owned[i] = globals.stock_prices[i] * stats.num_stocks_owned[i]
		
		total_asset_value = get_total_asset_value()
		
		total_change_amounts[i] = value_stocks_owned[i] - amount_invested[i]
		total_change_percentages[i] = 100 * (float(globals.stock_prices[i]) * stats.num_stocks_owned[i] / stats.amount_invested[i] - 1) if stats.amount_invested[i] != 0 else 0.0

static func reset_session() -> void:
	day_realized_profit.fill(0)
	day_sold_cost.fill(0)
	cash = 1000000
	total_asset_value = 0
	num_stocks_owned.fill(0)
	value_stocks_owned.fill(0)
	amount_invested.fill(0)
	total_change_amounts.fill(0)
	total_change_percentages.fill(0.0)
	curr_stock_idx = -1
	buy_sell_incr = 0
	total_cost = 0
	is_news = false
