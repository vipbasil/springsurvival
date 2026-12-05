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
## reward: material cards, [{"type", "quantity"}]

## act: the act a goal belongs to; ACTS holds their titles.
const ACTS := ["SURVIVE THE FIRST WEEK", "GO QUIET", "BREAK THE WATCH"]

## Journal links (#7): the subjects each goal is about. A goal's page shows
## them as chips; a subject's page shows the current goal that needs it.
const GOAL_SEE := {
	"step_outside": ["machine_route"],
	"drone_scan": ["drone_butterfly", "machine_route"],
	"find_facility": ["location_facility"],
	"bring_home": ["drone_spider"],
	"learn_recipe": ["machine_journal"],
	"growth_medium": ["material_growth_medium", "material_biomass", "material_fiber"],
	"tank": ["mechanism_tank", "location_facility", "material_metal", "material_hide"],
	"grow_food": ["mechanism_tank", "material_mealworms", "material_biomass", "material_dry_rations"],
	"make_medicine": ["material_medicine", "material_bacteria", "material_bone"],
	"arm": ["equipment_knife", "equipment_bow", "equipment_machete"],
	"leaks": ["mechanism_leak_detector"],
	"tame": ["structure_brood_cage", "location_nest"],
	"map_area": ["drone_butterfly"],
	"mantis": ["drone_mantis", "location_facility"],
	"rifle": ["equipment_rifle", "location_tower"],
	"watchers": ["enemy_surveillance_drone"],
	"warden": ["enemy_warden", "location_tower"],
	"records": ["structure_archive_shelf", "location_ruin"],
}

const GOALS := [
	{
		"id": "step_outside",
		"act": 0,
		"title": "STEP OUTSIDE",
		"how": "Put the operator on the ROUTE TABLE to go out on foot. Each trip costs energy and leaves tracks. You may find a place, a scrap of food, or something that follows you home.",
		"check": {"stat": "operator_trips", "at_least": 1},
		"reward": [{"type": "dry_rations", "quantity": 1}],
	},
	{
		"id": "drone_scan",
		"act": 0,
		"title": "SEND A DRONE INSTEAD",
		"how": "Load the BUTTERFLY with a tape that scans (SCN) and send it from the ROUTE TABLE. A drone leaves no tracks and eats nothing.",
		"check": {"stat": "drone_places", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 50}],
	},
	{
		"id": "find_facility",
		"act": 0,
		"title": "FIND THE FACILITY",
		"how": "Somewhere near the shelter stands an old FACILITY: tanks, tools and metal. Find it on foot or with the BUTTERFLY. Its card is needed to build a TANK.",
		"check": {"place_type": "facility"},
		"reward": [{"type": "metal", "quantity": 2}],
	},
	{
		"id": "bring_home",
		"act": 0,
		"title": "BRING SOMETHING HOME",
		"how": "Drop a blank tape on the BENCH and punch a walk for the SPIDER: out to a known place, pick up there (PCK), and home. Watch it on the bench map before you send it.",
		"check": {"stat": "salvage_hauls", "at_least": 1},
		"reward": [{"type": "paper", "quantity": 2}],
	},
	{
		"id": "learn_recipe",
		"act": 0,
		"title": "LEARN A RECIPE",
		"how": "Stack a card you found and the operator on the JOURNAL and let them study. Each step costs energy: keep food at hand.",
		"check": {"stat": "recipes_learned", "at_least": 1},
		"reward": [{"type": "dry_rations", "quantity": 2}],
	},
	{
		"id": "growth_medium",
		"act": 0,
		"title": "MAKE GROWTH MEDIUM",
		"how": "Study BIOMASS until it teaches GROWTH MEDIUM, then stack the blueprint, the operator and the parts. Cultures grow on it.",
		"check": {"stat": "crafted_growth_medium", "at_least": 1},
		"reward": [{"type": "mushrooms", "quantity": 1}],
	},
	{
		"id": "tank",
		"act": 0,
		"title": "BUILD A TANK",
		"how": "Study the FACILITY for the TANK blueprint: a mechanism that keeps a living culture.",
		"check": {"stat": "crafted_tank", "at_least": 1},
		"reward": [{"type": "mealworms", "quantity": 1}],
	},
	{
		"id": "grow_food",
		"act": 0,
		"title": "GROW FOOD",
		"how": "Study the TANK on the JOURNAL to learn its processes, then COPY the DRY RATIONS one. Load the TANK with MEALWORMS, BIOMASS and that blueprint: it makes a ration from each biomass.",
		"check": {"stat": "tank_dry_rations", "at_least": 1},
		"reward": [{"type": "biomass", "quantity": 2}],
	},
	{
		"id": "make_medicine",
		"act": 0,
		"title": "MAKE MEDICINE",
		"how": "Only MEDICINE heals the operator. Study BIOMASS until it teaches MEDICINE, then stack the blueprint, the operator, BIOMASS x2, FIBER and BONE. Drop medicine on the operator to heal.",
		"check": {"stat": "crafted_medicine", "at_least": 1},
		"reward": [{"type": "bone", "quantity": 2}],
	},
	{
		"id": "survive_visit",
		"act": 1,
		"title": "SURVIVE A VISIT",
		"how": "Tracks, heat and noise lead creatures home, and drones bring some back. Stack the operator on one to fight it.",
		"check": {"stat": "enemies_defeated", "at_least": 1},
		"reward": [{"type": "hide", "quantity": 1}],
	},
	{
		"id": "arm",
		"act": 1,
		"title": "ARM THE OPERATOR",
		"how": "Craft a piece of equipment: a KNIFE, a BOW or a MACHETE from metal, bone and hide.",
		"check": {"stat": "equipment_crafted", "at_least": 1},
		"reward": [{"type": "medicine", "quantity": 1}],
	},
	{
		"id": "leaks",
		"act": 1,
		"title": "WATCH FOR LEAKS",
		"how": "Heat, noise, waste and tracks draw machines to the shelter. Build a LEAK DETECTOR at the FACILITY to see them.",
		"check": {"stat": "crafted_leak_detector", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 50}],
	},
	{
		"id": "tame",
		"act": 1,
		"title": "A DOG AT THE DOOR",
		"how": "Study a NEST for the BROOD CAGE, catch a creature in it and tame it with BONE. A dog fights beside the operator, and eats every night.",
		"check": {"stat": "tamed", "at_least": 1},
		"reward": [{"type": "bone", "quantity": 2}],
	},
	{
		"id": "map_area",
		"act": 1,
		"title": "MAP THE VALLEY",
		"how": "Know six places. Every kind of place gives different salvage and teaches different recipes. The tower stands to the north.",
		"check": {"locations": 6},
		"reward": [{"type": "paper", "quantity": 2}],
	},
	{
		"id": "mantis",
		"act": 2,
		"title": "BUILD A MANTIS",
		"how": "An assault drone that fights with ATK. Its frame comes from the FACILITY.",
		"check": {"stat": "crafted_mantis_drone", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 100}],
	},
	{
		"id": "rifle",
		"act": 2,
		"title": "ARM FOR THE TOWER",
		"how": "Study the TOWER for the RIFLE pattern.",
		"check": {"stat": "crafted_rifle", "at_least": 1},
		"reward": [{"type": "metal", "quantity": 3}],
	},
	{
		"id": "watchers",
		"act": 2,
		"title": "BREAK THE WATCH",
		"how": "Surveillance drones hunt for signal. Defeat one.",
		"check": {"stat": "defeated_surveillance_drone", "at_least": 1},
		"reward": [{"type": "medicine", "quantity": 2}],
	},
	{
		"id": "warden",
		"act": 2,
		"title": "FACE THE WARDEN",
		"how": "While the WARDEN stands, the sky sees this valley. Prepare the operator, the animals and the drones, then defeat it.",
		"check": {"stat": "defeated_warden", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 200}],
	},
]

