class_name bias_timer

static var timer_1: int = 0
static var timer_2: int = 0

static var curr_truth_value: globals.SourceType
static var message_idx: int

static func execute(i: int) -> void:
	curr_truth_value = globals.news[i][2]
	message_idx = globals.news[i][3]
	
	if curr_truth_value == globals.SourceType.TRUE:
		print('hi')
		match message_idx:
			0, 1, 2, 4, 6, 7, 11, 12, 13:
				timer_1 = 10
			3:
				timer_1 = 5
				timer_2 = 10
			5:
				timer_1 = 10
				timer_2 = 5
			8:
				timer_1 = 8
			14:
				timer_1 = 10
				timer_2 = 10
	else:
		print('hi')
		match message_idx:
			0, 1, 3, 4, 5, 6, 7:
				timer_1 = 10
			2:
				timer_1 = 10
				timer_2 = 5

static func update() -> void:
	if timer_1 > 0:
		timer_1 -= 1
	if timer_2 > 0:
		timer_2 -= 1
	
	if curr_truth_value == globals.SourceType.TRUE:
		match message_idx:
			0:
				if timer_1 > 0:
					globals.bias[5] = -1.0
				else:
					globals.bias[5] = 0.0
			1:
				if timer_1 > 0:
					globals.bias[4] = randf_range(-2.0, -1.0)
				else:
					globals.bias[4] = 0.0
			2:
				if timer_1 > 8:
					globals.bias[3] = -3.0
				elif timer_1 > 0:
					globals.bias[3] = -1.0
				else:
					globals.bias[3] = 0.0
			3:
				if timer_1 > 0:
					globals.bias[4] = -0.5
				else:
					globals.bias[4] = 0.0
				if timer_2 > 0:
					globals.bias[8] = randf_range(-2.0, -1.0)
				else:
					globals.bias[8] = 0.0
			4:
				if timer_1 > 0:
					globals.bias[0] = randf_range(1.0, 2.0)
				else:
					globals.bias[0] = 0.0
			5:
				if timer_1 > 0:
					globals.bias[6] = randf_range(1.0, 2.0)
				else:
					globals.bias[6] = 0.0
				if timer_2 > 0:
					globals.bias[4] = -0.5
				else:
					globals.bias[4] = 0.0
			6:
				if timer_1 > 0:
					globals.bias[7] = randf_range(1.0, 2.0)
				else:
					globals.bias[7] = 0.0
			7:
				if timer_1 > 0:
					globals.bias[1] = randf_range(1.0, 2.0)
				else:
					globals.bias[1] = 0.0
			8:
				if timer_1 > 0:
					globals.bias[2] = randf_range(-2.0, -1.0)
				else:
					globals.bias[2] = 0.0
			11:
				if timer_1 > 0:
					globals.bias[9] = randf_range(1.0, 2.0)
				else:
					globals.bias[9] = 0.0
			12:
				if timer_1 > 0:
					globals.bias[5] = randf_range(1.0, 2.0)
				else:
					globals.bias[5] = 0.0
			13:
				if timer_1 > 0:
					globals.bias[4] = randf_range(1.0, 2.0)
				else:
					globals.bias[4] = 0.0
			14:
				if timer_1 > 0:
					globals.bias[8] = 1.0
				else:
					globals.bias[8] = 0.0
				if timer_2 > 0:
					globals.bias[6] = randf_range(-2.0, -1.0)
				else:
					globals.bias[6] = 0.0
	else:
		match message_idx:
			0:
				if timer_1 > 0:
					globals.bias[4] = randf_range(1.0, 2.0)
				else:
					globals.bias[4] = 0.0
			1:
				if timer_1 > 0:
					globals.bias[0] = randf_range(-2.0, -1.0)
				else:
					globals.bias[0] = 0.0
			2:
				if timer_1 > 0:
					globals.bias[6] = randf_range(-2.0, -1.0)
				else:
					globals.bias[6] = 0.0
				if timer_2 > 0:
					globals.bias[4] = 0.5
				else:
					globals.bias[4] = 0.0
			3:
				if timer_1 > 0:
					globals.bias[1] = randf_range(-2.0, 1.0)
				else:
					globals.bias[1] = 0.0
			4:
				if timer_1 > 0:
					globals.bias[7] = randf_range(-2.0, -1.0)
				else:
					globals.bias[7] = 0.0
			5:
				if timer_1 > 0:
					globals.bias[3] = randf_range(1.0, 2.0)
				else:
					globals.bias[3] = 0.0
			6:
				if timer_1 > 0:
					globals.bias[9] = randf_range(-2.0, -1.0)
				else:
					globals.bias[9] = 0.0
			7:
				if timer_1 > 0:
					globals.bias[5] = randf_range(-2.0, -1.0)
				else:
					globals.bias[5] = 0.0
