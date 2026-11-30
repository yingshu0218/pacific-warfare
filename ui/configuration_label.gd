class_name ConfigurationLabel
extends RefCounted
## UI only. A unit configuration date never gates a fictional scenario.

static func format_year(configuration_date: String) -> String:
	var value: String = configuration_date.strip_edges()
	var first: String = value.substr(0, 4)
	if not _valid_year(first) or (value.length() > 4 and value.substr(4, 1).is_valid_int()):
		return "配置年份：待核"
	var remainder: String = value.substr(4).strip_edges()
	if not remainder.is_empty() and remainder.left(1) in ["-", "–", "—", "至", "～", "/"]:
		var separator: String = remainder.left(1)
		var endpoint: String = remainder.substr(1).strip_edges()
		var last: String = endpoint.left(4)
		if separator != "-" and endpoint.left(2).is_valid_int() and (endpoint.length() == 2 or not endpoint.substr(2, 1).is_valid_int()) and not _valid_year(last):
			last = first.left(2) + endpoint.left(2)
		if _valid_year(last) and int(last) > int(first):
			return "配置年份：%s 至 %s 年" % [first, last]
	return "配置年份：%s 年" % first

static func _valid_year(value: String) -> bool:
	return value.length() == 4 and value.is_valid_int() and int(value) >= 1900 and int(value) <= 2099
