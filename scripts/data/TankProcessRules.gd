extends RefCounted

class_name TankProcessRules

const PROCESS_SPECS := {
	"fiber_cycle": {
		"recipe_result": "FIBER",
		"culture_type": "algae",
		"feed_type": "growth_medium",
		"result_type": "fiber",
		"display_name": "Fiber",
		"quantity": 1,
		"duration": 36.0,
		"feed_consumed": false,
	},
	"medicine_cycle": {
		"recipe_result": "MEDICINE",
		"culture_type": "bacteria",
		"feed_type": "biomass",
		"result_type": "medicine",
		"display_name": "Medicine",
		"quantity": 1,
		"duration": 54.0,
		"feed_consumed": true,
	},
	"rations_cycle": {
		"recipe_result": "DRY RATIONS",
		"culture_type": "mealworms",
		"feed_type": "biomass",
		"result_type": "dry_rations",
		"display_name": "Dry Rations",
		"quantity": 1,
		"duration": 18.0,
		"feed_consumed": true,
	},
	## MOULD (#19): bread mould, the penicillin kind, grown on GROWTH MEDIUM;
	## what it leaks into the medium is the drug. Slower than BACTERIA, but
	## it lives on medium instead of eating BIOMASS.
	"mould_medicine_cycle": {
		"recipe_result": "MEDICINE",
		"culture_type": "mould",
		"feed_type": "growth_medium",
		"result_type": "medicine",
		"display_name": "Medicine",
		"quantity": 1,
		"duration": 54.0,
		"feed_consumed": false,
	},
	"biomass_cycle": {
		"recipe_result": "BIOMASS",
		"culture_type": "mushrooms",
		"feed_type": "growth_medium",
		"result_type": "biomass",
		"display_name": "Biomass",
		"quantity": 1,
		"duration": 36.0,
		"feed_consumed": false,
	},
}

const RECIPE_RESULT_TO_PROCESS := {
	"FIBER": "fiber_cycle",
	"MEDICINE": "medicine_cycle",
	"DRY RATIONS": "rations_cycle",
	"BIOMASS": "biomass_cycle",
}

const CULTURE_TYPES := ["algae", "bacteria", "mealworms", "mushrooms", "mould"]

## Tanks run by nights (#13). What each living culture eats every night, how
## many fed nights one output takes, how long one GROWTH MEDIUM lasts, and
## which cultures leave WASTE.
const CULTURE_FEED := {"mealworms": "biomass", "bacteria": "biomass", "algae": "growth_medium", "mushrooms": "growth_medium", "mould": "growth_medium"}
const PROCESS_NIGHTS := {"rations_cycle": 2, "medicine_cycle": 2, "biomass_cycle": 1, "fiber_cycle": 1, "mould_medicine_cycle": 3}
const MEDIUM_NIGHTS := 2
const STARVE_NIGHTS := 2
const WASTE_CULTURES := ["mealworms", "bacteria"]
## Fed mealworms also leave FERTILISER (their droppings): one every this
## many fed nights, whatever the tank is making.
const FERTILISER_CULTURES := {"mealworms": 3}

static func feed_for_culture(culture_type: String) -> String:
	return str(CULTURE_FEED.get(culture_type, ""))

static func nights_for_process(process_id: String) -> int:
	return int(PROCESS_NIGHTS.get(normalize_process_id(process_id), 1))

## The process the tank's recipe runs with its culture ({} when they do not
## match). Feed is checked separately, night by night.
static func process_for_culture_and_recipe(tank_slots: Dictionary) -> Dictionary:
	var slots := normalize_slots(tank_slots)
	var culture_card: Dictionary = Dictionary(slots.get("culture", {}))
	var recipe_card: Dictionary = Dictionary(slots.get("recipe", {}))
	if culture_card.is_empty() or recipe_card.is_empty():
		return {}
	var process_id := process_id_for_recipe_and_culture(str(recipe_card.get("result", "")), str(culture_card.get("type", "")))
	var spec := spec_for_process_id(process_id)
	if spec.is_empty() or str(culture_card.get("type", "")) != str(spec.get("culture_type", "")):
		return {}
	spec["process_id"] = process_id
	return spec
const FEED_TYPES := ["growth_medium", "biomass"]
const LEGACY_PROCESS_IDS := {
	"algae_to_fiber": "fiber_cycle",
	"bacteria_to_medicine": "medicine_cycle",
	"mealworms_to_rations": "rations_cycle",
}

