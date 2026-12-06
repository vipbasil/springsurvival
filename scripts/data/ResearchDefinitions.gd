extends RefCounted

class_name ResearchDefinitions

const EngineRulesData = preload("res://scripts/data/EngineRules.gd")

## Journal research definitions (title, description, notes, recipes) for every
## subject kind. Extracted from GameState.gd; GameState owns the one instance.
##
## The definition bodies below call _get_loaded_research_recipes,
## get_drone_type_definition, the drone command text helpers and the location
## tables by the same names they had in GameState. Those are forwarded to
## GameState through the values passed to _init.

var _recipes_for: Callable
var _drone_definition_for: Callable
var _drone_command_text_for: Callable
var _drone_command_code_text_for: Callable
var LOCATION_SCAVENGE_TABLES: Dictionary
var LOCATION_ENCOUNTER_TABLES: Dictionary

func _init(
	recipes_for: Callable,
	drone_definition_for: Callable,
	drone_command_text_for: Callable,
	drone_command_code_text_for: Callable,
	location_scavenge_tables: Dictionary,
	location_encounter_tables: Dictionary
) -> void:
	_recipes_for = recipes_for
	_drone_definition_for = drone_definition_for
	_drone_command_text_for = drone_command_text_for
	_drone_command_code_text_for = drone_command_code_text_for
	LOCATION_SCAVENGE_TABLES = location_scavenge_tables
	LOCATION_ENCOUNTER_TABLES = location_encounter_tables

func get_definition(subject: Dictionary) -> Dictionary:
	return _get_research_subject_definition(subject)

func _get_loaded_research_recipes(subject_key: String) -> Array:
	return Array(_recipes_for.call(subject_key))

func get_drone_type_definition(drone_type: String) -> Dictionary:
	return Dictionary(_drone_definition_for.call(drone_type))

func _get_drone_action_command_text(drone_type: String) -> String:
	return str(_drone_command_text_for.call(drone_type))

func _get_drone_action_command_code_text(drone_type: String) -> String:
	return str(_drone_command_code_text_for.call(drone_type))

func _get_research_subject_definition(subject: Dictionary) -> Dictionary:
	var subject_kind := str(subject.get("kind", ""))
	var subject_type := str(subject.get("type", ""))
	match subject_kind:
		"material":
			return _get_material_research_definition(subject_type)
		"location":
			return _get_location_research_definition(subject_type)
		"enemy":
			return _get_enemy_research_definition(subject_type)
		"machine":
			return _get_machine_research_definition(subject_type)
		"mechanism":
			return _get_mechanism_research_definition(subject_type)
		"drone":
			return _get_drone_research_definition(subject_type)
		"tape":
			return _get_tape_research_definition(subject_type)
		"resource":
			return _get_resource_research_definition(subject_type)
		"equipment":
			return _get_equipment_research_definition(subject_type)
		"crafted", "structure":
			return _get_structure_research_definition(subject_type)
		_:
			return {}

