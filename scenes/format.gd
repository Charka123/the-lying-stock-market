class_name format

# Converts number of cents into its monetary string. Works properly with commas
# if |Money| < $1,000,000,000.00.
static func cents_to_str(total_cents: int, dollar_sign: bool) -> String:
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
	
	@warning_ignore('integer_division')
	var millions: int = total_cents / 100_000_000
	@warning_ignore('integer_division')
	var thousands: int = (total_cents % 100_000_000) / 100_000
	@warning_ignore('integer_division')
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