## Optional goals: done whenever their check holds, alongside the campaign.
const SIDE_GOALS := [
	{
		"id": "records",
		"title": "KEEP RECORDS",
		"how": "Study a RUIN for the ARCHIVE SHELF, so what this operator learns outlasts them.",
		"check": {"stat": "crafted_archive_shelf", "at_least": 1},
		"reward": [{"type": "paper", "quantity": 4}],
	},
]

## The goal ids of the first campaign, in order: saved runs map their
## progress through it onto GOALS by id.
const LEGACY_GOAL_IDS := ["find_place", "bring_home", "learn_recipe", "craft", "own_tape", "map_area", "substrate", "tank", "culture", "arm", "fight", "cage", "tame", "leaks", "records", "mantis", "rifle", "watchers", "warden"]
const LEGACY_ID_MAP := {"find_place": "drone_scan", "substrate": "growth_medium", "culture": "grow_food", "fight": "survive_visit"}

static func act_title(goal: Dictionary) -> String:
	var act := int(goal.get("act", -1))
	if act < 0 or act >= ACTS.size():
		return ""
	return "ACT %d  %s" % [act + 1, str(ACTS[act])]

## Where a run saved with the first campaign stands in GOALS: the first goal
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
	for index in range(GOALS.size()):
		if not done.has(str(Dictionary(GOALS[index]).get("id", ""))):
			return index
	return GOALS.size()

static func reward_text(goal: Dictionary) -> String:
	var parts: Array[String] = []
	for reward_variant in Array(goal.get("reward", [])):
		var reward: Dictionary = reward_variant
		parts.append("%s x%d" % [str(reward.get("type", "")).replace("_", " ").to_upper(), int(reward.get("quantity", 1))])
	return ", ".join(parts)
