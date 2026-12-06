extends RefCounted

class_name Balance

## Every gameplay number lives in res://resources/balance.json, grouped by
## system; code reads it by path ("illness.recovery"). No tuning numbers in
## code. Whole numbers come back as int, the rest as float (JSON has one
## number type). A missing path is an error, never a silent default.

const PATH := "res://resources/balance.json"

static var _data: Dictionary = {}
static var _loaded := false

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		push_error("Balance file missing: %s" % PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Balance file is not a JSON object: %s" % PATH)
		return
	_data = _ints(parsed)

## JSON numbers are all floats; whole ones become ints so counts, nights and
## indexes behave as in the code that reads them.
static func _ints(value: Variant) -> Variant:
	match typeof(value):
		TYPE_FLOAT:
			var number: float = value
			return int(number) if is_equal_approx(number, roundf(number)) and absf(number) < 1.0e15 else number
		TYPE_DICTIONARY:
			var out := {}
			for key in Dictionary(value).keys():
				if str(key).begins_with("_"):
					continue  # "_note" entries document the file; they are not values
				out[key] = _ints(value[key])
			return out
		TYPE_ARRAY:
			var items: Array = []
			for item in Array(value):
				items.append(_ints(item))
			return items
	return value

## The value at a dotted path ("food.waste_per_operator_meal").
static func value(path: String) -> Variant:
	_ensure_loaded()
	var node: Variant = _data
	for part in path.split("."):
		if typeof(node) != TYPE_DICTIONARY or not Dictionary(node).has(part):
			push_error("Balance value missing: %s" % path)
			return null
		node = node[part]
	return node

static func num(path: String) -> float:
	return float(value(path))

static func count(path: String) -> int:
	return int(value(path))

static func table(path: String) -> Dictionary:
	var found: Variant = value(path)
	return Dictionary(found).duplicate(true) if typeof(found) == TYPE_DICTIONARY else {}

static func list(path: String) -> Array:
	var found: Variant = value(path)
	return Array(found).duplicate(true) if typeof(found) == TYPE_ARRAY else []

## Tests and a future balance editor can swap the whole set.
static func reload() -> void:
	_loaded = false
	_ensure_loaded()
