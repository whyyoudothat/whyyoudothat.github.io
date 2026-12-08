class_name Fmt
extends RefCounted
## Zahlen- und Zeitformatierung (1.2K, 3.4M, "3h 12m").

const SUFFIXES: Array[String] = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]


static func number(value: float) -> String:
	if value < 0.0:
		return "-" + number(-value)
	var out: String
	if value > 0.0 and value < 1.0:
		out = "%.2f" % value
	elif value < 10.0 and absf(value - roundf(value)) >= 0.05:
		out = "%.1f" % value
	elif value < 1000.0:
		out = str(int(floor(value + 0.0001)))
	else:
		var tier: int = mini(int(floor(log(value) / log(1000.0))), SUFFIXES.size() - 1)
		var scaled: float = value / pow(1000.0, tier)
		if scaled >= 100.0:
			out = "%d%s" % [int(scaled), SUFFIXES[tier]]
		elif scaled >= 10.0:
			out = "%.1f%s" % [floor(scaled * 10.0) / 10.0, SUFFIXES[tier]]
		else:
			out = "%.2f%s" % [floor(scaled * 100.0) / 100.0, SUFFIXES[tier]]
	if TranslationServer.get_locale().begins_with("de"):
		out = out.replace(".", ",")
	return out


static func money(value: float) -> String:
	var pattern := String(TranslationServer.translate(&"FMT_MONEY"))
	if not pattern.contains("%s"):
		pattern = "$%s"
	return pattern % number(value)


static func duration(seconds: float) -> String:
	var s: int = int(seconds)
	if s < 60:
		return "%ds" % s
	if s < 3600:
		return "%dm %02ds" % [floori(s / 60.0), s % 60]
	return "%dh %02dm" % [floori(s / 3600.0), floori((s % 3600) / 60.0)]