static func process_specs() -> Dictionary:
	return PROCESS_SPECS.duplicate(true)

static func default_slots() -> Dictionary:
	return {
		"culture": {},
		"feed": {},
		"recipe": {},
	}

static func normalize_slots(entry: Dictionary) -> Dictionary:
	var slots := default_slots()
	if entry.is_empty():
		return slots
	slots["culture"] = Dictionary(entry.get("culture", {})).duplicate(true)
	slots["feed"] = Dictionary(entry.get("feed", {})).duplicate(true)
	slots["recipe"] = Dictionary(entry.get("recipe", {})).duplicate(true)
	return slots

static func normalize_batch(entry: Dictionary, default_duration: float) -> Dictionary:
	if entry.is_empty():
		return {}
	var process_id := normalize_process_id(str(entry.get("process_id", "")))
	if process_id.is_empty():
		return {}
	var spec := spec_for_process_id(process_id)
	if spec.is_empty():
		return {}
	var duration := maxf(float(entry.get("duration", default_duration)), 0.1)
	var ends_at := float(entry.get("ends_at", 0.0))
	if ends_at <= 0.0:
		ends_at = float(Time.get_unix_time_from_system()) + duration
	return {
		"process_id": process_id,
		"result_type": str(entry.get("result_type", spec.get("result_type", ""))),
		"display_name": str(entry.get("display_name", spec.get("display_name", "Tank Batch"))),
		"quantity": maxi(int(entry.get("quantity", int(spec.get("quantity", 1)))), 1),
		"duration": duration,
		"ends_at": ends_at,
	}

static func normalize_process_id(process_id: String) -> String:
	var normalized := process_id.strip_edges()
	if normalized.is_empty():
		return ""
	return str(LEGACY_PROCESS_IDS.get(normalized, normalized))

static func is_tank_recipe_result(recipe_result: String) -> bool:
	return RECIPE_RESULT_TO_PROCESS.has(recipe_result.strip_edges().to_upper())

static func process_id_for_recipe_result(recipe_result: String) -> String:
	return str(RECIPE_RESULT_TO_PROCESS.get(recipe_result.strip_edges().to_upper(), ""))

## One recipe can be made by more than one culture (MEDICINE: BACTERIA or
## MOULD): the process whose culture matches, else the recipe's default.
static func process_id_for_recipe_and_culture(recipe_result: String, culture_type: String) -> String:
	var wanted := recipe_result.strip_edges().to_upper()
	for process_id in PROCESS_SPECS.keys():
		var spec: Dictionary = PROCESS_SPECS[process_id]
		if str(spec.get("recipe_result", "")) == wanted and str(spec.get("culture_type", "")) == culture_type:
			return str(process_id)
	return process_id_for_recipe_result(recipe_result)

static func spec_for_process_id(process_id: String) -> Dictionary:
	var normalized := normalize_process_id(process_id)
	if normalized.is_empty():
		return {}
	return Dictionary(PROCESS_SPECS.get(normalized, {})).duplicate(true)

static func slot_name_for_material(material_type: String) -> String:
	var normalized := material_type.strip_edges().to_lower()
	if normalized in CULTURE_TYPES:
		return "culture"
	if normalized in FEED_TYPES:
		return "feed"
	return ""

static func process_spec_for_slots(tank_slots: Dictionary) -> Dictionary:
	var slots := normalize_slots(tank_slots)
	var culture_card: Dictionary = Dictionary(slots.get("culture", {}))
	var feed_card: Dictionary = Dictionary(slots.get("feed", {}))
	var recipe_card: Dictionary = Dictionary(slots.get("recipe", {}))
	if culture_card.is_empty() or feed_card.is_empty() or recipe_card.is_empty():
		return {}
	if maxi(int(feed_card.get("quantity", 0)), 0) <= 0:
		return {}
	var process_id := process_id_for_recipe_and_culture(str(recipe_card.get("result", "")), str(culture_card.get("type", "")))
	if process_id.is_empty():
		return {}
	var spec := spec_for_process_id(process_id)
	if spec.is_empty():
		return {}
	if str(culture_card.get("type", "")) != str(spec.get("culture_type", "")):
		return {}
	if str(feed_card.get("type", "")) != str(spec.get("feed_type", "")):
		return {}
	spec["process_id"] = process_id
	return spec