func _get_material_research_definition(material_type: String) -> Dictionary:
	var subject_key := "material_%s" % material_type
	match material_type:
		"metal":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "METAL",
				"description": "Recovered structural stock. Best used for frames, braces, mounts, and hard-wearing shells.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"spring":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "SPRING",
				"description": "Tension stock. Stores work in a compact form and anchors most wound or snapping mechanisms.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"paper":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "PAPER",
				"description": "Recording stock. Useful for labels, disposable notes, and the outer layers of printable media.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"fiber":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "FIBER",
				"description": "Dry plant stock, bark and stems: it stands in for wood. Pressed into PAPER, binds dried food, and two strips of willow bark left in a jar of cold water overnight make BARK TEA.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"biomass":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "BIOMASS",
				"description": "Wet organic stock. Ferments, binds, and carries scent more readily than harder materials.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"dry_rations":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "DRY RATIONS",
				"description": "Packed preserved food. Stable shelf stock for restoring operator energy.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"medicine":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "MEDICINE",
				"description": "Prepared treatment. Dropped on the operator it gives +2 HP and cures illness at once. Made from BIOMASS and BONE, or grown in a TANK by BACTERIA (on BIOMASS) or MOULD (on GROWTH MEDIUM).",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"growth_medium":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "GROWTH MEDIUM",
				"description": "Prepared bio substrate. Stable organic stock for later cultivation or cage work.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"mushrooms":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "MUSHROOMS",
				"description": "Fungal food. A raw meal (+2 energy) that can make the operator sick (15%), dried with FIBER into DRY RATIONS, grown through FIBER into a SHELTER PANEL, and the spawn for a MUSHROOM BED, which grows more of it from the shelter's scraps.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"vegetables":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "VEGETABLES",
				"description": "Cabbage, carrots, beans and turnips from a GARDEN. A raw meal (+2 energy); soil on them can make the operator sick (5%). Dried with FIBER, two make DRY RATIONS; soured in a FERMENTING JAR, PRESERVES. Both keep.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"preserves":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "PRESERVES",
				"description": "Vegetables or mushrooms soured in brine in a FERMENTING JAR. A meal (+3 energy) that keeps, and safe: fermenting kills what makes raw food dangerous.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"seeds":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "SEEDS",
				"description": "Old seed stock, found at fields and in caches. Carried by the operator onto a FIELD (with a KNIFE or TOOL KIT) they turn it into a GARDEN; onto a bare GARDEN they sow it again. Every harvest keeps one back.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"mould":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "MOULD",
				"description": "Blue-green fuzz with a white rim that grows on a WASTE pile left out 3 nights: the penicillin kind. Kept in a TANK on GROWTH MEDIUM with the MEDICINE recipe, it leaks the drug into the medium: one MEDICINE every 3 fed nights.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"steeping_jar":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "STEEPING JAR",
				"description": "Two strips of willow bark (FIBER) hung in a jar of cold water under a cloth. No fire: by the next morning it has steeped into BARK TEA.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"bark_tea":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "BARK TEA",
				"description": "Willow bark (FIBER) hung in a jar of cold water. No fire: the bitter salicin seeps out overnight, and by morning the STEEPING JAR is BARK TEA. Drunk while sick it doubles the night's chance of getting over it (35% to 70%). It does not cure; MEDICINE does.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"algae_cake":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "ALGAE CAKE",
				"description": "Algae pressed flat and dried in the air until it sets into a dark green cake, as lake people once did with spirulina. No fire. A plain meal (+3 energy) that keeps.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"algae":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "ALGAE",
				"description": "Green pond scum, the spirulina kind. Grown in a TANK it gives FIBER; pressed flat and dried, two make an ALGAE CAKE, the shelter's bread.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"bacteria":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "BACTERIA",
				"description": "Microbial stock. Useful for breakdown, fermentation, and medical processing lines.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"mealworms":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "MEALWORMS",
				"description": "Insect protein stock. In a TANK they eat BIOMASS and turn it into DRY RATIONS; fed, they also leave FERTILISER, their droppings, every 3 nights.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"fertiliser":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "FERTILISER",
				"description": "What a crop needs beyond its feed: ground BONE (2 make one) or the droppings fed MEALWORMS leave in a TANK every 3 nights. In a MUSHROOM BED it makes each flush 2 MUSHROOMS instead of 1, one a flush.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"hide":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "HIDE",
				"description": "Flexible organic sheet stock. Good for wraps, satchels, and quiet padded layers.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"waste":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "WASTE",
				"description": "Scraps from meals and from cultures that eat. It smells at night and draws visitors while it lies on the table. Thrown in the TRASH it smells once, outside. Every WASTE left out makes falling sick a little likelier. Left out 3 nights, the pile grows MOULD. MUSHROOMS eat it: in a MUSHROOM BED they fruit, in a TANK they turn it into BIOMASS (1 scrap a night, 9 BIOMASS every 3 nights).",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"bone":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "BONE",
				"description": "Hard organic stock. Light, rigid, and easy to shape into hooks, pins, and points.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"power_unit":
			return {
				"subject_kind": "material",
				"subject_type": material_type,
				"title": "POWER UNIT",
				"description": "Portable stored charge. Can be dropped directly onto a drone for immediate refilling away from the charge station loop.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_location_research_definition(location_type: String) -> Dictionary:
	var subject_key := "location_%s" % location_type
	var extract_text := _get_location_extracts_text(location_type)
	var risk_text := _get_location_risk_text(location_type)
	match location_type:
		"pond":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "POND",
				"description": "Shallow basin with recoverable wet stock.",
				"notes_sections": _build_location_note_sections("Wet collection site. Good for regenerative biological stock and low-grade harvest.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"crater":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "CRATER",
				"description": "Impact basin with sifted dust and hard edges.",
				"notes_sections": _build_location_note_sections("Broken mineral basin. Good for hard salvage and exposed remains.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"tower":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "TOWER",
				"description": "Elevated relay structure.",
				"notes_sections": _build_location_note_sections("Raised sight and relay point. Valuable, exposed, and usually watched.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"surveillance_zone":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "SURVEILLANCE ZONE",
				"description": "Observed corridor with repeated watch coverage.",
				"notes_sections": _build_location_note_sections("High-signature danger area. Route discipline matters more than yield here.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"facility":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "FACILITY",
				"description": "Industrial structure with repeated joints and work surfaces.",
				"notes_sections": _build_location_note_sections("Dense mechanical salvage site. Better yield, higher risk, good for structural work.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"bunker":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "BUNKER",
				"description": "Sealed shelter construction.",
				"notes_sections": _build_location_note_sections("High-value closed shelter site. Supplies and gear may survive, but access is dangerous.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"garden":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "GARDEN",
				"description": "A FIELD the operator cleared and sowed. VEGETABLES ripen in 3 nights (sown with FERTILISER the crop is 3, else 2); a visit or a drone's PCK harvests them and keeps 1 SEEDS back, and the bed lies bare until sown again. Left ripe or bare 4 nights, it grows over into a FIELD, its wild stock starting from nothing. Every visit leaves tracks, and the creatures of the field stay.",
				"notes_sections": _build_location_note_sections("Tended ground. No wild stock; the crop is everything it gives.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"field":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "FIELD",
				"description": "Open productive ground: wild biomass, fibre, hide and SEEDS. The operator can clear it into a GARDEN: stand on it with SEEDS and a KNIFE or TOOL KIT.",
				"notes_sections": _build_location_note_sections("Renewable organic ground. Lower salvage density, better long-term biological value.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"dump":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "DUMP",
				"description": "Mixed discard site.",
				"notes_sections": _build_location_note_sections("Chaotic salvage field. Good for mixed recovery, bad for predictable safe routes.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"cache":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "CACHE",
				"description": "Small reserve layout.",
				"notes_sections": _build_location_note_sections("Compact stash site. Good for concentrated finds if it has not already been stripped.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"nest":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "NEST",
				"description": "Organic clustered structure.",
				"notes_sections": _build_location_note_sections("High organic yield with biological risk. Good for cages, bad for safe extraction.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"ruin":
			return {
				"subject_kind": "location",
				"subject_type": location_type,
				"title": "RUIN",
				"description": "Broken structure with surviving edges and voids.",
				"notes_sections": _build_location_note_sections("Fragmented old structure. Good for mixed salvage and slow careful reading of the site.", extract_text, risk_text),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _build_location_note_sections(summary_text: String, extract_text: String, risk_text: String) -> Array:
	return [
		{"title": "SUMMARY", "text": summary_text},
		{"title": "EXTRACTS", "text": extract_text},
		{"title": "THREATS", "text": risk_text},
	]

func _get_location_extracts_text(location_type: String) -> String:
	var drop_table: Array = Array(LOCATION_SCAVENGE_TABLES.get(location_type, []))
	if drop_table.is_empty():
		return "no confirmed salvage"
	var parts: Array[String] = []
	for entry_variant in drop_table:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		var entry_kind := str(entry.get("kind", "material"))
		if entry_kind == "power":
			parts.append("POWER UNIT")
			continue
		if entry_kind in ["crafted", "structure", "equipment"]:
			var crafted_name := str(entry.get("display_name", entry.get("result", ""))).strip_edges()
			if crafted_name.is_empty():
				crafted_name = str(entry.get("type", "")).replace("_", " ")
			if not crafted_name.is_empty():
				parts.append(crafted_name.to_upper())
			continue
		var material_type := str(entry.get("type", ""))
		if material_type.is_empty():
			continue
		parts.append(material_type.replace("_", " ").to_upper())
	if parts.is_empty():
		return "no confirmed salvage"
	return _join_readable_list(_dedupe_strings(parts))

func _get_location_risk_text(location_type: String) -> String:
	var encounter_table: Dictionary = Dictionary(LOCATION_ENCOUNTER_TABLES.get(location_type, {}))
	var type_entries: Array = Array(encounter_table.get("types", []))
	if type_entries.is_empty():
		return "no confirmed hostile pattern"
	var parts: Array[String] = []
	for type_entry_variant in type_entries:
		if typeof(type_entry_variant) != TYPE_DICTIONARY:
			continue
		var type_entry: Dictionary = type_entry_variant
		var enemy_type := str(type_entry.get("type", ""))
		if enemy_type.is_empty():
			continue
		parts.append(enemy_type.replace("_", " ").to_upper())
	if parts.is_empty():
		return "no confirmed hostile pattern"
	return _join_readable_list(_dedupe_strings(parts))

static func _dedupe_strings(values: Array[String]) -> Array[String]:
	var deduped: Array[String] = []
	var seen := {}
	for value in values:
		if seen.has(value):
			continue
		seen[value] = true
		deduped.append(value)
	return deduped

static func _join_readable_list(items: Array[String]) -> String:
	if items.is_empty():
		return ""
	if items.size() == 1:
		return items[0]
	if items.size() == 2:
		return "%s and %s" % [items[0], items[1]]
	var head := ""
	for item_index in range(items.size() - 1):
		if item_index > 0:
			head += ", "
		head += items[item_index]
	return "%s, and %s" % [head, items[items.size() - 1]]

func _get_enemy_research_definition(enemy_type: String) -> Dictionary:
	var subject_key := "enemy_%s" % enemy_type
	match enemy_type:
		"surveillance_drone":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "SURVEILLANCE DRONE",
				"description": "A light machine watcher. Useful for masking sightlines and redirecting observation.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"infantry_drone":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "INFANTRY DRONE",
				"description": "A heavier combat chassis. Teaches armor layering and recoil management.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"stalker":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "STALKER",
				"description": "A hostile scavenger. Its carried remnants suggest note-keeping, stalking gear, and field improvisation.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"grizzly":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "GRIZZLY",
				"description": "Heavy animal mass. Suggests insulation, load-bearing hide use, and hook geometry from bone.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"wolf_pack":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "WOLF PACK",
				"description": "Coordinated animal threat. Reveals pack spacing, tether logic, and scent-driven movement.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"warden":
			return {
				"subject_kind": "enemy",
				"subject_type": enemy_type,
				"title": "WARDEN",
				"description": "Heavy enforcement chassis. Dense plating, high strike force, and direct pursuit logic make it the most dangerous field machine yet.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_machine_research_definition(machine_type: String) -> Dictionary:
	var subject_key := "machine_%s" % machine_type
	match machine_type:
		"bench":
			return {
				"subject_kind": "machine",
				"subject_type": machine_type,
				"title": "PROGRAMMING BENCH",
				"description": "Punch-driven media station. Best for discovering recording layouts and tape handling procedures.",
				"notes_sections": _how_it_works_sections("bench", "Punch-driven media station. Best for discovering recording layouts and tape handling procedures."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"route":
			return {
				"subject_kind": "machine",
				"subject_type": machine_type,
				"title": "ROUTE TABLE",
				"description": "Paper plotting station. Useful for route slips, survey marks, and path abstractions.",
				"notes_sections": _how_it_works_sections("route", "Paper plotting station. Useful for route slips, survey marks, and path abstractions."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"charge":
			return {
				"subject_kind": "machine",
				"subject_type": machine_type,
				"title": "CHARGE MACHINE",
				"description": "Spring winding apparatus. A direct reference for charge handling and tension storage.",
				"notes_sections": _how_it_works_sections("charge", "Spring winding apparatus. A direct reference for charge handling and tension storage."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"trash":
			return {
				"subject_kind": "machine",
				"subject_type": machine_type,
				"title": "TRASH",
				"description": "Sorting and discard point. Good for learning reclamation, pulping, and material separation.",
				"notes_sections": _how_it_works_sections("trash", "Sorting and discard point. Good for learning reclamation, pulping, and material separation."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_mechanism_research_definition(mechanism_type: String) -> Dictionary:
	var subject_key := "mechanism_%s" % mechanism_type
	match mechanism_type:
		"tank":
			return {
				"subject_kind": "mechanism",
				"subject_type": mechanism_type,
				"title": "TANK",
				"description": "Portable bioprocess mechanism. Holds a living culture, a consumable feed stock, and a recipe blueprint for continuous slow output.",
				"notes_sections": _how_it_works_sections("tank", "Portable bioprocess mechanism. Holds a living culture, a consumable feed stock, and a recipe blueprint for continuous slow output."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"mushroom_bed":
			return {
				"subject_kind": "mechanism",
				"subject_type": mechanism_type,
				"title": "MUSHROOM BED",
				"description": "A steel crate of compost threaded with mushroom spawn. It eats the shelter's scraps and fruits in the dark. Quiet, cold, and it leaves nothing behind.",
				"notes_sections": _how_it_works_sections("mushroom_bed", "A steel crate of compost threaded with mushroom spawn. It eats the shelter's scraps and fruits in the dark. Quiet, cold, and it leaves nothing behind."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"fermenting_jar":
			return {
				"subject_kind": "mechanism",
				"subject_type": mechanism_type,
				"title": "FERMENTING JAR",
				"description": "A crock of brine weighted with a stone, a cloth over its mouth and a water seal to let the gas out. Bacteria sour the food and keep it. No fire: this is the shelter's only cooking.",
				"notes_sections": _how_it_works_sections("fermenting_jar", "A crock of brine weighted with a stone, a cloth over its mouth and a water seal to let the gas out. Bacteria sour the food and keep it. No fire: this is the shelter's only cooking."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"leak_detector":
			return {
				"subject_kind": "mechanism",
				"subject_type": mechanism_type,
				"title": "LEAK DETECTOR",
				"description": "Analog shelter diagnostic board. Reads the current leak profile across trace, noise, waste, and heat without creating any of it.",
				"notes_sections": _how_it_works_sections("leak_detector", "Analog shelter diagnostic board. Reads the current leak profile across trace, noise, waste, and heat without creating any of it."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_drone_research_definition(drone_type: String) -> Dictionary:
	var subject_key := "drone_%s" % drone_type
	var drone_def := get_drone_type_definition(drone_type)
	if drone_def.is_empty():
		return {}
	return {
		"subject_kind": "drone",
		"subject_type": drone_type,
		"title": str(drone_def.get("title", drone_type.replace("_", " ").to_upper())),
		"description": str(drone_def.get("description", "")),
		"notes_sections": [
			{"title": "ROLE", "text": str(drone_def.get("role_text", ""))},
			{"title": "COMMANDS", "text": _get_drone_action_command_text(drone_type)},
			{"title": "PUNCH CODES", "text": _get_drone_action_command_code_text(drone_type)},
			{"title": "LIMITS", "text": str(drone_def.get("limits_text", ""))},
			{"title": "PROGRAMMING", "text": str(drone_def.get("programming_text", ""))},
		],
		"recipes": _get_loaded_research_recipes(subject_key),
	}

func _get_tape_research_definition(tape_type: String) -> Dictionary:
	var subject_key := "tape_%s" % tape_type
	match tape_type:
		"programmed":
			return {
				"subject_kind": "tape",
				"subject_type": tape_type,
				"title": "PROGRAMMED TAPE",
				"description": "Punched instruction medium. Reveals sequencing, loops, and reusable command patterns.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"blank":
			return {
				"subject_kind": "tape",
				"subject_type": tape_type,
				"title": "BLANK TAPE",
				"description": "Unused media stock. Useful for fresh recording surfaces and clean punched layouts.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_resource_research_definition(resource_type: String) -> Dictionary:
	match resource_type:
		"spring_charge":
			return _get_material_research_definition("power_unit")
		_:
			return {}

func _get_equipment_research_definition(equipment_type: String) -> Dictionary:
	var subject_key := "equipment_%s" % equipment_type
	if EngineRulesData.is_engine_card_type(equipment_type):
		var tier_id := EngineRulesData.tier_of_card_type(equipment_type)
		return {
			"subject_kind": "equipment",
			"subject_type": equipment_type,
			"title": EngineRulesData.title(tier_id),
			"description": str(EngineRulesData.tier(tier_id).get("text", "")) + " Drop it on a drone at home to fit it; double-click the engine plate on the drone to take it out with its tapes and sensors.",
			"recipes": _get_loaded_research_recipes(subject_key),
		}
	if EngineRulesData.is_sensor_card_type(equipment_type):
		var sensor_id := EngineRulesData.sensor_of_card_type(equipment_type)
		return {
			"subject_kind": "equipment",
			"subject_type": equipment_type,
			"title": EngineRulesData.sensor_title(sensor_id),
			"description": str(Dictionary(EngineRulesData.SENSORS.get(sensor_id, {})).get("text", "")) + " Passive: it reads, never emits. Drop it on a drone whose engine has a free sensor slot; SNS k reads slot k into ACC.",
			"recipes": _get_loaded_research_recipes(subject_key),
		}
	match equipment_type:
		"knife":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "KNIFE",
				"description": "Close combat tool. Grants ATTACK +1 per copy when equipped in a universal slot.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"bow":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "BOW",
				"description": "Ranged weapon platform. Grants ATTACK +3 and ARMOR -1 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"plate_mail":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "PLATE MAIL",
				"description": "Heavy layered protection. Grants ARMOR +3 and STEALTH -1 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"hide_cloak":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "HIDE CLOAK",
				"description": "Soft concealment layer. Grants STEALTH +3 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"shovel":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "SHOVEL",
				"description": "A blade cut from scrap sheet, riveted to a wooden handle and bound with cord. Worn by the operator it digs new ROOMS (half a day of loud work). ATTACK +1, UTILITY +1.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"tool_kit":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "TOOL KIT",
				"description": "Field repair and build bundle. Grants UTILITY +3 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"machete":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "MACHETE",
				"description": "Heavy field blade. Grants ATTACK +2 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"scrap_vest":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "SCRAP VEST",
				"description": "Salvaged plate carrier. Grants ARMOR +2 and STEALTH -1 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"shock_baton":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "SHOCK BATON",
				"description": "Powered enforcement weapon. Grants ATTACK +3 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"rifle":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "RIFLE",
				"description": "High-tier military firearm. Grants ATTACK +5 and ARMOR -1 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"riot_gear":
			return {
				"subject_kind": "equipment",
				"subject_type": equipment_type,
				"title": "RIOT GEAR",
				"description": "Heavy enforcement armor. Grants ARMOR +4 and STEALTH -2 per copy when equipped.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_structure_research_definition(crafted_type: String) -> Dictionary:
	var subject_key := "structure_%s" % crafted_type
	match crafted_type:
		"tool_chest":
			return {
				"subject_kind": "structure",
				"subject_type": crafted_type,
				"title": "TOOL CHEST",
				"description": "Heavy workshop storage. Holds stacks and cage items without using table space.",
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"brood_cage":
			return {
				"subject_kind": "structure",
				"subject_type": crafted_type,
				"title": "BROOD CAGE",
				"description": "Containment cage for hostile biological subjects. Empty or occupied, and valid for enemy research when loaded.",
				"notes_sections": _how_it_works_sections("brood_cage", "Containment cage for hostile biological subjects. Empty or occupied, and valid for enemy research when loaded."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"shelter_panel":
			return {
				"subject_kind": "structure",
				"subject_type": crafted_type,
				"title": "SHELTER PANEL",
				"description": "Mushroom mycelium grown through packed fiber until it sets into a light, stiff board. Stood against the walls it soaks up warmth and sound.",
				"notes_sections": _how_it_works_sections("shelter_panel", "Mushroom mycelium grown through packed fiber until it sets into a light, stiff board. Stood against the walls it soaks up warmth and sound."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"room":
			return {
				"subject_kind": "structure",
				"subject_type": crafted_type,
				"title": "ROOM",
				"description": "A room the operator dug deeper into the earth under the shelter, propped with boards. Each room is its own table behind its door.",
				"notes_sections": _how_it_works_sections("room", "A room the operator dug deeper into the earth under the shelter, propped with boards. Each room is its own table behind its door."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		"archive_shelf":
			return {
				"subject_kind": "structure",
				"subject_type": crafted_type,
				"title": "ARCHIVE SHELF",
				"description": "Paper and archive storage. Keeps knowledge stock organized without consuming active table area.",
				"notes_sections": _how_it_works_sections("archive_shelf", "Paper and archive storage. Keeps knowledge stock organized without consuming active table area."),
				"recipes": _get_loaded_research_recipes(subject_key),
			}
		_:
			return {}

func _get_crafted_research_definition(crafted_type: String) -> Dictionary:
	return _get_structure_research_definition(crafted_type)

## WHAT IT IS + HOW IT WORKS for the shelter's machines, mechanisms and
## structures (the journal had only a one-line description). The TANK's
## processes come from TankProcessRules, so the page cannot drift from the rules.
const HOW_IT_WORKS := {
	"bench": "Drop a blank tape here to punch a program. Watch its test walk on the map, then EXIT and name the tape. Blueprints that list the BENCH are crafted on it with the operator.",
	"route": "Drop a drone with a loaded tape on the ROUTE TABLE to send it out. The tape decides where it walks and what it does there.",
	"charge": "Stack a drone and the operator on the CHARGE MACHINE. The operator winds the drone's spring: it costs energy and makes heat and noise.",
	"trash": "Drop a card here to throw it away. It is gone for good.",
	"tank": "Drop a CULTURE, its FEED and the matching BLUEPRINT on the tank. The culture eats every night; fed, it works toward its output, which lands next to the tank. Fed MEALWORMS also leave FERTILISER every 3 nights. MUSHROOMS eat WASTE, from the feed slot or else off the table, and slowly make BIOMASS. Two hungry nights kill it. Double-click the tank to take everything back.",
	"mushroom_bed": "Drop MUSHROOMS on the bed once as spawn. One WASTE or BIOMASS feeds it for 3 nights, from its slot or else from the table, and every 2 fed nights it gives MUSHROOMS. FERTILISER in its slot makes the flush 2 instead of 1, one a flush. Two hungry nights kill the spawn. Double-click to take everything back.",
	"fermenting_jar": "Drop BACTERIA on the jar once as the starter: it lives on in the brine. Load VEGETABLES or MUSHROOMS; every night it turns 2 of them into 2 PRESERVES, which land next to the jar. Nothing to feed, nothing dies. Double-click to take everything back.",
	"leak_detector": "Keep it on the table: it shows how much trace, noise, waste and heat the shelter is giving off. It makes none itself.",
	"brood_cage": "Drop a creature on the cage to hold it, then feed it to tame it. A tamed animal fights beside the operator. A caged creature can be studied on the JOURNAL.",
	"room": "Drop the operator on the door to go in: the table shows that room, with a door back out. Drop any card on a door to send it in. Double-click the name to rename the room. Rooms can hold rooms. Every room has the JOURNAL and the TRASH. Everything keeps working wherever it lies: food is eaten, machines run.",
	"shelter_panel": "Keep it on the table: each panel cuts the heat and noise the shelter gives off by a quarter, two panels at most. It does nothing for tracks or the smell of waste.",
	"archive_shelf": "Click it to open the shelf. Cards kept there are off the table but not lost.",
}

func _how_it_works_sections(subject_type: String, description: String) -> Array:
	var sections: Array = [{"title": "WHAT IT IS", "text": description}]
	if HOW_IT_WORKS.has(subject_type):
		sections.append({"title": "HOW IT WORKS", "text": str(HOW_IT_WORKS[subject_type]), "max_lines": 5})
	if subject_type == "tank":
		var lines: PackedStringArray = []
		for process_id in TankProcessRules.PROCESS_SPECS.keys():
			var spec: Dictionary = TankProcessRules.PROCESS_SPECS[process_id]
			var nights := TankProcessRules.nights_for_process(str(process_id))
			lines.append("%s + %s > %s  every %d night%s" % [
				str(spec.get("culture_type", "")).replace("_", " ").to_upper(),
				str(spec.get("feed_type", "")).replace("_", " ").to_upper(),
				str(spec.get("result_type", "")).replace("_", " ").to_upper(),
				nights,
				"" if nights == 1 else "s",
			])
		sections.append({"title": "PROCESSES", "text": "\n".join(lines), "max_lines": 6})
	return sections
