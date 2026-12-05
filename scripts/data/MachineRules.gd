extends RefCounted

## Slow machines that live by nights (#13): the TANK and the MUSHROOM BED.
## Each has named slots that take cards; GameState runs them at night
## (_resolve_machines_night). The tank's cultures and processes stay in
## TankProcessRules; this table says what each machine holds and how the
## simple machines (one culture, one product) work.

const TankProcessRulesData = preload("res://scripts/data/TankProcessRules.gd")

const MACHINES := {
	"tank": {
		"label": "TANK",
		"slots": ["culture", "feed", "recipe"],
	},
	## A crate of damp substrate. Mushroom spawn eats scraps (WASTE) or
	## biomass every night and fruits every 2 fed nights; BONE MEAL fertilises
	## it to fruit every night (one lasts 3 nights). Quiet, leaves no waste.
	## Without the slot fed, it takes its night's WASTE from the table.
	"mushroom_bed": {
		"label": "MUSHROOM BED",
		"slots": ["culture", "feed", "fertiliser"],
		"cultures": ["mushrooms"],
		"feeds": ["waste", "biomass"],
		"fertilisers": ["bone_meal"],
		"eats_table": "waste",
		"output": "mushrooms",
		"output_quantity": 1,
		"nights": 2,
		"fertilised_nights": 1,
		"fertiliser_lasts": 3,
		"leaves_waste": 0,
	},
}

const STARVE_NIGHTS := 2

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
		slots[slot_name] = Dictionary(entry.get(slot_name, {})).duplicate(true)
	return slots

## Fed nights one output takes (fertilised or not).
static func nights_needed(card_type: String, fertilised: bool) -> int:
	var machine := spec(card_type)
	return maxi(int(machine.get("fertilised_nights" if fertilised else "nights", 1)), 1)

## The feed this culture lives on, for a simple machine (first listed).
static func diet_label(card_type: String) -> String:
	var feeds: Array = Array(spec(card_type).get("feeds", []))
	return "" if feeds.is_empty() else str(feeds[0])
