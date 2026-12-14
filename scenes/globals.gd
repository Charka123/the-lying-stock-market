# Global variables, consts, and enums.

class_name globals

static var stock_names: Array[String] = [
	'Helix Energy', 'Robert\'s Materials', 'Clearmax', 'Ben\'s Diner',
	'Fall', 'Absolute Cinema', 'LBC', 'Jakarta', 'Z', 'GoFi'
]

# List of the 10 stock prices in cents.
static var stock_prices: Array[int] = [10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000]

# Bias for influencing how a stock increases or decreases based on news.
static var bias: Array[float] = [
	0.0, 0.0, 0.0, 0.0, 0.0,
	0.0, 0.0, 0.0, 0.0, 0.0
]

# Opening prices remain fixed throughout the current day.
static var day_open_prices: Array[int] = [10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000]

static var daily_change_amounts: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
static var daily_change_percentages: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

static var tree: SceneTree

static var sources: Dictionary[Source, SourceType] = {
	Source.A: SourceType.TRUE,
	Source.B: SourceType.TRUE,
	Source.C: SourceType.TRUE,
	Source.D: SourceType.TRUE,
	Source.E: SourceType.TRUE,
}

static var true_sources: Array[Source]
static var half_sources: Array[Source]
static var false_sources: Array[Source]

# for each entry: [source, message, source truth value, index of message]
static var news: Array[Array] = []

const NUM_STOCKS: int = 10
const NUM_NEWS_PANELS: int = 5
const NEWS_TIMES: Array[int] = [30, 85, 140, 195, 250]
const TOTAL_DAYS: int = 5
static var current_day: int = 1

enum Action {BUY, SELL}
enum Source {A, B, C, D, E}
enum SourceType {TRUE, HALF, FALSE}

static func init(_tree: SceneTree) -> void:
	tree = _tree
	current_day = 1
	stock_prices.fill(10000)
	day_open_prices.assign(stock_prices)
	bias.fill(0.0)
	daily_change_amounts.fill(0)
	daily_change_percentages.fill(0.0)
	true_sources.clear()
	half_sources.clear()
	false_sources.clear()
	
	# Assign source truth values
	var truth_values: Array[SourceType] = [SourceType.TRUE, SourceType.TRUE, SourceType.HALF, SourceType.FALSE, SourceType.FALSE]
	truth_values.shuffle()
	sources[Source.A] = truth_values.pop_front()
	sources[Source.B] = truth_values.pop_front()
	sources[Source.C] = truth_values.pop_front()
	sources[Source.D] = truth_values.pop_front()
	sources[Source.E] = truth_values.pop_front()
	
	# Populate lists of sources categorized by truth value
	for source: Source in sources:
		if sources[source] == SourceType.TRUE:
			true_sources.append(source)
		elif sources[source] == SourceType.HALF:
			half_sources.append(source)
		else:
			false_sources.append(source)
	
	generate_day_news()

static func generate_day_news() -> void:
	news.clear()
	var true_count: int = 3 if current_day == 1 else 1 if current_day == 5 else 2
	var outcomes: Array[SourceType] = []
	for i: int in range(4):
		outcomes.append(SourceType.TRUE if i < true_count else SourceType.FALSE)
	var used_true: Array[int] = []
	var used_false: Array[int] = []
	for i: int in range(5):
		var truth: SourceType = outcomes[i] if i < 4 else SourceType.TRUE if randf() < 0.5 else SourceType.FALSE
		var source: Source = half_sources[0] if i == 4 else true_sources.pick_random() if truth == SourceType.TRUE else false_sources.pick_random()
		var messages: Array[String] = news_list.real_messages if truth == SourceType.TRUE else news_list.fake_messages_1
		var used: Array[int] = used_true if truth == SourceType.TRUE else used_false
		var index: int = randi_range(0, messages.size() - 1)
		while index in used:
			index = randi_range(0, messages.size() - 1)
		used.append(index)
		news.append([source, messages[index], truth, index])
	news.shuffle()
