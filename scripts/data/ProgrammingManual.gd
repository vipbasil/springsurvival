extends RefCounted

class_name ProgrammingManual

## The journal's MANUAL (#16): how punch tapes run, every opcode with its
## holes, the engines, the sensors and worked tapes. CLOCKWORK pages are
## there from the start; the LOOP pages (loops, SNS, YLD, sensors, the longer
## examples) appear once a LOOP or DRUM engine is known.

const EngineRulesData = preload("res://scripts/data/EngineRules.gd")
const PunchEncodingData = preload("res://scripts/data/PunchEncoding.gd")

const OPS := {
	"MOV": "One step forward the way the drone faces. Blocked at the map's edge.",
	"ROT": "Turn by the next row: +1 is an eighth turn right, +2 a quarter, 4 a half turn; -1 (11111) an eighth left.",
	"SCN": "Look. Spider and mantis scan the tile ahead. The butterfly sees up to 3 steps around: always what is under it, less sure the farther (75%, 50%, 25%).",
	"PCK": "Pick up at a known place the drone stands on (spider only). Finds come home with it.",
	"DRP": "Drop. No field effect yet.",
	"ATK": "Strike during a fight (spider, mantis). Outside a fight it only arms.",
	"CHG": "Wind one power back into the drone.",
	"OUT": "Signal. No field effect yet.",
	"DIE": "Stop here. Stopping at home counts as returned: finds are kept.",
	"NOP": "Do nothing for one step.",
	"SET": "Put the next row's number (0-31) into ACC, the counter.",
	"INC": "ACC + 1.",
	"DEC": "ACC - 1.",
	"JMP": "Go to step N (the next row). Steps count from 0; a command with its number row is one step.",
	"JNZ": "Go to step N if ACC is not 0; else go on.",
	"SNS": "Read sensor slot N (the next row) into ACC, 0-9.",
	"YLD": "Hand over to the engine's next tape. Each tape keeps its own step and ACC.",
}

const STRAIGHT := ["MOV", "ROT", "SCN", "PCK", "DRP", "ATK", "CHG", "OUT", "DIE", "NOP"]
const LOOPS := ["SET", "INC", "DEC", "JMP", "JNZ"]
const MULTI := ["SNS", "YLD"]

const CODES := {"NOP": 0, "MOV": 1, "ROT": 2, "SNS": 3, "CHG": 4, "SCN": 5, "PCK": 6, "DRP": 7, "OUT": 8, "INC": 9, "DEC": 10, "SET": 11, "YLD": 12, "JNZ": 13, "JMP": 15, "DIE": 17, "ATK": 18}

static func holes(op: String) -> String:
	return PunchEncodingData.bits_for_index(int(CODES.get(op, 0)))

static func _op_items(ops: Array) -> Array:
	var items: Array = []
	for op in ops:
		items.append({"holes": holes(str(op)), "head": str(op), "text": str(OPS.get(op, ""))})
	return items

static func page_key(title: String) -> String:
	return "__manual_%s__" % title.to_lower().replace(" ", "_").replace(":", "")

## Subjects each page is about (#7): chips on the page, and a MANUAL link on
## those subjects' pages.
const SEE := {
	"MANUAL: TAPES": ["machine_bench", "tape_blank", "tape_programmed"],
	"MANUAL: CLOCKWORK": ["equipment_clockwork_engine", "drone_spider", "drone_butterfly", "drone_mantis"],
	"MANUAL: FIRST TAPES": ["drone_spider", "drone_butterfly", "drone_mantis"],
	"MANUAL: MORE": ["equipment_loop_engine", "machine_bench"],
	"MANUAL: LOOP": ["equipment_loop_engine", "equipment_drum_engine"],
	"MANUAL: SENSORS": ["equipment_whisker", "equipment_scent_tube", "equipment_light_cell", "equipment_spring_scale", "equipment_tension_gauge", "equipment_lodestone"],
	"MANUAL: LOOPS": ["equipment_loop_engine", "equipment_drum_engine"],
}

static func _page(title: String, left: Array, right: Array) -> Dictionary:
	return {
		"subject_key": page_key(title),
		"see": Array(SEE.get(title, [])).duplicate(),
		"subject_kind": "manual",
		"subject_type": "manual",
		"title": title,
		"locked": false,
		"unread": false,
		"attempts": 0,
		"recipes": [],
		"recipe_ids": [],
		"manual_left": left,
		"manual_right": right,
	}

static func build_pages(advanced: bool) -> Array:
	var pages := _build_chapters(advanced)
	# CONTENTS first: every chapter as a link.
	var links: Array = []
	for page in pages:
		links.append({"head": str(Dictionary(page).get("title", "")).trim_prefix("MANUAL: "), "link": str(Dictionary(page).get("subject_key", ""))})
	var half := ceili(float(links.size()) / 2.0)
	var contents := _page("MANUAL: CONTENTS", links.slice(0, half), links.slice(half))
	contents["manual_contents"] = true
	return [contents] + pages

