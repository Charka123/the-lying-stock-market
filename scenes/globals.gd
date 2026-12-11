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
const NUM_NEWS_PANELS: int = 4
const NEWS_TIMES: Array[int] = [30, 90, 150, 240]

enum Action {BUY, SELL}
enum Source {A, B, C, D, E}
enum SourceType {TRUE, HALF, FALSE}

static func init(_tree: SceneTree) -> void:
	tree = _tree
	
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
	
	# Determine which sources and what news get presented during the trading
	# day. Temporarily hardcoded for Day 1 only. Needs to be revised for Days
	# 2-5.
	var rolled_true_indices: Array[int]
	var rolled_false_indices: Array[int]
	for i: int in range(3):
		var entry: Array = [null, null, null, null]
		if randf_range(0, 1) < 0.25: # False source
			entry[2] = SourceType.FALSE
			entry[0] = false_sources[randi_range(0, 1)]
			var r: int = randi_range(0, 7)
			while r in rolled_false_indices:
				r = randi_range(0, 7)
			rolled_false_indices.append(r)
			entry[3] = r
			entry[1] = news_list.fake_messages_1[entry[3]]
		else: # True source
			entry[2] = SourceType.TRUE
			entry[0] = true_sources[randi_range(0, 1)]
			var r: int = randi_range(0, 14)
			while r in rolled_true_indices:
				r = randi_range(0, 14)
			entry[3] = r
			entry[1] = news_list.real_messages[entry[3]]
		news.append(entry)
	var entry: Array = [null, null, null, null] # Half source
	entry[0] = half_sources[0]
	if randf_range(0, 1) < 0.5:
		entry[2] = SourceType.FALSE
		var r: int = randi_range(0, 7)
		while r in rolled_false_indices:
			r = randi_range(0, 7)
		rolled_false_indices.append(r)
		entry[3] = r
		entry[1] = news_list.fake_messages_1[entry[3]]
	else:
		entry[2] = SourceType.TRUE
		var r: int = randi_range(0, 14)
		while r in rolled_false_indices:
			r = randi_range(0, 14)
		rolled_false_indices.append(r)
		entry[3] = r
		entry[1] = news_list.real_messages[entry[3]]
	news.append(entry)
	news.shuffle()
