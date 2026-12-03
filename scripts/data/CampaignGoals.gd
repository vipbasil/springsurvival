extends RefCounted

class_name CampaignGoals

## The run's campaign: one goal at a time, in order, each opening up more of
## the game. A goal is done when its check holds; then its reward lands on the
## table and the next goal opens.
##
## check: {"stat": key, "at_least": n}  - a counter GameState.bump_campaign_stat keeps
##        {"locations": n}               - known places on the map
## reward: material cards, [{"type", "quantity"}]

const GOALS := [
	{
		"id": "find_place",
		"title": "FIND A PLACE",
		"how": "Load the BUTTERFLY with a tape that scans (SCN) and send it out from the ROUTE TABLE. What it sees becomes a place card.",
		"check": {"locations": 1},
		"reward": [{"type": "paper", "quantity": 2}],
	},
	{
		"id": "bring_home",
		"title": "BRING SOMETHING HOME",
		"how": "Punch a tape that walks the SPIDER to a known place, picks up there (PCK) and walks home. Watch the walk on the BENCH map before you send it.",
		"check": {"stat": "salvage_hauls", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 50}],
	},
	{
		"id": "learn_recipe",
		"title": "LEARN A RECIPE",
		"how": "Stack a card you found and the operator on the JOURNAL and let them study. Each step costs energy: keep food at hand.",
		"check": {"stat": "recipes_learned", "at_least": 1},
		"reward": [{"type": "fiber", "quantity": 2}],
	},
	{
		"id": "craft",
		"title": "CRAFT SOMETHING",
		"how": "Stack a blueprint, the operator and the parts the blueprint lists.",
		"check": {"stat": "crafts", "at_least": 1},
		"reward": [{"type": "metal", "quantity": 2}],
	},
	{
		"id": "own_tape",
		"title": "WRITE YOUR OWN TAPE",
		"how": "Drop a blank tape on the BENCH. Punch a program, watch the test on the map, then EXIT and name it.",
		"check": {"stat": "tapes_written", "at_least": 1},
		"reward": [{"type": "paper", "quantity": 2}],
	},
	{
		"id": "map_area",
		"title": "MAP THE SURROUNDINGS",
		"how": "Scan in other directions. Every kind of place gives different salvage and teaches different recipes.",
		"check": {"locations": 6},
		"reward": [{"type": "power_unit", "quantity": 50}],
	},
	{
		"id": "substrate",
		"title": "MAKE SUBSTRATE",
		"how": "Research BIOMASS until it teaches GROWTH MEDIUM, then craft it. Cultures grow on it.",
		"check": {"stat": "crafted_growth_medium", "at_least": 1},
		"reward": [{"type": "biomass", "quantity": 2}],
	},
	{
		"id": "tank",
		"title": "BUILD A TANK",
		"how": "Research the FACILITY for the TANK blueprint: a mechanism that grows a living culture.",
		"check": {"stat": "crafted_tank", "at_least": 1},
		"reward": [{"type": "growth_medium", "quantity": 1}],
	},
	{
		"id": "culture",
		"title": "GROW A CULTURE",
		"how": "Load a TANK with a culture, its feed and the matching blueprint. The TANK page in this journal lists the four processes.",
		"check": {"stat": "tank_batches", "at_least": 1},
		"reward": [{"type": "bacteria", "quantity": 1}],
	},
	{
		"id": "arm",
		"title": "ARM THE OPERATOR",
		"how": "Craft a piece of equipment: a KNIFE, a BOW or a MACHETE from metal, bone and hide.",
		"check": {"stat": "equipment_crafted", "at_least": 1},
		"reward": [{"type": "hide", "quantity": 1}],
	},
	{
		"id": "fight",
		"title": "WIN A FIGHT",
		"how": "Drones sometimes bring creatures back. Stack the operator on one to fight it.",
		"check": {"stat": "enemies_defeated", "at_least": 1},
		"reward": [{"type": "medicine", "quantity": 1}],
	},
	{
		"id": "cage",
		"title": "BUILD A CAGE",
		"how": "Research a NEST for the BROOD CAGE blueprint.",
		"check": {"stat": "crafted_brood_cage", "at_least": 1},
		"reward": [{"type": "bone", "quantity": 2}],
	},
	{
		"id": "tame",
		"title": "TAME A BEAST",
		"how": "Put a creature into the BROOD CAGE. A tamed animal fights beside the operator.",
		"check": {"stat": "captures", "at_least": 1},
		"reward": [{"type": "biomass", "quantity": 3}],
	},
	{
		"id": "leaks",
		"title": "WATCH FOR LEAKS",
		"how": "The shelter leaks signal, and machines listen. Build a LEAK DETECTOR at the FACILITY.",
		"check": {"stat": "crafted_leak_detector", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 50}],
	},
	{
		"id": "records",
		"title": "KEEP RECORDS",
		"how": "Research a RUIN for the ARCHIVE SHELF, so what this operator learns can outlast them.",
		"check": {"stat": "crafted_archive_shelf", "at_least": 1},
		"reward": [{"type": "paper", "quantity": 4}],
	},
	{
		"id": "mantis",
		"title": "BUILD A MANTIS",
		"how": "An assault drone that fights with ATK. Its frame comes from the FACILITY.",
		"check": {"stat": "crafted_mantis_drone", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 100}],
	},
	{
		"id": "rifle",
		"title": "ARM FOR THE TOWER",
		"how": "Research the TOWER for the RIFLE pattern.",
		"check": {"stat": "crafted_rifle", "at_least": 1},
		"reward": [{"type": "metal", "quantity": 3}],
	},
	{
		"id": "watchers",
		"title": "BREAK THE WATCH",
		"how": "Surveillance drones hunt for signal. Defeat one.",
		"check": {"stat": "defeated_surveillance_drone", "at_least": 1},
		"reward": [{"type": "medicine", "quantity": 2}],
	},
	{
		"id": "warden",
		"title": "FACE THE WARDEN",
		"how": "The WARDEN is the strongest machine near the shelter. Prepare the operator, the animals and the drones, then defeat it.",
		"check": {"stat": "defeated_warden", "at_least": 1},
		"reward": [{"type": "power_unit", "quantity": 200}],
	},
]

static func reward_text(goal: Dictionary) -> String:
	var parts: Array[String] = []
	for reward_variant in Array(goal.get("reward", [])):
		var reward: Dictionary = reward_variant
		parts.append("%s x%d" % [str(reward.get("type", "")).replace("_", " ").to_upper(), int(reward.get("quantity", 1))])
	return ", ".join(parts)
