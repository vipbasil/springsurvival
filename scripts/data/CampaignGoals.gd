extends RefCounted

class_name CampaignGoals

## The run's campaign: three acts, one goal at a time, in order, each opening
## up more of the game. Each act starts from the pressure the operator feels
## then: food, then the machines that hear the shelter, then the WARDEN. A
## goal is done when its check holds; then its reward lands on the table and
## the next goal opens.
##
## check: {"stat": key, "at_least": n}  - a counter GameState.bump_campaign_stat keeps
##        {"locations": n}               - known places on the map
##        {"place_type": type}           - a known place of that type
##        {"any": [check, ...]}          - one of them holds
## reward: material cards, [{"type", "quantity"}]

## The 18 goal ids of campaign v4, in v4 order (indexes 0-8 Act 1, 9-13 Act 2,
## 14-17 Act 3): a save from before v5 kept its place as an index into this list.
const V4_GOAL_IDS := ["step_outside", "drone_scan", "find_facility", "bring_home", "learn_recipe", "growth_medium", "tank", "grow_food", "make_medicine", "survive_visit", "arm", "leaks", "tame", "map_area", "mantis", "rifle", "watchers", "warden"]
const V4_ACT_STARTS := [0, 9, 14]

## The goals themselves live in resources/goals.json (#13 owner rule: no
## gameplay numbers in code): acts in order, each with its title, opening
## logbook line and goals {id, title, how, check, reward, see, log, last?}.
const GOALS_PATH := "res://resources/goals.json"
static var _acts: Array = []
static var _loaded := false

static func acts() -> Array:
	_ensure_loaded()
	return _acts.duplicate(true)

## Every goal in act order, each with "act": its act's index.
static func all_goals() -> Array:
	_ensure_loaded()
	var goals: Array = []
	for act_index in range(_acts.size()):
		for goal in Array(Dictionary(_acts[act_index]).get("goals", [])):
			var entry: Dictionary = Dictionary(goal).duplicate(true)
			entry["act"] = act_index
			goals.append(entry)
	return goals

static func goal_by_id(goal_id: String) -> Dictionary:
	for goal in all_goals():
		if str(Dictionary(goal).get("id", "")) == goal_id:
			return Dictionary(goal)
	return {}

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GOALS_PATH)) if FileAccess.file_exists(GOALS_PATH) else null
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Goals file missing or broken: %s" % GOALS_PATH)
		return
	_acts = Array(_clean(Dictionary(parsed).get("acts", [])))

## Drops "_note" keys; whole numbers become ints (JSON has one number type).
static func _clean(value: Variant) -> Variant:
	match typeof(value):
		TYPE_FLOAT:
			var number: float = value
			return int(number) if is_equal_approx(number, roundf(number)) else number
		TYPE_DICTIONARY:
			var out := {}
			for key in Dictionary(value).keys():
				if not str(key).begins_with("_"):
					out[key] = _clean(value[key])
			return out
		TYPE_ARRAY:
			var items: Array = []
			for item in Array(value):
				items.append(_clean(item))
			return items
	return value




## The goal ids of the first campaign, in order: saved runs map their
## progress through it onto V4_GOAL_IDS by id.
const LEGACY_GOAL_IDS := ["find_place", "bring_home", "learn_recipe", "craft", "own_tape", "map_area", "substrate", "tank", "culture", "arm", "fight", "cage", "tame", "leaks", "records", "mantis", "rifle", "watchers", "warden"]
const LEGACY_ID_MAP := {"find_place": "drone_scan", "substrate": "growth_medium", "culture": "grow_food", "fight": "survive_visit"}

static func act_title(goal: Dictionary) -> String:
	var act := int(goal.get("act", -1))
	var all_acts := acts()
	if act < 0 or act >= all_acts.size():
		return ""
	return "ACT %d  %s" % [act + 1, str(Dictionary(all_acts[act]).get("title", ""))]

## Where a run saved with the first campaign stands in V4_GOAL_IDS: the first goal
## whose id was not among the goals it had done.
static func migrate_legacy_index(legacy_index: int) -> int:
	var done := {}
	if legacy_index > 0:
		done["step_outside"] = true  # new in this list; anyone past goal 1 has been out
	if legacy_index > 1:
		done["find_facility"] = true
	if legacy_index > 8:
		done["make_medicine"] = true  # past the old GROW A CULTURE
	for index in range(mini(legacy_index, LEGACY_GOAL_IDS.size())):
		var legacy_id := str(LEGACY_GOAL_IDS[index])
		done[str(LEGACY_ID_MAP.get(legacy_id, legacy_id))] = true
	for index in range(V4_GOAL_IDS.size()):
		if not done.has(str(V4_GOAL_IDS[index])):
			return index
	return V4_GOAL_IDS.size()

static func reward_text(goal: Dictionary) -> String:
	var parts: Array[String] = []
	for reward_variant in Array(goal.get("reward", [])):
		var reward: Dictionary = reward_variant
		parts.append("%s x%d" % [str(reward.get("type", "")).replace("_", " ").to_upper(), int(reward.get("quantity", 1))])
	return ", ".join(parts)