static func _build_chapters(advanced: bool) -> Array:
	var pages: Array = []
	pages.append(_page("MANUAL: TAPES", [
		{"head": "A TAPE", "text": "Each row is 5 holes, punched at the BENCH. A row is one command; ROT, SET, JMP, JNZ and SNS read the next row as their number."},
		{"head": "A RUN", "text": "The drone leaves home facing north and reads its tape step by step. Every step costs 1 power. At 0 power it stops where it is."},
		{"head": "COMING HOME", "text": "A drone that stops at home (DIE or the end of the tape) has returned: its finds are kept. Stopped outside, it waits to be recovered."},
		{"head": "THE BENCH", "text": "The map beside the punch dry-runs the tape as you punch it. A PAPER patch glues over the last row."},
	], [
		{"head": "ENGINES", "text": "The engine is the drone's brain: a card dropped on the drone at home. It decides which commands the drone reads, how many tapes and sensors it holds and how long a tape may be."},
		{"head": EngineRulesData.title("clockwork"), "text": str(EngineRulesData.tier("clockwork").get("text", ""))},
		{"head": EngineRulesData.title("loop"), "text": str(EngineRulesData.tier("loop").get("text", "")) if advanced else "Not yet built. The BENCH can make one."},
		{"head": EngineRulesData.title("drum"), "text": str(EngineRulesData.tier("drum").get("text", "")) if advanced else "Unknown."},
		{"head": "STOPS", "text": "A drone stops and says so when its engine meets a command it cannot read."},
	]))
	var straight := _op_items(STRAIGHT)
	pages.append(_page("MANUAL: CLOCKWORK", straight.slice(0, 5), straight.slice(5)))
	pages.append(_page("MANUAL: FIRST TAPES", [
		{"head": "OUT AND BACK", "text": "MOV  MOV  ROT 4  MOV  MOV  DIE\nTwo steps out, a half turn, two steps home. 7 rows."},
		{"head": "LOOK AHEAD", "text": "SCN  MOV  ROT 4  MOV  DIE\nThe starting tape: scan the tile ahead, step out and back."},
		{"head": "PICKUP RUN", "text": "MOV  MOV  MOV  PCK  PCK  ROT 4  MOV  MOV  MOV  DIE\nFor a place 3 steps north. Spider only. 11 rows."},
	], [
		{"head": "WHO DOES WHAT", "text": "SPIDER: every command; hauls with PCK.\nBUTTERFLY: MOV ROT SCN only; wide scan.\nMANTIS: MOV ROT SCN ATK; fights."},
		{"head": "TURNS", "text": "8 headings: ROT 2 is a quarter turn right, ROT -2 left. Diagonal steps count as one step."},
	]))
	if not advanced:
		pages.append(_page("MANUAL: MORE", [
			{"head": "LOOPS AND SENSORS", "text": "Counters, jumps, several tapes and sensors need a better engine. Study the BENCH on the JOURNAL for the LOOP ENGINE."},
		], []))
		return pages
	var loops := _op_items(LOOPS)
	pages.append(_page("MANUAL: LOOP", loops, _op_items(MULTI)))
	var sensor_items: Array = []
	for sensor_id in ["whisker", "nose", "light", "scale", "gauge", "lodestone"]:
		sensor_items.append({"head": EngineRulesData.sensor_title(sensor_id), "text": str(Dictionary(EngineRulesData.SENSORS[sensor_id]).get("text", ""))})
	pages.append(_page("MANUAL: SENSORS", [{"head": "PASSIVE", "text": "Sensors only read; they never make noise or light. Drop one on a drone whose engine has a free sensor slot. SNS 0 reads slot 0."}] + sensor_items.slice(0, 2), sensor_items.slice(2)))
	pages.append(_page("MANUAL: LOOPS", [
		{"head": "SCAN LOOP", "text": "SET 3  MOV  SCN  DEC  JNZ 1  ROT 4  MOV  MOV  MOV  DIE\nThree steps out scanning each tile, then home. Step 1 is the MOV (SET 3 is step 0)."},
		{"head": "COUNT HOME", "text": "Out with SET n  MOV  DEC  JNZ 1; back with ROT 4 and the same loop. One tape for any distance."},
	], [
		{"head": "TWO TAPES", "text": "Tape 1: MOV  YLD  JMP 0\nTape 2: SNS 0  JNZ 4  YLD  JMP 0  ROT 4 ...\nWith a WHISKER in slot 0: tape 1 walks a step, tape 2 feels ahead; when blocked it jumps to step 4, turns and keeps the drone."},
		{"head": "HOME WHEN LOW", "text": "With a TENSION GAUGE in slot 0: SNS 0, then DEC down to a mark and JNZ to keep working; at the mark, turn and walk home."},
		{"head": "FIND HOME", "text": "With a LODESTONE in slot 0:\nSNS 0  JNZ 3  JMP 5  ROT 1  JMP 0  MOV ...\nIt turns an eighth at a time until it reads 0, then walks (step 5)."},
	]))
	return pages
