extends RefCounted

class_name session_save

const PATH: String = "user://session.cfg"

static func write(state: Dictionary, path: String = PATH) -> Error:
	var file := ConfigFile.new()
	file.set_value("session", "state", state)
	return file.save(path)

static func read(path: String = PATH) -> Dictionary:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return {}
	var state = file.get_value("session", "state", {})
	if not state is Dictionary or state.get("version") != 1:
		return {}
	for key in ["stock_prices", "num_stocks_owned", "amount_invested", "bias", "day_open_prices"]:
		if not state.get(key) is Array or state[key].size() != 10:
			return {}
		for value in state[key]:
			if not (value is int or value is float) or not is_finite(float(value)):
				return {}
	for key in ["money", "progress"]:
		if not (state.get(key) is int or state.get(key) is float):
			return {}
	return state
