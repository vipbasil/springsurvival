extends RefCounted

const BalanceData := preload("res://scripts/data/Balance.gd")



## Drone engines (issue #18). The engine is a separate card that is fitted
## into a drone's engine slot. It decides the language: which opcodes the
## drone can read, how many punch tapes it holds (coroutines, switched with
## YLD), how many passive sensors it carries (read with SNS) and how long a
## tape may be. Tapes and sensors live in the engine and move with it.

const STRAIGHT_OPS := ["nop", "mov", "rot", "scn", "pck", "drp", "atk", "chg", "die", "out"]
const LOOP_OPS := ["set", "inc", "dec", "jmp", "jnz"]
const MULTI_OPS := ["sns", "yld"]

const TIER_TEXT := {
	"clockwork": {
		"title": "CLOCKWORK",
		"reads": STRAIGHT_OPS,
		"text": "A spring and an escapement. Reads one straight tape, row after row, no jumps. {rows} rows.",
	},
	"loop": {
		"title": "LOOP ENGINE",
		"reads": STRAIGHT_OPS + LOOP_OPS + MULTI_OPS,
		"text": "A cam wheel and a counter. Reads loops and counters (SET INC DEC JMP JNZ), holds {tape_slots} tapes switched by YLD and {sensor_slots} sensor read by SNS. {rows} rows a tape.",
	},
	"drum": {
		"title": "DRUM ENGINE",
		"reads": STRAIGHT_OPS + LOOP_OPS + MULTI_OPS,
		"text": "A pin drum with tape gates. Holds {tape_slots} tapes switched by YLD and {sensor_slots} sensors. {rows} rows a tape.",
	},
}

## Tier sizes (tape slots, sensor slots, rows) come from balance.json.
static var TIERS: Dictionary = _build_tiers()

static func _build_tiers() -> Dictionary:
	var sizes: Dictionary = BalanceData.table("engines.tiers")
	var tiers := {}
	for tier in TIER_TEXT.keys():
		var entry: Dictionary = Dictionary(TIER_TEXT[tier]).duplicate(true)
		var size: Dictionary = Dictionary(sizes.get(tier, {}))
		for key in size.keys():
			entry[key] = int(size[key])
		entry["text"] = str(entry.get("text", "")).format(size)
		tiers[tier] = entry
	return tiers

## Analog, passive sensors: they only read (0-9) and never emit anything.
const SENSORS := {
	"whisker": {"title": "WHISKER", "text": "Contact wire. 9 when the way ahead is blocked (edge of the map or a place with creatures in it), else 0."},
	"nose": {"title": "SCENT TUBE", "text": "A bellows draws air through a glass reagent tube; creature scent stains it along a scale. Creature smell here, 0-9: residents of the places within 2 steps, nearer counts more."},
	"light": {"title": "LIGHT CELL", "text": "Selenium cell. Daylight, 9 at dawn down to 0 at dusk."},
	"scale": {"title": "SPRING SCALE", "text": "Load spring. How much the drone carries, 0-9 (one per item picked up)."},
	"gauge": {"title": "TENSION GAUGE", "text": "Spring tension. Power left, 9 full down to 0 empty."},
	"lodestone": {"title": "LODESTONE", "text": "Needle to home. How many eighth turns right (ROT 1 each) until the drone faces home, 0-7; 0 also when at home."},
}

## Card types (they follow the recipe result names).
const ENGINE_CARD_TYPES := {"clockwork_engine": "clockwork", "loop_engine": "loop", "drum_engine": "drum"}
## Names from before the LOOP ENGINE was called that.
const LEGACY_TIERS := {"cam": "loop"}
const LEGACY_CARD_TYPES := {"cam_engine": "loop_engine", "vane_nose": "scent_tube"}
const SENSOR_CARD_TYPES := {"whisker": "whisker", "scent_tube": "nose", "light_cell": "light", "spring_scale": "scale", "tension_gauge": "gauge", "lodestone": "lodestone"}

static func is_engine_card_type(card_type: String) -> bool:
	return ENGINE_CARD_TYPES.has(card_type)

static func is_sensor_card_type(card_type: String) -> bool:
	return SENSOR_CARD_TYPES.has(card_type)

static func tier_of_card_type(card_type: String) -> String:
	return str(ENGINE_CARD_TYPES.get(card_type, ""))

static func sensor_of_card_type(card_type: String) -> String:
	return str(SENSOR_CARD_TYPES.get(card_type, ""))

static func card_type_of_tier(tier_id: String) -> String:
	for card_type in ENGINE_CARD_TYPES.keys():
		if str(ENGINE_CARD_TYPES[card_type]) == tier_id:
			return str(card_type)
	return ""

static func card_type_of_sensor(sensor_id: String) -> String:
	for card_type in SENSOR_CARD_TYPES.keys():
		if str(SENSOR_CARD_TYPES[card_type]) == sensor_id:
			return str(card_type)
	return ""

static func sensor_title(sensor_id: String) -> String:
	return str(Dictionary(SENSORS.get(sensor_id, {})).get("title", sensor_id.to_upper()))

static func tier(tier_id: String) -> Dictionary:
	return Dictionary(TIERS.get(tier_id, {}))

static func title(tier_id: String) -> String:
	return str(tier(tier_id).get("title", "NO ENGINE"))

static func tape_slots(tier_id: String) -> int:
	return int(tier(tier_id).get("tape_slots", 0))

static func sensor_slots(tier_id: String) -> int:
	return int(tier(tier_id).get("sensor_slots", 0))

static func max_rows(tier_id: String) -> int:
	return int(tier(tier_id).get("rows", 0))

static func reads(tier_id: String, op_type: String) -> bool:
	return Array(tier(tier_id).get("reads", [])).has(op_type)

## The lowest engine that reads an opcode ("" when none does).
static func first_tier_reading(op_type: String) -> String:
	for tier_id in ["clockwork", "loop", "drum"]:
		if reads(tier_id, op_type):
			return tier_id
	return ""

## An engine record as kept on a drone or on a loose engine card.
static func make_engine(given_tier_id: String, tapes: Array = [], sensors: Array = []) -> Dictionary:
	var tier_id := str(LEGACY_TIERS.get(given_tier_id, given_tier_id))
	if not TIERS.has(tier_id):
		return {"type": "", "tapes": [], "sensors": []}
	var tape_list: Array = []
	for index in range(tape_slots(tier_id)):
		tape_list.append(str(tapes[index]) if index < tapes.size() else "")
	var sensor_list: Array = []
	for index in range(sensor_slots(tier_id)):
		var sensor_id := str(sensors[index]) if index < sensors.size() else ""
		sensor_list.append(sensor_id if SENSORS.has(sensor_id) else "")
	return {"type": tier_id, "tapes": tape_list, "sensors": sensor_list}

static func normalize_engine(value: Variant) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return make_engine("")
	var entry := Dictionary(value)
	return make_engine(str(entry.get("type", "")), Array(entry.get("tapes", [])), Array(entry.get("sensors", [])))

static func loaded_tapes(engine: Dictionary) -> Array:
	var result: Array = []
	for tape_id in Array(engine.get("tapes", [])):
		if not str(tape_id).is_empty():
			result.append(str(tape_id))
	return result

static func fitted_sensors(engine: Dictionary) -> Array:
	var result: Array = []
	for sensor_id in Array(engine.get("sensors", [])):
		if not str(sensor_id).is_empty():
			result.append(str(sensor_id))
	return result
