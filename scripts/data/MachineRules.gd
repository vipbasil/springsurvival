extends RefCounted

const BalanceData := preload("res://scripts/data/Balance.gd")

## Slow machines that live by nights (#13): the TANK and the MUSHROOM BED.
## Each has named slots that take cards; GameState runs them at night
## (_resolve_machines_night). The tank's cultures and processes stay in
## TankProcessRules; this table says what each machine holds and how the
## simple machines (one culture, one product) work.

const TankProcessRulesData = preload("res://scripts/data/TankProcessRules.gd")

static var MACHINES: Dictionary = BalanceData.table("machines.simple")

static var STARVE_NIGHTS: int = BalanceData.count("machines.starve_nights")

## Materials renamed since older saves: BONE MEAL is now the common FERTILISER;
## PICKLES are PRESERVES.
const LEGACY_MATERIAL_TYPES := {"bone_meal": "fertiliser", "pickles": "preserves"}

static func is_machine(card_type: String) -> bool:
	return MACHINES.has(card_type)

static func spec(card_type: String) -> Dictionary:
	return Dictionary(MACHINES.get(card_type, {}))

static func label(card_type: String) -> String:
	return str(spec(card_type).get("label", card_type.replace("_", " ").to_upper()))

static func slot_names(card_type: String) -> Array:
	return Array(spec(card_type).get("slots", []))

## Which slot of this machine takes a material ("" = it does not fit).
static func slot_for_material(card_type: String, material_type: String) -> String:
	if card_type == "tank":
		return TankProcessRulesData.slot_name_for_material(material_type)
	var machine := spec(card_type)
	if material_type in Array(machine.get("cultures", [])):
		return "culture"
	if material_type in Array(machine.get("feeds", [])):
		return "feed"
	if material_type in Array(machine.get("fertilisers", [])):
		return "fertiliser"
	if material_type in Array(machine.get("foods", [])):
		return "food"
	return ""

static func takes_blueprints(card_type: String) -> bool:
	return "recipe" in slot_names(card_type)

static func default_slots(card_type: String) -> Dictionary:
	var slots := {}
	for slot_name in slot_names(card_type):
		slots[slot_name] = {}
	return slots

## Saved slots for this machine (old saves carry the tank's three).
static func normalize_slots(card_type: String, entry: Dictionary) -> Dictionary:
	if card_type == "tank" or not MACHINES.has(card_type):
		return TankProcessRulesData.normalize_slots(entry)
	var slots := default_slots(card_type)
	for slot_name in slots.keys():
		var held := Dictionary(entry.get(slot_name, {})).duplicate(true)
		if LEGACY_MATERIAL_TYPES.has(str(held.get("type", ""))):
			held["type"] = str(LEGACY_MATERIAL_TYPES[str(held.get("type", ""))])
			held["display_name"] = str(held.get("type", "")).capitalize()
		slots[slot_name] = held
	return slots

## Fed nights one output takes.
static func nights_needed(card_type: String) -> int:
	return maxi(int(spec(card_type).get("nights", 1)), 1)

## The jar's recipe for this culture and food ({} when none matches).
static func jar_recipe(card_type: String, culture_type: String, food_type: String) -> Dictionary:
	for recipe in Array(spec(card_type).get("recipes", [])):
		if str(Dictionary(recipe).get("culture", "")) == culture_type and str(Dictionary(recipe).get("food", "")) == food_type:
			return Dictionary(recipe).duplicate(true)
	return {}

## The feed this culture lives on, for a simple machine (first listed).
static func diet_label(card_type: String) -> String:
	var feeds: Array = Array(spec(card_type).get("feeds", []))
	return "" if feeds.is_empty() else str(feeds[0])
