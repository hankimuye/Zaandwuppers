extends RefCounted
## Only the explicit --dedicated launch path bypasses the normal title.
const USAGE := "Use --dedicated [--port 1024..65535] [--players 2..8] [--minutes 1..60] [--map ginkies|westhaven|havenkom|de_bult|ommelebommelestien|kotter|tideworks|breakwater] [--recharge on|auto]"
const MAPS := ["Tideworks", "Breakwater", "Ginkies", "Westhaven", "Havenkom",
		"De Bult", "Ommelebommelestien", "Kotter"]
const DEFAULT_MAP := 2
const RANGES := {"--port": [1024, 65535], "--players": [2, 8], "--minutes": [1, 60]}


static func parse(args: PackedStringArray) -> Dictionary:
	var options := {"--port": 24680, "--players": 4, "--minutes": 5}
	var first := DEFAULT_MAP
	var auto_recharge := false
	var seen := {}
	var index := 0
	while index < args.size():
		var key := args[index]
		if seen.has(key):
			return {}
		seen[key] = true
		index += 1
		if key == "--dedicated":
			continue
		if index == args.size():
			return {}
		var value := args[index]
		index += 1
		if key == "--map":
			first = MAPS.find(value.replace("_", " ").capitalize())
			if first < 0:
				return {}
		elif key == "--recharge" and value in ["on", "auto"]:
			auto_recharge = value == "auto"
		elif RANGES.has(key) and value.is_valid_int() and value.length() <= 5:
			if int(value) < RANGES[key][0] or int(value) > RANGES[key][1]:
				return {}
			options[key] = int(value)
		else:
			return {}
	if not seen.has("--dedicated"):
		return {}
	return {"mode": "dedicated", "port": options["--port"], "limit": options["--players"],
			"seconds": options["--minutes"] * 60, "map": first, "auto_recharge": auto_recharge}
