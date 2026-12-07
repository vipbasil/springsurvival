extends Node

const BalanceData := preload("res://scripts/data/Balance.gd")
const SaveStoreData := preload("res://scripts/core/SaveStore.gd")

const PunchEncodingData = preload("res://scripts/data/PunchEncoding.gd")
const TapeDecoderData = preload("res://scripts/data/TapeDecoder.gd")
const EngineRules = preload("res://scripts/data/EngineRules.gd")
const ProgrammingManualData = preload("res://scripts/data/ProgrammingManual.gd")
const ShelterLeakRulesData = preload("res://scripts/data/ShelterLeakRules.gd")
const EncounterWeightRulesData = preload("res://scripts/data/EncounterWeightRules.gd")
const TankProcessRulesData = preload("res://scripts/data/TankProcessRules.gd")
const MachineRulesData = preload("res://scripts/data/MachineRules.gd")
const CampaignGoalsData = preload("res://scripts/data/CampaignGoals.gd")
const ValleyRulesData = preload("res://scripts/data/ValleyRules.gd")
const StoryLogData = preload("res://scripts/data/StoryLog.gd")
const JournalRecipeStateData = preload("res://scripts/data/JournalRecipeState.gd")
const JournalEntryBuilderData = preload("res://scripts/data/JournalEntryBuilder.gd")
const JournalCrossrefsData = preload("res://scripts/data/JournalCrossrefs.gd")
const ResearchSubjectCatalogData = preload("res://scripts/data/ResearchSubjectCatalog.gd")
const ResearchDefinitionsData = preload("res://scripts/data/ResearchDefinitions.gd")
const StateTableCardRegistryData = preload("res://scripts/data/StateTableCardRegistry.gd")

const RECIPE_CATALOG_PATH := "res://resources/instructions/recipes.json"
const ENEMY_LOOT_CATALOG_PATH := "res://resources/instructions/enemy_loot.json"
const START_POSITION := Vector2(5, 5)
const START_FACING := "north"
const SHELTER_MARKER := "shelter"
# Saves: one file per deployment in RUNS_DIR. ARK_ARCHIVE_PATH holds what the
# Ark keeps across deployments: the journal and the fallen operators.
# SAVE_ROOT is user:// for players; tests/run.sh points it at a temporary
# folder (LASTSPRING_SAVE_ROOT, ending in "/") so tests never touch real saves.
static var SAVE_ROOT: String = OS.get_environment("LASTSPRING_SAVE_ROOT") if not OS.get_environment("LASTSPRING_SAVE_ROOT").is_empty() else "user://"
static var RUNS_DIR: String = SAVE_ROOT + "runs"
static var RUN_BACKUP_DIR: String = SAVE_ROOT + "runs/backup"
static var ARK_ARCHIVE_PATH: String = SAVE_ROOT + "ark_archive.json"
## Save format versions (#23). A run saved without "save_version" is 1.
const SAVE_VERSION := 2
const ARCHIVE_VERSION := 1
## True while the active run's file (and its .bak) cannot be read: nothing is
## saved over it. Cleared on every load and every new deployment.
var run_damaged := false
## All game-rule randomness (#23): tests seed it for repeatable runs.
var rng := RandomNumberGenerator.new()

func seed_rng(seed_value: int) -> void:
	rng.seed = seed_value
## True while ark_archive.json (and its .bak) cannot be read: the damaged file
## is moved aside before a new archive is written.
var archive_damaged := false
## The first save after a load or deployment refreshes the .bak.
var _rotate_run_backup := false
var _archive_backup_rotated := false
static var LEGACY_SAVE_PATH: String = SAVE_ROOT + "programmed_cartridges.json"
static var PROGRAMMED_CARTRIDGE_CAPACITY: int = BalanceData.count("tapes.programmed_capacity")
static var BLANK_CARTRIDGE_SLOT_COUNT: int = BalanceData.count("tapes.blank_slots")
static var BOT_POWER_CAPACITY: int = BalanceData.count("drones.power_capacity")
static var CHARGE_MACHINE_TRANSFER_UNITS: int = BalanceData.count("drones.charge_transfer_units")
static var UNIT_EQUIPMENT_SLOT_COUNT: int = BalanceData.count("equipment.slots_per_unit")
static var OPERATOR_MAX_ENERGY: int = BalanceData.count("operator.max_energy")
static var OPERATOR_MAX_HP: int = BalanceData.count("operator.max_hp")
## The day timer: a day lasts DAY_LENGTH_SECONDS of unpaused play. When it
## ends, the operator and every dog eat one meal from the table, first type
## first; whoever goes without loses 1 HP.
static var DAY_LENGTH_SECONDS: float = BalanceData.num("time.day_length_seconds")
## Raw MUSHROOMS are a small meal, eaten last (#13).
static var OPERATOR_MEALS: Array = BalanceData.list("food.operator_meals")
static var DOG_MEALS: Array = BalanceData.list("food.dog_meals")
static var DOG_MAX_ENERGY: int = BalanceData.count("dogs.max_energy")
static var DOG_MAX_HP: int = BalanceData.count("dogs.max_hp")
static var DOG_BASE_ATTACK: int = BalanceData.count("dogs.base_attack")
static var DOG_BASE_ARMOR: int = BalanceData.count("dogs.base_armor")
static var CHARGE_WORK_COST: int = BalanceData.count("drones.charge_work_cost")
const MAX_PREDICTION_STEPS := 64
static var TANK_PROCESS_DEFAULT_DURATION: float = BalanceData.num("machines.tank_default_duration")
const LOCATION_NAME_CORPUS := [
	"watchtower",
	"waystation",
	"relay",
	"bunker",
	"spillway",
	"scrapyard",
	"redoubt",
	"reservoir",
	"glassfield",
	"ironbank",
	"drywell",
	"coldpit",
	"brinepond",
	"windcut",
	"crateredge",
	"foundry",
	"longditch",
	"underpass",
	"nestfield",
	"vaultgate",
]
const START_BOT_TYPES := ["spider", "butterfly"]
static var START_OPERATOR_PROFILES: Array = BalanceData.list("operator.profiles")
const STARTER_DISCOVERED_SUBJECT_KEYS := ["location_field", "location_pond", "material_fiber", "material_biomass"]

static var ENEMY_TYPE_DEFS: Dictionary = BalanceData.table("creatures.types")
static var LOCATION_SCAVENGE_TABLES: Dictionary = BalanceData.table("valley.scavenge_tables")
static var LOCATION_SCAVENGE_CHANCES: Dictionary = BalanceData.table("valley.scavenge_chances")
static var LOCATION_ENCOUNTER_TABLES: Dictionary = BalanceData.table("valley.encounter_tables")
const ENEMY_NAME_CORPUS := [
	"stalker",
	"skitter",
	"marauder",
	"shrike",
	"rattler",
	"prowler",
	"drifter",
	"scavver",
	"mangler",
	"needleback",
	"wretch",
	"fangmite",
	"thornjaw",
	"scrapling",
	"gnashhound",
	"brittleswarm",
	"redmaw",
	"coilrunner",
	"ashraider",
	"spinecrawler",
]

var automaton_position: Vector2 = START_POSITION
var automaton_facing: String = START_FACING
var automaton_energy: int = 100
var automaton_acc: int = 0
var automaton_ptr: int = 0
var automaton_status: String = "idle"
var tape_program: Array = []
var inventory: Array = []
var trail_positions: Array = [START_POSITION]
var grid_size: Vector2 = Vector2(11, 11)
var max_energy: int = 100
var energy_per_move: int = 5
var energy_per_action: int = 2
var programmed_cartridges: Array = []
var blank_cartridge_slots: Array = []
var power_unit_slots: Array = []
var selected_cartridge_id: String = ""
var bot_loadouts: Array = []
var outside_objects: Array = []
## The generated valley: every place of this run, known or not, with its
## stock and residents (ValleyRules). location_cards holds the known ones.
var valley_sites: Array = []
var location_cards: Array = []
var enemy_cards: Array = []
var dog_cards: Array = []
var material_cards: Array = []
var blueprint_cards: Array = []
var crafted_cards: Array = []
var equipment_cards: Array = []
var journal_entries: Array = []
var workshop_layout: Dictionary = {}
## Rooms (#21): which room each table card lies in (layout key -> ROOM card
## id; missing = the main room) and the room the operator is in, which is the
## room the table shows.
var card_rooms: Dictionary = {}
var operator_room := ""
var operator_state: Dictionary = {}
var shelter_leaks: Dictionary = {}
## The run's campaign: {"done", "act_logged", "stats", "unread", ...}. See CampaignGoals.
var campaign: Dictionary = {}
## LOGBOOK lines of every deployment; kept in the Ark archive, across runs.
var story_log: Array = []
var story_unread := false
var recipe_catalog: Dictionary = {}
var enemy_loot_catalog: Dictionary = {}
var _research_definitions: ResearchDefinitionsData = null
var active_run_id := ""
var run_meta: Dictionary = {}
var fallen_operators: Array = []
var _ark_archive_journal: Array = []
var _ark_archive_loaded := false
# Card positions on the Ark table, keyed "profile:<id>", "run:<id>", "earth", "trash".
var ark_layout: Dictionary = {}

static var DRONE_TYPE_DEFS: Dictionary = BalanceData.table("drones.types")
const DRONE_SHARED_COMMANDS := ["nop", "jmp", "jnz", "dec", "inc", "set", "die", "sns", "yld"]
const STACKABLE_CRAFT_RESULT_SPECS := {
	"DRY RATIONS": {"type": "dry_rations", "display_name": "Dry Rations", "quantity": 1},
	"ALGAE CAKE": {"type": "algae_cake", "display_name": "Algae Cake", "quantity": 1},
	"MEDICINE": {"type": "medicine", "display_name": "Medicine", "quantity": 1},
	"STEEPING JAR": {"type": "steeping_jar", "display_name": "Steeping Jar", "quantity": 1},
	"BARK TEA": {"type": "bark_tea", "display_name": "Bark Tea", "quantity": 1},
	"MOULD": {"type": "mould", "display_name": "Mould", "quantity": 1},
	"VEGETABLES": {"type": "vegetables", "display_name": "Vegetables", "quantity": 1},
	"PRESERVES": {"type": "preserves", "display_name": "Preserves", "quantity": 1},
	"SEEDS": {"type": "seeds", "display_name": "Seeds", "quantity": 1},
	"GROWTH MEDIUM": {"type": "growth_medium", "display_name": "Growth Medium", "quantity": 1},
	"MUSHROOMS": {"type": "mushrooms", "display_name": "Mushrooms", "quantity": 1},
	"ALGAE": {"type": "algae", "display_name": "Algae", "quantity": 1},
	"BACTERIA": {"type": "bacteria", "display_name": "Bacteria", "quantity": 1},
	"MEALWORMS": {"type": "mealworms", "display_name": "Mealworms", "quantity": 1},
	"FERTILISER": {"type": "fertiliser", "display_name": "Fertiliser", "quantity": 1},
	"FIBER": {"type": "fiber", "display_name": "Fiber", "quantity": 1},
	"PAPER": {"type": "paper", "display_name": "Paper", "quantity": 1},
}
static var EQUIPMENT_TYPE_SPECS: Dictionary = BalanceData.table("equipment.types")
const STORAGE_CRAFTED_TYPES := ["tool_chest", "archive_shelf"]

func _ready():
	rng.randomize()
	_load_recipe_catalog()
	_load_enemy_loot_catalog()
	_migrate_legacy_save()
	_load_ark_archive()
	load_programmed_cartridges()

func set_automaton_position(new_position: Vector2):
	automaton_position = new_position
	if trail_positions.is_empty() or trail_positions[-1] != new_position:
		trail_positions.append(new_position)

func reset_trail():
	trail_positions = [automaton_position]

func get_default_cartridge_label() -> String:
	return "Tape %02d" % [_get_next_program_number()]

func get_shelter_position() -> Vector2:
	return Vector2(floori(grid_size.x * 0.5), floori(grid_size.y * 0.5))

func has_blank_cartridge_available() -> bool:
	return _get_first_blank_slot_index() != -1

func has_charged_power_unit_available() -> bool:
	return _get_total_material_quantity("power_unit") > 0

func has_free_programmed_slot() -> bool:
	return true

func is_run_active() -> bool:
	return int(operator_state.get("hp", 0)) > 0 and str(operator_state.get("status", "active")) != "dead"

func get_operator_state() -> Dictionary:
	var state := operator_state.duplicate(true)
	state["specialization"] = get_operator_specialization()
	state["equipment_totals"] = get_operator_equipment_totals()
	state["combat_totals"] = get_operator_combat_totals()
	return state

func get_start_operator_profiles() -> Array:
	return START_OPERATOR_PROFILES.duplicate(true)

func has_persistent_run_data() -> bool:
	var save_path := _get_active_save_path()
	return not save_path.is_empty() and FileAccess.file_exists(save_path)

func has_active_run() -> bool:
	return not active_run_id.is_empty()

func needs_operator_selection() -> bool:
	return not has_persistent_run_data() and str(operator_state.get("profile_id", "")).is_empty()

func start_new_run_with_operator(profile_id: String) -> bool:
	var profile := _get_start_operator_profile(profile_id)
	if profile.is_empty():
		return false
	var persistent_journal_entries := Array(journal_entries).duplicate(true)
	programmed_cartridges.clear()
	_initialize_operator_state()
	_initialize_bot_loadouts()
	_initialize_outside_objects()
	location_cards = []
	valley_sites = []
	enemy_cards = []
	dog_cards = []
	material_cards = []
	blueprint_cards = []
	crafted_cards = []
	equipment_cards = []
	journal_entries = persistent_journal_entries
	workshop_layout = {}
	card_rooms = {}
	operator_room = ""
	_initialize_power_unit_slots()
	_initialize_blank_slots()
	selected_cartridge_id = ""
	_apply_start_operator_profile(profile)
	_seed_starter_shelter()
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.cartridge_selected.emit(selected_cartridge_id)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return true

# --- Deployments (saves) -----------------------------------------------------
# Every deployment is its own save file; the Ark scene shows each one as a
# stamped operator card. There are no fixed slots.

static func _now_iso() -> String:
	return Time.get_datetime_string_from_system()

func _get_run_save_path(run_id: String) -> String:
	return "%s/%s.json" % [RUNS_DIR, run_id]

func _get_active_save_path() -> String:
	if active_run_id.is_empty():
		return ""
	return _get_run_save_path(active_run_id)

## One summary per saved deployment, most recently played first.
func get_saved_runs() -> Array:
	var runs: Array = []
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(RUNS_DIR)):
		return runs
	var run_ids := {}
	for file_name in DirAccess.get_files_at(RUNS_DIR):
		if file_name.ends_with(".json"):
			run_ids[file_name.get_basename()] = true
		elif file_name.ends_with(".json.bak"):
			run_ids[file_name.trim_suffix(".json.bak")] = true  # main file lost, backup kept
	for run_id in run_ids.keys():
		var result := SaveStoreData.read(_get_run_save_path(str(run_id)))
		if bool(result.get("ok", false)):
			runs.append(_build_run_summary(str(run_id), Dictionary(result.get("data", {}))))
		else:
			# Shown, not hidden: continuing it fails and leaves the file alone.
			var damaged := _build_run_summary(str(run_id), {})
			damaged["status"] = "damaged"
			damaged["name"] = "DAMAGED SAVE"
			runs.append(damaged)
	runs.sort_custom(func(a: Dictionary, b: Dictionary): return str(a.get("last_played", "")) > str(b.get("last_played", "")))
	return runs

func _build_run_summary(run_id: String, parsed: Dictionary) -> Dictionary:
	var saved_operator: Dictionary = Dictionary(parsed.get("operator_state", {}))
	var meta: Dictionary = Dictionary(parsed.get("run_meta", {}))
	var dead := int(saved_operator.get("hp", 1)) <= 0 or str(saved_operator.get("status", "")) == "dead"
	return {
		"run_id": run_id,
		"profile_id": str(saved_operator.get("profile_id", meta.get("profile_id", ""))),
		"name": str(saved_operator.get("display_name", "OPERATOR")),
		"focus": str(saved_operator.get("focus", "")),
		"status": "rip" if dead else "deployed",
		"operator_state": saved_operator,
		"deployed_at": str(meta.get("deployed_at", "")),
		"last_played": str(meta.get("last_played", "")),
		"ended_at": str(meta.get("ended_at", "")),
		"cause": str(meta.get("cause", "")),
		"drones": Array(parsed.get("bot_loadouts", [])).size(),
		"sites": Array(parsed.get("location_cards", [])).size(),
	}

func continue_run(run_id: String) -> bool:
	if run_id.is_empty() or not SaveStoreData.exists(_get_run_save_path(run_id)):
		return false
	active_run_id = run_id
	load_programmed_cartridges()
	if run_damaged:
		# The file stays exactly as it is; the Ark says the deployment failed.
		active_run_id = ""
		run_meta = {}
		return false
	return true

## Starts a new deployment with this operator and returns its run id.
func deploy_new_run(profile_id: String) -> String:
	if _get_start_operator_profile(profile_id).is_empty():
		return ""
	var stamp := _now_iso().replace(":", "").replace("-", "").replace("T", "_")
	run_damaged = false
	_rotate_run_backup = true
	active_run_id = "%s_%s" % [profile_id, stamp]
	run_meta = {"run_id": active_run_id, "profile_id": profile_id, "deployed_at": _now_iso()}
	_apply_ark_archive_journal()
	if not start_new_run_with_operator(profile_id):
		active_run_id = ""
		run_meta = {}
		return ""
	_ensure_story_deploy_entry()
	if not save_programmed_cartridges():
		active_run_id = ""
		run_meta = {}
		return ""
	return active_run_id

## Moves a deployment's save to RUN_BACKUP_DIR (never deleted outright).
func shred_run(run_id: String) -> bool:
	var source := _get_run_save_path(run_id)
	if run_id.is_empty() or not SaveStoreData.exists(source):
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RUN_BACKUP_DIR))
	var stamp := _now_iso().replace(":", "").replace("-", "").replace("T", "_")
	# The save and its .bak / .tmp siblings move together.
	for suffix in ["", ".bak", ".tmp"]:
		if not FileAccess.file_exists(source + suffix):
			continue
		var target := "%s/%s.shredded_%s.json%s" % [RUN_BACKUP_DIR, run_id, stamp, suffix]
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(source + suffix), ProjectSettings.globalize_path(target)) != OK:
			return false
	ark_layout.erase("run:%s" % run_id)
	if run_id == active_run_id:
		active_run_id = ""
		load_programmed_cartridges()
	_save_ark_archive()
	return true

static var ARCHIVE_BACKUP_DIR: String = SAVE_ROOT + "backup"

## A fresh campaign: the Ark archive (journal, logbook, fallen) and every
## deployment move to ARCHIVE_BACKUP_DIR/archive_<time>, never deleted.
func wipe_ark_archive() -> bool:
	var stamp := _now_iso().replace(":", "").replace("-", "").replace("T", "_")
	var backup_dir := "%s/archive_%s" % [ARCHIVE_BACKUP_DIR, stamp]
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(backup_dir)) != OK:
		return false
	var moves: Array = []
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(ARK_ARCHIVE_PATH + suffix):
			moves.append([ARK_ARCHIVE_PATH + suffix, "%s/ark_archive.json%s" % [backup_dir, suffix]])
	if FileAccess.file_exists(LEGACY_SAVE_PATH):
		moves.append([LEGACY_SAVE_PATH, "%s/%s" % [backup_dir, LEGACY_SAVE_PATH.get_file()]])
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(RUNS_DIR)):
		for file_name in DirAccess.get_files_at(RUNS_DIR):
			if file_name.ends_with(".json") or file_name.ends_with(".json.bak") or file_name.ends_with(".json.tmp"):
				moves.append(["%s/%s" % [RUNS_DIR, file_name], "%s/%s" % [backup_dir, file_name]])
	for move in moves:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(str(move[0])), ProjectSettings.globalize_path(str(move[1]))) != OK:
			return false
	active_run_id = ""
	run_meta = {}
	campaign = {}
	journal_entries = []
	_ark_archive_journal = []
	fallen_operators = []
	ark_layout = {}
	story_log = []
	story_unread = false
	_ark_archive_loaded = true
	_save_ark_archive()
	load_programmed_cartridges()
	return true

## Saves the current deployment and returns to "no run loaded" (the Ark).
func leave_run() -> void:
	if not active_run_id.is_empty():
		save_programmed_cartridges()
	active_run_id = ""
	load_programmed_cartridges()

func save_ark_archive() -> void:
	_save_ark_archive()

## The journal as the Ark holds it, for reading on the Ark between deployments.
func use_ark_journal() -> void:
	if active_run_id.is_empty():
		_apply_ark_archive_journal()

## Window close (and Cmd+Q / Alt+F4): save before the game quits. Losing focus
## also saves, since a browser tab can be closed without any warning.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if has_active_run():
			save_programmed_cartridges()
		elif _ark_archive_loaded:
			_save_ark_archive()

func get_ark_card_position(key: String) -> Variant:
	var saved: Variant = ark_layout.get(key, null)
	if typeof(saved) == TYPE_DICTIONARY:
		return Vector2(float(saved.get("x", 0.0)), float(saved.get("y", 0.0)))
	return null

func set_ark_card_position(key: String, position: Vector2) -> void:
	ark_layout[key] = {"x": position.x, "y": position.y}
	_save_ark_archive()

func _record_operator_death(cause: String) -> void:
	if run_meta.has("ended_at"):
		return
	run_meta["ended_at"] = _now_iso()
	run_meta["cause"] = cause
	fallen_operators.append({
		"run_id": active_run_id,
		"profile_id": str(operator_state.get("profile_id", "")),
		"name": str(operator_state.get("display_name", "OPERATOR")),
		"focus": str(operator_state.get("focus", "")),
		"deployed_at": str(run_meta.get("deployed_at", "")),
		"ended_at": str(run_meta["ended_at"]),
		"cause": cause,
		"drones": bot_loadouts.size(),
		"sites": location_cards.size(),
	})
	_add_story_entry("ARK", StoryLogData.lost_text(str(operator_state.get("display_name", "OPERATOR")), cause))
	_save_ark_archive()

func _build_fallen_operator_journal_entry(fallen: Dictionary) -> Dictionary:
	var operator_name := str(fallen.get("name", "OPERATOR"))
	var service := "Deployed %s, lost %s." % [_short_date(str(fallen.get("deployed_at", ""))), _short_date(str(fallen.get("ended_at", "")))]
	var cause := str(fallen.get("cause", "")).strip_edges()
	if cause.is_empty():
		cause = "cause unknown"
	return {
		"subject_key": "fallen_%s" % str(fallen.get("run_id", operator_name)),
		"subject_kind": "operator",
		"subject_type": str(fallen.get("profile_id", "")),
		"title": "%s · R.I.P." % operator_name,
		"description": "%s %s. Remembered by the Ark." % [service, cause.substr(0, 1).to_upper() + cause.substr(1)],
		"notes_sections": [
			{"title": "SERVICE", "text": "%s · %s" % [str(fallen.get("focus", "")), service]},
			{"title": "CAUSE", "text": cause},
			{"title": "LEFT BEHIND", "text": "%d drones, %d sites charted" % [int(fallen.get("drones", 0)), int(fallen.get("sites", 0))]},
		],
		"recipes": [],
		"recipe_ids": [],
		"related_subjects": [],
		"locked": false,
		"unread": false,
		"memorial": fallen.duplicate(true),
	}

static func _short_date(iso: String) -> String:
	# "2026-12-02T21:16:41" -> "02.12.26"
	if iso.length() < 10:
		return "?"
	return "%s.%s.%s" % [iso.substr(8, 2), iso.substr(5, 2), iso.substr(2, 2)]

func _read_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	return JSON.parse_string(file.get_as_text())

func _load_ark_archive() -> void:
	var result := SaveStoreData.read(ARK_ARCHIVE_PATH)
	if not bool(result.get("ok", false)):
		archive_damaged = str(result.get("error", "")) == "damaged"
		if archive_damaged:
			push_warning("Ark archive is damaged (and has no good .bak): it will be kept aside, not overwritten.")
		return
	archive_damaged = false
	if bool(result.get("from_backup", false)):
		push_warning("Ark archive was damaged: loaded its .bak instead.")
	var parsed: Variant = result.get("data", {})
	_ark_archive_loaded = true
	_ark_archive_journal = Array(Dictionary(parsed).get("journal_entries", []))
	fallen_operators = Array(Dictionary(parsed).get("fallen_operators", []))
	ark_layout = Dictionary(Dictionary(parsed).get("ark_layout", {}))
	story_log = Array(Dictionary(parsed).get("story_log", []))
	story_unread = bool(Dictionary(parsed).get("story_unread", false))

func _apply_ark_archive_journal() -> void:
	if _ark_archive_loaded:
		journal_entries = _normalize_saved_journal_entries(_ark_archive_journal)

func _save_ark_archive() -> void:
	_ark_archive_journal = journal_entries.duplicate(true)
	_ark_archive_loaded = true
	if archive_damaged:
		if FileAccess.file_exists(ARK_ARCHIVE_PATH):
			var kept := SaveStoreData.move_aside(ARK_ARCHIVE_PATH, "damaged")
			if kept.is_empty():
				push_error("Damaged Ark archive could not be moved aside: not overwriting it.")
				return
			push_warning("Damaged Ark archive kept as %s" % kept)
		archive_damaged = false
	var result := SaveStoreData.write(ARK_ARCHIVE_PATH, {"archive_version": ARCHIVE_VERSION, "journal_entries": journal_entries, "fallen_operators": fallen_operators, "ark_layout": ark_layout, "story_log": story_log, "story_unread": story_unread}, not _archive_backup_rotated)
	if bool(result.get("ok", false)):
		_archive_backup_rotated = true
	else:
		push_error("Ark archive not saved: %s" % str(result.get("error", "")))

## The single pre-Ark save becomes the first deployment card. The original
## file is kept as LEGACY_SAVE_PATH.migrated.bak.
func _migrate_legacy_save() -> void:
	if not FileAccess.file_exists(LEGACY_SAVE_PATH):
		return
	var parsed: Variant = _read_json_file(LEGACY_SAVE_PATH)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = Dictionary(parsed)
	var saved_operator: Dictionary = Dictionary(data.get("operator_state", {}))
	var profile_id := str(saved_operator.get("profile_id", "")).strip_edges()
	if profile_id.is_empty():
		profile_id = "operator"
	var modified_iso := Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(LEGACY_SAVE_PATH))
	var run_id := "%s_%s" % [profile_id, modified_iso.replace(":", "").replace("-", "").replace("T", "_")]
	var meta := Dictionary(data.get("run_meta", {}))
	meta["run_id"] = run_id
	meta["profile_id"] = profile_id
	if not meta.has("deployed_at"):
		meta["deployed_at"] = modified_iso
	meta["last_played"] = modified_iso
	data["run_meta"] = meta
	# The legacy file is retired only once its copies are safely written, and
	# a run already there (a retry after a failed rename) is never overwritten.
	if not SaveStoreData.exists(_get_run_save_path(run_id)):
		if not bool(SaveStoreData.write(_get_run_save_path(run_id), data).get("ok", false)):
			push_error("Legacy save not migrated: could not write the run file.")
			return
	if not SaveStoreData.exists(ARK_ARCHIVE_PATH):
		if not bool(SaveStoreData.write(ARK_ARCHIVE_PATH, {"archive_version": ARCHIVE_VERSION, "journal_entries": Array(data.get("journal_entries", [])), "fallen_operators": []}).get("ok", false)):
			push_error("Legacy save not migrated: could not write the archive.")
			return
	DirAccess.rename_absolute(ProjectSettings.globalize_path(LEGACY_SAVE_PATH), ProjectSettings.globalize_path(LEGACY_SAVE_PATH + ".migrated.bak"))

func _get_start_operator_profile(profile_id: String) -> Dictionary:
	var normalized_id := profile_id.strip_edges().to_lower()
	if normalized_id.is_empty():
		return {}
	for profile_variant in START_OPERATOR_PROFILES:
		if typeof(profile_variant) != TYPE_DICTIONARY:
			continue
		var profile: Dictionary = profile_variant
		if str(profile.get("id", "")).to_lower() == normalized_id:
			return profile.duplicate(true)
	return {}

func _apply_operator_profile_defaults() -> void:
	var profile_id := str(operator_state.get("profile_id", "")).strip_edges().to_lower()
	if profile_id.is_empty():
		return
	var profile := _get_start_operator_profile(profile_id)
	if profile.is_empty():
		return
	if str(operator_state.get("display_name", "")).strip_edges().is_empty():
		operator_state["display_name"] = str(profile.get("name", "OPERATOR"))
	if str(operator_state.get("focus", "")).strip_edges().is_empty():
		operator_state["focus"] = str(profile.get("focus", ""))
	if str(operator_state.get("specialization", "")).strip_edges().is_empty():
		operator_state["specialization"] = str(profile.get("specialization", ""))

func _apply_start_operator_profile(profile: Dictionary) -> void:
	operator_state["profile_id"] = str(profile.get("id", ""))
	operator_state["display_name"] = str(profile.get("name", "OPERATOR"))
	operator_state["focus"] = str(profile.get("focus", ""))
	operator_state["specialization"] = str(profile.get("specialization", ""))
	operator_state["equipment_slots"] = _default_equipment_slots()
	var equipment_type := str(profile.get("starting_equipment", "")).strip_edges().to_lower()
	if not equipment_type.is_empty():
		var spec := _get_equipment_type_spec(equipment_type)
		if not spec.is_empty():
			var slots := _default_equipment_slots()
			slots[0] = {
				"slot_index": 0,
				"item_type": equipment_type,
				"display_name": str(spec.get("display_name", _get_equipment_display_name(equipment_type))),
			}
			operator_state["equipment_slots"] = slots

func _seed_starter_shelter() -> void:
	# One card per material type: the operator's extra materials join the base
	# stock of the same type instead of becoming a second card.
	var starting_materials := BalanceData.table("operator.start_materials")
	var profile := _get_start_operator_profile(str(operator_state.get("profile_id", "")))
	for extra_variant in Array(profile.get("extra_materials", [])):
		if typeof(extra_variant) != TYPE_DICTIONARY:
			continue
		var extra_material: Dictionary = extra_variant
		var extra_type := str(extra_material.get("type", "")).strip_edges()
		var extra_quantity := maxi(int(extra_material.get("quantity", 0)), 0)
		if extra_type.is_empty() or extra_quantity <= 0:
			continue
		starting_materials[extra_type] = int(starting_materials.get(extra_type, 0)) + extra_quantity
	for material_type in starting_materials:
		_add_material_card({"type": material_type, "quantity": int(starting_materials[material_type])})
	for subject_key in STARTER_DISCOVERED_SUBJECT_KEYS:
		_seed_journal_subject(str(subject_key))
	for subject_key_variant in Array(profile.get("known_subjects", [])):
		_seed_journal_subject(str(subject_key_variant))
	# What the shelter starts with is known from the start (no NEW dots for it).
	note_held_subjects(false)
	save_programmed_cartridge("START LOOP", _build_starter_demo_cartridge_rows())
	note_held_subjects(false)

# --- Journal links (#7) -------------------------------------------------------

## Adds to a known page: its recipe rows (MAKE IT / USED IN, learned recipes
## only, with have/need counts in a run) and its links (FOUND AT, DROPPED BY,
## YIELDS, DANGERS, DROPS, SEEN AT, GOAL). Each link is {key, label, known}.
func _add_journal_links(entry: Dictionary, known: Dictionary, learned: Dictionary) -> void:
	var subject_key := str(entry.get("subject_key", ""))
	var kind := str(entry.get("subject_kind", ""))
	var type := str(entry.get("subject_type", ""))
	var make_it: Array = []
	var used_in: Array = []
	var unlearned := 0
	for recipe_id in _get_related_recipe_ids(subject_key):
		var recipe := _get_loaded_recipe_by_id(str(recipe_id))
		if recipe.is_empty():
			continue
		if not learned.has(str(recipe_id)):
			unlearned += 1
			continue
		var row := _journal_recipe_row(recipe, known)
		if str(row.get("result_key", "")) == subject_key:
			make_it.append(row)
		else:
			used_in.append(row)
	entry["make_it"] = make_it
	entry["used_in"] = used_in
	entry["unlearned_recipes"] = unlearned
	var links := {}
	match kind:
		"material", "equipment":
			links["FOUND AT"] = _journal_link_list(_places_yielding(kind, type), known)
			links["DROPPED BY"] = _journal_link_list(_enemies_dropping(kind, type), known)
		"location":
			var yields: Array = []
			for drop in Array(LOCATION_SCAVENGE_TABLES.get(type, [])):
				var drop_kind := str(Dictionary(drop).get("kind", ""))
				if drop_kind == "power":
					yields.append("material_power_unit")
				elif drop_kind in ["material", "equipment"]:
					yields.append("%s_%s" % [drop_kind, str(Dictionary(drop).get("type", ""))])
			links["YIELDS"] = _journal_link_list(yields, known)
			var dangers: Array = []
			for enemy in Array(Dictionary(LOCATION_ENCOUNTER_TABLES.get(type, {})).get("types", [])):
				dangers.append("enemy_%s" % str(Dictionary(enemy).get("type", "")))
			links["DANGERS"] = _journal_link_list(dangers, known)
		"enemy":
			var drops: Array = []
			for drop in Array(enemy_loot_catalog.get(type, [])):
				var drop_kind := str(Dictionary(drop).get("kind", ""))
				if drop_kind == "power":
					drops.append("material_power_unit")
				elif drop_kind in ["material", "equipment"]:
					drops.append("%s_%s" % [drop_kind, str(Dictionary(drop).get("type", ""))])
			links["DROPS"] = _journal_link_list(drops, known)
			var seen: Array = []
			for place_type in LOCATION_ENCOUNTER_TABLES.keys():
				for enemy in Array(Dictionary(LOCATION_ENCOUNTER_TABLES[place_type]).get("types", [])):
					if str(Dictionary(enemy).get("type", "")) == type:
						seen.append("location_%s" % str(place_type))
			links["SEEN AT"] = _journal_link_list(seen, known)
	if has_active_run():
		var goal := get_open_goal_for_subject(subject_key)
		if not goal.is_empty():
			links["GOAL"] = [{"key": "%s#%s" % [CAMPAIGN_PAGE_KEY, str(goal.get("id", ""))], "label": str(goal.get("title", "")), "known": true}]
	for manual_title in ProgrammingManualData.SEE.keys():
		if subject_key in Array(ProgrammingManualData.SEE[manual_title]):
			links["MANUAL"] = [{"key": ProgrammingManualData.page_key(str(manual_title)), "label": str(manual_title).trim_prefix("MANUAL: "), "known": true, "kind": "manual"}]
			break
	for link_name in links.keys():
		if Array(links[link_name]).is_empty():
			links.erase(link_name)
	entry["links"] = links
	entry["on_table"] = has_active_run() and _journal_have_count(kind, type) > 0 and kind in ["material", "equipment", "location", "mechanism", "structure"]

## Subject keys as links (known or "?").
func journal_links_for(keys: Array) -> Array:
	var known := {}
	for journal_entry in journal_entries:
		known[str(Dictionary(journal_entry).get("subject_key", ""))] = true
	return _journal_link_list(keys, known)

## The current goal's subjects as links (GOALS and NOW pages).
func get_goal_see_links() -> Array:
	if not has_active_run():
		return []
	var goal := get_first_open_goal()
	if goal.is_empty():
		return []
	var known := {}
	for journal_entry in journal_entries:
		known[str(Dictionary(journal_entry).get("subject_key", ""))] = true
	return _journal_link_list(Array(goal.get("see", [])), known)

## The goal a subject's page points at: the first open goal of the current
## act whose subjects include it ({} when none).
func get_open_goal_for_subject(subject_key: String) -> Dictionary:
	var done := _campaign_done()
	var current := get_current_act()
	for goal in CampaignGoalsData.all_goals():
		if int(Dictionary(goal).get("act", 0)) != current or done.has(str(Dictionary(goal).get("id", ""))):
			continue
		if subject_key in Array(Dictionary(goal).get("see", [])):
			return Dictionary(goal)
	return {}

func _journal_link_list(keys: Array, known: Dictionary) -> Array:
	var result: Array = []
	var seen := {}
	for key_variant in keys:
		var link_key := str(key_variant)
		if seen.has(link_key):
			continue
		var subject_def := _get_research_subject_definition_by_key(link_key)
		if subject_def.is_empty():
			continue
		seen[link_key] = true
		result.append({"key": link_key, "label": str(subject_def.get("title", link_key)).to_upper(), "known": known.has(link_key), "kind": str(subject_def.get("subject_kind", ""))})
	return result

func _places_yielding(kind: String, type: String) -> Array:
	var places: Array = []
	for place_type in LOCATION_SCAVENGE_TABLES.keys():
		for drop in Array(LOCATION_SCAVENGE_TABLES[place_type]):
			var drop_kind := str(Dictionary(drop).get("kind", ""))
			if (drop_kind == kind and str(Dictionary(drop).get("type", "")) == type) or (drop_kind == "power" and type == "power_unit"):
				places.append("location_%s" % str(place_type))
	return places

func _enemies_dropping(kind: String, type: String) -> Array:
	var enemies: Array = []
	for enemy_type in enemy_loot_catalog.keys():
		for drop in Array(enemy_loot_catalog[enemy_type]):
			var drop_kind := str(Dictionary(drop).get("kind", ""))
			if (drop_kind == kind and str(Dictionary(drop).get("type", "")) == type) or (drop_kind == "power" and type == "power_unit"):
				enemies.append("enemy_%s" % str(enemy_type))
	return enemies

## One recipe as a row of chips: result, ingredients with have/need, station.
func _journal_recipe_row(recipe: Dictionary, known: Dictionary) -> Dictionary:
	var result_name := str(recipe.get("result", "")).to_upper()
	var result_key := _get_named_subject_key(result_name)
	var parts: Array = []
	var missing: Array = []
	var all_known := true
	var in_run := has_active_run()
	for part_variant in Array(recipe.get("formula_parts", recipe.get("parts", []))):
		var part := str(part_variant).strip_edges()
		var upper := part.to_upper()
		if upper == "BLUEPRINT" or upper == "OPERATOR" or upper.is_empty():
			continue
		var need := 1
		var name := part
		var marker := part.to_lower().rfind(" x")
		if marker != -1:
			need = maxi(part.substr(marker + 2).to_int(), 1)
			name = part.substr(0, marker).strip_edges()
		var part_key := _get_formula_part_subject_key(part)
		var part_def := _get_research_subject_definition_by_key(part_key)
		var part_kind := str(part_def.get("subject_kind", ""))
		var part_known := known.has(part_key)
		if not part_known:
			all_known = false
		var have := -1
		if in_run:
			have = _journal_have_count(part_kind, str(part_def.get("subject_type", "")))
			if have < need:
				missing.append("%s x%d" % [name.to_upper(), need - maxi(have, 0)] if part_kind == "material" else name.to_upper())
		parts.append({
			"key": part_key,
			"label": name.to_upper(),
			"known": part_known,
			"kind": part_kind,
			"need": need,
			"have": have,
			"station": part_kind in ["machine", "location", "mechanism", "structure"],
		})
	return {
		"id": str(recipe.get("id", "")),
		"result": result_name,
		"result_key": result_key,
		"result_known": known.has(result_key),
		"parts": parts,
		"missing": missing,
		"copyable": all_known,
		"ready": in_run and all_known and missing.is_empty(),
		"recipe": _build_journal_recipe_entry(result_key, recipe, known),
	}

func _journal_have_count(part_kind: String, part_type: String) -> int:
	match part_kind:
		"material":
			return _get_total_material_quantity(part_type)
		"machine":
			return 1
		"location":
			for card in location_cards:
				if str(Dictionary(card).get("type", "")) == part_type:
					return 1
			return 0
		"mechanism", "structure":
			for card in crafted_cards:
				if str(Dictionary(card).get("type", "")) == part_type:
					return 1
			return 0
		"equipment":
			var count := 0
			for card in equipment_cards:
				if str(Dictionary(card).get("type", "")) == part_type:
					count += 1
			return count
	return 0

## Known = held at least once (#7): every card on the table gives its subject
## a journal page (marked NEW unless told otherwise). Studying teaches recipes.
func note_held_subjects(unread: bool = true) -> void:
	var subjects: Array = []
	for card in material_cards:
		subjects.append({"kind": "material", "type": str(Dictionary(card).get("type", ""))})
	for card in equipment_cards:
		subjects.append({"kind": "equipment", "type": str(Dictionary(card).get("type", ""))})
	for card in location_cards:
		subjects.append({"kind": "location", "type": str(Dictionary(card).get("type", ""))})
	for card in enemy_cards:
		subjects.append({"kind": "enemy", "type": str(Dictionary(card).get("type", ""))})
	for card in crafted_cards:
		subjects.append({"kind": "mechanism", "type": str(Dictionary(card).get("type", ""))})
		subjects.append({"kind": "structure", "type": str(Dictionary(card).get("type", ""))})
	for bot in bot_loadouts:
		subjects.append({"kind": "drone", "type": str(Dictionary(bot).get("drone_type", ""))})
	for machine_type in ["bench", "route", "charge", "journal"]:
		subjects.append({"kind": "machine", "type": machine_type})
	if not programmed_cartridges.is_empty():
		subjects.append({"kind": "tape", "type": "programmed"})
	if not blank_cartridge_slots.is_empty():
		subjects.append({"kind": "tape", "type": "blank"})
	for subject in subjects:
		if str(Dictionary(subject).get("type", "")).is_empty():
			continue
		var subject_key := _get_research_subject_key(subject)
		# Only real subjects of the catalog: a crafted card is either a
		# mechanism or a structure, not both (one TANK page, not two).
		if ResearchSubjectCatalogData.get_subject(subject_key).is_empty():
			continue
		if _get_journal_entry_index(subject_key) == -1:
			_seed_journal_subject(subject_key, unread)
	# Pages made twice for one crafted card (mechanism and structure): keep the
	# catalog's, drop the other while it holds nothing learned.
	for index in range(journal_entries.size() - 1, -1, -1):
		var journal_key := str(Dictionary(journal_entries[index]).get("subject_key", ""))
		if not (journal_key.begins_with("structure_") or journal_key.begins_with("mechanism_")):
			continue
		if not ResearchSubjectCatalogData.get_subject(journal_key).is_empty():
			continue
		if Array(Dictionary(journal_entries[index]).get("recipes", [])).is_empty() and int(Dictionary(journal_entries[index]).get("attempts", 0)) == 0:
			journal_entries.remove_at(index)

func _seed_journal_subject(subject_key: String, unread: bool = false) -> void:
	if subject_key.is_empty():
		return
	invalidate_journal_cache()
	if _get_journal_entry_index(subject_key) != -1:
		return
	var subject_def := _get_research_subject_definition_by_key(subject_key)
	if subject_def.is_empty():
		return
	journal_entries.append({
		"subject_key": subject_key,
		"subject_kind": str(subject_def.get("subject_kind", "")),
		"subject_type": str(subject_def.get("subject_type", "")),
		"title": str(subject_def.get("title", subject_key.replace("_", " ").to_upper())),
		"description": str(subject_def.get("description", "")),
		"notes_sections": Array(subject_def.get("notes_sections", [])).duplicate(true),
		"recipe_ids": _get_related_recipe_ids(subject_key),
		"recipes": [],
		"related_subjects": [],
		"unread": unread,
		"attempts": 0,
	})

func _build_starter_demo_cartridge_rows() -> Array:
	# Scan the tile ahead, step out, turn around, step back in, halt. Halting
	# at the shelter counts as "returned", so the scan's finds are committed.
	var row_indices := [
		5,   # SCN
		1,   # MOV
		2,   # ROT
		4,   # arg 4 (half a turn)
		1,   # MOV
		17,  # DIE
	]
	var rows: Array = []
	for row_number in range(row_indices.size()):
		var opcode_index := int(row_indices[row_number])
		# "index" is the row's code index (same as its bits), as the punch
		# machine stores it; decode_rows reads it as the opcode.
		rows.append({
			"index": opcode_index,
			"bits": PunchEncodingData.bits_for_index(opcode_index),
		})
	return rows

func can_open_programming_bench() -> bool:
	return has_blank_cartridge_available()

func get_blank_cartridge_count() -> int:
	return blank_cartridge_slots.size()

func get_free_programmed_slot_count() -> int:
	return 999999

func get_workshop_card_position(layout_key: String, fallback: Vector2) -> Vector2:
	if not workshop_layout.has(layout_key):
		if layout_key.begins_with("mechanism_"):
			var structure_key := "structure_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
			if workshop_layout.has(structure_key):
				return _vector_from_variant(workshop_layout[structure_key], fallback)
			var legacy_key := "crafted_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
			if workshop_layout.has(legacy_key):
				return _vector_from_variant(workshop_layout[legacy_key], fallback)
		if layout_key.begins_with("structure_"):
			var legacy_key := "crafted_%s" % layout_key.substr("structure_".length(), layout_key.length() - "structure_".length())
			if workshop_layout.has(legacy_key):
				return _vector_from_variant(workshop_layout[legacy_key], fallback)
		return fallback
	return _vector_from_variant(workshop_layout[layout_key], fallback)

## --- Rooms (#21) -------------------------------------------------------------
func is_room_card(card_id: String) -> bool:
	var index := _find_crafted_card_index(card_id)
	return index != -1 and str(Dictionary(crafted_cards[index]).get("type", "")) == "room"

## The room a card lies in; a room that no longer exists counts as the main room.
func get_card_room(layout_key: String) -> String:
	var room := str(card_rooms.get(layout_key, ""))
	return room if room.is_empty() or is_room_card(room) else ""

func has_card_room(layout_key: String) -> bool:
	return card_rooms.has(layout_key)

func set_card_room(layout_key: String, room_id: String) -> void:
	if layout_key.is_empty():
		return
	if room_id.is_empty():
		card_rooms.erase(layout_key)
	else:
		card_rooms[layout_key] = room_id

func get_operator_room() -> String:
	return operator_room if operator_room.is_empty() or is_room_card(operator_room) else ""

func set_operator_room(room_id: String) -> void:
	operator_room = room_id if is_room_card(room_id) else ""
	save_programmed_cartridges()

## The room a ROOM card stands in (its parent).
func get_room_parent(room_id: String) -> String:
	return get_card_room(get_state_table_card_layout_key("structure", room_id))

func get_room_name(room_id: String) -> String:
	if room_id.is_empty():
		return "SHELTER"
	var index := _find_crafted_card_index(room_id)
	if index == -1:
		return "SHELTER"
	return str(Dictionary(crafted_cards[index]).get("room_name", "ROOM"))

func rename_room(room_id: String, new_name: String) -> bool:
	var index := _find_crafted_card_index(room_id)
	var clean := new_name.strip_edges().to_upper().left(18)
	if index == -1 or clean.is_empty():
		return false
	crafted_cards[index]["room_name"] = clean
	save_programmed_cartridges()
	return true

## SHELTER > WORKSHOP > TAPES for the room the table shows.
func get_room_path(room_id: String) -> Array:
	var names: Array = []
	var guard := 0
	var current := room_id if is_room_card(room_id) else ""
	while not current.is_empty() and guard < 32:
		names.push_front(get_room_name(current))
		current = get_room_parent(current)
		guard += 1
	names.push_front("SHELTER")
	return names

## True when room_id is ancestor or the same room as inside_id (a room cannot
## go into itself or into a room inside it).
func room_contains(room_id: String, inside_id: String) -> bool:
	var current := inside_id
	var guard := 0
	while not current.is_empty() and guard < 32:
		if current == room_id:
			return true
		current = get_room_parent(current)
		guard += 1
	return false

func set_workshop_card_position(layout_key: String, position: Vector2):
	var serialized := _serialize_vector(position)
	if workshop_layout.has(layout_key) and workshop_layout[layout_key] == serialized:
		return
	workshop_layout[layout_key] = serialized
	if layout_key.begins_with("mechanism_"):
		var structure_key := "structure_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
		workshop_layout.erase(structure_key)
		var crafted_key := "crafted_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
		workshop_layout.erase(crafted_key)
	if layout_key.begins_with("structure_"):
		var legacy_key := "crafted_%s" % layout_key.substr("structure_".length(), layout_key.length() - "structure_".length())
		workshop_layout.erase(legacy_key)
	save_programmed_cartridges()

func clear_workshop_card_position(layout_key: String):
	var changed := false
	if workshop_layout.has(layout_key):
		workshop_layout.erase(layout_key)
		changed = true
	if layout_key.begins_with("mechanism_"):
		var structure_key := "structure_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
		if workshop_layout.has(structure_key):
			workshop_layout.erase(structure_key)
			changed = true
		var crafted_key := "crafted_%s" % layout_key.substr("mechanism_".length(), layout_key.length() - "mechanism_".length())
		if workshop_layout.has(crafted_key):
			workshop_layout.erase(crafted_key)
			changed = true
	if layout_key.begins_with("structure_"):
		var legacy_key := "crafted_%s" % layout_key.substr("structure_".length(), layout_key.length() - "structure_".length())
		if workshop_layout.has(legacy_key):
			workshop_layout.erase(legacy_key)
			changed = true
	if not changed:
		return
	save_programmed_cartridges()

func save_programmed_cartridge(label: String, rows: Array) -> Dictionary:
	var blank_slot_index := _get_first_blank_slot_index()
	if blank_slot_index == -1:
		return {}

	var trimmed_label := label.strip_edges()
	if trimmed_label.is_empty():
		trimmed_label = get_default_cartridge_label()
	if trimmed_label != "START LOOP":
		bump_campaign_stat("tapes_written")

	var normalized_rows := _duplicate_rows(rows)
	var cartridge := {
		"id": str(Time.get_unix_time_from_system()) + "_" + str(rng.randi()),
		"label": trimmed_label,
		"rows": normalized_rows,
		"slot_index": programmed_cartridges.size(),
		"location": "shelf",
		"use_count": 0,
		"wear": 0.0,
		"saved_at": Time.get_unix_time_from_system(),
	}

	blank_cartridge_slots.remove_at(blank_slot_index)
	programmed_cartridges.append(cartridge)
	selected_cartridge_id = str(cartridge.get("id", ""))
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.cartridge_selected.emit(selected_cartridge_id)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return cartridge

func select_programmed_cartridge(cartridge_id: String):
	var cartridge := get_programmed_cartridge_by_id(cartridge_id)
	if cartridge.is_empty() or str(cartridge.get("location", "")) != "shelf":
		selected_cartridge_id = ""
	else:
		selected_cartridge_id = cartridge_id
	save_programmed_cartridges()
	EventBus.cartridge_selected.emit(selected_cartridge_id)

func get_selected_cartridge() -> Dictionary:
	var cartridge := get_programmed_cartridge_by_id(selected_cartridge_id)
	if cartridge.is_empty() or str(cartridge.get("location", "")) != "shelf":
		return {}
	return cartridge

func get_programmed_cartridge_by_id(cartridge_id: String) -> Dictionary:
	for cartridge in programmed_cartridges:
		if str(cartridge.get("id", "")) == cartridge_id:
			return cartridge
	return {}

func get_programmed_cartridge_in_slot(slot_index: int) -> Dictionary:
	var shelf_cartridges := get_shelf_programmed_cartridges()
	if slot_index < 0 or slot_index >= shelf_cartridges.size():
		return {}
	return Dictionary(shelf_cartridges[slot_index]).duplicate(true)

func get_shelf_programmed_cartridges() -> Array:
	var shelf_cartridges: Array = []
	for cartridge in programmed_cartridges:
		if str(cartridge.get("location", "")) == "shelf":
			shelf_cartridges.append(Dictionary(cartridge).duplicate(true))
	return shelf_cartridges

func recycle_programmed_cartridge(cartridge_id: String) -> bool:
	var cartridge_index := _get_programmed_cartridge_index(cartridge_id)
	if cartridge_index == -1:
		return false
	var cartridge: Dictionary = programmed_cartridges[cartridge_index]
	if str(cartridge.get("location", "")) != "shelf":
		return false
	blank_cartridge_slots.append(true)
	programmed_cartridges.remove_at(cartridge_index)
	if selected_cartridge_id == cartridge_id:
		selected_cartridge_id = ""
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.cartridge_selected.emit(selected_cartridge_id)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func discard_programmed_cartridge(cartridge_id: String) -> bool:
	var cartridge_index := _get_programmed_cartridge_index(cartridge_id)
	if cartridge_index == -1:
		return false
	var cartridge: Dictionary = programmed_cartridges[cartridge_index]
	if str(cartridge.get("location", "")) != "shelf":
		return false
	programmed_cartridges.remove_at(cartridge_index)
	if selected_cartridge_id == cartridge_id:
		selected_cartridge_id = ""
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.cartridge_selected.emit(selected_cartridge_id)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func discard_blank_cartridge(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= blank_cartridge_slots.size():
		return false
	blank_cartridge_slots.remove_at(slot_index)
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func is_blank_slot_filled(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= blank_cartridge_slots.size():
		return false
	return true

func has_empty_blank_cartridge_slot() -> bool:
	return true

func get_power_unit_in_slot(slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= power_unit_slots.size():
		return {}
	return power_unit_slots[slot_index]

func is_power_unit_charged(slot_index: int) -> bool:
	var power_unit := get_power_unit_in_slot(slot_index)
	return not power_unit.is_empty() and int(power_unit.get("charge", 0)) > 0

func create_power_unit_in_slot(slot_index: int) -> bool:
	if slot_index < 0:
		return false
	if slot_index == power_unit_slots.size():
		power_unit_slots.append({})
	elif slot_index > power_unit_slots.size():
		return false
	if not power_unit_slots[slot_index].is_empty():
		return false
	power_unit_slots[slot_index] = {
		"id": "power_unit_%d" % slot_index,
		"charge": BOT_POWER_CAPACITY,
		"max_charge": BOT_POWER_CAPACITY,
	}
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func recharge_power_unit_in_slot(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= power_unit_slots.size():
		return false
	if power_unit_slots[slot_index].is_empty():
		return false
	power_unit_slots[slot_index]["max_charge"] = maxi(int(power_unit_slots[slot_index].get("max_charge", BOT_POWER_CAPACITY)), BOT_POWER_CAPACITY)
	power_unit_slots[slot_index]["charge"] = int(power_unit_slots[slot_index]["max_charge"])
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func discard_power_unit_in_slot(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= power_unit_slots.size():
		return false
	if power_unit_slots[slot_index].is_empty():
		return false
	power_unit_slots[slot_index] = {}
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

func consume_operator_charge_work(cost: int = CHARGE_WORK_COST) -> bool:
	if cost <= 0:
		return is_run_active()
	var remaining_cost := cost
	var current_energy := int(operator_state.get("energy", 0))
	if current_energy > 0:
		var energy_spent := mini(current_energy, remaining_cost)
		current_energy -= energy_spent
		remaining_cost -= energy_spent
		operator_state["energy"] = current_energy
	if remaining_cost > 0:
		operator_state["hp"] = int(operator_state.get("hp", 0)) - remaining_cost
	if int(operator_state.get("hp", 0)) <= 0:
		operator_state["hp"] = 0
		operator_state["status"] = "dead"
		_record_operator_death("worked to exhaustion at the charge machine")
	else:
		operator_state["status"] = "exhausted" if int(operator_state.get("energy", 0)) <= 0 else "active"
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	if str(operator_state.get("status", "")) == "dead":
		EventBus.log_message.emit("Operator collapsed. Run ended.")
	return is_run_active()

func is_bot_available_in_workshop(bot_index: int) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	var outside_status := str(bot_loadouts[bot_index].get("outside_status", "cabinet"))
	return outside_status == "cabinet" or outside_status == "returned"

func load_selected_cartridge_into_bot(bot_index: int) -> bool:
	return load_cartridge_into_bot(bot_index, selected_cartridge_id)

func load_cartridge_into_bot(bot_index: int, cartridge_id: String) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	if not is_bot_available_in_workshop(bot_index):
		return false

	if cartridge_id.is_empty():
		return false

	var selected_index := _get_programmed_cartridge_index(cartridge_id)
	if selected_index == -1:
		return false
	var selected: Dictionary = programmed_cartridges[selected_index]
	if str(selected.get("location", "")) != "shelf":
		return false

	var load_blocker := get_cartridge_load_blocker(bot_index, cartridge_id)
	if not load_blocker.is_empty():
		EventBus.log_message.emit(load_blocker)
		return false
	var engine := get_bot_engine(bot_index)

	# The first free tape slot; when all are full the last slot's tape goes back to the shelf.
	var tapes: Array = Array(engine.get("tapes", [])).duplicate()
	var slot := tapes.find("")
	if slot == -1:
		slot = tapes.size() - 1
		var replaced_index := _get_programmed_cartridge_index(str(tapes[slot]))
		if replaced_index != -1:
			programmed_cartridges[replaced_index]["location"] = "shelf"
	tapes[slot] = cartridge_id
	engine["tapes"] = tapes
	bot_loadouts[bot_index]["engine"] = engine
	_sync_engine_tape_alias(bot_loadouts[bot_index])

	programmed_cartridges[selected_index]["location"] = "bot:%d" % bot_index
	programmed_cartridges[selected_index]["use_count"] = int(programmed_cartridges[selected_index].get("use_count", 0)) + 1
	bot_loadouts[bot_index]["combat_ptr"] = 0
	var slot_note := "" if tapes.size() <= 1 else " in tape slot %d" % (slot + 1)
	_append_bot_log_entry(bot_loadouts[bot_index], "load", "Loaded tape %s%s" % [str(selected.get("label", cartridge_id)), slot_note])
	if selected_cartridge_id == cartridge_id:
		selected_cartridge_id = ""
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.cartridge_selected.emit(selected_cartridge_id)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

## Takes out the top tape (the last filled slot), the one shown on the card.
func unload_bot_cartridge(bot_index: int) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	if not is_bot_available_in_workshop(bot_index):
		return false

	var loaded := get_bot_loaded_cartridge(bot_index)
	if loaded.is_empty():
		return false
	var loaded_index := _get_programmed_cartridge_index(str(loaded.get("id", "")))
	if loaded_index == -1:
		return false

	programmed_cartridges[loaded_index]["location"] = "shelf"
	var engine := get_bot_engine(bot_index)
	var tapes: Array = Array(engine.get("tapes", [])).duplicate()
	var slot := tapes.rfind(str(loaded.get("id", "")))
	if slot != -1:
		tapes[slot] = ""
	engine["tapes"] = tapes
	bot_loadouts[bot_index]["engine"] = engine
	_sync_engine_tape_alias(bot_loadouts[bot_index])
	bot_loadouts[bot_index]["combat_ptr"] = 0
	_append_bot_log_entry(bot_loadouts[bot_index], "unload", "Unloaded tape %s" % str(loaded.get("label", "")))
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return true

# --- Engines (#18) -----------------------------------------------------------

## Why a tape cannot go into this drone now ("" when it can). Said to the
## player in a bubble on the drone card.
func get_cartridge_load_blocker(bot_index: int, cartridge_id: String) -> String:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return "No drone there."
	if not is_bot_available_in_workshop(bot_index):
		return "It is outside. Tapes go in at home."
	var index := _get_programmed_cartridge_index(cartridge_id)
	if index == -1:
		return "That tape is gone."
	var tape: Dictionary = programmed_cartridges[index]
	if str(tape.get("location", "")) != "shelf":
		return "That tape is already in a drone or an engine."
	var tier_id := str(get_bot_engine(bot_index).get("type", ""))
	if tier_id.is_empty():
		return "No engine in it. Drop an engine card on the drone first."
	var rows := Array(tape.get("rows", [])).size()
	if rows > EngineRules.max_rows(tier_id):
		var hint := "Shorten it, or fit a LOOP ENGINE (48 rows)." if tier_id == "clockwork" else "Shorten it."
		return "%s is %d rows; the %s reads %d. %s" % [str(tape.get("label", "The tape")), rows, EngineRules.title(tier_id), EngineRules.max_rows(tier_id), hint]
	return ""

## The first command of a tape this drone's engine cannot read ("" when it
## reads all of it): the tape still loads, and the drone will stop there.
func get_tape_unreadable_note(bot_index: int, cartridge_id: String) -> String:
	var tier_id := str(get_bot_engine(bot_index).get("type", ""))
	var index := _get_programmed_cartridge_index(cartridge_id)
	if tier_id.is_empty() or index == -1:
		return ""
	var program := _decode_program_from_rows(Array(programmed_cartridges[index].get("rows", [])))
	for step in range(program.size()):
		var op := str(Dictionary(program[step]).get("type", ""))
		if not EngineRules.reads(tier_id, op):
			var needs := EngineRules.first_tier_reading(op)
			return "The %s cannot read step %d (%s); it will stop there.%s" % [
				EngineRules.title(tier_id), step, op.to_upper(),
				"" if needs.is_empty() else " %s needs a %s." % [op.to_upper(), EngineRules.title(needs)]]
	return ""

## True once a LOOP or DRUM engine exists (fitted or as a card): the manual
## then shows loops, sensors and coroutines.
func has_advanced_engine() -> bool:
	for bot_index in range(bot_loadouts.size()):
		if str(get_bot_engine(bot_index).get("type", "")) in ["loop", "drum"]:
			return true
	for card in equipment_cards:
		if str(Dictionary(card).get("type", "")) in ["loop_engine", "drum_engine"]:
			return true
	return false

func get_bot_engine(bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return EngineRules.make_engine("")
	return EngineRules.normalize_engine(bot_loadouts[bot_index].get("engine", {}))

## The tape cards in each of the engine's tape slots ({} for an empty slot).
func get_bot_tapes(bot_index: int) -> Array:
	var result: Array = []
	for tape_id in Array(get_bot_engine(bot_index).get("tapes", [])):
		var index := _get_programmed_cartridge_index(str(tape_id))
		result.append(Dictionary(programmed_cartridges[index]).duplicate(true) if index != -1 else {})
	return result

## loaded_cartridge_id stays the first filled tape slot, for older readers.
func _sync_engine_tape_alias(bot_state: Dictionary) -> void:
	var tapes := EngineRules.loaded_tapes(EngineRules.normalize_engine(bot_state.get("engine", {})))
	bot_state["loaded_cartridge_id"] = str(tapes[0]) if not tapes.is_empty() else ""

## Tapes inside a fitted engine sit in the drone; tapes inside a loose engine
## card sit in that card; a tape that points at neither goes back to the shelf.
func _reconcile_engine_tape_locations() -> void:
	var owner_of := {}
	for bot_index in range(bot_loadouts.size()):
		for tape_id in EngineRules.loaded_tapes(get_bot_engine(bot_index)):
			owner_of[str(tape_id)] = "bot:%d" % bot_index
	for card in equipment_cards:
		if not EngineRules.is_engine_card_type(str(Dictionary(card).get("type", ""))):
			continue
		for tape_id in EngineRules.loaded_tapes(EngineRules.normalize_engine(Dictionary(card).get("engine", {}))):
			owner_of[str(tape_id)] = "engine:%s" % str(Dictionary(card).get("id", ""))
	for index in range(programmed_cartridges.size()):
		var tape_id := str(programmed_cartridges[index].get("id", ""))
		var location := str(programmed_cartridges[index].get("location", "shelf"))
		if owner_of.has(tape_id):
			programmed_cartridges[index]["location"] = str(owner_of[tape_id])
		elif location.begins_with("bot:") or location.begins_with("engine:"):
			programmed_cartridges[index]["location"] = "shelf"

## Storage keeps the engine and its sensors; its tapes go back to the shelf.
func _empty_engine_card_tapes(card: Dictionary) -> Dictionary:
	if not EngineRules.is_engine_card_type(str(card.get("type", ""))):
		return card
	var engine := EngineRules.normalize_engine(card.get("engine", {}))
	_set_tapes_location(EngineRules.loaded_tapes(engine), "shelf")
	card["engine"] = EngineRules.make_engine(str(engine.get("type", "")), [], Array(engine.get("sensors", [])))
	return card

func _set_tapes_location(tape_ids: Array, location: String) -> void:
	for tape_id in tape_ids:
		var index := _get_programmed_cartridge_index(str(tape_id))
		if index != -1:
			programmed_cartridges[index]["location"] = location

## Drops an engine card onto a drone: it is fitted with the tapes and sensors
## it holds; the drone's old engine comes out as a card with its own.
func fit_engine_on_bot(card_id: String, bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "The drone must be home to change its engine"}
	var card_index := _find_equipment_card_index(card_id)
	if card_index == -1:
		return {"ok": false, "message": "Engine card not found"}
	var card := Dictionary(equipment_cards[card_index]).duplicate(true)
	var tier_id := EngineRules.tier_of_card_type(str(card.get("type", "")))
	if tier_id.is_empty():
		return {"ok": false, "message": "Not an engine"}
	var new_engine := EngineRules.normalize_engine(card.get("engine", {}))
	if str(new_engine.get("type", "")) != tier_id:
		new_engine = EngineRules.make_engine(tier_id)
	equipment_cards.remove_at(card_index)
	var old_card := {}
	if not str(get_bot_engine(bot_index).get("type", "")).is_empty():
		old_card = _take_engine_out_of_bot(bot_index)
	bot_loadouts[bot_index]["engine"] = new_engine
	_set_tapes_location(EngineRules.loaded_tapes(new_engine), "bot:%d" % bot_index)
	_sync_engine_tape_alias(bot_loadouts[bot_index])
	bot_loadouts[bot_index]["combat_ptr"] = 0
	_append_bot_log_entry(bot_loadouts[bot_index], "engine", "Fitted %s" % EngineRules.title(tier_id))
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	var message := "%s fitted in %s" % [EngineRules.title(tier_id), _bot_display_name(bot_index)]
	if not old_card.is_empty():
		message += "; the %s comes out" % EngineRules.title(EngineRules.tier_of_card_type(str(old_card.get("type", ""))))
	return {"ok": true, "message": message, "engine_card": old_card}

## Takes the engine out of a drone at home, as a card holding its tapes and sensors.
func extract_engine_from_bot(bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "The drone must be home to change its engine"}
	var tier_id := str(get_bot_engine(bot_index).get("type", ""))
	if tier_id.is_empty():
		return {"ok": false, "message": "%s has no engine" % _bot_display_name(bot_index)}
	var card := _take_engine_out_of_bot(bot_index)
	_append_bot_log_entry(bot_loadouts[bot_index], "engine", "Took out %s" % EngineRules.title(tier_id))
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return {"ok": true, "message": "%s taken out of %s" % [EngineRules.title(tier_id), _bot_display_name(bot_index)], "engine_card": card}

func _take_engine_out_of_bot(bot_index: int) -> Dictionary:
	var engine := get_bot_engine(bot_index)
	var card := _add_equipment_card({"type": EngineRules.card_type_of_tier(str(engine.get("type", "")))})
	if card.is_empty():
		return {}
	var card_index := _find_equipment_card_index(str(card.get("id", "")))
	equipment_cards[card_index]["engine"] = engine.duplicate(true)
	card["engine"] = engine.duplicate(true)
	_set_tapes_location(EngineRules.loaded_tapes(engine), "engine:%s" % str(card.get("id", "")))
	bot_loadouts[bot_index]["engine"] = EngineRules.make_engine("")
	_sync_engine_tape_alias(bot_loadouts[bot_index])
	bot_loadouts[bot_index]["combat_ptr"] = 0
	return card

## Drops a sensor card onto a drone: it goes into the engine's first free sensor slot.
func fit_sensor_on_bot(card_id: String, bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "The drone must be home to fit a sensor"}
	var card_index := _find_equipment_card_index(card_id)
	if card_index == -1:
		return {"ok": false, "message": "Sensor card not found"}
	var sensor_id := EngineRules.sensor_of_card_type(str(Dictionary(equipment_cards[card_index]).get("type", "")))
	if sensor_id.is_empty():
		return {"ok": false, "message": "Not a sensor"}
	var engine := get_bot_engine(bot_index)
	var tier_id := str(engine.get("type", ""))
	if tier_id.is_empty():
		return {"ok": false, "message": "%s has no engine to hold a sensor" % _bot_display_name(bot_index)}
	var sensors: Array = Array(engine.get("sensors", [])).duplicate()
	var slot := sensors.find("")
	if slot == -1:
		if sensors.is_empty():
			return {"ok": false, "message": "The %s has no sensor slot (a LOOP ENGINE has one)" % EngineRules.title(tier_id)}
		return {"ok": false, "message": "The %s's sensor slots are full" % EngineRules.title(tier_id)}
	sensors[slot] = sensor_id
	engine["sensors"] = sensors
	bot_loadouts[bot_index]["engine"] = engine
	equipment_cards.remove_at(card_index)
	_append_bot_log_entry(bot_loadouts[bot_index], "engine", "Fitted %s in sensor slot %d" % [EngineRules.sensor_title(sensor_id), slot])
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return {"ok": true, "message": "%s fitted in sensor slot %d (read it with SNS %d)" % [EngineRules.sensor_title(sensor_id), slot, slot]}

func extract_sensor_from_bot(bot_index: int, slot: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "The drone must be home to take out a sensor"}
	var engine := get_bot_engine(bot_index)
	var sensors: Array = Array(engine.get("sensors", [])).duplicate()
	if slot < 0 or slot >= sensors.size() or str(sensors[slot]).is_empty():
		return {"ok": false, "message": "No sensor in that slot"}
	var sensor_id := str(sensors[slot])
	var card := _add_equipment_card({"type": EngineRules.card_type_of_sensor(sensor_id)})
	sensors[slot] = ""
	engine["sensors"] = sensors
	bot_loadouts[bot_index]["engine"] = engine
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return {"ok": true, "message": "%s taken out" % EngineRules.sensor_title(sensor_id), "equipment_card": card}

func install_power_unit(bot_index: int) -> int:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return -1
	if not is_bot_available_in_workshop(bot_index):
		return -1

	var current_energy := int(bot_loadouts[bot_index].get("power_charge", 0))
	var max_power_charge := int(bot_loadouts[bot_index].get("max_power_charge", BOT_POWER_CAPACITY))
	if current_energy >= max_power_charge:
		return current_energy
	var slot_index := _get_first_charged_power_unit_slot_index()
	if slot_index == -1:
		return -1

	var power_unit: Dictionary = power_unit_slots[slot_index]
	bot_loadouts[bot_index]["power_charge"] = int(bot_loadouts[bot_index].get("power_charge", 0)) + int(power_unit.get("charge", max_power_charge))
	bot_loadouts[bot_index]["power_card_count"] = int(bot_loadouts[bot_index].get("power_card_count", 0)) + 1
	bot_loadouts[bot_index]["installed_power_slot_index"] = -1
	power_unit_slots[slot_index] = {}
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return int(bot_loadouts[bot_index].get("power_charge", 0))

func install_power_unit_from_slot(bot_index: int, slot_index: int) -> int:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return -1
	if not is_bot_available_in_workshop(bot_index):
		return -1
	if slot_index < 0 or slot_index >= power_unit_slots.size():
		return -1
	var power_unit: Dictionary = power_unit_slots[slot_index]
	if power_unit.is_empty():
		return -1
	if int(power_unit.get("charge", 0)) <= 0:
		return -1
	var added_charge := int(power_unit.get("charge", BOT_POWER_CAPACITY))
	bot_loadouts[bot_index]["power_charge"] = int(bot_loadouts[bot_index].get("power_charge", 0)) + added_charge
	bot_loadouts[bot_index]["power_card_count"] = int(bot_loadouts[bot_index].get("power_card_count", 0)) + 1
	bot_loadouts[bot_index]["installed_power_slot_index"] = -1
	power_unit_slots[slot_index] = {}
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.cartridges_changed.emit(programmed_cartridges)
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	return int(bot_loadouts[bot_index].get("power_charge", 0))

func remove_power_unit(bot_index: int) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	if not is_bot_available_in_workshop(bot_index):
		return false
	return false

## The top tape: the last filled tape slot of the drone's engine (the one
## drawn on the card, and the one a drag takes out).
func get_bot_loaded_cartridge(bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {}
	var tapes := EngineRules.loaded_tapes(get_bot_engine(bot_index))
	var cartridge_id := str(tapes[-1]) if not tapes.is_empty() else ""
	if cartridge_id.is_empty():
		return {}
	for cartridge in programmed_cartridges:
		if str(cartridge.get("id", "")) == cartridge_id:
			return cartridge
	return {}

func get_bot_launch_blocker(bot_index: int) -> String:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return "Invalid bot"
	var bot: Dictionary = bot_loadouts[bot_index]
	if not is_bot_available_in_workshop(bot_index):
		return "It is already outside."
	var engine := get_bot_engine(bot_index)
	var tier_id := str(engine.get("type", ""))
	if tier_id.is_empty():
		return "No engine. Drop an engine card on it."
	if get_bot_loaded_cartridge(bot_index).is_empty():
		return "No tape. Drop a punched tape on it."
	for tape in get_bot_tapes(bot_index):
		var rows := Array(Dictionary(tape).get("rows", [])).size()
		if rows > EngineRules.max_rows(tier_id):
			return "Tape %s is too long for the %s (%d rows, it reads %d)" % [str(Dictionary(tape).get("label", "")), EngineRules.title(tier_id), rows, EngineRules.max_rows(tier_id)]
	if int(bot.get("power_charge", 0)) <= 0:
		return "No power. Drop a POWER UNIT on it, or wind it at the CHARGE machine."
	return ""

func get_location_card_by_id(location_id: String) -> Dictionary:
	if location_id.is_empty():
		return {}
	for location_card in location_cards:
		if str(location_card.get("id", "")) == location_id:
			return Dictionary(location_card).duplicate(true)
	return {}

func launch_bot(bot_index: int) -> bool:
	var blocker := get_bot_launch_blocker(bot_index)
	if not blocker.is_empty():
		return false

	var shelter := get_shelter_position()
	bot_loadouts[bot_index]["outside_status"] = "active"
	bot_loadouts[bot_index]["outside_position"] = shelter
	bot_loadouts[bot_index]["outside_facing"] = START_FACING
	bot_loadouts[bot_index]["outside_acc"] = 0
	bot_loadouts[bot_index]["outside_ptr"] = 0
	_reset_tape_pointers(bot_loadouts[bot_index])
	bot_loadouts[bot_index]["combat_ptr"] = 0
	bot_loadouts[bot_index]["outside_trail"] = [shelter]
	bot_loadouts[bot_index]["pending_discovery_ids"] = []
	bot_loadouts[bot_index]["pending_salvage_drops"] = []
	bot_loadouts[bot_index]["last_mission_summary"] = ""
	bot_loadouts[bot_index]["mission_location_id"] = ""
	bot_loadouts[bot_index]["mission_location_type"] = ""
	bot_loadouts[bot_index]["mission_location_position"] = shelter
	bot_loadouts[bot_index]["mission_pickups"] = 0
	bot_loadouts[bot_index]["mission_pickup_attempts"] = 0
	bot_loadouts[bot_index]["mission_encounters"] = 0
	_append_bot_log_entry(bot_loadouts[bot_index], "launch", "Launched from shelter")
	bump_campaign_stat("drone_launches")  # a drone out opens the night (closed nights)
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return true

func launch_bot_to_location(bot_index: int, location_id: String) -> bool:
	var location_card := get_location_card_by_id(location_id)
	if location_card.is_empty():
		return false
	if not launch_bot(bot_index):
		return false
	bot_loadouts[bot_index]["mission_location_id"] = location_id
	bot_loadouts[bot_index]["mission_location_type"] = str(location_card.get("type", ""))
	bot_loadouts[bot_index]["mission_location_position"] = _vector_from_variant(location_card.get("position", {}), get_shelter_position())
	bot_loadouts[bot_index]["mission_pickups"] = 0
	bot_loadouts[bot_index]["mission_pickup_attempts"] = 0
	bot_loadouts[bot_index]["mission_encounters"] = 0
	_append_bot_log_entry(bot_loadouts[bot_index], "target", "Assigned location target %s at (%d,%d)" % [
		str(location_card.get("type", "site")).to_upper(),
		int(Vector2(bot_loadouts[bot_index]["mission_location_position"]).x),
		int(Vector2(bot_loadouts[bot_index]["mission_location_position"]).y),
	])
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return true

func _clear_bot_mission_state(bot_state: Dictionary) -> void:
	bot_state["mission_location_id"] = ""
	bot_state["mission_location_type"] = ""
	bot_state["mission_location_position"] = get_shelter_position()
	bot_state["pending_salvage_drops"] = []
	bot_state["mission_pickups"] = 0
	bot_state["mission_pickup_attempts"] = 0
	bot_state["mission_encounters"] = 0

func get_bot_activity_log(bot_index: int) -> Array:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return []
	return Array(bot_loadouts[bot_index].get("activity_log", [])).duplicate(true)

func _append_bot_log_entry(bot_state: Dictionary, kind: String, message: String, count_as_tick: bool = false) -> void:
	var log_entries: Array = Array(bot_state.get("activity_log", [])).duplicate(true)
	var activity_tick := maxi(int(bot_state.get("activity_tick", 0)), 0)
	if count_as_tick:
		activity_tick += 1
		bot_state["activity_tick"] = activity_tick
	log_entries.append({
		"tick": activity_tick,
		"kind": kind,
		"position": _serialize_vector(Vector2(bot_state.get("outside_position", get_shelter_position()))),
		"power_charge": int(bot_state.get("power_charge", 0)),
		"acc": int(bot_state.get("outside_acc", 0)),
		"ptr": int(bot_state.get("outside_ptr", 0)),
		"message": message,
	})
	while log_entries.size() > 128:
		log_entries.pop_front()
	bot_state["activity_log"] = log_entries

func tick_active_bots() -> bool:
	var changed := false
	for bot_index in range(bot_loadouts.size()):
		if str(bot_loadouts[bot_index].get("outside_status", "cabinet")) != "active":
			continue
		var previous_status := str(bot_loadouts[bot_index].get("outside_status", "active"))
		if _step_active_bot(bot_index):
			changed = true
			var current_status := str(bot_loadouts[bot_index].get("outside_status", "active"))
			if current_status != previous_status and current_status != "active":
				var summary := str(bot_loadouts[bot_index].get("last_mission_summary", ""))
				EventBus.log_message.emit(summary if not summary.is_empty() else "%s %s" % [_bot_display_name(bot_index), current_status])
	if changed:
		_refresh_bot_predictions()
		save_programmed_cartridges()
		EventBus.bot_loadouts_changed.emit(bot_loadouts)
		EventBus.outside_world_changed.emit()
	return changed

func can_recover_bot(bot_index: int) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	var status := str(bot_loadouts[bot_index].get("outside_status", "cabinet"))
	return status == "halted" or status == "stranded"

func can_operator_retrieve_bot(bot_index: int) -> bool:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return false
	var status := str(bot_loadouts[bot_index].get("outside_status", "cabinet"))
	return status == "active" or status == "halted" or status == "stranded"

func get_bot_recovery_distance(bot_index: int) -> int:
	if not can_operator_retrieve_bot(bot_index):
		return 0
	var bot_state: Dictionary = bot_loadouts[bot_index]
	var bot_position := Vector2(bot_state.get("outside_position", get_shelter_position()))
	var shelter := get_shelter_position()
	return absi(int(bot_position.x - shelter.x)) + absi(int(bot_position.y - shelter.y))

func get_bot_recovery_energy_cost(bot_index: int) -> int:
	var distance := maxi(get_bot_recovery_distance(bot_index), 1)
	var recovery := BalanceData.table("drones.recovery_energy")
	return maxi(1, int(ceil(float(distance) / float(recovery.get("steps_per_energy", 1)))) + int(recovery.get("base", 0)))

func resolve_bot_recovery(bot_index: int) -> Dictionary:
	if not can_operator_retrieve_bot(bot_index):
		return {"ok": false, "message": "Recovery unavailable"}
	var bot_name := _bot_display_name(bot_index)
	var bot_state: Dictionary = bot_loadouts[bot_index]
	var retrieval_from_active := str(bot_state.get("outside_status", "cabinet")) == "active"
	var energy_before := int(operator_state.get("energy", 0))
	var hp_before := int(operator_state.get("hp", 0))
	var energy_cost := get_bot_recovery_energy_cost(bot_index)
	_apply_operator_loss(energy_cost, "lost recovering %s" % bot_name)
	bot_state["outside_position"] = get_shelter_position()
	var trail: Array = bot_state.get("outside_trail", []).duplicate()
	if trail.is_empty() or trail[-1] != get_shelter_position():
		trail.append(get_shelter_position())
	bot_state["outside_trail"] = trail
	_set_terminal_status(bot_state, "halted")
	bot_loadouts[bot_index] = bot_state
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"bot_index": bot_index,
		"bot_name": bot_name,
		"energy_cost": energy_cost,
		"energy_loss": maxi(energy_before - int(operator_state.get("energy", 0)), 0),
		"hp_loss": maxi(hp_before - int(operator_state.get("hp", 0)), 0),
		"collapsed": str(operator_state.get("status", "")) == "dead",
		"retrieval_from_active": retrieval_from_active,
		"summary": str(bot_state.get("last_mission_summary", "%s %s" % [bot_name, "retrieved" if retrieval_from_active else "recovered"])),
	}

func recover_bot(bot_index: int) -> bool:
	if not can_recover_bot(bot_index):
		return false
	var bot_state: Dictionary = bot_loadouts[bot_index]
	bot_state["outside_position"] = get_shelter_position()
	var trail: Array = bot_state.get("outside_trail", []).duplicate()
	if trail.is_empty() or trail[-1] != get_shelter_position():
		trail.append(get_shelter_position())
	bot_state["outside_trail"] = trail
	_set_terminal_status(bot_state, "halted")
	bot_loadouts[bot_index] = bot_state
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	EventBus.log_message.emit("Dangerous recovery completed: %s" % str(bot_state.get("last_mission_summary", _bot_display_name(bot_index))))
	return true

func spawn_random_enemy_card(source: String = "operator_scan") -> Dictionary:
	var enemy_card := _build_enemy_scan_card(source)
	enemy_cards.append(enemy_card)
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return enemy_card.duplicate(true)

func get_active_or_away_bots() -> Array:
	var bots: Array = []
	for bot in bot_loadouts:
		var status := str(bot.get("outside_status", "cabinet"))
		if status != "cabinet":
			bots.append(bot)
	return bots

func get_discovered_outside_objects() -> Array:
	var discovered: Array = []
	for location_card in location_cards:
		discovered.append({
			"id": str(location_card.get("id", "")),
			"type": str(location_card.get("type", "site")),
			"position": _vector_from_variant(location_card.get("position", {}), Vector2.ZERO),
			"discovered": true,
			"depleted": bool(location_card.get("depleted", false)),
		})
	return discovered

func get_location_cards() -> Array:
	return location_cards.duplicate(true)

func get_enemy_cards() -> Array:
	return enemy_cards.duplicate(true)

func get_dog_cards() -> Array:
	return dog_cards.duplicate(true)

func get_material_cards() -> Array:
	return material_cards.duplicate(true)

func get_blueprint_cards() -> Array:
	return blueprint_cards.duplicate(true)

func get_crafted_cards() -> Array:
	return crafted_cards.duplicate(true)

func get_structure_cards() -> Array:
	var result: Array = []
	for entry_variant in crafted_cards:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		if _is_mechanism_card_type(str(entry.get("type", ""))):
			continue
		result.append(entry.duplicate(true))
	return result

func get_mechanism_cards() -> Array:
	var result: Array = []
	for entry_variant in crafted_cards:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		if not _is_mechanism_card_type(str(entry.get("type", ""))):
			continue
		result.append(entry.duplicate(true))
	return result

func get_shelter_leaks() -> Dictionary:
	return _normalize_saved_shelter_leaks(shelter_leaks)

func add_shelter_leak(channel: String, amount: float) -> Dictionary:
	var updates := {}
	updates[str(channel).strip_edges().to_lower()] = amount
	return add_shelter_leaks(updates)

## SHELTER PANEL (#13): a mycelium board grown through fiber. Each one on
## the table damps the shelter's heat and noise by a quarter, two at most.
static var SHELTER_PANEL_DAMPING: float = BalanceData.num("shelter.panel_damping")
static var SHELTER_PANEL_MAX: int = BalanceData.count("shelter.panel_max")

func get_shelter_panel_count() -> int:
	var count := 0
	for crafted_card_variant in crafted_cards:
		if typeof(crafted_card_variant) == TYPE_DICTIONARY and str(Dictionary(crafted_card_variant).get("type", "")) == "shelter_panel":
			count += 1
	return mini(count, SHELTER_PANEL_MAX)

func _damp_leaks_with_panels(updates: Dictionary) -> Dictionary:
	var panels := get_shelter_panel_count()
	if panels <= 0:
		return updates
	var damped := Dictionary(updates).duplicate(true)
	var keep := 1.0 - SHELTER_PANEL_DAMPING * float(panels)
	for channel in ["heat", "noise"]:
		if damped.has(channel) and float(damped[channel]) > 0.0:
			damped[channel] = float(damped[channel]) * keep
	return damped

func add_shelter_leaks(updates: Dictionary) -> Dictionary:
	updates = _damp_leaks_with_panels(updates)
	_add_day_leaks(updates)
	var leaks := ShelterLeakRulesData.apply_updates(shelter_leaks, updates)
	var changed := leaks != _normalize_saved_shelter_leaks(shelter_leaks)
	if changed:
		shelter_leaks = leaks
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
	return leaks.duplicate(true)

func tick_shelter_leaks(delta: float) -> Dictionary:
	if delta <= 0.0:
		return get_shelter_leaks()
	var leaks := ShelterLeakRulesData.decay(shelter_leaks, delta)
	var changed := leaks != _normalize_saved_shelter_leaks(shelter_leaks)
	if changed:
		shelter_leaks = leaks
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
	return leaks.duplicate(true)

func get_equipment_cards() -> Array:
	return equipment_cards.duplicate(true)

func get_state_table_cards(kind: String) -> Array:
	match StateTableCardRegistryData.normalize_kind(kind):
		"location":
			return get_location_cards()
		"enemy":
			return get_enemy_cards()
		"dog":
			return get_dog_cards()
		"material":
			return get_material_cards()
		"blueprint":
			return get_blueprint_cards()
		"mechanism":
			return get_mechanism_cards()
		"structure":
			return get_structure_cards()
		"equipment":
			return get_equipment_cards()
		_:
			return []

func get_state_table_card_layout_key(kind: String, card_id: String) -> String:
	return StateTableCardRegistryData.get_layout_key(kind, card_id)

func get_journal_entries() -> Array:
	return journal_entries.duplicate(true)

## The journal's pages are built once and kept until something changes (a
## save, a page read, a new subject) or a second passes: building them takes
## a few hundred milliseconds, and the book redraws every frame.
var _journal_cache: Array = []
var _journal_cache_msec := -100000
var _journal_cache_dirty := true
const JOURNAL_CACHE_MAX_MSEC := 1000

func invalidate_journal_cache() -> void:
	_journal_cache_dirty = true

func get_journal_display_entries() -> Array:
	var now := Time.get_ticks_msec()
	if not _journal_cache_dirty and now - _journal_cache_msec < JOURNAL_CACHE_MAX_MSEC:
		return _journal_cache
	_journal_cache = _build_journal_display_entries_now()
	_journal_cache_msec = now
	_journal_cache_dirty = false
	return _journal_cache

func _build_journal_display_entries_now() -> Array:
	var entries := _build_research_journal_display_entries()
	var known := {}
	for entry_variant in entries:
		if not bool(Dictionary(entry_variant).get("locked", false)):
			known[str(Dictionary(entry_variant).get("subject_key", ""))] = true
	var learned := {}
	for journal_entry in journal_entries:
		for recipe in Array(Dictionary(journal_entry).get("recipes", [])):
			if typeof(recipe) == TYPE_DICTIONARY:
				learned[str(Dictionary(recipe).get("id", Dictionary(recipe).get("recipe_id", "")))] = true
	for entry_variant in entries:
		var display_entry: Dictionary = entry_variant
		var key := str(display_entry.get("subject_key", ""))
		if not key.is_empty():
			display_entry["study"] = get_study_info(key)
			if not bool(display_entry.get("locked", false)):
				_add_journal_links(display_entry, known, learned)
	for fallen in fallen_operators:
		if typeof(fallen) == TYPE_DICTIONARY:
			entries.append(_build_fallen_operator_journal_entry(Dictionary(fallen)))
	return entries

func _build_research_journal_display_entries() -> Array:
	return JournalEntryBuilderData.build_display_entries(
		journal_entries,
		_get_all_research_subjects(),
		Callable(self, "_get_research_subject_key"),
		Callable(self, "_get_research_subject_definition"),
		Callable(self, "_get_related_recipe_ids"),
		Callable(self, "_build_journal_recipe_display_list"),
		_get_all_loaded_research_recipes(),
		Callable(self, "_get_named_subject_key"),
		Callable(self, "_normalize_recipe_result_parts"),
		Callable(self, "_sanitize_recipe_parts"),
		Callable(self, "_get_journal_recipe_state"),
		Callable(self, "_get_research_subject_definition_by_key"),
		Callable(self, "_get_loaded_recipe_by_id"),
		Callable(self, "_get_recipe_related_subject_keys"),
		Callable(self, "_dedupe_strings"),
		Callable(self, "_mask_locked_journal_label"),
		Callable(self, "is_journal_entry_unread"),
		Callable(self, "_build_locked_journal_recipe_list"),
		Callable(self, "_build_locked_journal_description")
	)

func _apply_live_journal_subject_fields(entry: Dictionary, subject_def: Dictionary) -> Dictionary:
	return JournalEntryBuilderData.apply_live_subject_fields(entry, subject_def)

func _build_formula_known_journal_entries(discovered_by_key: Dictionary) -> Dictionary:
	return JournalEntryBuilderData.build_formula_known_entries(
		discovered_by_key,
		_get_all_loaded_research_recipes(),
		Callable(self, "_get_named_subject_key"),
		Callable(self, "_normalize_recipe_result_parts"),
		Callable(self, "_sanitize_recipe_parts"),
		Callable(self, "_get_journal_recipe_state"),
		Callable(self, "_get_research_subject_definition_by_key"),
		Callable(self, "_get_related_recipe_ids")
	)

func _build_formula_known_journal_entry(subject_key: String, subject_def: Dictionary) -> Dictionary:
	return JournalEntryBuilderData.build_formula_known_entry(subject_key, subject_def, Callable(self, "_get_related_recipe_ids"))

func _build_journal_related_subjects(subject_key: String, related_recipe_ids: Array, discovered_by_key: Dictionary) -> Array:
	return JournalEntryBuilderData.build_related_subjects(
		subject_key,
		related_recipe_ids,
		discovered_by_key,
		Callable(self, "_get_loaded_recipe_by_id"),
		Callable(self, "_get_recipe_related_subject_keys"),
		Callable(self, "_dedupe_strings"),
		Callable(self, "_get_research_subject_definition_by_key"),
		Callable(self, "_mask_locked_journal_label"),
		Callable(self, "is_journal_entry_unread")
	)

var _subject_def_cache := {}
func _get_research_subject_definition_by_key(subject_key: String) -> Dictionary:
	if _subject_def_cache.has(subject_key):
		return Dictionary(_subject_def_cache[subject_key]).duplicate(true)
	var subject := _build_research_subject_from_key(subject_key)
	var definition := {} if subject.is_empty() else _get_research_subject_definition(subject)
	_subject_def_cache[subject_key] = definition.duplicate(true)
	return definition

func _build_research_subject_from_key(subject_key: String) -> Dictionary:
	var normalized_key := _normalize_legacy_subject_key(subject_key)
	var split_index := normalized_key.find("_")
	if split_index == -1 or split_index >= normalized_key.length() - 1:
		return {}
	return {
		"kind": normalized_key.substr(0, split_index),
		"type": normalized_key.substr(split_index + 1, normalized_key.length() - split_index - 1),
	}

## Which sign the JOURNAL card shows: "goal_done" (ochre "!"), "goal_new"
## (steel "?"), "news" (red "!") or "" for nothing new.
func get_journal_badge_style() -> String:
	if campaign.is_empty():
		return ""
	if int(campaign.get("done_unseen", 0)) > 0:
		return "goal_done"
	if bool(campaign.get("unread", false)):
		return "goal_new"
	return "news" if has_unread_journal_entries() else ""

func has_unread_journal_entries() -> bool:
	if bool(campaign.get("unread", false)) or story_unread:
		return true
	for entry_variant in journal_entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		if bool(entry.get("unread", false)):
			return true
		for recipe_variant in Array(entry.get("recipes", [])):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			if bool(Dictionary(recipe_variant).get("unread", false)):
				return true
	return false

func is_journal_entry_unread(subject_key: String) -> bool:
	if subject_key.is_empty():
		return false
	for entry_variant in journal_entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		if str(entry.get("subject_key", "")) == subject_key:
			if bool(entry.get("unread", false)):
				return true
			for recipe_variant in Array(entry.get("recipes", [])):
				if typeof(recipe_variant) != TYPE_DICTIONARY:
					continue
				if bool(Dictionary(recipe_variant).get("unread", false)):
					return true
			return false
	return false

func is_journal_recipe_unread(subject_key: String, recipe_id: String) -> bool:
	if subject_key.is_empty() or recipe_id.is_empty():
		return false
	for entry_variant in journal_entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		if str(entry.get("subject_key", "")) != subject_key:
			continue
		for recipe_variant in Array(entry.get("recipes", [])):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			var recipe: Dictionary = recipe_variant
			if str(recipe.get("id", "")) == recipe_id:
				return bool(recipe.get("unread", false))
		return false
	return false

func _get_discovered_journal_recipe_ids() -> Dictionary:
	var discovered_recipe_ids := {}
	for entry_variant in journal_entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = Dictionary(entry_variant)
		for recipe_variant in Array(entry.get("recipes", [])):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			var recipe: Dictionary = Dictionary(recipe_variant)
			var recipe_id := str(recipe.get("id", ""))
			if recipe_id.is_empty():
				continue
			discovered_recipe_ids[recipe_id] = true
	return discovered_recipe_ids

func mark_journal_entry_read(subject_key: String) -> bool:
	if subject_key.is_empty():
		return false
	invalidate_journal_cache()
	if subject_key == CAMPAIGN_PAGE_KEY:
		var was_unread := bool(campaign.get("unread", false))
		campaign["unread"] = false
		campaign["done_unseen"] = 0
		return was_unread
	if subject_key == STORY_PAGE_KEY:
		var log_was_unread := story_unread
		story_unread = false
		return log_was_unread
	for entry_index in range(journal_entries.size()):
		var entry: Dictionary = journal_entries[entry_index]
		if str(entry.get("subject_key", "")) != subject_key:
			continue
		var changed := bool(entry.get("unread", false))
		entry["unread"] = false
		var entry_recipes: Array = Array(entry.get("recipes", [])).duplicate(true)
		for recipe_index in range(entry_recipes.size()):
			if typeof(entry_recipes[recipe_index]) != TYPE_DICTIONARY:
				continue
			var recipe: Dictionary = Dictionary(entry_recipes[recipe_index]).duplicate(true)
			if bool(recipe.get("unread", false)):
				changed = true
			recipe["unread"] = false
			entry_recipes[recipe_index] = recipe
		entry["recipes"] = entry_recipes
		if not changed:
			return false
		journal_entries[entry_index] = entry
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return true
	return false

func forget_location_card(card_id: String) -> bool:
	return forget_state_table_card("location", card_id)

func forget_material_card(card_id: String) -> bool:
	return forget_state_table_card("material", card_id)

func merge_material_cards(source_card_id: String, target_card_id: String) -> Dictionary:
	if source_card_id.is_empty() or target_card_id.is_empty() or source_card_id == target_card_id:
		return {}
	var source_index := -1
	var target_index := -1
	for card_index in range(material_cards.size()):
		var card: Dictionary = material_cards[card_index]
		var card_id := str(card.get("id", ""))
		if card_id == source_card_id:
			source_index = card_index
		elif card_id == target_card_id:
			target_index = card_index
	if source_index == -1 or target_index == -1:
		return {}
	var source_card: Dictionary = material_cards[source_index]
	var target_card: Dictionary = material_cards[target_index]
	if str(source_card.get("type", "")) != str(target_card.get("type", "")):
		return {}
	# A hungry culture keeps its hunger: it does not mix with a fed one.
	if int(source_card.get("hungry_nights", 0)) != int(target_card.get("hungry_nights", 0)):
		return {}
	var source_quantity := maxi(int(source_card.get("quantity", 0)), 0)
	var target_quantity := maxi(int(target_card.get("quantity", 0)), 0)
	if source_quantity <= 0 or target_quantity <= 0:
		return {}
	var merged_quantity := source_quantity + target_quantity
	target_card["quantity"] = merged_quantity
	material_cards[target_index] = target_card
	material_cards.remove_at(source_index)
	if source_index < target_index:
		target_index -= 1
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"target_id": str(target_card.get("id", "")),
		"type": str(target_card.get("type", "")),
		"quantity": merged_quantity,
	}

func forget_blueprint_card(card_id: String) -> bool:
	return forget_state_table_card("blueprint", card_id)

func forget_crafted_card(card_id: String) -> bool:
	return forget_state_table_card("structure", card_id)

func forget_structure_card(card_id: String) -> bool:
	return forget_state_table_card("structure", card_id)

func forget_mechanism_card(card_id: String) -> bool:
	return forget_state_table_card("mechanism", card_id)

func forget_equipment_card(card_id: String) -> bool:
	return forget_state_table_card("equipment", card_id)

func get_operator_equipment_totals() -> Dictionary:
	return _sum_equipment_slot_totals(Array(operator_state.get("equipment_slots", [])))

func get_operator_specialization() -> String:
	var explicit_specialization := str(operator_state.get("specialization", "")).strip_edges().to_lower()
	if not explicit_specialization.is_empty():
		return explicit_specialization
	var profile := _get_start_operator_profile(str(operator_state.get("profile_id", "")))
	return str(profile.get("specialization", "")).strip_edges().to_lower()

func get_operator_combat_totals() -> Dictionary:
	var totals := get_operator_equipment_totals()
	var specialization := get_operator_specialization()
	if specialization == "military":
		totals["attack"] = int(totals.get("attack", 0)) + BalanceData.count("specializations.military_attack")
		totals["armor"] = int(totals.get("armor", 0)) + BalanceData.count("specializations.military_armor")
	return totals

func adjust_shelter_leak_updates_for_operator(updates: Dictionary) -> Dictionary:
	var adjusted := Dictionary(updates).duplicate(true)
	var multipliers: Dictionary = Dictionary(BalanceData.table("specializations.leak_multipliers").get(get_operator_specialization(), {}))
	for channel in multipliers.keys():
		if adjusted.has(channel):
			adjusted[channel] = float(adjusted.get(channel, 0.0)) * float(multipliers[channel])
	return adjusted

func _get_operator_research_bonus(subject_kind: String, subject_type: String) -> float:
	var specialization := get_operator_specialization()
	var matches := false
	match specialization:
		"ranger":
			matches = _is_ranger_research_subject(subject_kind, subject_type)
		"mechanic":
			matches = _is_mechanic_research_subject(subject_kind, subject_type)
		"military":
			matches = _is_military_research_subject(subject_kind, subject_type)
		"scientist":
			matches = _is_scientist_research_subject(subject_kind, subject_type)
	return float(BalanceData.table("specializations.research_bonus").get(specialization, 0.0)) if matches else 0.0

func _is_ranger_research_subject(subject_kind: String, subject_type: String) -> bool:
	if subject_kind == "material":
		return subject_type in ["biomass", "growth_medium", "mushrooms", "algae", "bacteria", "mealworms", "fertiliser", "hide", "bone"]
	if subject_kind == "enemy":
		return subject_type in ["wolf_pack", "grizzly"]
	if subject_kind == "location":
		return subject_type in ["field", "garden", "pond", "nest"]
	if subject_kind == "structure":
		return subject_type == "brood_cage"
	return false

func _is_mechanic_research_subject(subject_kind: String, subject_type: String) -> bool:
	if subject_kind in ["machine", "mechanism", "drone"]:
		return true
	if subject_kind == "material":
		return subject_type in ["metal", "spring", "power_unit", "paper"]
	if subject_kind == "enemy":
		return subject_type in ["surveillance_drone", "infantry_drone", "warden"]
	if subject_kind == "location":
		return subject_type in ["facility", "tower", "surveillance_zone", "ruin"]
	if subject_kind == "structure":
		return subject_type in ["tool_chest", "archive_shelf"]
	return false

func _is_military_research_subject(subject_kind: String, subject_type: String) -> bool:
	if subject_kind == "enemy":
		return true
	if subject_kind == "equipment":
		return subject_type in ["knife", "bow", "plate_mail", "hide_cloak", "machete", "scrap_vest", "shock_baton", "rifle", "riot_gear"]
	if subject_kind == "location":
		return subject_type in ["tower", "surveillance_zone", "facility"]
	return false

func _is_scientist_research_subject(subject_kind: String, subject_type: String) -> bool:
	if subject_kind == "material":
		return subject_type in ["medicine", "growth_medium", "bacteria", "fertiliser", "biomass", "mushrooms", "algae", "mealworms"]
	if subject_kind == "mechanism":
		return subject_type in ["tank", "leak_detector", "mushroom_bed", "fermenting_jar"]
	return false

func get_bot_equipment_totals(bot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return _default_equipment_totals()
	return _sum_equipment_slot_totals(Array(bot_loadouts[bot_index].get("equipment_slots", [])))

func get_dog_equipment_totals(card_id: String) -> Dictionary:
	var dog_index := _find_dog_card_index(card_id)
	if dog_index == -1:
		return _default_equipment_totals()
	return _sum_equipment_slot_totals(Array(dog_cards[dog_index].get("equipment_slots", [])))

func get_dog_combat_totals(card_id: String) -> Dictionary:
	var dog_index := _find_dog_card_index(card_id)
	if dog_index == -1:
		return _default_equipment_totals()
	var dog_card := Dictionary(dog_cards[dog_index])
	var totals := get_dog_equipment_totals(card_id)
	totals["attack"] = int(dog_card.get("base_attack", DOG_BASE_ATTACK)) + int(totals.get("attack", 0))
	totals["armor"] = int(dog_card.get("base_armor", DOG_BASE_ARMOR)) + int(totals.get("armor", 0))
	return totals

func equip_equipment_on_operator(card_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No equipment selected"}
	if not is_run_active():
		return {"ok": false, "message": "Operator can no longer equip gear"}
	var result := _equip_equipment_into_slots(card_id, Array(operator_state.get("equipment_slots", [])))
	if not bool(result.get("ok", false)):
		return result
	operator_state["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"message": "%s equipped" % str(result.get("display_name", "Equipment")),
	}

func unequip_equipment_on_operator(slot_index: int) -> Dictionary:
	var result := _unequip_equipment_from_slots(Array(operator_state.get("equipment_slots", [])), slot_index)
	if not bool(result.get("ok", false)):
		return result
	operator_state["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"equipment_card": Dictionary(result.get("equipment_card", {})).duplicate(true),
		"message": "%s extracted" % str(result.get("display_name", "Equipment")),
	}

func equip_equipment_on_bot(card_id: String, bot_index: int) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No equipment selected"}
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "Drone is not in workshop"}
	var dropped_type := _get_equipment_card_type(card_id)
	if EngineRules.is_engine_card_type(dropped_type):
		return fit_engine_on_bot(card_id, bot_index)
	if EngineRules.is_sensor_card_type(dropped_type):
		return fit_sensor_on_bot(card_id, bot_index)
	var bot_entry := Dictionary(bot_loadouts[bot_index]).duplicate(true)
	var result := _equip_equipment_into_slots(card_id, Array(bot_entry.get("equipment_slots", [])))
	if not bool(result.get("ok", false)):
		return result
	bot_entry["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	bot_loadouts[bot_index] = bot_entry
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"message": "%s equipped on %s" % [
			str(result.get("display_name", "Equipment")),
			str(bot_entry.get("drone_type", "drone")).replace("_", " ").capitalize(),
		],
	}

func unequip_equipment_on_bot(bot_index: int, slot_index: int) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "Drone is not in workshop"}
	var bot_entry := Dictionary(bot_loadouts[bot_index]).duplicate(true)
	var result := _unequip_equipment_from_slots(Array(bot_entry.get("equipment_slots", [])), slot_index)
	if not bool(result.get("ok", false)):
		return result
	bot_entry["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	bot_loadouts[bot_index] = bot_entry
	save_programmed_cartridges()
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"equipment_card": Dictionary(result.get("equipment_card", {})).duplicate(true),
		"message": "%s extracted from %s" % [
			str(result.get("display_name", "Equipment")),
			str(bot_entry.get("drone_type", "drone")).replace("_", " ").capitalize(),
		],
	}

func equip_equipment_on_dog(card_id: String, dog_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No equipment selected"}
	var dog_index := _find_dog_card_index(dog_id)
	if dog_index == -1:
		return {"ok": false, "message": "Dog not found"}
	var dog_card := Dictionary(dog_cards[dog_index]).duplicate(true)
	var result := _equip_equipment_into_slots(card_id, Array(dog_card.get("equipment_slots", [])))
	if not bool(result.get("ok", false)):
		return result
	dog_card["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	dog_cards[dog_index] = dog_card
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"message": "%s equipped on dog" % str(result.get("display_name", "Equipment")),
	}

func unequip_equipment_on_dog(dog_id: String, slot_index: int) -> Dictionary:
	var dog_index := _find_dog_card_index(dog_id)
	if dog_index == -1:
		return {"ok": false, "message": "Dog not found"}
	var dog_card := Dictionary(dog_cards[dog_index]).duplicate(true)
	var result := _unequip_equipment_from_slots(Array(dog_card.get("equipment_slots", [])), slot_index)
	if not bool(result.get("ok", false)):
		return result
	dog_card["equipment_slots"] = Array(result.get("slots", _default_equipment_slots())).duplicate(true)
	dog_cards[dog_index] = dog_card
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"slot_index": int(result.get("slot_index", -1)),
		"display_name": str(result.get("display_name", "Equipment")),
		"equipment_card": Dictionary(result.get("equipment_card", {})).duplicate(true),
		"message": "%s extracted from dog" % str(result.get("display_name", "Equipment")),
	}

func is_storage_crafted_card(card_id: String) -> bool:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return false
	return _is_storage_crafted_type(str(crafted_cards[crafted_index].get("type", "")))

func is_tool_chest_crafted_card(card_id: String) -> bool:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return false
	return str(crafted_cards[crafted_index].get("type", "")) == "tool_chest"

func is_archive_shelf_crafted_card(card_id: String) -> bool:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return false
	return str(crafted_cards[crafted_index].get("type", "")) == "archive_shelf"

func get_crafted_storage_contents(card_id: String) -> Array:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return []
	return Array(crafted_cards[crafted_index].get("stored_cards", [])).duplicate(true)

func store_card_in_crafted_storage(container_id: String, source_kind: String, card_id: String) -> Dictionary:
	var container_index := _find_crafted_card_index(container_id)
	if container_index == -1:
		return {"ok": false, "message": "Storage card not found"}
	var container := Dictionary(crafted_cards[container_index])
	var container_type := str(container.get("type", ""))
	if not _is_storage_crafted_type(container_type):
		return {"ok": false, "message": "Card is not storage"}
	if container_type == "tool_chest":
		return _store_card_in_tool_chest(container_index, container, source_kind, card_id)
	return _store_card_in_archive_shelf(container_index, container, source_kind, card_id)

func _store_card_in_archive_shelf(container_index: int, container: Dictionary, source_kind: String, card_id: String) -> Dictionary:
	var stored_cards := Array(container.get("stored_cards", [])).duplicate(true)
	if card_id.is_empty():
		return {"ok": false, "message": "Card not found"}
	var entry_id := "stored_%d_%d" % [int(Time.get_unix_time_from_system()), stored_cards.size()]
	var stored_entry: Dictionary = {}
	match source_kind:
		"location":
			for card_index in range(location_cards.size()):
				var location_card: Dictionary = Dictionary(location_cards[card_index]).duplicate(true)
				if str(location_card.get("id", "")) != card_id:
					continue
				stored_entry = {
					"entry_id": entry_id,
					"kind": "location",
					"type": str(location_card.get("type", "")),
					"display_name": str(location_card.get("display_name", location_card.get("type", "Location"))),
					"card": location_card,
				}
				location_cards.remove_at(card_index)
				break
		"dog":
			var dog_index := _find_dog_card_index(card_id)
			if dog_index != -1:
				var dog_card := Dictionary(dog_cards[dog_index]).duplicate(true)
				stored_entry = {
					"entry_id": entry_id,
					"kind": "dog",
					"type": "dog",
					"display_name": str(dog_card.get("display_name", "Dog")),
					"card": dog_card,
				}
				dog_cards.remove_at(dog_index)
		"material":
			var material_index := _find_material_card_index(card_id)
			if material_index != -1:
				var material_card := Dictionary(material_cards[material_index]).duplicate(true)
				if maxi(int(material_card.get("quantity", 0)), 0) <= 0:
					return {"ok": false, "message": "Nothing to store"}
				stored_entry = {
					"entry_id": entry_id,
					"kind": "material",
					"type": str(material_card.get("type", "")),
					"display_name": str(material_card.get("display_name", _default_material_display_name(str(material_card.get("type", ""))))),
					"quantity": maxi(int(material_card.get("quantity", 1)), 1),
					"card": material_card,
				}
				material_cards.remove_at(material_index)
		"blueprint":
			var blueprint_index := _find_blueprint_card_index(card_id)
			if blueprint_index != -1:
				var blueprint_card := Dictionary(blueprint_cards[blueprint_index]).duplicate(true)
				stored_entry = {
					"entry_id": entry_id,
					"kind": "blueprint",
					"type": "blueprint",
					"display_name": str(blueprint_card.get("display_name", blueprint_card.get("result", "Blueprint"))),
					"result": str(blueprint_card.get("result", "Blueprint")),
					"recipe_id": str(blueprint_card.get("recipe_id", "")),
					"formula": str(blueprint_card.get("formula", "")),
					"formula_parts": Array(blueprint_card.get("formula_parts", [])).duplicate(true),
					"subject_key": str(blueprint_card.get("subject_key", "")),
					"card": blueprint_card,
				}
				blueprint_cards.remove_at(blueprint_index)
		"equipment":
			var equipment_index := _find_equipment_card_index(card_id)
			if equipment_index != -1:
				var equipment_card := Dictionary(equipment_cards[equipment_index]).duplicate(true)
				equipment_card = _empty_engine_card_tapes(equipment_card)
				stored_entry = {
					"entry_id": entry_id,
					"kind": "equipment",
					"type": str(equipment_card.get("type", "")),
					"display_name": str(equipment_card.get("display_name", _get_equipment_display_name(str(equipment_card.get("type", ""))))),
					"card": equipment_card,
				}
				equipment_cards.remove_at(equipment_index)
		"mechanism", "crafted", "structure":
			var source_index := _find_crafted_card_index(card_id)
			if source_index == -1 or source_index == container_index:
				return {"ok": false, "message": "Card not found"}
			var crafted_card := Dictionary(crafted_cards[source_index]).duplicate(true)
			var stored_kind := "mechanism" if source_kind == "mechanism" or _is_mechanism_card_type(str(crafted_card.get("type", ""))) else "structure"
			stored_entry = {
				"entry_id": entry_id,
				"kind": stored_kind,
				"type": str(crafted_card.get("type", "")),
				"display_name": str(crafted_card.get("display_name", crafted_card.get("result", "Item"))),
				"result": str(crafted_card.get("result", "")),
				"recipe_id": str(crafted_card.get("recipe_id", "")),
				"formula": str(crafted_card.get("formula", "")),
				"captive_enemy": _normalize_saved_captive_enemy(Dictionary(crafted_card.get("captive_enemy", {}))),
				"card": crafted_card,
			}
			crafted_cards.remove_at(source_index)
			if source_index < container_index:
				container_index -= 1
				container = Dictionary(crafted_cards[container_index])
		"enemy":
			return {"ok": false, "message": "Hostile creatures cannot be archived"}
		_:
			return {"ok": false, "message": "Card type cannot be stored"}
	if stored_entry.is_empty():
		return {"ok": false, "message": "Card not found"}
	stored_cards.append(stored_entry)
	container["stored_cards"] = stored_cards
	crafted_cards[container_index] = container
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"kind": str(stored_entry.get("kind", "")),
		"type": str(stored_entry.get("type", "")),
		"message": "%s stored" % str(container.get("display_name", container.get("result", "Storage"))),
	}

func withdraw_crafted_storage_item(container_id: String, entry_id: String) -> Dictionary:
	var container_index := _find_crafted_card_index(container_id)
	if container_index == -1:
		return {}
	var container := Dictionary(crafted_cards[container_index])
	if not _is_storage_crafted_type(str(container.get("type", ""))):
		return {}
	var stored_cards := Array(container.get("stored_cards", [])).duplicate(true)
	for stored_index in range(stored_cards.size()):
		var stored_entry := Dictionary(stored_cards[stored_index])
		if str(stored_entry.get("entry_id", "")) != entry_id:
			continue
		stored_cards.remove_at(stored_index)
		container["stored_cards"] = stored_cards
		crafted_cards[container_index] = container
		var entry_kind := str(stored_entry.get("kind", ""))
		var created_card: Dictionary = {}
		if entry_kind == "material":
			if typeof(stored_entry.get("card", {})) == TYPE_DICTIONARY and not Dictionary(stored_entry.get("card", {})).is_empty():
				created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
				material_cards.append(created_card)
			else:
				created_card = _add_material_card({
					"type": str(stored_entry.get("type", "")),
					"display_name": str(stored_entry.get("display_name", "")),
					"quantity": maxi(int(stored_entry.get("quantity", 1)), 1),
				})
			if not created_card.is_empty():
				created_card["kind"] = "material"
		elif entry_kind == "location":
			created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
			if created_card.is_empty():
				return {}
			location_cards.append(created_card)
			created_card["kind"] = "location"
		elif entry_kind == "dog":
			created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
			if created_card.is_empty():
				return {}
			dog_cards.append(created_card)
			created_card["kind"] = "dog"
		elif entry_kind == "mechanism":
			if typeof(stored_entry.get("card", {})) == TYPE_DICTIONARY and not Dictionary(stored_entry.get("card", {})).is_empty():
				created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
			else:
				created_card = {
					"id": "mechanism_%d_%d" % [int(Time.get_unix_time_from_system()), crafted_cards.size()],
					"type": str(stored_entry.get("type", "")),
					"display_name": str(stored_entry.get("display_name", stored_entry.get("result", "Mechanism"))),
					"result": str(stored_entry.get("result", "TANK")),
					"recipe_id": str(stored_entry.get("recipe_id", "")),
					"formula": str(stored_entry.get("formula", "")),
					"stored_cards": [],
					"captive_enemy": _normalize_saved_captive_enemy(Dictionary(stored_entry.get("captive_enemy", {}))),
					"tank_batch": {},
					"tank_slots": MachineRulesData.default_slots(str(stored_entry.get("type", "tank"))),
				}
			crafted_cards.append(created_card)
			created_card["kind"] = "mechanism"
		elif entry_kind in ["crafted", "structure"]:
			if typeof(stored_entry.get("card", {})) == TYPE_DICTIONARY and not Dictionary(stored_entry.get("card", {})).is_empty():
				created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
			else:
				created_card = {
					"id": "structure_%d_%d" % [int(Time.get_unix_time_from_system()), crafted_cards.size()],
					"type": str(stored_entry.get("type", "")),
					"display_name": str(stored_entry.get("display_name", stored_entry.get("result", "Item"))),
					"result": str(stored_entry.get("result", "Crafted Item")),
					"recipe_id": str(stored_entry.get("recipe_id", "")),
					"formula": str(stored_entry.get("formula", "")),
					"stored_cards": [],
					"captive_enemy": _normalize_saved_captive_enemy(Dictionary(stored_entry.get("captive_enemy", {}))),
				}
			crafted_cards.append(created_card)
			created_card["kind"] = "structure"
		elif entry_kind == "blueprint":
			if typeof(stored_entry.get("card", {})) == TYPE_DICTIONARY and not Dictionary(stored_entry.get("card", {})).is_empty():
				created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
			else:
				created_card = {
					"id": "blueprint_%d_%d" % [int(Time.get_unix_time_from_system()), blueprint_cards.size()],
					"recipe_id": str(stored_entry.get("recipe_id", "")),
					"result": str(stored_entry.get("result", "Blueprint")),
					"formula": str(stored_entry.get("formula", "")),
					"formula_parts": Array(stored_entry.get("formula_parts", [])).duplicate(true),
					"subject_key": str(stored_entry.get("subject_key", "")),
				}
			blueprint_cards.append(created_card)
			created_card["kind"] = "blueprint"
		elif entry_kind == "equipment":
			if typeof(stored_entry.get("card", {})) == TYPE_DICTIONARY and not Dictionary(stored_entry.get("card", {})).is_empty():
				created_card = Dictionary(stored_entry.get("card", {})).duplicate(true)
				equipment_cards.append(created_card)
			else:
				created_card = _add_equipment_card({
					"type": str(stored_entry.get("type", "")),
					"display_name": str(stored_entry.get("display_name", "")),
				})
			if not created_card.is_empty():
				created_card["kind"] = "equipment"
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return created_card.duplicate(true)
	return {}

func withdraw_latest_crafted_storage_item(container_id: String) -> Dictionary:
	var stored_cards := get_crafted_storage_contents(container_id)
	if stored_cards.is_empty():
		return {}
	var latest_entry: Dictionary = Dictionary(stored_cards[stored_cards.size() - 1]).duplicate(true)
	return withdraw_crafted_storage_item(container_id, str(latest_entry.get("entry_id", "")))

func forget_state_table_card(kind: String, card_id: String) -> bool:
	if card_id.is_empty():
		return false
	var removed := false
	match kind:
		"location":
			removed = _remove_table_card_by_id(location_cards, card_id)
			# The place is still out there: losing its card means finding it again.
			var site_index := _find_site_index(card_id)
			if removed and site_index >= 0:
				valley_sites[site_index]["discovered"] = false
		"enemy":
			removed = _remove_table_card_by_id(enemy_cards, card_id)
		"dog":
			removed = _remove_table_card_by_id(dog_cards, card_id)
		"material":
			var thrown := _find_material_card_index(card_id)
			if thrown != -1 and str(Dictionary(material_cards[thrown]).get("type", "")) == "waste":
				# Dumped outside: it smells once, tonight.
				_add_day_leaks({"waste": float(int(Dictionary(material_cards[thrown]).get("quantity", 1))) * WASTE_TRASH_SMELL_PER_UNIT})
			removed = _remove_table_card_by_id(material_cards, card_id)
		"blueprint":
			removed = _remove_table_card_by_id(blueprint_cards, card_id)
		"mechanism":
			removed = _remove_table_card_by_id(crafted_cards, card_id)
		"crafted", "structure":
			removed = _remove_table_card_by_id(crafted_cards, card_id)
		"equipment":
			removed = _remove_table_card_by_id(equipment_cards, card_id)
	if not removed:
		return false
	# Tapes inside a thrown-away engine go back to the shelf.
	_reconcile_engine_tape_locations()
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return true

func _remove_table_card_by_id(cards: Array, card_id: String) -> bool:
	for card_index in range(cards.size()):
		if str(cards[card_index].get("id", "")) != card_id:
			continue
		cards.remove_at(card_index)
		return true
	return false

func _find_crafted_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(crafted_cards.size()):
		if str(crafted_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _find_blueprint_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(blueprint_cards.size()):
		if str(blueprint_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _find_enemy_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(enemy_cards.size()):
		if str(enemy_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _find_dog_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(dog_cards.size()):
		if str(dog_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _find_material_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(material_cards.size()):
		if str(material_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _is_storage_crafted_type(crafted_type: String) -> bool:
	return crafted_type in STORAGE_CRAFTED_TYPES

func _is_cage_crafted_type(crafted_type: String) -> bool:
	return crafted_type.contains("cage")

func is_enemy_cage_crafted_card(card_id: String) -> bool:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return false
	return _is_cage_crafted_type(str(crafted_cards[crafted_index].get("type", "")))

func is_enemy_cage_occupied(card_id: String) -> bool:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return false
	return not Dictionary(crafted_cards[crafted_index].get("captive_enemy", {})).is_empty()

func get_caged_enemy(card_id: String) -> Dictionary:
	var crafted_index := _find_crafted_card_index(card_id)
	if crafted_index == -1:
		return {}
	return Dictionary(crafted_cards[crafted_index].get("captive_enemy", {})).duplicate(true)

func capture_enemy_in_cage(cage_id: String, enemy_id: String) -> Dictionary:
	var cage_index := _find_crafted_card_index(cage_id)
	if cage_index == -1:
		return {"ok": false, "message": "Cage not found"}
	var cage_card := Dictionary(crafted_cards[cage_index]).duplicate(true)
	if not _is_cage_crafted_type(str(cage_card.get("type", ""))):
		return {"ok": false, "message": "Card is not a cage"}
	if not Dictionary(cage_card.get("captive_enemy", {})).is_empty():
		return {"ok": false, "message": "Cage already occupied"}
	var enemy_index := -1
	for card_index in range(enemy_cards.size()):
		if str(enemy_cards[card_index].get("id", "")) == enemy_id:
			enemy_index = card_index
			break
	if enemy_index == -1:
		return {"ok": false, "message": "Enemy not found"}
	var enemy_card: Dictionary = Dictionary(enemy_cards[enemy_index]).duplicate(true)
	enemy_cards.remove_at(enemy_index)
	cage_card["captive_enemy"] = enemy_card
	crafted_cards[cage_index] = cage_card
	bump_campaign_stat("captures")
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"enemy": enemy_card.duplicate(true),
		"message": "%s captured" % str(enemy_card.get("display_name", "Enemy")),
	}

func release_enemy_from_cage(cage_id: String) -> Dictionary:
	var cage_index := _find_crafted_card_index(cage_id)
	if cage_index == -1:
		return {"ok": false, "message": "Cage not found"}
	var cage_card := Dictionary(crafted_cards[cage_index]).duplicate(true)
	var captive_enemy: Dictionary = Dictionary(cage_card.get("captive_enemy", {})).duplicate(true)
	if captive_enemy.is_empty():
		return {"ok": false, "message": "Cage is empty"}
	cage_card["captive_enemy"] = {}
	crafted_cards[cage_index] = cage_card
	enemy_cards.append(captive_enemy)
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"enemy": captive_enemy.duplicate(true),
		"message": "%s released" % str(captive_enemy.get("display_name", "Enemy")),
	}

func is_wolf_taming_cage(card_id: String) -> bool:
	if not is_enemy_cage_occupied(card_id):
		return false
	var captive_enemy := get_caged_enemy(card_id)
	return str(captive_enemy.get("type", "")).strip_edges() == "wolf_pack"

func resolve_enemy_cage_capture(cage_id: String, enemy_id: String) -> Dictionary:
	var cage_index := _find_crafted_card_index(cage_id)
	if cage_index == -1:
		return {"ok": false, "message": "Cage not found"}
	var cage_card := Dictionary(crafted_cards[cage_index]).duplicate(true)
	if not _is_cage_crafted_type(str(cage_card.get("type", ""))):
		return {"ok": false, "message": "Card is not a cage"}
	if not Dictionary(cage_card.get("captive_enemy", {})).is_empty():
		return {"ok": false, "message": "Cage already occupied"}
	var enemy_index := _find_enemy_card_index(enemy_id)
	if enemy_index == -1:
		return {"ok": false, "message": "Enemy not found"}
	var enemy_card: Dictionary = Dictionary(enemy_cards[enemy_index]).duplicate(true)
	var operator_energy := maxi(int(operator_state.get("energy", 0)), 0)
	var enemy_hp := maxi(int(enemy_card.get("hp", 1)), 1)
	var enemy_attack := maxi(int(enemy_card.get("attack", 1)), 1)
	var capture := BalanceData.table("combat.capture")
	var success_chance := clampf(float(capture.base) + float(operator_energy) * float(capture.per_energy) - float(enemy_hp) * float(capture.per_enemy_hp) - float(enemy_attack) * float(capture.per_enemy_attack), float(capture.min), float(capture.max))
	if get_operator_specialization() == "military":
		success_chance = clampf(success_chance + float(capture.military_bonus), float(capture.min), float(capture.military_max))
	if rng.randf() <= success_chance:
		var capture_result := capture_enemy_in_cage(cage_id, enemy_id)
		capture_result["success"] = true
		capture_result["chance"] = success_chance
		capture_result["enemy"] = enemy_card.duplicate(true)
		capture_result["enemy_hp"] = enemy_hp
		capture_result["enemy_attack"] = enemy_attack
		capture_result["operator_energy"] = operator_energy
		return capture_result
	forget_state_table_card("structure", cage_id)
	return {
		"ok": true,
		"success": false,
		"chance": success_chance,
		"enemy": enemy_card.duplicate(true),
		"enemy_hp": enemy_hp,
		"enemy_attack": enemy_attack,
		"operator_energy": operator_energy,
		"cage_destroyed": true,
		"message": "%s broke the cage" % str(enemy_card.get("display_name", "Enemy")),
	}

func resolve_wolf_taming(cage_id: String, material_id: String) -> Dictionary:
	var cage_index := _find_crafted_card_index(cage_id)
	if cage_index == -1:
		return {"ok": false, "message": "Cage not found"}
	var cage_card := Dictionary(crafted_cards[cage_index]).duplicate(true)
	if not _is_cage_crafted_type(str(cage_card.get("type", ""))):
		return {"ok": false, "message": "Card is not a cage"}
	var captive_enemy: Dictionary = Dictionary(cage_card.get("captive_enemy", {})).duplicate(true)
	if str(captive_enemy.get("type", "")).strip_edges() != "wolf_pack":
		return {"ok": false, "message": "Only captured wolves can be tamed"}
	var material_index := _find_material_card_index(material_id)
	if material_index == -1:
		return {"ok": false, "message": "Bone card not found"}
	var material_card := Dictionary(material_cards[material_index]).duplicate(true)
	if str(material_card.get("type", "")).strip_edges() != "bone":
		return {"ok": false, "message": "Use bone to start taming"}
	var operator_energy := maxi(int(operator_state.get("energy", 0)), 0)
	var enemy_hp := maxi(int(captive_enemy.get("hp", 1)), 1)
	var enemy_attack := maxi(int(captive_enemy.get("attack", 1)), 1)
	var tame := BalanceData.table("combat.tame")
	var success_chance := clampf(float(tame.base) + float(operator_energy) * float(tame.per_energy) - float(enemy_hp) * float(tame.per_enemy_hp) - float(enemy_attack) * float(tame.per_enemy_attack), float(tame.min), float(tame.max))
	if get_operator_specialization() == "ranger":
		success_chance = clampf(success_chance + float(tame.ranger_bonus), float(tame.min), float(tame.ranger_max))
	var quantity := maxi(int(material_card.get("quantity", 0)), 0) - 1
	var removed_material := false
	if quantity <= 0:
		material_cards.remove_at(material_index)
		removed_material = true
	else:
		material_cards[material_index]["quantity"] = quantity
	if rng.randf() <= success_chance:
		cage_card["captive_enemy"] = {}
		crafted_cards[cage_index] = cage_card
		var dog_entry := {
			"display_name": "DOG",
			"source_enemy_type": "wolf_pack",
		}
		if get_operator_specialization() == "ranger":
			dog_entry["max_energy"] = 10
			dog_entry["energy"] = 10
			dog_entry["max_hp"] = DOG_MAX_HP + 1
			dog_entry["hp"] = DOG_MAX_HP + 1
			dog_entry["base_attack"] = DOG_BASE_ATTACK + 1
		var dog_card := _add_dog_card(dog_entry)
		bump_campaign_stat("tamed")
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return {
			"ok": true,
			"success": true,
			"chance": success_chance,
			"dog_card": dog_card,
			"removed_material": removed_material,
			"remaining_quantity": maxi(quantity, 0),
			"message": "Wolf tamed",
		}
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"success": false,
		"chance": success_chance,
		"removed_material": removed_material,
		"remaining_quantity": maxi(quantity, 0),
		"message": "Taming failed",
	}

func use_crafted_card_on_operator(card_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No crafted card selected"}
	if not is_run_active():
		return {"ok": false, "message": "Operator can no longer use supplies"}
	for card_index in range(crafted_cards.size()):
		var crafted_card: Dictionary = crafted_cards[card_index]
		if str(crafted_card.get("id", "")) != card_id:
			continue
		var use_result := _apply_operator_supply_effect(str(crafted_card.get("result", "")))
		if not bool(use_result.get("ok", false)):
			return use_result
		crafted_cards.remove_at(card_index)
		save_programmed_cartridges()
		EventBus.operator_state_changed.emit(get_operator_state())
		EventBus.outside_world_changed.emit()
		return use_result
	return {"ok": false, "message": "Crafted card not found"}

func use_material_card_on_operator(card_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No resource card selected"}
	if not is_run_active():
		return {"ok": false, "message": "Operator can no longer use supplies"}
	for card_index in range(material_cards.size()):
		var material_card: Dictionary = material_cards[card_index]
		if str(material_card.get("id", "")) != card_id:
			continue
		var use_result := _apply_operator_supply_effect(str(material_card.get("type", "")))
		if not bool(use_result.get("ok", false)):
			return use_result
		var quantity := maxi(int(material_card.get("quantity", 0)), 0) - 1
		var removed := false
		if quantity <= 0:
			material_cards.remove_at(card_index)
			removed = true
		else:
			material_cards[card_index]["quantity"] = quantity
		save_programmed_cartridges()
		EventBus.operator_state_changed.emit(get_operator_state())
		EventBus.outside_world_changed.emit()
		use_result["removed"] = removed
		use_result["remaining_quantity"] = maxi(quantity, 0)
		return use_result
	return {"ok": false, "message": "Resource card not found"}

func use_crafted_card_on_dog(card_id: String, dog_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No crafted card selected"}
	var dog_index := _find_dog_card_index(dog_id)
	if dog_index == -1:
		return {"ok": false, "message": "Dog not found"}
	for card_index in range(crafted_cards.size()):
		var crafted_card: Dictionary = crafted_cards[card_index]
		if str(crafted_card.get("id", "")) != card_id:
			continue
		var dog_card := Dictionary(dog_cards[dog_index]).duplicate(true)
		var use_result := _apply_dog_supply_effect(dog_card, str(crafted_card.get("result", "")))
		if not bool(use_result.get("ok", false)):
			return use_result
		dog_cards[dog_index] = Dictionary(use_result.get("dog_card", dog_card)).duplicate(true)
		crafted_cards.remove_at(card_index)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return use_result
	return {"ok": false, "message": "Crafted card not found"}

func use_material_card_on_dog(card_id: String, dog_id: String) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No resource card selected"}
	var dog_index := _find_dog_card_index(dog_id)
	if dog_index == -1:
		return {"ok": false, "message": "Dog not found"}
	for card_index in range(material_cards.size()):
		var material_card: Dictionary = material_cards[card_index]
		if str(material_card.get("id", "")) != card_id:
			continue
		var dog_card := Dictionary(dog_cards[dog_index]).duplicate(true)
		var use_result := _apply_dog_supply_effect(dog_card, str(material_card.get("type", "")))
		if not bool(use_result.get("ok", false)):
			return use_result
		dog_cards[dog_index] = Dictionary(use_result.get("dog_card", dog_card)).duplicate(true)
		var quantity := maxi(int(material_card.get("quantity", 0)), 0) - 1
		var removed := false
		if quantity <= 0:
			material_cards.remove_at(card_index)
			removed = true
		else:
			material_cards[card_index]["quantity"] = quantity
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		use_result["removed"] = removed
		use_result["remaining_quantity"] = maxi(quantity, 0)
		return use_result
	return {"ok": false, "message": "Resource card not found"}

func use_material_card_on_bot(card_id: String, bot_index: int) -> Dictionary:
	if card_id.is_empty():
		return {"ok": false, "message": "No resource card selected"}
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Drone not found"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "Drone is not in workshop"}
	for card_index in range(material_cards.size()):
		var material_card: Dictionary = material_cards[card_index]
		if str(material_card.get("id", "")) != card_id:
			continue
		var material_type := str(material_card.get("type", ""))
		if material_type != "power_unit":
			return {"ok": false, "message": "%s cannot be used on the drone" % _default_material_display_name(material_type)}
		var max_power_charge := int(bot_loadouts[bot_index].get("max_power_charge", BOT_POWER_CAPACITY))
		var current_power := int(bot_loadouts[bot_index].get("power_charge", 0))
		var missing_power := maxi(max_power_charge - current_power, 0)
		if missing_power <= 0:
			return {"ok": false, "message": "%s is already full" % _bot_display_name(bot_index)}
		var available_units := maxi(int(material_card.get("quantity", 0)), 0)
		if available_units <= 0:
			return {"ok": false, "message": "No power units"}
		var consumed := mini(available_units, missing_power)
		bot_loadouts[bot_index]["power_charge"] = current_power + consumed
		_sync_power_card_count(bot_loadouts[bot_index])
		_refresh_bot_predictions()
		var remaining_quantity := available_units - consumed
		var removed := false
		if remaining_quantity <= 0:
			material_cards.remove_at(card_index)
			removed = true
		else:
			material_cards[card_index]["quantity"] = remaining_quantity
		save_programmed_cartridges()
		EventBus.bot_loadouts_changed.emit(bot_loadouts)
		EventBus.outside_world_changed.emit()
		return {
			"ok": true,
			"charged": consumed,
			"removed": removed,
			"remaining_quantity": maxi(remaining_quantity, 0),
			"power_charge": int(bot_loadouts[bot_index].get("power_charge", 0)),
			"message": "%s charged" % _bot_display_name(bot_index),
		}
	return {"ok": false, "message": "Resource card not found"}

func create_blueprint_card(recipe: Dictionary) -> Dictionary:
	if recipe.is_empty():
		return {}
	var recipe_id := str(recipe.get("id", ""))
	var formula_parts: Array = _sanitize_recipe_parts(Array(recipe.get("formula_parts", [])).duplicate(true))
	if formula_parts.is_empty() and not recipe_id.is_empty():
		var live_recipe := _get_loaded_recipe_by_id(recipe_id)
		if not live_recipe.is_empty():
			formula_parts = _sanitize_recipe_parts(Array(live_recipe.get("formula_parts", [])).duplicate(true))
	if formula_parts.is_empty():
		formula_parts = _sanitize_recipe_parts(_formula_parts_from_formula_string(str(recipe.get("formula", ""))))
	var blueprint_card := {
		"id": "blueprint_%d_%d" % [int(Time.get_unix_time_from_system()), blueprint_cards.size()],
		"recipe_id": str(recipe.get("id", "")),
		"result": str(recipe.get("result", "Blueprint")),
		"formula": "%s = %s" % [str(recipe.get("result", "Blueprint")).to_upper(), _join_formula_parts(formula_parts)],
		"formula_parts": formula_parts,
		"subject_key": str(recipe.get("subject_key", "")),
	}
	blueprint_cards.append(blueprint_card)
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return blueprint_card.duplicate(true)

## Seconds a blueprint takes at the table with the operator on it. Food made
## at home is slow (#13): the operator is busy with it the whole time.
static var BLUEPRINT_CRAFT_SECONDS: float = BalanceData.num("crafting.blueprint_seconds")
static var RECIPE_CRAFT_SECONDS: Dictionary = BalanceData.table("crafting.recipe_seconds")

func get_blueprint_craft_seconds(blueprint_id: String) -> float:
	for card in blueprint_cards:
		if str(Dictionary(card).get("id", "")) == blueprint_id:
			return float(RECIPE_CRAFT_SECONDS.get(str(Dictionary(card).get("recipe_id", "")), BLUEPRINT_CRAFT_SECONDS))
	return BLUEPRINT_CRAFT_SECONDS

## Why this blueprint cannot start ("" = it can): some crafts need an
## instrument on the operator (a ROOM is dug with a SHOVEL).
func get_blueprint_craft_blocker(blueprint_id: String) -> String:
	for card in blueprint_cards:
		if str(Dictionary(card).get("id", "")) != blueprint_id:
			continue
		var result := str(Dictionary(card).get("result", "")).to_upper()
		var needs := str(BalanceData.table("crafting.requires_equipment").get(result, ""))
		if not needs.is_empty() and not operator_has_equipment(needs):
			return "%s needs a %s on the operator." % [result, needs.replace("_", " ").to_upper()]
	return ""

func operator_has_equipment(equipment_type: String) -> bool:
	for slot in Array(operator_state.get("equipment_slots", [])):
		if str(Dictionary(slot).get("item_type", "")) == equipment_type:
			return true
	return false

func resolve_blueprint_craft(blueprint_id: String, material_consumptions: Array) -> Dictionary:
	if blueprint_id.is_empty():
		return {}
	var blueprint_index := -1
	for card_index in range(blueprint_cards.size()):
		if str(blueprint_cards[card_index].get("id", "")) == blueprint_id:
			blueprint_index = card_index
			break
	if blueprint_index == -1:
		return {}
	var blueprint_card: Dictionary = blueprint_cards[blueprint_index]
	if str(blueprint_card.get("recipe_id", "")) in RETIRED_RECIPE_IDS:
		return {}
	var result_name := str(blueprint_card.get("result", "")).to_upper()
	if not get_blueprint_craft_blocker(blueprint_id).is_empty():
		return {}
	if result_name == "ROOM":
		add_shelter_leaks({"noise": BalanceData.num("rooms.dig_noise")})  # digging is loud
	var crafted_result_spec := _get_craft_result_spec(result_name)
	var result_kind := str(crafted_result_spec.get("kind", "structure"))
	if result_kind == "crafted":
		result_kind = "structure"
	for consumption_variant in material_consumptions:
		if typeof(consumption_variant) != TYPE_DICTIONARY:
			return {}
		var consumption: Dictionary = consumption_variant
		var material_id := str(consumption.get("card_id", ""))
		var quantity := maxi(int(consumption.get("quantity", 0)), 0)
		if material_id.is_empty() or quantity <= 0:
			return {}
		if not _consume_material_quantity(material_id, quantity):
			return {}
	bump_campaign_stat("crafts")
	bump_campaign_stat("crafted_%s" % _result_name_to_type(result_name))
	if result_kind == "equipment":
		bump_campaign_stat("equipment_crafted")
	if result_kind == "blank":
		blank_cartridge_slots.append(true)
		blueprint_cards.remove_at(blueprint_index)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return {
			"kind": "blank",
			"result": result_name,
			"type": str(crafted_result_spec.get("type", "blank_tape")),
			"display_name": str(crafted_result_spec.get("display_name", "Fresh Tape")),
			"blank_index": blank_cartridge_slots.size() - 1,
		}
	if result_kind == "material":
		var created_material := _add_material_card({
			"type": str(crafted_result_spec.get("type", _result_name_to_type(result_name))),
			"display_name": str(crafted_result_spec.get("display_name", result_name)),
			"quantity": maxi(int(crafted_result_spec.get("quantity", 1)), 1),
			"source_recipe_id": str(blueprint_card.get("recipe_id", "")),
		})
		if created_material.is_empty():
			return {}
		blueprint_cards.remove_at(blueprint_index)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		created_material["kind"] = "material"
		return created_material.duplicate(true)
	if result_kind == "equipment":
		var created_equipment := _add_equipment_card({
			"type": str(crafted_result_spec.get("type", _result_name_to_type(result_name))),
			"display_name": str(crafted_result_spec.get("display_name", result_name)),
		})
		if created_equipment.is_empty():
			return {}
		blueprint_cards.remove_at(blueprint_index)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		created_equipment["kind"] = "equipment"
		return created_equipment.duplicate(true)
	if result_kind == "drone":
		var created_drone := _add_bot_loadout_entry(str(crafted_result_spec.get("type", _result_name_to_type(result_name).replace("_drone", ""))))
		if created_drone.is_empty():
			return {}
		blueprint_cards.remove_at(blueprint_index)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return created_drone.duplicate(true)
	var created_kind := "structure"
	var created_id_prefix := "structure"
	if result_kind == "mechanism":
		created_kind = "mechanism"
		created_id_prefix = "mechanism"
	var crafted_card := {
		"id": "%s_%d_%d" % [created_id_prefix, int(Time.get_unix_time_from_system()), crafted_cards.size()],
		"type": str(crafted_result_spec.get("type", _result_name_to_type(result_name))),
		"display_name": str(crafted_result_spec.get("display_name", result_name.replace("_", " ").capitalize())),
		"result": str(blueprint_card.get("result", "Crafted Item")),
		"recipe_id": str(blueprint_card.get("recipe_id", "")),
		"formula": str(blueprint_card.get("formula", "")),
		"stored_cards": [],
		"captive_enemy": {},
	}
	blueprint_cards.remove_at(blueprint_index)
	crafted_cards.append(crafted_card)
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	crafted_card["kind"] = created_kind
	return crafted_card.duplicate(true)

# --- Study (journal research) -----------------------------------------------
# Research is long work: a subject takes a number of study steps, each step
# costs the operator 1 energy, and when the steps are done the next recipe of
# that subject is always learned. Out of energy, the study pauses; progress is
# kept on the journal entry. Risky subjects can cause an accident on a step.

static var STUDY_STEPS_BY_KIND: Dictionary = BalanceData.table("study.steps_by_kind")
static var STUDY_ACCIDENT_CHANCE: Dictionary = BalanceData.table("study.accident_chance")
const STUDY_RISKY_TYPES := {
	"material": ["bacteria", "growth_medium", "mushrooms", "power_unit", "fertiliser"],
	"equipment": ["rifle", "shock_baton"],
	"location": ["facility", "bunker", "dump", "nest"],
}
const STUDY_DANGEROUS_TYPES := {"location": ["tower", "surveillance_zone", "crater"]}
const STUDY_ACCIDENT_TEXT := {
	"material": "a reagent burned the operator's hands",
	"equipment": "the mechanism snapped shut on a finger",
	"location": "the operator breathed bad dust from the samples",
	"mechanism": "a pressure line burst",
	"drone": "a spring tore loose",
	"enemy": "the specimen bit the operator",
}

func _get_study_risk(subject_kind: String, subject_type: String) -> String:
	if subject_kind == "enemy":
		return "dangerous"
	if subject_type in Array(STUDY_DANGEROUS_TYPES.get(subject_kind, [])):
		return "dangerous"
	if subject_type in Array(STUDY_RISKY_TYPES.get(subject_kind, [])):
		return "risky"
	if subject_kind in ["mechanism", "drone"]:
		return "risky"
	return "safe"

func _is_operator_specialist_for(subject_kind: String, subject_type: String) -> bool:
	return _get_operator_research_bonus(subject_kind, subject_type) > 0.0

## Steps for the next recipe of this subject: longer for each recipe already
## learned from it, one fewer for an operator trained in it.
func _get_study_steps_needed(subject_kind: String, subject_type: String, known_count: int) -> int:
	var steps := int(STUDY_STEPS_BY_KIND.get(subject_kind, BalanceData.count("study.default_steps"))) + known_count
	if _is_operator_specialist_for(subject_kind, subject_type):
		steps -= 1
	return maxi(steps, BalanceData.count("study.min_steps"))

## Recipes of the subject not yet learned, in their journal order.
func _get_unlearned_subject_recipes(subject_def: Dictionary) -> Array:
	var known_recipe_ids := _get_discovered_journal_recipe_ids()
	var unlearned: Array = []
	for recipe_variant in Array(subject_def.get("recipes", [])):
		if typeof(recipe_variant) != TYPE_DICTIONARY:
			continue
		if known_recipe_ids.has(str(Dictionary(recipe_variant).get("id", ""))):
			continue
		unlearned.append(Dictionary(recipe_variant).duplicate(true))
	return unlearned

## What the journal and the JOURNAL card show about studying a subject.
func get_study_info(subject_key: String) -> Dictionary:
	var subject_def := _get_research_subject_definition_by_key(subject_key)
	if subject_def.is_empty():
		return {}
	var kind := str(subject_def.get("subject_kind", ""))
	var type := str(subject_def.get("subject_type", ""))
	var entry_index := _get_journal_entry_index(subject_key)
	var entry: Dictionary = journal_entries[entry_index] if entry_index != -1 else {}
	var unlearned := _get_unlearned_subject_recipes(subject_def)
	var known_count := Array(entry.get("recipes", [])).size()
	var done := entry_index != -1 and unlearned.is_empty()
	return {
		"title": str(subject_def.get("title", subject_key)),
		"risk": _get_study_risk(kind, type),
		"steps": int(entry.get("study_steps", 0)),
		"steps_needed": _get_study_steps_needed(kind, type, known_count),
		"unlearned": unlearned.size(),
		"done": done,
	}

## One step of study on this subject. Returns {"state": ...}:
##   "done"       nothing left to learn here (no energy spent)
##   "exhausted"  the operator has no energy left (nothing happens)
##   "step"       progress made (maybe with "accident")
##   "learned"    the steps are complete: "recipe" learned (or, for a subject
##                with no recipes, just "noted"); the sample is used up
func study_journal_subject_step(subject: Dictionary) -> Dictionary:
	var subject_key := _get_research_subject_key(subject)
	if subject_key.is_empty():
		return {}
	var subject_def := _get_research_subject_definition(subject)
	if subject_def.is_empty():
		return {}
	var kind := str(subject_def.get("subject_kind", ""))
	var type := str(subject_def.get("subject_type", ""))
	var entry_index := _get_journal_entry_index(subject_key)
	var unlearned := _get_unlearned_subject_recipes(subject_def)
	if entry_index != -1 and unlearned.is_empty():
		return {"state": "done", "subject_key": subject_key}
	if int(operator_state.get("energy", 0)) <= 0:
		return {"state": "exhausted", "subject_key": subject_key}
	var created_entry := false
	if entry_index == -1:
		journal_entries.append({
			"subject_key": subject_key,
			"subject_kind": kind,
			"subject_type": type,
			"title": str(subject_def.get("title", subject_key.replace("_", " ").to_upper())),
			"description": str(subject_def.get("description", "")),
			"recipe_ids": _get_related_recipe_ids(subject_key),
			"recipes": [],
			"unread": true,
			"attempts": 0,
			"study_steps": 0,
		})
		entry_index = journal_entries.size() - 1
		created_entry = true
	var entry: Dictionary = journal_entries[entry_index].duplicate(true)
	# The step: 1 energy, and on a risky subject maybe an accident.
	operator_state["energy"] = maxi(int(operator_state.get("energy", 0)) - 1, 0)
	var accident := {}
	var risk := _get_study_risk(kind, type)
	var accident_chance := float(STUDY_ACCIDENT_CHANCE.get(risk, 0.0))
	if get_operator_specialization() == "scientist":
		accident_chance = 0.0
	elif _is_operator_specialist_for(kind, type):
		accident_chance *= BalanceData.num("specializations.specialist_accident_factor")
	if accident_chance > 0.0 and rng.randf() < accident_chance:
		var hp_loss := BalanceData.count("study.dangerous_hp_loss") if risk == "dangerous" and rng.randf() < BalanceData.num("study.dangerous_heavy_chance") else 1
		var penalty := _apply_operator_research_penalty(0, hp_loss)
		accident = {"text": str(STUDY_ACCIDENT_TEXT.get(kind, "something went wrong")), "hp_loss": int(penalty.get("hp_loss", hp_loss)), "collapsed": bool(penalty.get("collapsed", false))}
	if int(operator_state.get("energy", 0)) <= 0 and str(operator_state.get("status", "")) != "dead":
		operator_state["status"] = "exhausted"
	var steps := int(entry.get("study_steps", 0)) + 1
	var steps_needed := _get_study_steps_needed(kind, type, Array(entry.get("recipes", [])).size())
	var result := {"state": "step", "subject_key": subject_key, "steps": steps, "steps_needed": steps_needed, "accident": accident, "created_entry": created_entry, "title": str(entry.get("title", ""))}
	if steps < steps_needed:
		entry["study_steps"] = steps
		entry["attempts"] = int(entry.get("attempts", 0)) + 1
		journal_entries[entry_index] = entry
		save_programmed_cartridges()
		EventBus.operator_state_changed.emit(get_operator_state())
		return result
	# Study complete: the sample is used up, the next recipe is learned.
	_consume_research_subject(subject)
	entry["study_steps"] = 0
	entry["attempts"] = int(entry.get("attempts", 0)) + 1
	entry["unread"] = true
	var learned := {}
	if not unlearned.is_empty():
		learned = Dictionary(unlearned[0]).duplicate(true)
		learned["unread"] = true
		var entry_recipes: Array = Array(entry.get("recipes", [])).duplicate(true)
		entry_recipes.append(learned)
		entry["recipes"] = entry_recipes
		bump_campaign_stat("recipes_learned")
	entry["recipe_ids"] = _get_related_recipe_ids(subject_key)
	journal_entries[entry_index] = entry
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.outside_world_changed.emit()
	result["state"] = "learned"
	result["recipe"] = learned
	result["entry"] = entry.duplicate(true)
	return result

func resolve_enemy_fight(enemy_id: String, use_operator: bool, bot_indices: Array, dog_ids: Array = []) -> Dictionary:
	if enemy_id.is_empty():
		return {}
	var enemy_index := -1
	for card_index in range(enemy_cards.size()):
		if str(enemy_cards[card_index].get("id", "")) == enemy_id:
			enemy_index = card_index
			break
	if enemy_index == -1:
		return {}
	var enemy_card: Dictionary = enemy_cards[enemy_index]
	var enemy_attack := maxi(int(enemy_card.get("attack", int(enemy_card.get("threat_level", 1)))), 1)
	var enemy_hp := maxi(int(enemy_card.get("hp", 1)), 1)
	var enemy_armor := maxi(int(enemy_card.get("armor", 0)), 0)
	var total_attack := 0
	var operator_attack := 0
	var operator_damage := 0
	var bot_damage_events: Array = []
	var bot_attack_events: Array = []
	var dog_damage_events: Array = []
	var dog_attack_events: Array = []
	var dog_drop_events: Array = []
	var combat_participants: Array = []
	var dog_participants: Array = []
	var dead_dog_indices: Array = []
	if use_operator and is_run_active():
		var operator_totals := get_operator_combat_totals()
		operator_attack = BalanceData.count("operator.base_attack") + int(operator_totals.get("attack", 0))
		total_attack += operator_attack
	for bot_index_variant in bot_indices:
		var bot_index := int(bot_index_variant)
		if bot_index < 0 or bot_index >= bot_loadouts.size():
			continue
		var bot_state: Dictionary = bot_loadouts[bot_index]
		if int(bot_state.get("power_charge", 0)) <= 0:
			continue
		var instruction_type := _get_bot_combat_instruction_type(bot_index)
		combat_participants.append(bot_index)
		if instruction_type == "atk":
			var bot_totals := get_bot_equipment_totals(bot_index)
			var bot_type := get_bot_drone_type(bot_index)
			var bot_def := get_drone_type_definition(bot_type)
			var bot_attack := int(bot_def.get("attack", BalanceData.count("drones.default_attack"))) + int(bot_totals.get("attack", 0))
			total_attack += bot_attack
			bot_attack_events.append({
				"bot_index": bot_index,
				"attack": bot_attack,
			})
	for dog_id_variant in dog_ids:
		var dog_id := str(dog_id_variant)
		var dog_index := _find_dog_card_index(dog_id)
		if dog_index == -1:
			continue
		var dog_card: Dictionary = Dictionary(dog_cards[dog_index]).duplicate(true)
		if int(dog_card.get("energy", 0)) <= 0:
			continue
		if int(dog_card.get("hp", 0)) <= 0:
			continue
		if str(dog_card.get("status", "active")) == "dead":
			continue
		var dog_totals := get_dog_combat_totals(dog_id)
		var dog_attack := maxi(int(dog_totals.get("attack", DOG_BASE_ATTACK)), 0)
		total_attack += dog_attack
		dog_participants.append(dog_index)
		dog_attack_events.append({
			"dog_id": dog_id,
			"attack": dog_attack,
		})
	if not use_operator and combat_participants.is_empty() and dog_participants.is_empty():
		return {}
	enemy_hp -= maxi(total_attack - enemy_armor, 0)
	if use_operator and is_run_active():
		operator_damage = maxi(enemy_attack - int(get_operator_combat_totals().get("armor", 0)), 0)
		_apply_operator_loss(operator_damage, "lost to %s" % str(enemy_card.get("type", "an enemy")).replace("_", " ").to_upper())
	for bot_index in combat_participants:
		var bot_state: Dictionary = bot_loadouts[bot_index]
		if int(bot_state.get("power_charge", 0)) <= 0:
			continue
		var mitigated_damage := maxi(enemy_attack - int(get_bot_equipment_totals(bot_index).get("armor", 0)), 0)
		bot_state["power_charge"] = maxi(int(bot_state.get("power_charge", 0)) - mitigated_damage, 0)
		_sync_power_card_count(bot_state)
		bot_loadouts[bot_index] = bot_state
		bot_damage_events.append({
			"bot_index": bot_index,
			"damage": mitigated_damage,
		})
	for dog_index in dog_participants:
		if dog_index < 0 or dog_index >= dog_cards.size():
			continue
		var dog_card: Dictionary = Dictionary(dog_cards[dog_index]).duplicate(true)
		var dog_id := str(dog_card.get("id", ""))
		var dog_totals := get_dog_combat_totals(dog_id)
		var mitigated_damage := maxi(enemy_attack - int(dog_totals.get("armor", 0)), 0)
		dog_card["energy"] = maxi(int(dog_card.get("energy", 0)) - 1, 0)
		dog_card["hp"] = maxi(int(dog_card.get("hp", 0)) - mitigated_damage, 0)
		dog_damage_events.append({
			"dog_id": dog_id,
			"damage": mitigated_damage,
		})
		if int(dog_card.get("hp", 0)) <= 0:
			dog_card["status"] = "dead"
			dog_cards[dog_index] = dog_card
			var source_enemy_type := str(dog_card.get("source_enemy_type", "wolf_pack"))
			var dog_drop_card := _build_enemy_drop_card(source_enemy_type)
			if not dog_drop_card.is_empty() and str(dog_drop_card.get("kind", "")) == "material":
				material_cards.append(dog_drop_card)
			dog_drop_events.append({
				"dog_id": dog_id,
				"drop_card": dog_drop_card.duplicate(true),
				"display_name": str(dog_card.get("display_name", "DOG")),
			})
			dead_dog_indices.append(dog_index)
		else:
			dog_cards[dog_index] = dog_card
	dead_dog_indices.sort()
	for dead_dog_index in range(dead_dog_indices.size() - 1, -1, -1):
		var participant_index := int(dead_dog_indices[dead_dog_index])
		if participant_index < 0 or participant_index >= dog_cards.size():
			continue
		dog_cards.remove_at(participant_index)
	var defeated := enemy_hp <= 0
	var drop_card := {}
	if defeated:
		enemy_cards.remove_at(enemy_index)
		bump_campaign_stat("enemies_defeated")
		bump_campaign_stat("defeated_%s" % str(enemy_card.get("type", "")))
		drop_card = _build_enemy_drop_card(str(enemy_card.get("type", "")))
		if not drop_card.is_empty() and str(drop_card.get("kind", "")) == "material":
			material_cards.append(drop_card)
	else:
		enemy_cards[enemy_index]["hp"] = enemy_hp
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"defeated": defeated,
		"enemy_name": str(enemy_card.get("display_name", _default_enemy_display_name(str(enemy_card.get("type", "hostile_creature"))))),
		"enemy_type": str(enemy_card.get("type", "hostile_creature")),
		"enemy_id": enemy_id,
		"total_attack": total_attack,
		"enemy_attack": enemy_attack,
		"enemy_armor": enemy_armor,
		"operator_attack": operator_attack,
		"operator_damage": operator_damage,
		"bot_attacks": bot_attack_events,
		"bot_damage": bot_damage_events,
		"dog_attacks": dog_attack_events,
		"dog_damage": dog_damage_events,
		"dog_drops": dog_drop_events,
		"remaining_hp": maxi(enemy_hp, 0),
		"drop_card": drop_card.duplicate(true),
	}

## Going out on foot (the operator on the ROUTE TABLE): each trip costs
## OPERATOR_TRIP_ENERGY and leaves tracks (a trace leak). It brings back a
## place, or a creature that followed; sometimes a small find as well.
static var OPERATOR_TRIP_ENERGY: int = BalanceData.count("trips.energy")
static var OPERATOR_TRIP_TRACE: float = BalanceData.num("trips.trace")
static var OPERATOR_TRIP_ENEMY_CHANCE: float = BalanceData.num("trips.enemy_chance")
static var OPERATOR_TRIP_PLACE_CHANCE: float = BalanceData.num("trips.place_chance")
## How far the operator walks: places beyond it need a drone.
static var OPERATOR_WALK_RADIUS: float = BalanceData.num("trips.walk_radius")
static var OPERATOR_TRIP_FINDS: Array = BalanceData.list("trips.finds")

func can_operator_scan_route() -> bool:
	return is_run_active() and int(operator_state.get("energy", 0)) >= OPERATOR_TRIP_ENERGY

## Foraging (#13): the operator stacked on a known place within walking
## distance gathers what grows there. It is a trip (energy, tracks) and the
## place's creatures may follow; drones forage the same stock with PCK.
const FORAGE_TYPES := ["biomass", "algae", "mushrooms", "fiber", "seeds"]
static var FORAGE_ENCOUNTER_BONUS: float = BalanceData.num("trips.forage_encounter_bonus")
const FOOD_PICKUP_TYPES := ["dry_rations", "energy_bar", "biomass", "mushrooms", "algae", "vegetables"]
static var FOOD_PICKUP_ENCOUNTER_BONUS: float = BalanceData.num("trips.food_pickup_encounter_bonus")

func get_forage_blocker(location_id: String, stack_types: Array = []) -> String:
	if not is_run_active():
		return "The run is over."
	if int(operator_state.get("energy", 0)) < OPERATOR_TRIP_ENERGY:
		return "Too tired to walk out: eat or rest first."
	var site := get_valley_site(location_id)
	if site.is_empty():
		return "That place is not on the valley map."
	var steps := get_shelter_position().distance_to(_site_position(site))
	if steps > OPERATOR_WALK_RADIUS + 0.01:
		return "Too far to walk (%d steps, the operator walks %d). Send a drone with PCK." % [roundi(steps), roundi(OPERATOR_WALK_RADIUS)]
	var garden_work := _get_garden_work(site, stack_types)
	if not garden_work.is_empty():
		return str(garden_work.get("blocker", ""))
	var grows := false
	for entry in Array(LOCATION_SCAVENGE_TABLES.get(str(site.get("type", "")), [])):
		if str(Dictionary(entry).get("type", "")) in FORAGE_TYPES:
			grows = true
	if not grows:
		return "Nothing grows at the %s to forage." % str(site.get("type", "place")).to_upper()
	return ""

func resolve_operator_forage(location_id: String, stack_card_ids: Array = []) -> Dictionary:
	var stack_types: Array = []
	for card_id in stack_card_ids:
		var card := _get_material_card_by_id(str(card_id))
		if not card.is_empty():
			stack_types.append(str(card.get("type", "")))
	var blocker := get_forage_blocker(location_id, stack_types)
	if not blocker.is_empty():
		return {"ok": false, "message": blocker}
	var site := get_valley_site(location_id)
	var garden_work := _get_garden_work(site, stack_types)
	if not garden_work.is_empty():
		return _resolve_garden_work(location_id, str(garden_work.get("action", "")), stack_card_ids)
	var site_type := str(site.get("type", ""))
	operator_state["energy"] = int(operator_state.get("energy", 0)) - OPERATOR_TRIP_ENERGY
	if int(operator_state.get("energy", 0)) <= 0:
		operator_state["status"] = "exhausted"
	add_shelter_leaks(adjust_shelter_leak_updates_for_operator({"trace": OPERATOR_TRIP_TRACE}))
	bump_campaign_stat("operator_trips")
	bump_campaign_stat("forage_trips")
	var stock: Dictionary = Dictionary(site.get("stock", {}))
	var chance := BalanceData.num("trips.forage_base_chance") + BalanceData.num("trips.forage_richness_chance") * ValleyRulesData.richness(stock)
	var drop := _roll_location_scavenge_drop(site_type, 1, location_id, FORAGE_TYPES, [], chance)
	var found := {}
	var message := "Nothing to gather at the %s today" % site_type.to_upper()
	if not drop.is_empty():
		found = _add_material_card({"type": str(drop.get("type", "")), "quantity": maxi(int(drop.get("quantity", 1)), 1), "source_location_type": site_type})
		message = "Foraged at the %s: %dx %s" % [site_type.to_upper(), int(found.get("quantity", 1)), str(drop.get("type", "")).replace("_", " ").to_upper()]
	elif not ValleyRulesData.has_living_left(stock):
		message = "The %s is picked clean; it grows back night by night" % site_type.to_upper()
	var follower := _roll_location_encounter_card(site_type, location_id, FORAGE_ENCOUNTER_BONUS)
	if not follower.is_empty():
		enemy_cards.append(follower)
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.outside_world_changed.emit()
	return {"ok": true, "message": message, "found": found, "enemy": follower}

## GARDEN (#13): the operator turns a known FIELD into a vegetable garden.
## Stacked on the FIELD with SEEDS (and a KNIFE or TOOL KIT to clear the
## ground), a visit sows it: the field's wild stock is gone, the place is a
## GARDEN. The crop grows by nights; ripe, a visit (or a drone's PCK) harvests
## VEGETABLES and keeps back SEEDS; then it lies bare until sown again. Left
## ripe or bare too long it grows over and is a FIELD again, its wild stock
## starting from nothing. Creatures living at the field stay.
static var GARDEN_CROP_NIGHTS: int = BalanceData.count("garden.crop_nights")
static var GARDEN_YIELD: int = BalanceData.count("garden.yield")
static var GARDEN_FERTILISED_YIELD: int = BalanceData.count("garden.fertilised_yield")
static var GARDEN_SEEDS_BACK: int = BalanceData.count("garden.seeds_back")
static var GARDEN_WILD_NIGHTS: int = BalanceData.count("garden.wild_nights")
const GARDEN_TOOLS := ["knife", "tool_kit"]

func _get_material_card_by_id(card_id: String) -> Dictionary:
	var index := _find_material_card_index(card_id)
	return {} if index < 0 else Dictionary(material_cards[index]).duplicate(true)

func operator_has_garden_tool() -> bool:
	for slot in Array(operator_state.get("equipment_slots", [])):
		if str(Dictionary(slot).get("item_type", "")) in GARDEN_TOOLS:
			return true
	return false

## What a visit to this place does as garden work: {} when it is not garden
## work (plain foraging), else {"action": "sow"/"harvest"/"", "blocker": text}.
func _get_garden_work(site: Dictionary, stack_types: Array) -> Dictionary:
	var site_type := str(site.get("type", ""))
	var has_seeds := "seeds" in stack_types
	if site_type == "field" and has_seeds:
		if not operator_has_garden_tool():
			return {"action": "", "blocker": "Clearing a field needs a KNIFE or TOOL KIT on the operator."}
		return {"action": "sow", "blocker": ""}
	if site_type != "garden":
		return {}
	var garden: Dictionary = Dictionary(site.get("garden", {}))
	match str(garden.get("state", "")):
		"ripe":
			return {"action": "harvest", "blocker": ""}
		"growing":
			return {"action": "", "blocker": "The crop is growing: night %d of %d. Come back when it is ripe." % [int(garden.get("nights", 0)), GARDEN_CROP_NIGHTS]}
		_:
			if has_seeds:
				return {"action": "sow", "blocker": ""}
			return {"action": "", "blocker": "The garden is bare. Bring SEEDS with the operator to sow it."}

func _resolve_garden_work(location_id: String, action: String, stack_card_ids: Array) -> Dictionary:
	var site_index := _find_site_index(location_id)
	if site_index < 0:
		return {"ok": false, "message": "That place is not on the valley map."}
	var site: Dictionary = Dictionary(valley_sites[site_index]).duplicate(true)
	operator_state["energy"] = int(operator_state.get("energy", 0)) - OPERATOR_TRIP_ENERGY
	if int(operator_state.get("energy", 0)) <= 0:
		operator_state["status"] = "exhausted"
	add_shelter_leaks(adjust_shelter_leak_updates_for_operator({"trace": OPERATOR_TRIP_TRACE}))
	bump_campaign_stat("operator_trips")
	var found: Array = []
	var message := ""
	var encounter_bonus := FORAGE_ENCOUNTER_BONUS
	if action == "sow":
		var fertilised := false
		for card_id in stack_card_ids:
			var card := _get_material_card_by_id(str(card_id))
			if str(card.get("type", "")) == "seeds" and not bool(site.get("_sowed", false)):
				_consume_material_quantity(str(card_id), 1)
				site["_sowed"] = true
			elif str(card.get("type", "")) == "fertiliser" and not fertilised:
				_consume_material_quantity(str(card_id), 1)
				fertilised = true
		site.erase("_sowed")
		var was_field := str(site.get("type", "")) == "field"
		site["type"] = "garden"
		site["stock"] = {}
		site["garden"] = {"crop": "vegetables", "state": "growing", "nights": 0, "idle_nights": 0, "fertilised": fertilised}
		bump_campaign_stat("gardens_sown")
		message = "%s the %s: VEGETABLES ripen in %d nights%s" % ["Cleared and sowed" if was_field else "Sowed", "FIELD" if was_field else "GARDEN", GARDEN_CROP_NIGHTS, " (fertilised: a bigger crop)" if fertilised else ""]
	else:
		var garden: Dictionary = Dictionary(site.get("garden", {}))
		var amount := GARDEN_FERTILISED_YIELD if bool(garden.get("fertilised", false)) else GARDEN_YIELD
		var veg := _add_material_card({"type": "vegetables", "quantity": amount, "source_location_type": "garden"})
		var seeds := _add_material_card({"type": "seeds", "quantity": GARDEN_SEEDS_BACK, "source_location_type": "garden"})
		found = [veg, seeds]
		site["garden"] = {"crop": "", "state": "bare", "nights": 0, "idle_nights": 0, "fertilised": false}
		bump_campaign_stat("gardens_harvested")
		encounter_bonus = FOOD_PICKUP_ENCOUNTER_BONUS
		message = "Harvested the GARDEN: %dx VEGETABLES, %dx SEEDS kept back" % [amount, GARDEN_SEEDS_BACK]
	valley_sites[site_index] = site
	_retype_site_card(site)
	var follower := _roll_location_encounter_card(str(site.get("type", "")), location_id, encounter_bonus)
	if not follower.is_empty():
		enemy_cards.append(follower)
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.outside_world_changed.emit()
	return {"ok": true, "message": message, "found": {} if found.is_empty() else found[0], "found_all": found, "enemy": follower, "garden_action": action}

## A drone's PCK at a ripe garden harvests it (into the drone's haul).
func _harvest_garden_by_drone(location_id: String) -> Array:
	var site_index := _find_site_index(location_id)
	if site_index < 0:
		return []
	var site: Dictionary = Dictionary(valley_sites[site_index]).duplicate(true)
	var garden: Dictionary = Dictionary(site.get("garden", {}))
	if str(site.get("type", "")) != "garden" or str(garden.get("state", "")) != "ripe":
		return []
	var amount := GARDEN_FERTILISED_YIELD if bool(garden.get("fertilised", false)) else GARDEN_YIELD
	site["garden"] = {"crop": "", "state": "bare", "nights": 0, "idle_nights": 0, "fertilised": false}
	valley_sites[site_index] = site
	_retype_site_card(site)
	bump_campaign_stat("gardens_harvested")
	return [
		{"kind": "material", "type": "vegetables", "quantity": amount},
		{"kind": "material", "type": "seeds", "quantity": GARDEN_SEEDS_BACK},
	]

## Gardens at night: the crop grows; a ripe or bare garden left alone grows
## over and turns back into a FIELD.
func _resolve_gardens_night(lines: Array[String], new_cards: Array) -> void:
	for site_index in range(valley_sites.size()):
		var site: Dictionary = Dictionary(valley_sites[site_index]).duplicate(true)
		if str(site.get("type", "")) != "garden":
			continue
		var garden: Dictionary = Dictionary(site.get("garden", {}))
		var name := str(site.get("display_name", "")).to_upper()
		if str(garden.get("state", "")) == "growing":
			garden["nights"] = int(garden.get("nights", 0)) + 1
			if int(garden.get("nights", 0)) >= GARDEN_CROP_NIGHTS:
				garden["state"] = "ripe"
				garden["idle_nights"] = 0
				lines.append("The GARDEN %s is ripe: go and harvest it." % name)
				new_cards.append({"alert": "The garden %s is ripe. Harvest it with the operator or a drone's PCK before it grows over." % name, "near": "location:%s" % str(site.get("id", "")), "title": "Ripe"})
		else:
			garden["idle_nights"] = int(garden.get("idle_nights", 0)) + 1
			if int(garden.get("idle_nights", 0)) >= GARDEN_WILD_NIGHTS:
				site["type"] = "field"
				site.erase("garden")
				var stock := ValleyRulesData.stock_for(Array(LOCATION_SCAVENGE_TABLES.get("field", [])), "field")
				for key in stock.keys():
					stock[key]["left"] = 0
				site["stock"] = stock
				valley_sites[site_index] = site
				_retype_site_card(site)
				lines.append("The GARDEN %s grew over: it is a FIELD again." % name)
				continue
		site["garden"] = garden
		valley_sites[site_index] = site
		_retype_site_card(site)

## The place's known card follows its type (FIELD <-> GARDEN) and garden state.
func _retype_site_card(site: Dictionary) -> void:
	for card_index in range(location_cards.size()):
		var card: Dictionary = location_cards[card_index]
		if str(card.get("id", "")) != str(site.get("id", "")):
			continue
		card["type"] = str(site.get("type", card.get("type", "")))
		if card["type"] != "garden":
			card.erase("garden")
		location_cards[card_index] = card
		break
	_sync_site_card(site)

## A garden card shows its crop: the bar is the crop's growth, never DEPLETED.
func _apply_garden_card_fields(card: Dictionary, site: Dictionary) -> void:
	if str(site.get("type", "")) != "garden":
		return
	var garden: Dictionary = Dictionary(site.get("garden", {}))
	card["type"] = "garden"
	card["garden"] = garden.duplicate(true)
	var state := str(garden.get("state", ""))
	card["richness"] = 1.0 if state == "ripe" else (clampf(float(garden.get("nights", 0)) / float(GARDEN_CROP_NIGHTS), 0.0, 1.0) if state == "growing" else 0.0)
	card["depleted"] = false
	card["regrows"] = true
	card["living_left"] = state != "bare"

func resolve_operator_scan() -> Dictionary:
	if not can_operator_scan_route():
		return {}
	operator_state["energy"] = int(operator_state.get("energy", 0)) - OPERATOR_TRIP_ENERGY
	if int(operator_state.get("energy", 0)) <= 0:
		operator_state["status"] = "exhausted"
	add_shelter_leaks(adjust_shelter_leak_updates_for_operator({"trace": OPERATOR_TRIP_TRACE}))
	bump_campaign_stat("operator_trips")
	var found := {}
	var roll := rng.randf()
	for find_variant in OPERATOR_TRIP_FINDS:
		var find: Dictionary = find_variant
		var chance := float(find.get("chance", 0.0))
		if roll < chance:
			found = _add_material_card({"type": str(find.get("type", "")), "quantity": 1})
			found["kind"] = "material"
			break
		roll -= chance
	var result := {"kind": "nothing"}
	var shelter := get_shelter_position()
	var follower := {}
	if rng.randf() < OPERATOR_TRIP_ENEMY_CHANCE:
		var inhabited: Array = []
		for site_variant in _sites_within(shelter, OPERATOR_WALK_RADIUS, true) + _sites_within(shelter, OPERATOR_WALK_RADIUS, false):
			var site: Dictionary = site_variant
			if int(site.get("residents", 0)) > 0:
				inhabited.append(site)
		if not inhabited.is_empty():
			var home: Dictionary = inhabited[rng.randi() % inhabited.size()]
			follower = _take_site_resident(str(home.get("id", "")), "operator_trip:%s" % str(home.get("id", "")))
	if not follower.is_empty():
		enemy_cards.append(follower)
		result = {"kind": "enemy", "card": follower.duplicate(true)}
	else:
		var unknown := _sites_within(shelter, OPERATOR_WALK_RADIUS, false)
		if not unknown.is_empty() and rng.randf() < OPERATOR_TRIP_PLACE_CHANCE:
			var site: Dictionary = unknown[rng.randi() % unknown.size()]
			var location_card := _site_card(site, "operator_scan", 2)
			location_cards.append(location_card)
			_mark_site_discovered(str(site.get("id", "")))
			result = {"kind": "location", "card": location_card.duplicate(true)}
		elif unknown.is_empty():
			result = {"kind": "nothing", "message": "Nothing new within walking distance"}
	result["found"] = found.duplicate(true)
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	return result

func load_programmed_cartridges():
	invalidate_journal_cache()
	run_damaged = false
	dog_cards = []
	card_rooms = {}
	operator_room = ""
	programmed_cartridges.clear()
	_initialize_blank_slots()
	_initialize_power_unit_slots()
	selected_cartridge_id = ""
	_initialize_operator_state()
	_initialize_bot_loadouts()
	shelter_leaks = _default_shelter_leaks()
	campaign = _default_campaign()
	_initialize_outside_objects()
	location_cards = []
	valley_sites = []
	enemy_cards = []
	material_cards = []
	blueprint_cards = []
	crafted_cards = []
	equipment_cards = []
	journal_entries = []
	workshop_layout = {}
	run_meta = {}
	_apply_ark_archive_journal()
	var save_path := _get_active_save_path()
	if save_path.is_empty() or not SaveStoreData.exists(save_path):
		_refresh_bot_predictions()
		return
	var read_result := SaveStoreData.read(save_path)
	if not bool(read_result.get("ok", false)):
		run_damaged = true
		push_warning("Run %s is damaged (no good .bak): it will not be loaded or overwritten." % active_run_id)
		_refresh_bot_predictions()
		return
	if bool(read_result.get("from_backup", false)):
		push_warning("Run %s was damaged: loaded its .bak instead." % active_run_id)
	var load_problem := _save_load_problem(Dictionary(read_result.get("data", {})))
	if not load_problem.is_empty():
		run_damaged = true
		push_warning("Run %s not loaded (%s): it will not be overwritten." % [active_run_id, load_problem])
		_refresh_bot_predictions()
		return
	_rotate_run_backup = true
	var parsed: Variant = read_result.get("data", {})

	var cartridges_data: Array = parsed.get("cartridges", [])
	if typeof(cartridges_data) == TYPE_ARRAY:
		var fallback_slot_index := 0
		for entry in cartridges_data:
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var normalized: Dictionary = {
				"id": str(entry.get("id", "")),
				"label": str(entry.get("label", get_default_cartridge_label())),
				"rows": _duplicate_rows(entry.get("rows", [])),
				"slot_index": int(entry.get("slot_index", fallback_slot_index)),
				"location": str(entry.get("location", "shelf")),
				"use_count": int(entry.get("use_count", 0)),
				"wear": float(entry.get("wear", 0.0)),
				"saved_at": int(entry.get("saved_at", 0)),
			}
			if not normalized["id"].is_empty():
				programmed_cartridges.append(normalized)
				fallback_slot_index += 1

	var blank_data: Array = parsed.get("blank_cartridge_slots", [])
	if typeof(blank_data) == TYPE_ARRAY:
		blank_cartridge_slots.clear()
		for blank_entry in blank_data:
			if bool(blank_entry):
				blank_cartridge_slots.append(true)
	selected_cartridge_id = str(parsed.get("selected_cartridge_id", ""))

	var bot_data: Array = parsed.get("bot_loadouts", [])
	if typeof(bot_data) == TYPE_ARRAY:
		while bot_loadouts.size() < bot_data.size():
			var next_index := bot_loadouts.size()
			var next_entry: Variant = bot_data[next_index]
			var next_type := ""
			if typeof(next_entry) == TYPE_DICTIONARY:
				next_type = str(next_entry.get("drone_type", ""))
			bot_loadouts.append(_default_bot_state(next_index, next_type))
		for bot_index in range(mini(bot_data.size(), bot_loadouts.size())):
			var bot_entry: Variant = bot_data[bot_index]
			if typeof(bot_entry) != TYPE_DICTIONARY:
				continue
			_apply_saved_bot_entry(bot_index, bot_entry)

	var saved_operator_state: Variant = parsed.get("operator_state", {})
	if typeof(saved_operator_state) == TYPE_DICTIONARY:
		operator_state["max_energy"] = maxi(int(saved_operator_state.get("max_energy", OPERATOR_MAX_ENERGY)), OPERATOR_MAX_ENERGY)
		operator_state["energy"] = clampi(int(saved_operator_state.get("energy", OPERATOR_MAX_ENERGY)), 0, int(operator_state["max_energy"]))
		operator_state["max_hp"] = maxi(int(saved_operator_state.get("max_hp", OPERATOR_MAX_HP)), OPERATOR_MAX_HP)
		operator_state["hp"] = clampi(int(saved_operator_state.get("hp", OPERATOR_MAX_HP)), 0, int(operator_state["max_hp"]))
		operator_state["status"] = str(saved_operator_state.get("status", "active"))
		operator_state["sick"] = bool(saved_operator_state.get("sick", false))
		operator_state["tea"] = bool(saved_operator_state.get("tea", false))
		operator_state["profile_id"] = str(saved_operator_state.get("profile_id", ""))
		operator_state["display_name"] = str(saved_operator_state.get("display_name", ""))
		operator_state["focus"] = str(saved_operator_state.get("focus", ""))
		operator_state["specialization"] = str(saved_operator_state.get("specialization", ""))
		operator_state["equipment_slots"] = _normalize_equipment_slots(Array(saved_operator_state.get("equipment_slots", [])))
		_apply_operator_profile_defaults()

	var object_data: Array = parsed.get("outside_objects", [])
	if typeof(object_data) == TYPE_ARRAY:
		_apply_saved_outside_objects(object_data)

	var saved_location_cards: Array = parsed.get("location_cards", [])
	if typeof(saved_location_cards) == TYPE_ARRAY:
		location_cards = _normalize_saved_location_cards(saved_location_cards)
	var saved_valley: Variant = parsed.get("valley_sites", [])
	valley_sites = Array(saved_valley).duplicate(true) if typeof(saved_valley) == TYPE_ARRAY else []

	var saved_enemy_cards: Array = parsed.get("enemy_cards", [])
	if typeof(saved_enemy_cards) == TYPE_ARRAY:
		enemy_cards = _normalize_saved_enemy_cards(saved_enemy_cards)

	var saved_dog_cards: Array = parsed.get("dog_cards", [])
	if typeof(saved_dog_cards) == TYPE_ARRAY:
		dog_cards = _normalize_saved_dog_cards(saved_dog_cards)

	var saved_material_cards: Array = parsed.get("material_cards", [])
	if typeof(saved_material_cards) == TYPE_ARRAY:
		material_cards = _normalize_saved_material_cards(saved_material_cards)
	var migrated_power_units := 0
	var power_data: Array = parsed.get("power_unit_slots", [])
	if typeof(power_data) == TYPE_ARRAY:
		for power_entry_variant in power_data:
			if typeof(power_entry_variant) != TYPE_DICTIONARY:
				continue
			var power_entry: Dictionary = power_entry_variant
			var saved_max_charge := maxi(int(power_entry.get("max_charge", BOT_POWER_CAPACITY)), BOT_POWER_CAPACITY)
			var normalized_charge := clampi(int(power_entry.get("charge", 0)), 0, saved_max_charge)
			migrated_power_units += normalized_charge
	if migrated_power_units > 0:
		_add_material_card({"type": "power_unit", "quantity": migrated_power_units})
	power_unit_slots.clear()

	var saved_blueprint_cards: Array = parsed.get("blueprint_cards", [])
	if typeof(saved_blueprint_cards) == TYPE_ARRAY:
		_retired_blueprints_found = 0
		blueprint_cards = _normalize_saved_blueprint_cards(saved_blueprint_cards)
		if _retired_blueprints_found > 0:
			_add_material_to_stack("paper", _retired_blueprints_found)

	var saved_structure_cards: Array = parsed.get("structure_cards", parsed.get("crafted_cards", []))
	var saved_mechanism_cards: Array = parsed.get("mechanism_cards", [])
	var normalized_legacy_table_cards := false
	if typeof(saved_structure_cards) == TYPE_ARRAY and typeof(saved_mechanism_cards) == TYPE_ARRAY:
		var merged_table_cards := _normalize_saved_table_cards(saved_structure_cards, saved_mechanism_cards)
		crafted_cards = Array(merged_table_cards.get("cards", []))
		normalized_legacy_table_cards = bool(merged_table_cards.get("normalized_legacy", false))
	var saved_equipment_cards: Array = parsed.get("equipment_cards", [])
	if typeof(saved_equipment_cards) == TYPE_ARRAY:
		equipment_cards = _normalize_saved_equipment_cards(saved_equipment_cards)
	shelter_leaks = _normalize_saved_shelter_leaks(Dictionary(parsed.get("shelter_leaks", {})))
	campaign = _normalize_campaign(Dictionary(parsed.get("campaign", {})))
	_migrate_stackable_crafted_cards_to_materials()
	_migrate_equipment_like_crafted_cards_to_equipment()

	var saved_journal_entries: Array = parsed.get("journal_entries", [])
	if typeof(saved_journal_entries) == TYPE_ARRAY:
		journal_entries = _normalize_saved_journal_entries(saved_journal_entries)
	var saved_run_meta: Variant = parsed.get("run_meta", {})
	if typeof(saved_run_meta) == TYPE_DICTIONARY:
		run_meta = Dictionary(saved_run_meta).duplicate(true)
	# The Ark archive is the journal's home; a run file's copy is only a fallback.
	_apply_ark_archive_journal()

	card_rooms = Dictionary(parsed.get("card_rooms", {})) if typeof(parsed.get("card_rooms", {})) == TYPE_DICTIONARY else {}
	operator_room = str(parsed.get("operator_room", ""))
	var layout_data: Variant = parsed.get("workshop_layout", {})
	if typeof(layout_data) == TYPE_DICTIONARY:
		workshop_layout = layout_data.duplicate(true)

	_reconcile_engine_tape_locations()

	if get_selected_cartridge().is_empty():
		selected_cartridge_id = ""
		for cartridge in programmed_cartridges:
			if str(cartridge.get("location", "")) == "shelf":
				selected_cartridge_id = str(cartridge.get("id", ""))
				break

	var normalized_bot_states := _normalize_loaded_bot_states()
	var normalized_legacy_power_units := migrated_power_units > 0

	_refresh_bot_predictions()
	if normalized_bot_states or normalized_legacy_power_units or normalized_legacy_table_cards:
		save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())

## The top-level keys of a run save and their types: a save whose keys have
## other types (or that comes from a newer version of the game) is not loaded.
const SAVE_KEY_TYPES := {
	"cartridges": TYPE_ARRAY, "blank_cartridge_slots": TYPE_ARRAY, "power_unit_slots": TYPE_ARRAY,
	"bot_loadouts": TYPE_ARRAY, "outside_objects": TYPE_ARRAY, "location_cards": TYPE_ARRAY,
	"valley_sites": TYPE_ARRAY, "enemy_cards": TYPE_ARRAY, "dog_cards": TYPE_ARRAY,
	"material_cards": TYPE_ARRAY, "blueprint_cards": TYPE_ARRAY, "crafted_cards": TYPE_ARRAY,
	"structure_cards": TYPE_ARRAY, "mechanism_cards": TYPE_ARRAY, "equipment_cards": TYPE_ARRAY,
	"journal_entries": TYPE_ARRAY, "shelter_leaks": TYPE_DICTIONARY, "campaign": TYPE_DICTIONARY,
	"workshop_layout": TYPE_DICTIONARY, "card_rooms": TYPE_DICTIONARY, "operator_state": TYPE_DICTIONARY,
	"run_meta": TYPE_DICTIONARY,
}

## Why a run save cannot be loaded safely, or "".
func _save_load_problem(data: Dictionary) -> String:
	if int(data.get("save_version", 1)) > SAVE_VERSION:
		return "made by a newer version of the game (save_version %d)" % int(data.get("save_version", 1))
	for key in SAVE_KEY_TYPES.keys():
		if data.has(key) and typeof(data[key]) != int(SAVE_KEY_TYPES[key]):
			return "\"%s\" has the wrong type" % key
	return ""

## Saves the whole run (and the Ark archive). Returns false when nothing was
## written: no active run, a damaged run (never overwritten), or a failed write.
func save_programmed_cartridges() -> bool:
	invalidate_journal_cache()
	var save_path := _get_active_save_path()
	if save_path.is_empty():
		return false
	if run_damaged:
		return false
	note_held_subjects()
	run_meta["run_id"] = active_run_id
	run_meta["last_played"] = _now_iso()

	var saved_structure_cards := get_structure_cards()
	var saved_mechanism_cards := get_mechanism_cards()
	var data := {
		"save_version": SAVE_VERSION,
		"selected_cartridge_id": selected_cartridge_id,
		"cartridges": programmed_cartridges,
		"blank_cartridge_slots": blank_cartridge_slots,
		"power_unit_slots": power_unit_slots,
		"bot_loadouts": _serialize_bot_loadouts(),
		"outside_objects": _serialize_outside_objects(),
		"location_cards": location_cards,
		"valley_sites": _ensure_valley(),
		"enemy_cards": enemy_cards,
		"dog_cards": dog_cards,
		"material_cards": material_cards,
		"blueprint_cards": blueprint_cards,
		"crafted_cards": saved_structure_cards + saved_mechanism_cards,
		"structure_cards": saved_structure_cards,
		"mechanism_cards": saved_mechanism_cards,
		"equipment_cards": equipment_cards,
		"shelter_leaks": _normalize_saved_shelter_leaks(shelter_leaks),
		"campaign": _normalize_campaign(campaign),
		"journal_entries": journal_entries,
		"workshop_layout": workshop_layout,
		"card_rooms": card_rooms,
		"operator_room": operator_room,
		"operator_state": operator_state,
		"run_meta": run_meta,
	}
	var result := SaveStoreData.write(save_path, data, _rotate_run_backup)
	if not bool(result.get("ok", false)):
		push_error("Run not saved: %s" % str(result.get("error", "")))
		return false
	_rotate_run_backup = false
	_save_ark_archive()
	return true

func _duplicate_rows(rows: Array) -> Array:
	var normalized: Array = []
	for row in rows:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		normalized.append({
			"bits": str(row.get("bits", "")),
			"index": int(row.get("index", 0)),
		})
	return normalized

func _initialize_bot_loadouts():
	bot_loadouts.clear()
	for bot_index in range(START_BOT_TYPES.size()):
		bot_loadouts.append(_default_bot_state(bot_index, str(START_BOT_TYPES[bot_index])))

func _initialize_operator_state():
	operator_state = {
		"energy": OPERATOR_MAX_ENERGY,
		"max_energy": OPERATOR_MAX_ENERGY,
		"hp": OPERATOR_MAX_HP,
		"max_hp": OPERATOR_MAX_HP,
		"status": "active",
		"profile_id": "",
		"display_name": "OPERATOR",
		"focus": "",
		"specialization": "",
		"equipment_slots": _default_equipment_slots(),
		"sick": false,
		"tea": false,
	}

func _default_shelter_leaks() -> Dictionary:
	return ShelterLeakRulesData.default_profile()

func _normalize_saved_shelter_leaks(entry: Dictionary) -> Dictionary:
	return ShelterLeakRulesData.normalize(entry)

func _is_mechanism_card_type(card_type: String) -> bool:
	return card_type in ["tank", "leak_detector", "mushroom_bed", "fermenting_jar"]

func _default_dog_card(entry: Dictionary = {}) -> Dictionary:
	var max_energy := maxi(int(entry.get("max_energy", DOG_MAX_ENERGY)), DOG_MAX_ENERGY)
	var max_hp := maxi(int(entry.get("max_hp", DOG_MAX_HP)), DOG_MAX_HP)
	return {
		"id": str(entry.get("id", "dog_%d_%d" % [int(Time.get_unix_time_from_system()), dog_cards.size()])),
		"type": "dog",
		"display_name": str(entry.get("display_name", "DOG")),
		"energy": clampi(int(entry.get("energy", max_energy)), 0, max_energy),
		"max_energy": max_energy,
		"hp": clampi(int(entry.get("hp", max_hp)), 0, max_hp),
		"max_hp": max_hp,
		"status": str(entry.get("status", "active")),
		"base_attack": maxi(int(entry.get("base_attack", DOG_BASE_ATTACK)), 0),
		"base_armor": int(entry.get("base_armor", DOG_BASE_ARMOR)),
		"equipment_slots": _normalize_equipment_slots(Array(entry.get("equipment_slots", []))),
		"source_enemy_type": str(entry.get("source_enemy_type", "wolf_pack")),
	}

func _default_bot_state(bot_index: int, drone_type: String = "") -> Dictionary:
	var resolved_type := _normalize_drone_type(drone_type)
	return {
		"id": "cabinet_a%d" % [bot_index + 1],
		"drone_type": resolved_type,
		"loaded_cartridge_id": "",
		"engine": EngineRules.make_engine("clockwork"),
		"tape_ptrs": [],
		"tape_accs": [],
		"active_tape": 0,
		"combat_ptr": 0,
		"power_charge": 0,
		"power_card_count": 0,
		"max_power_charge": BOT_POWER_CAPACITY,
		"installed_power_slot_index": -1,
		"outside_status": "cabinet",
		"outside_position": get_shelter_position(),
		"outside_facing": START_FACING,
		"outside_acc": 0,
		"outside_ptr": 0,
		"outside_trail": [],
		"predicted_trail": [],
		"pending_discovery_ids": [],
		"pending_location_cards": [],
		"mission_location_id": "",
		"mission_location_type": "",
		"mission_location_position": get_shelter_position(),
		"pending_salvage_drops": [],
		"mission_pickups": 0,
		"mission_pickup_attempts": 0,
		"mission_encounters": 0,
		"activity_tick": 0,
		"activity_log": [],
		"last_mission_summary": "",
		"equipment_slots": _default_equipment_slots(),
	}

func _default_equipment_slots() -> Array:
	var slots: Array = []
	for slot_index in range(UNIT_EQUIPMENT_SLOT_COUNT):
		slots.append({
			"slot_index": slot_index,
			"item_type": "",
			"display_name": "",
		})
	return slots

func _normalize_equipment_slots(saved_slots: Array) -> Array:
	var slots := _default_equipment_slots()
	for slot_index in range(mini(saved_slots.size(), UNIT_EQUIPMENT_SLOT_COUNT)):
		var saved_slot: Variant = saved_slots[slot_index]
		if typeof(saved_slot) != TYPE_DICTIONARY:
			continue
		var item_type := str(saved_slot.get("item_type", ""))
		var display_name := str(saved_slot.get("display_name", ""))
		if display_name.is_empty() and not item_type.is_empty():
			display_name = _get_equipment_display_name(item_type)
		slots[slot_index] = {
			"slot_index": slot_index,
			"item_type": item_type,
			"display_name": display_name,
		}
	return slots

func _initialize_blank_slots():
	blank_cartridge_slots.clear()
	for _slot_index in range(BLANK_CARTRIDGE_SLOT_COUNT):
		blank_cartridge_slots.append(true)

func _initialize_power_unit_slots():
	power_unit_slots.clear()

func _initialize_outside_objects():
	outside_objects = [
		{"id": "supply_cache", "type": "resource", "position": Vector2(2, 3), "discovered": false},
		{"id": "rust_pit", "type": "hazard", "position": Vector2(8, 2), "discovered": false},
		{"id": "old_tower", "type": "landmark", "position": Vector2(8, 8), "discovered": false},
		{"id": "watch_arc", "type": "surveillance", "position": Vector2(3, 8), "discovered": false},
	]

func _build_enemy_scan_card(source: String = "operator_scan") -> Dictionary:
	# The WARDEN is not a random visitor: it lives at the tower (ValleyRules).
	var enemy_types: Array = ["surveillance_drone", "stalker", "infantry_drone", "grizzly", "wolf_pack"]
	if get_day() < STRONG_VISITOR_MIN_DAY:
		for strong_type in STRONG_RESIDENTS:
			enemy_types.erase(strong_type)
	var enemy_type: String = str(enemy_types[rng.randi() % enemy_types.size()])
	return _build_enemy_card_for_type(enemy_type, source)

func _build_enemy_drop_card(enemy_type: String) -> Dictionary:
	var drop_table: Array = _get_loaded_enemy_loot_table(enemy_type)
	if drop_table.is_empty():
		return {}
	var drop_entry := _roll_weighted_material_drop_entry(drop_table)
	if drop_entry.is_empty():
		return {}
	var drop_kind := str(drop_entry.get("kind", "material"))
	if drop_kind == "power":
		return {
			"kind": "material",
			"id": "material_%d_%d" % [int(Time.get_unix_time_from_system()), material_cards.size()],
			"type": "power_unit",
			"display_name": "Power Unit",
			"quantity": CHARGE_MACHINE_TRANSFER_UNITS,
			"source_enemy_type": enemy_type,
		}
	if drop_kind == "equipment":
		var equipment_type := str(drop_entry.get("type", ""))
		var equipment_card := _add_equipment_card({
			"type": equipment_type,
			"display_name": _get_equipment_display_name(equipment_type),
		})
		if equipment_card.is_empty():
			return {}
		equipment_card["kind"] = "equipment"
		equipment_card["source_enemy_type"] = enemy_type
		return equipment_card
	var material_type := str(drop_entry.get("type", ""))
	var quantity_min := maxi(int(drop_entry.get("quantity_min", 1)), 1)
	var quantity_max := maxi(int(drop_entry.get("quantity_max", quantity_min)), quantity_min)
	return {
		"kind": "material",
		"id": "material_%d_%d" % [int(Time.get_unix_time_from_system()), material_cards.size()],
		"type": material_type,
		"display_name": material_type.replace("_", " ").capitalize(),
		"quantity": rng.randi_range(quantity_min, quantity_max),
		"source_enemy_type": enemy_type,
	}

func _get_first_empty_power_drop_slot_index() -> int:
	for slot_index in range(power_unit_slots.size()):
		if power_unit_slots[slot_index].is_empty():
			return slot_index
	return power_unit_slots.size()

func _roll_weighted_material_drop_entry(drop_table: Array) -> Dictionary:
	var total_weight := 0
	for entry in drop_table:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		total_weight += maxi(int(entry.get("weight", 0)), 0)
	if total_weight <= 0:
		return {}
	var roll := rng.randi_range(1, total_weight)
	var running_weight := 0
	for entry in drop_table:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		running_weight += maxi(int(entry.get("weight", 0)), 0)
		if roll <= running_weight:
			return Dictionary(entry)
	return Dictionary(drop_table[0])

func _generate_random_location_position() -> Vector2:
	var occupied := {}
	occupied[_serialize_vector(get_shelter_position())] = true
	for location_card in location_cards:
		occupied[_serialize_vector(_vector_from_variant(location_card.get("position", {}), Vector2.ZERO))] = true
	for _attempt in range(128):
		var candidate := Vector2(
			rng.randi_range(0, int(grid_size.x) - 1),
			rng.randi_range(0, int(grid_size.y) - 1)
		)
		if occupied.has(_serialize_vector(candidate)):
			continue
		return candidate
	return Vector2(
		rng.randi_range(0, int(grid_size.x) - 1),
		rng.randi_range(0, int(grid_size.y) - 1)
	)

func _apply_operator_loss(loss: int, cause: String = ""):
	if loss <= 0:
		return
	var remaining_loss := loss
	var current_energy := int(operator_state.get("energy", 0))
	if current_energy > 0:
		var energy_spent := mini(current_energy, remaining_loss)
		current_energy -= energy_spent
		remaining_loss -= energy_spent
		operator_state["energy"] = current_energy
	if remaining_loss > 0:
		operator_state["hp"] = int(operator_state.get("hp", 0)) - remaining_loss
	if int(operator_state.get("hp", 0)) <= 0:
		operator_state["hp"] = 0
		operator_state["status"] = "dead"
		_record_operator_death(cause)
	else:
		operator_state["status"] = "exhausted" if int(operator_state.get("energy", 0)) <= 0 else "active"
	if str(operator_state.get("status", "")) == "dead":
		EventBus.log_message.emit("Operator collapsed. Run ended.")

func _apply_operator_research_penalty(energy_loss: int, hp_loss: int) -> Dictionary:
	var applied_energy := mini(maxi(energy_loss, 0), maxi(int(operator_state.get("energy", 0)), 0))
	var applied_hp := mini(maxi(hp_loss, 0), maxi(int(operator_state.get("hp", 0)), 0))
	if applied_energy > 0:
		operator_state["energy"] = int(operator_state.get("energy", 0)) - applied_energy
	if applied_hp > 0:
		operator_state["hp"] = int(operator_state.get("hp", 0)) - applied_hp
	if int(operator_state.get("hp", 0)) <= 0:
		operator_state["hp"] = 0
		operator_state["status"] = "dead"
		_record_operator_death("research accident")
	else:
		operator_state["status"] = "exhausted" if int(operator_state.get("energy", 0)) <= 0 else "active"
	return {
		"energy_loss": applied_energy,
		"hp_loss": applied_hp,
		"collapsed": str(operator_state.get("status", "")) == "dead",
	}

func _get_next_program_number() -> int:
	var max_number := 0
	for cartridge in programmed_cartridges:
		var label := str(cartridge.get("label", ""))
		if label.begins_with("Tape "):
			var value := label.substr(5).to_int()
			max_number = maxi(max_number, value)
	return max_number + 1

func _get_programmed_cartridge_index(cartridge_id: String) -> int:
	for cartridge_index in range(programmed_cartridges.size()):
		if str(programmed_cartridges[cartridge_index].get("id", "")) == cartridge_id:
			return cartridge_index
	return -1

func _get_first_blank_slot_index() -> int:
	return 0 if not blank_cartridge_slots.is_empty() else -1

func _get_first_empty_blank_slot_index() -> int:
	return blank_cartridge_slots.size()

func _get_first_free_programmed_slot_index() -> int:
	return programmed_cartridges.size()

func _decode_program_from_rows(rows: Array) -> Array:
	var decoded_rows: Dictionary = PunchEncodingData.decode_rows(rows)
	var program_lines: Array = decoded_rows.get("program_lines", [])
	if program_lines.is_empty():
		return []
	var decoder = TapeDecoderData.new()
	return decoder.decode_tape("\n".join(program_lines))

## One decoded program per tape slot of the drone's engine ([] for an empty slot).
func _programs_for_state(state: Dictionary) -> Array:
	var programs: Array = []
	for tape_id in Array(EngineRules.normalize_engine(state.get("engine", {})).get("tapes", [])):
		var index := _get_programmed_cartridge_index(str(tape_id))
		programs.append(_decode_program_from_rows(Array(programmed_cartridges[index].get("rows", []))) if index != -1 else [])
	return programs

## Each tape keeps its own pointer and ACC; the run starts on the first filled slot.
func _reset_tape_pointers(state: Dictionary) -> void:
	var tapes: Array = Array(EngineRules.normalize_engine(state.get("engine", {})).get("tapes", []))
	var ptrs: Array = []
	var accs: Array = []
	var first := 0
	var found := false
	for index in range(tapes.size()):
		ptrs.append(0)
		accs.append(0)
		if not found and not str(tapes[index]).is_empty():
			first = index
			found = true
	state["tape_ptrs"] = ptrs
	state["tape_accs"] = accs
	state["active_tape"] = first
	state["outside_ptr"] = 0
	state["outside_acc"] = 0

func _active_program(state: Dictionary, programs: Array) -> Array:
	var active := int(state.get("active_tape", 0))
	if active >= 0 and active < programs.size():
		return Array(programs[active])
	return []

## Analog passive sensor reading, 0-9 (EngineRules.SENSORS).
func _read_sensor(state: Dictionary, sensor_id: String) -> int:
	var here := Vector2(state.get("outside_position", get_shelter_position()))
	var facing := str(state.get("outside_facing", START_FACING))
	match sensor_id:
		"whisker":
			var ahead := here + _get_direction_vector(facing)
			if not _is_inside_grid(ahead):
				return 9
			for site in valley_sites:
				if _site_position(Dictionary(site)) == ahead and int(Dictionary(site).get("residents", 0)) > 0:
					return 9
			return 0
		"nose":
			var scent := 0.0
			for site in valley_sites:
				var residents := int(Dictionary(site).get("residents", 0))
				if residents <= 0:
					continue
				var distance := here.distance_to(_site_position(Dictionary(site)))
				var scent_radius := BalanceData.num("engines.scent_radius")
				if distance <= scent_radius:
					scent += float(residents) * (scent_radius + 1.0 - distance)
			return clampi(roundi(scent), 0, 9)
		"light":
			return clampi(9 - floori(get_day_progress() * 10.0), 0, 9)
		"scale":
			var carried := 0
			for drop in Array(state.get("pending_salvage_drops", [])):
				carried += maxi(int(Dictionary(drop).get("quantity", 1)), 1) if str(Dictionary(drop).get("kind", "")) == "material" else 1
			return clampi(carried, 0, 9)
		"gauge":
			var max_power := maxi(int(state.get("max_power_charge", BOT_POWER_CAPACITY)), 1)
			return clampi(floori(float(int(state.get("power_charge", 0))) * 9.0 / float(max_power)), 0, 9)
		"lodestone":
			var shelter := get_shelter_position()
			if here == shelter:
				return 0
			var probe := facing
			var best := 0
			var best_distance := INF
			for turn in range(8):
				var next_distance := (here + _get_direction_vector(probe)).distance_to(shelter)
				if next_distance < best_distance - 0.001:
					best_distance = next_distance
					best = turn
				probe = _rotate_facing(probe, 1)
			return best
	return 0

func _get_bot_combat_instruction_type(bot_index: int) -> String:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return ""
	var program := _active_program(bot_loadouts[bot_index], _programs_for_state(bot_loadouts[bot_index]))
	if program.is_empty():
		bot_loadouts[bot_index]["combat_ptr"] = 0
		return ""
	var combat_ptr := posmod(int(bot_loadouts[bot_index].get("combat_ptr", 0)), program.size())
	var instruction: Dictionary = program[combat_ptr]
	bot_loadouts[bot_index]["combat_ptr"] = posmod(combat_ptr + 1, program.size())
	return str(instruction.get("type", ""))

func _step_active_bot(bot_index: int) -> bool:
	var programs := _programs_for_state(bot_loadouts[bot_index])
	if Array(bot_loadouts[bot_index].get("tape_ptrs", [])).size() != programs.size():
		# Launched before engines, or the engine changed: start the tapes over.
		var keep_ptr := int(bot_loadouts[bot_index].get("outside_ptr", 0))
		var keep_acc := int(bot_loadouts[bot_index].get("outside_acc", 0))
		_reset_tape_pointers(bot_loadouts[bot_index])
		bot_loadouts[bot_index]["outside_ptr"] = keep_ptr
		bot_loadouts[bot_index]["outside_acc"] = keep_acc
	var program := _active_program(bot_loadouts[bot_index], programs)
	if program.is_empty():
		_set_terminal_status(bot_loadouts[bot_index], "halted")
		return true

	var bot_state: Dictionary = bot_loadouts[bot_index]
	if int(bot_state.get("outside_ptr", 0)) >= program.size():
		_set_terminal_status(bot_loadouts[bot_index], "halted")
		return true

	var execution_result := _execute_instruction_on_state(bot_state, program, true, true, programs)
	bot_loadouts[bot_index] = execution_result["state"]
	return bool(execution_result["changed"])

func _execute_instruction_on_state(source_state: Dictionary, program: Array, discover_objects: bool, allow_world_side_effects: bool = true, programs: Array = []) -> Dictionary:
	var state: Dictionary = source_state.duplicate(true)
	var changed := false
	var start_position := Vector2(state.get("outside_position", get_shelter_position()))
	var pointer := int(state.get("outside_ptr", 0))
	if pointer < 0 or pointer >= program.size():
		_set_terminal_status(state, "halted", allow_world_side_effects)
		return {"state": state, "changed": true}

	var instruction: Dictionary = program[pointer]
	var instruction_type := str(instruction.get("type", ""))
	var instruction_arg := int(instruction.get("arg", 0))
	var action_result := ""
	state["outside_ptr"] = pointer + 1
	changed = true
	var drone_type := str(state.get("drone_type", "spider"))
	if int(state.get("power_charge", 0)) <= 0:
		_set_terminal_status(state, "halted", allow_world_side_effects)
		action_result = "NO POWER -> halt"
		if allow_world_side_effects:
			_append_bot_log_entry(state, "tick", "[%d,%d] %s -> %s" % [int(start_position.x), int(start_position.y), instruction_type.to_upper(), action_result], true)
		return {"state": state, "changed": true}
	if not _is_drone_command_supported(drone_type, instruction_type):
		_set_terminal_status(state, "halted", allow_world_side_effects)
		var bot_index := _get_bot_index_from_state(state)
		var bot_name := _bot_display_name(bot_index) if bot_index >= 0 else drone_type.capitalize()
		state["last_mission_summary"] = "%s halted: %s unsupported" % [bot_name, instruction_type.to_upper()]
		return {"state": state, "changed": true}
	# The engine decides the language: it stops on a hole pattern it cannot read.
	var engine_tier := str(EngineRules.normalize_engine(state.get("engine", {})).get("type", ""))
	if engine_tier.is_empty() or not EngineRules.reads(engine_tier, instruction_type):
		_set_terminal_status(state, "halted", allow_world_side_effects)
		var stop_text := "no engine" if engine_tier.is_empty() else "the %s cannot read step %d (%s)" % [
			EngineRules.title(engine_tier), pointer + 1, instruction_type.to_upper()]
		state["last_mission_summary"] = "Halted: %s" % stop_text
		if allow_world_side_effects:
			_append_bot_log_entry(state, "status", "Halted: %s" % stop_text)
		return {"state": state, "changed": true}
	var remaining_energy := int(state.get("power_charge", 0)) - 1
	state["power_charge"] = remaining_energy
	_sync_power_card_count(state)

	match instruction_type:
		"nop":
			action_result = "NOP, power %d" % remaining_energy
		"mov":
			var direction := _get_direction_vector(str(state.get("outside_facing", START_FACING)))
			var new_position := Vector2(state.get("outside_position", get_shelter_position())) + direction
			if _is_inside_grid(new_position):
				state["outside_position"] = new_position
				var trail: Array = state.get("outside_trail", []).duplicate()
				if trail.is_empty() or trail[-1] != new_position:
					trail.append(new_position)
				state["outside_trail"] = trail
				action_result = "MOV to (%d,%d), power %d" % [int(new_position.x), int(new_position.y), remaining_energy]
			else:
				action_result = "MOV blocked at edge, power %d" % remaining_energy
		"scn":
			if discover_objects:
				var drone_def := get_drone_type_definition(drone_type)
				if str(drone_def.get("scan_mode", "direct")) == "wide_scan":
					var pending_before := Array(state.get("pending_location_cards", [])).size()
					_queue_butterfly_scan_findings(state)
					var pending_after := Array(state.get("pending_location_cards", [])).size()
					action_result = "SCN radius 3 -> %d new pending finds, power %d" % [maxi(pending_after - pending_before, 0), remaining_energy]
				else:
					var pending_ids_before := Array(state.get("pending_discovery_ids", [])).size()
					_queue_discovery_for_state(state, Vector2(state.get("outside_position", get_shelter_position())) + _get_direction_vector(str(state.get("outside_facing", START_FACING))))
					var pending_ids_after := Array(state.get("pending_discovery_ids", [])).size()
					action_result = "SCN forward -> %d pending discoveries, power %d" % [maxi(pending_ids_after - pending_ids_before, 0), remaining_energy]
			else:
				action_result = "SCN prediction only, power %d" % remaining_energy
		"pck":
			if allow_world_side_effects:
				action_result = "%s, power %d" % [_attempt_location_pickup(state), remaining_energy]
			else:
				action_result = "PCK prediction only, power %d" % remaining_energy
		"drp":
			action_result = "DRP no field effect, power %d" % remaining_energy
		"atk":
			action_result = "ATK armed, power %d" % remaining_energy
		"chg":
			state["power_charge"] = mini(remaining_energy + 1, int(state.get("max_power_charge", BOT_POWER_CAPACITY)))
			_sync_power_card_count(state)
			action_result = "CHG -> power %d" % int(state.get("power_charge", 0))
		"jmp":
			state["outside_ptr"] = instruction_arg
			action_result = "JMP -> %d, power %d" % [instruction_arg, remaining_energy]
		"jnz":
			if int(state.get("outside_acc", 0)) != 0:
				state["outside_ptr"] = instruction_arg
				action_result = "JNZ taken -> %d, power %d" % [instruction_arg, remaining_energy]
			else:
				action_result = "JNZ skipped, power %d" % remaining_energy
		"dec":
			state["outside_acc"] = int(state.get("outside_acc", 0)) - 1
			action_result = "DEC -> ACC %d, power %d" % [int(state.get("outside_acc", 0)), remaining_energy]
		"inc":
			state["outside_acc"] = int(state.get("outside_acc", 0)) + 1
			action_result = "INC -> ACC %d, power %d" % [int(state.get("outside_acc", 0)), remaining_energy]
		"set":
			state["outside_acc"] = instruction_arg
			action_result = "SET -> ACC %d, power %d" % [instruction_arg, remaining_energy]
		"out":
			action_result = "OUT no field effect, power %d" % remaining_energy
		"die":
			_set_terminal_status(state, "halted", allow_world_side_effects)
			action_result = "DIE -> halt, power %d" % remaining_energy
		"rot":
			state["outside_facing"] = _rotate_facing(str(state.get("outside_facing", START_FACING)), instruction_arg)
			action_result = "ROT -> %s, power %d" % [str(state.get("outside_facing", START_FACING)).to_upper(), remaining_energy]
		"sns":
			var sensors: Array = Array(EngineRules.normalize_engine(state.get("engine", {})).get("sensors", []))
			if instruction_arg < 0 or instruction_arg >= sensors.size() or str(sensors[instruction_arg]).is_empty():
				_set_terminal_status(state, "halted", allow_world_side_effects)
				action_result = "SNS %d: no sensor in that slot -> halt, power %d" % [instruction_arg, remaining_energy]
			else:
				var reading := _read_sensor(state, str(sensors[instruction_arg]))
				state["outside_acc"] = reading
				action_result = "SNS %d %s -> ACC %d, power %d" % [instruction_arg, EngineRules.sensor_title(str(sensors[instruction_arg])), reading, remaining_energy]
		"yld":
			action_result = "YLD -> tape %d, power %d" % [_yield_to_next_tape(state, programs) + 1, remaining_energy]
		_:
			_set_terminal_status(state, "halted", allow_world_side_effects)
			action_result = "%s unsupported, power %d" % [instruction_type.to_upper(), remaining_energy]

	if _should_complete_location_mission(state):
		_set_terminal_status(state, "halted", allow_world_side_effects)
		action_result = "%s; mission returned to shelter" % action_result if not action_result.is_empty() else "Mission returned to shelter"
		if allow_world_side_effects:
			_append_bot_log_entry(state, "tick", "[%d,%d] %s -> %s" % [int(start_position.x), int(start_position.y), instruction_type.to_upper(), action_result], true)
		return {"state": state, "changed": true}

	var running_program := program
	if not programs.is_empty():
		running_program = _active_program(state, programs)
	if str(state.get("outside_status", "active")) == "active" and int(state.get("outside_ptr", 0)) >= running_program.size():
		_set_terminal_status(state, "halted", allow_world_side_effects)
	elif str(state.get("outside_status", "active")) == "active" and int(state.get("power_charge", 0)) <= 0:
		_set_terminal_status(state, "halted", allow_world_side_effects)
		action_result = "%s; no power -> halt" % action_result if not action_result.is_empty() else "NO POWER -> halt"

	if allow_world_side_effects:
		if action_result.is_empty():
			action_result = "%s executed" % instruction_type.to_upper()
		_append_bot_log_entry(state, "tick", "[%d,%d] %s -> %s" % [int(start_position.x), int(start_position.y), instruction_type.to_upper(), action_result], true)

	return {"state": state, "changed": changed}

## YLD: the running tape keeps its row and ACC; the next filled tape slot
## resumes where it left off. Round-robin is the whole scheduler.
func _yield_to_next_tape(state: Dictionary, programs: Array) -> int:
	var active := int(state.get("active_tape", 0))
	if programs.size() <= 1:
		return active
	var ptrs: Array = Array(state.get("tape_ptrs", [])).duplicate()
	var accs: Array = Array(state.get("tape_accs", [])).duplicate()
	while ptrs.size() < programs.size():
		ptrs.append(0)
	while accs.size() < programs.size():
		accs.append(0)
	ptrs[active] = int(state.get("outside_ptr", 0))
	accs[active] = int(state.get("outside_acc", 0))
	var next := active
	for step in range(1, programs.size() + 1):
		var candidate := posmod(active + step, programs.size())
		if not Array(programs[candidate]).is_empty():
			next = candidate
			break
	state["tape_ptrs"] = ptrs
	state["tape_accs"] = accs
	state["active_tape"] = next
	state["outside_ptr"] = int(ptrs[next])
	state["outside_acc"] = int(accs[next])
	return next

func _should_complete_location_mission(state: Dictionary) -> bool:
	if str(state.get("outside_status", "active")) != "active":
		return false
	if str(state.get("mission_location_id", "")).is_empty():
		return false
	if Vector2(state.get("outside_position", get_shelter_position())) != get_shelter_position():
		return false
	var trail: Array = Array(state.get("outside_trail", []))
	var did_progress := trail.size() > 1 or int(state.get("mission_pickup_attempts", 0)) > 0 or int(state.get("mission_pickups", 0)) > 0
	return did_progress

func _set_terminal_status(state: Dictionary, terminal_status: String, commit_world_side_effects: bool = true):
	var position := Vector2(state.get("outside_position", get_shelter_position()))
	if terminal_status != "stranded" and position == get_shelter_position():
		var discoveries := 0
		var salvage := {}
		if commit_world_side_effects:
			discoveries = _commit_pending_discoveries(state)
			salvage = _commit_pending_salvage(state)
		state["outside_status"] = "returned"
		_clear_bot_mission_state(state)
		state["last_mission_summary"] = _build_mission_summary(state, "returned", discoveries, salvage)
		if commit_world_side_effects:
			bump_campaign_stat("sorties")
		if commit_world_side_effects:
			_append_bot_log_entry(state, "status", str(state.get("last_mission_summary", "Returned to shelter")))
	else:
		state["outside_status"] = terminal_status
		state["last_mission_summary"] = _build_mission_summary(state, terminal_status, 0)
		if commit_world_side_effects:
			_append_bot_log_entry(state, "status", str(state.get("last_mission_summary", "Status updated")))

func _bot_display_name(bot_index: int) -> String:
	var drone_type := get_bot_drone_type(bot_index)
	var drone_def := get_drone_type_definition(drone_type)
	var display_name := str(drone_def.get("display_name", ""))
	if not display_name.is_empty():
		return display_name
	return "Bot %d" % [bot_index + 1]

func _refresh_bot_predictions():
	for bot_index in range(bot_loadouts.size()):
		bot_loadouts[bot_index]["predicted_trail"] = _predict_bot_trail(bot_index)

func _predict_bot_trail(bot_index: int) -> Array:
	var programs := _programs_for_state(bot_loadouts[bot_index])
	var has_tape := false
	for candidate in programs:
		if not Array(candidate).is_empty():
			has_tape = true
	if not has_tape:
		return []

	var status := str(bot_loadouts[bot_index].get("outside_status", "cabinet"))
	var simulation_state: Dictionary = bot_loadouts[bot_index].duplicate(true)
	if status == "cabinet" or status == "returned":
		simulation_state["outside_status"] = "active"
		simulation_state["outside_position"] = get_shelter_position()
		simulation_state["outside_facing"] = START_FACING
		simulation_state["outside_trail"] = [get_shelter_position()]
		_reset_tape_pointers(simulation_state)
	elif Array(simulation_state.get("tape_ptrs", [])).size() != programs.size():
		var keep_ptr := int(simulation_state.get("outside_ptr", 0))
		var keep_acc := int(simulation_state.get("outside_acc", 0))
		_reset_tape_pointers(simulation_state)
		simulation_state["outside_ptr"] = keep_ptr
		simulation_state["outside_acc"] = keep_acc

	if str(simulation_state.get("outside_status", "active")) != "active":
		return []

	var starting_trail: Array = simulation_state.get("outside_trail", []).duplicate()
	for _step_index in range(MAX_PREDICTION_STEPS):
		var program := _active_program(simulation_state, programs)
		if int(simulation_state.get("outside_ptr", 0)) >= program.size():
			break
		var result := _execute_instruction_on_state(simulation_state, program, false, false, programs)
		simulation_state = result["state"]
		if str(simulation_state.get("outside_status", "active")) != "active":
			break

	var predicted_trail: Array = simulation_state.get("outside_trail", []).duplicate()
	if not starting_trail.is_empty():
		for _remove_index in range(starting_trail.size()):
			if predicted_trail.is_empty():
				break
			predicted_trail.pop_front()
	return predicted_trail

## A dry run of a punched tape for the programming bench: the drone starts
## at the shelter facing north and runs the tape with no effect on the world.
## Returns {"steps": [{position, facing, op}], "end": "home" | "out" | "empty"};
## steps[0] is the start, then one entry per instruction executed.
func simulate_tape_rows(rows: Array) -> Dictionary:
	var program := _decode_program_from_rows(rows)
	var shelter := get_shelter_position()
	var steps: Array = [{"position": shelter, "facing": START_FACING, "op": ""}]
	if program.is_empty():
		return {"steps": steps, "end": "empty"}
	var state: Dictionary = {}
	for loadout in bot_loadouts:
		if str(Dictionary(loadout).get("drone_type", "spider")) == "spider":
			state = Dictionary(loadout).duplicate(true)
			break
	if state.is_empty() and not bot_loadouts.is_empty():
		state = Dictionary(bot_loadouts[0]).duplicate(true)
	state["drone_type"] = "spider"
	# The bench is not a drone: its dry run reads every opcode. The drone's
	# engine decides at launch.
	state["engine"] = EngineRules.make_engine("drum")
	state["active_tape"] = 0
	state["outside_status"] = "active"
	state["outside_position"] = shelter
	state["outside_facing"] = START_FACING
	state["outside_acc"] = 0
	state["outside_ptr"] = 0
	state["outside_trail"] = [shelter]
	state["power_charge"] = BOT_POWER_CAPACITY
	state["max_power_charge"] = BOT_POWER_CAPACITY
	_clear_bot_mission_state(state)
	for _step_index in range(MAX_PREDICTION_STEPS):
		var pointer := int(state.get("outside_ptr", 0))
		var op := ""
		if pointer >= 0 and pointer < program.size():
			op = str(Dictionary(program[pointer]).get("name", ""))
		var result := _execute_instruction_on_state(state, program, false, false)
		state = result["state"]
		steps.append({
			"position": Vector2(state.get("outside_position", shelter)),
			"facing": str(state.get("outside_facing", START_FACING)),
			"op": op,
		})
		if str(state.get("outside_status", "active")) != "active":
			break
		if int(state.get("outside_ptr", 0)) >= program.size():
			break
	var end_position := Vector2(Dictionary(steps[-1]).get("position", shelter))
	return {"steps": steps, "end": "home" if end_position == shelter else "out"}

# --- Campaign ----------------------------------------------------------------

const CAMPAIGN_PAGE_KEY := "__goals__"

func _default_campaign() -> Dictionary:
	# A new run starts its day-1 baselines at 0, so a trip on day 1 opens
	# night 1 (a migrated save without them is judged from its first night).
	return {"done": [], "act_logged": -1, "stats": {"day_start_trips": 0, "day_start_launches": 0}, "unread": true, "goals_version": CAMPAIGN_GOALS_VERSION}

## 2: the campaign in three acts. Runs saved with the first list keep the
## goals they had done, mapped by id. 3: FIND THE FACILITY added as goal 3.
## 4: MAKE MEDICINE added at the end of Act 1 (index 8).
## 5: goals in resources/goals.json; a list of done goals instead of one index
## (acts open in order, any order inside the open act).
const CAMPAIGN_GOALS_VERSION := 5

func _normalize_campaign(entry: Dictionary) -> Dictionary:
	if entry.is_empty():
		# Runs saved before the campaign existed start it now, unread.
		return _default_campaign()
	var saved_version := int(entry.get("goals_version", 1))
	var done: Array = []
	var act_logged := int(entry.get("act_logged", -1))
	if saved_version >= 5:
		done = Array(entry.get("done", [])).duplicate()
	else:
		var migrated := _migrate_campaign_done(entry, saved_version)
		done = Array(migrated.get("done", []))
		act_logged = int(migrated.get("act_logged", 0))
	return {
		"goals_version": CAMPAIGN_GOALS_VERSION,
		"done": done,
		"act_logged": act_logged,
		"stats": Dictionary(entry.get("stats", {})).duplicate(true),
		"unread": bool(entry.get("unread", false)),
		"log_year": int(entry.get("log_year", 0)),
		"done_unseen": int(entry.get("done_unseen", 0)),
		"day_leaks": Dictionary(entry.get("day_leaks", {})).duplicate(),
		"day": maxi(int(entry.get("day", 1 + int(Dictionary(entry.get("stats", {})).get("sorties", 0)))), 1),
		"clock": maxf(float(entry.get("clock", -1.0)), 0.0) if entry.has("clock") else float(maxi(int(entry.get("day", 1 + int(Dictionary(entry.get("stats", {})).get("sorties", 0)))), 1) - 1) * DAY_LENGTH_SECONDS,
	}

## A save from before v5 kept one index into the old goal order. The old
## adjustments give its v4 index; every goal before it is done, and every goal
## of the acts before the save's act too (new ones included: a player never
## goes back an act). A finished campaign stays finished. No rewards, no lines.
func _migrate_campaign_done(entry: Dictionary, saved_version: int) -> Dictionary:
	var goal_index := int(entry.get("goal_index", 0))
	if saved_version < 2:
		goal_index = CampaignGoalsData.migrate_legacy_index(goal_index)
	elif saved_version == 2 and goal_index >= 2:
		goal_index += 1  # past goal 2 in v2: FIND THE FACILITY counts as done
	if saved_version >= 2 and saved_version < 4 and goal_index >= 8:
		goal_index += 1  # already in Act 2: MAKE MEDICINE counts as done
	var v4: Array = CampaignGoalsData.V4_GOAL_IDS
	var done: Array = []
	for index in range(mini(goal_index, v4.size())):
		done.append(str(v4[index]))
	for side_id in Array(entry.get("side_done", [])):
		if not done.has(str(side_id)):
			done.append(str(side_id))
	var all_goals: Array = CampaignGoalsData.all_goals()
	var save_act := CampaignGoalsData.acts().size() - 1
	if goal_index < v4.size():
		save_act = 0
		for act_index in range(CampaignGoalsData.V4_ACT_STARTS.size()):
			if goal_index >= int(CampaignGoalsData.V4_ACT_STARTS[act_index]):
				save_act = act_index
	for goal in all_goals:
		var goal_id := str(Dictionary(goal).get("id", ""))
		if done.has(goal_id):
			continue
		if goal_index >= v4.size() or int(Dictionary(goal).get("act", 0)) < save_act:
			done.append(goal_id)
	return {"done": done, "act_logged": save_act}

func bump_campaign_stat(key: String, amount: int = 1) -> void:
	if campaign.is_empty():
		campaign = _default_campaign()
	var stats: Dictionary = Dictionary(campaign.get("stats", {}))
	stats[key] = int(stats.get(key, 0)) + amount
	campaign["stats"] = stats

func _is_campaign_goal_done(goal: Dictionary) -> bool:
	var check: Dictionary = Dictionary(goal.get("check", {}))
	if check.has("any"):
		for option in Array(check.get("any", [])):
			if _is_campaign_goal_done({"check": option}):
				return true
		return false
	if check.has("locations"):
		return location_cards.size() >= int(check.get("locations", 1))
	if check.has("place_type"):
		for location_card in location_cards:
			if str(Dictionary(location_card).get("type", "")) == str(check.get("place_type", "")):
				return true
		return false
	var stats: Dictionary = Dictionary(campaign.get("stats", {}))
	return int(stats.get(str(check.get("stat", "")), 0)) >= int(check.get("at_least", 1))

func _campaign_done() -> Array:
	return Array(campaign.get("done", []))

func is_campaign_complete() -> bool:
	var done := _campaign_done()
	for goal in CampaignGoalsData.all_goals():
		if not done.has(str(Dictionary(goal).get("id", ""))):
			return false
	return true

## The act the run is in: the first act with an open goal (a "last" goal
## counts only when nothing else is open); the last act when all are done.
func get_current_act() -> int:
	var done := _campaign_done()
	var all_acts := CampaignGoalsData.acts()
	var last_open := -1
	for act_index in range(all_acts.size()):
		for goal in Array(Dictionary(all_acts[act_index]).get("goals", [])):
			if done.has(str(Dictionary(goal).get("id", ""))):
				continue
			if bool(Dictionary(goal).get("last", false)):
				if last_open == -1:
					last_open = act_index
				continue
			return act_index
	return last_open if last_open != -1 else maxi(all_acts.size() - 1, 0)

## The goal NOW shows: the first open goal of the current act, in list order
## (a "last" goal only when nothing else is open); {} when all are done.
func get_first_open_goal() -> Dictionary:
	var done := _campaign_done()
	var last_goal := {}
	for goal in CampaignGoalsData.all_goals():
		if done.has(str(Dictionary(goal).get("id", ""))):
			continue
		if bool(Dictionary(goal).get("last", false)):
			if last_goal.is_empty():
				last_goal = Dictionary(goal)
			continue
		return Dictionary(goal)
	return last_goal

func _only_last_goals_open() -> bool:
	var done := _campaign_done()
	for goal in CampaignGoalsData.all_goals():
		if not done.has(str(Dictionary(goal).get("id", ""))) and not bool(Dictionary(goal).get("last", false)):
			return false
	return true

## Writes the opening lines of every act up to the current one not yet written.
func _log_opened_acts() -> void:
	var current := get_current_act()
	var all_acts := CampaignGoalsData.acts()
	var logged := int(campaign.get("act_logged", -1))
	while logged < current:
		logged += 1
		_ensure_story_deploy_entry()
		for line in Array(Dictionary(all_acts[logged]).get("opened_log", [])):
			_add_story_entry(str(Dictionary(line).get("author", "")), str(Dictionary(line).get("text", "")))
	campaign["act_logged"] = logged

## Ticks every goal of the open act whose check holds, in any order: pays its
## reward, writes its logbook lines. When the act is complete the next one
## opens (its opening line is written) and is checked in the same call, so a
## goal of a later act done early ticks the moment its act opens. Future acts
## are never ticked. Returns the goals ticked.
func update_campaign() -> Array:
	if campaign.is_empty():
		campaign = _default_campaign()
	var completed: Array = []
	_log_opened_acts()
	var all_acts := CampaignGoalsData.acts()
	var guard := 0
	while guard < all_acts.size() + 2:
		guard += 1
		var act_index := get_current_act()
		var done := _campaign_done()
		for goal_variant in Array(Dictionary(all_acts[act_index]).get("goals", [])):
			var goal: Dictionary = Dictionary(goal_variant).duplicate(true)
			goal["act"] = act_index
			var goal_id := str(goal.get("id", ""))
			if done.has(goal_id):
				continue
			if bool(goal.get("last", false)) and not _only_last_goals_open():
				continue
			if not _is_campaign_goal_done(goal):
				continue
			done.append(goal_id)
			campaign["done"] = done
			for reward_variant in Array(goal.get("reward", [])):
				var reward: Dictionary = reward_variant
				_grant_material(str(reward.get("type", "")), int(reward.get("quantity", 1)))
			campaign["unread"] = true
			campaign["done_unseen"] = int(campaign.get("done_unseen", 0)) + 1
			completed.append(goal)
			_ensure_story_deploy_entry()
			for line_variant in Array(goal.get("log", [])):
				var line: Dictionary = line_variant
				_add_story_entry(str(line.get("author", "")), str(line.get("text", "")))
		if get_current_act() == act_index:
			break
		_log_opened_acts()  # the next act opened: write its line and check it now
	if not completed.is_empty():
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
	return completed

## Adds to the table's card of that material, or makes one.
func _grant_material(material_type: String, quantity: int) -> void:
	if material_type.is_empty() or quantity <= 0:
		return
	for card_index in range(material_cards.size()):
		if str(Dictionary(material_cards[card_index]).get("type", "")) == material_type:
			material_cards[card_index]["quantity"] = maxi(int(material_cards[card_index].get("quantity", 0)), 0) + quantity
			return
	_add_material_card({"type": material_type, "quantity": quantity})

## For the journal's GOALS and NOW pages: the opened acts only (future acts
## stay hidden), with their goals and how many are done.
func get_campaign_view() -> Dictionary:
	if campaign.is_empty():
		campaign = _default_campaign()
	var done := _campaign_done()
	var current := get_current_act()
	var all_acts := CampaignGoalsData.acts()
	var acts_view: Array = []
	for act_index in range(mini(current + 1, all_acts.size())):
		var goals: Array = []
		var done_count := 0
		for goal in Array(Dictionary(all_acts[act_index]).get("goals", [])):
			var entry: Dictionary = Dictionary(goal).duplicate(true)
			entry["act"] = act_index
			entry["done"] = done.has(str(entry.get("id", "")))
			if bool(entry["done"]):
				done_count += 1
			goals.append(entry)
		acts_view.append({"index": act_index, "title": str(Dictionary(all_acts[act_index]).get("title", "")), "goals": goals, "done_count": done_count, "total": goals.size(), "opened": true})
	var first_open := get_first_open_goal()
	return {
		"acts": acts_view,
		"current_act": current,
		"done": done.duplicate(),
		"first_open": first_open,
		"complete": is_campaign_complete(),
		"unread": bool(campaign.get("unread", false)),
		"done_unseen": int(campaign.get("done_unseen", 0)),
	}

# --- Logbook -----------------------------------------------------------------

const STORY_PAGE_KEY := "__log__"

## This deployment's year: the first one is FIRST_DEPLOYMENT_YEAR, each later
## deployment a year on. Fixed once, in the run's campaign state.
func _get_story_year() -> int:
	if campaign.is_empty():
		campaign = _default_campaign()
	var year := int(campaign.get("log_year", 0))
	if year <= 0:
		var runs := {}
		for entry_variant in story_log:
			runs[str(Dictionary(entry_variant).get("run_id", ""))] = true
		runs.erase(active_run_id)
		year = StoryLogData.FIRST_DEPLOYMENT_YEAR + runs.size()
		campaign["log_year"] = year
	return year

## Day of the deployment, from the day timer.
func _get_story_day() -> int:
	return get_day()

func get_run_clock() -> float:
	return float(campaign.get("clock", 0.0))

func get_day() -> int:
	return maxi(int(campaign.get("day", 1)), 1)

## 0..1: how far the current day has run.
func get_day_progress() -> float:
	var day_start := float(get_day() - 1) * DAY_LENGTH_SECONDS
	return clampf((get_run_clock() - day_start) / DAY_LENGTH_SECONDS, 0.0, 1.0)

## Moves the run clock on by delta seconds of play. Every day that ends on the
## way is resolved (meals); returns one report per night.
func advance_run_clock(delta: float) -> Array:
	var nights: Array = []
	if delta <= 0.0 or not is_run_active():
		return nights
	if campaign.is_empty():
		campaign = _default_campaign()
	campaign["clock"] = get_run_clock() + delta
	while is_run_active() and get_run_clock() >= float(get_day()) * DAY_LENGTH_SECONDS:
		nights.append(_resolve_night())
		campaign["day"] = get_day() + 1
	if not nights.is_empty():
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
	return nights

# --- Night visitors -------------------------------------------------------------

## What the shelter gave off today, channel by channel (every leak added,
## before it fades). At night it decides whether something comes.
func _add_day_leaks(updates: Dictionary) -> void:
	if campaign.is_empty():
		campaign = _default_campaign()
	var totals: Dictionary = Dictionary(campaign.get("day_leaks", {}))
	for channel_variant in updates.keys():
		var amount := float(updates.get(channel_variant, 0.0))
		if amount > 0.0:
			var channel := str(channel_variant).strip_edges().to_lower()
			totals[channel] = float(totals.get(channel, 0.0)) + amount
	campaign["day_leaks"] = totals

func get_day_leaks() -> Dictionary:
	return Dictionary(campaign.get("day_leaks", {})).duplicate()

## How much each channel counts toward a visit, and what it is called.
static var VISIT_CHANNEL_WEIGHTS: Dictionary = BalanceData.table("night_visits.channel_weights")
const VISIT_CHANNEL_NAMES := {"trace": "your tracks", "heat": "the heat", "noise": "the noise", "waste": "the smell of waste"}
## Weighted leak total for a sure visit is beyond reach: chance = total / this.
static var VISIT_LEAK_SCALE: float = BalanceData.num("night_visits.leak_scale")
static var VISIT_MAX_CHANCE: float = BalanceData.num("night_visits.max_chance")

func get_night_visit_chance() -> float:
	var total := 0.0
	var day_leaks := get_day_leaks()
	for channel in VISIT_CHANNEL_WEIGHTS.keys():
		total += float(day_leaks.get(channel, 0.0)) * float(VISIT_CHANNEL_WEIGHTS[channel])
	return clampf(total / VISIT_LEAK_SCALE, 0.0, VISIT_MAX_CHANCE)

## At night: what the shelter gave off today may bring a creature or a machine
## from the valley, the nearer and the more drawn to that leak the likelier.
## Returns the enemy card (already on the table's list), or {}.
func _roll_night_visitor() -> Dictionary:
	var day_leaks := get_day_leaks()
	campaign["day_leaks"] = {}
	var chance := 0.0
	var strongest := ""
	var strongest_amount := 0.0
	var total := 0.0
	for channel in VISIT_CHANNEL_WEIGHTS.keys():
		var weighted := float(day_leaks.get(channel, 0.0)) * float(VISIT_CHANNEL_WEIGHTS[channel])
		total += weighted
		if weighted > strongest_amount:
			strongest_amount = weighted
			strongest = str(channel)
	chance = clampf(total / VISIT_LEAK_SCALE, 0.0, VISIT_MAX_CHANCE)
	if strongest.is_empty() or rng.randf() >= chance:
		return {}
	var capped := {}
	for channel in day_leaks.keys():
		capped[channel] = minf(float(day_leaks[channel]), ShelterLeakRulesData.MAX_VALUE)
	var shelter := get_shelter_position()
	var candidates: Array = []
	for site_variant in _ensure_valley():
		var site: Dictionary = site_variant
		if int(site.get("residents", 0)) <= 0:
			continue
		var distance := _site_position(site).distance_to(shelter)
		var encounter_def: Dictionary = Dictionary(LOCATION_ENCOUNTER_TABLES.get(str(site.get("type", "")), {}))
		for type_variant in Array(encounter_def.get("types", [])):
			var type_entry: Dictionary = type_variant
			var enemy_type := str(type_entry.get("type", ""))
			if enemy_type == "warden":
				continue
			if enemy_type in STRONG_RESIDENTS and (distance < STRONG_RESIDENT_MIN_DISTANCE or get_day() < STRONG_VISITOR_MIN_DAY):
				continue
			var pull := BalanceData.num("night_visits.resident_pull_base") + EncounterWeightRulesData.enemy_leak_encounter_bonus(enemy_type, capped) * BalanceData.num("night_visits.resident_pull_scale")
			candidates.append({
				"site_id": str(site.get("id", "")),
				"type": enemy_type,
				"weight": maxi(int(round(float(type_entry.get("weight", 1)) * pull * BalanceData.num("night_visits.resident_weight_scale") / (1.0 + distance))), 1),
			})
	if candidates.is_empty():
		return {}
	var pick := _roll_weighted_material_drop_entry(candidates)
	var visitor := _take_site_resident(str(pick.get("site_id", "")), "night_visit", str(pick.get("type", "")))
	if visitor.is_empty():
		return {}
	enemy_cards.append(visitor)
	bump_campaign_stat("night_visits")
	var card := visitor.duplicate(true)
	card["drawn_by"] = str(VISIT_CHANNEL_NAMES.get(strongest, strongest))
	return card

## Eats the first meal type in the list that is on the table; {} when none.
## Illness (#19): the operator can fall SICK at night from raw food, a weak
## body (low HP) or dirt (WASTE on the table). Sick, every night costs 1 HP
## and meals give half their energy, until a fed night of luck or MEDICINE.
static var RAW_MEAL_ILLNESS: Dictionary = BalanceData.table("illness.raw_meal_chance")
static var WEAK_BODY_HP: int = BalanceData.count("illness.weak_body_hp")
static var WEAK_BODY_ILLNESS: float = BalanceData.num("illness.weak_body_chance")
static var DIRT_ILLNESS_PER_WASTE: float = BalanceData.num("illness.dirt_per_waste")
static var ILLNESS_RECOVERY: float = BalanceData.num("illness.recovery")
## BARK TEA (#19): willow bark steeped cold overnight; drunk while sick it
## doubles tonight's chance of getting over it. It does not cure.
static var BARK_TEA_RECOVERY: float = BalanceData.num("illness.bark_tea_recovery")
## MOULD (#19): a WASTE pile left out this many nights grows a MOULD culture.
static var MOULD_NIGHTS: int = BalanceData.count("illness.mould_nights")
## Tests set this to a fixed roll (0..1); below 0, rolls are random.
var illness_roll_override := -1.0

func _illness_roll() -> float:
	return illness_roll_override if illness_roll_override >= 0.0 else rng.randf()

func is_operator_sick() -> bool:
	return bool(operator_state.get("sick", false))

## Tonight's chance of falling sick from the body and the table (not food):
## the WASTE left out through the day counts, not tonight's fresh scraps.
func get_illness_chance(waste_left_out: int = -1) -> float:
	if waste_left_out < 0:
		waste_left_out = _get_total_material_quantity("waste")
	var chance := DIRT_ILLNESS_PER_WASTE * float(waste_left_out)
	if int(operator_state.get("hp", 0)) <= WEAK_BODY_HP:
		chance += WEAK_BODY_ILLNESS
	return clampf(chance, 0.0, 1.0)

func _resolve_operator_illness_night(lines: Array[String], new_cards: Array, meal: Dictionary, was_sick: bool, waste_left_out: int) -> void:
	if str(operator_state.get("status", "")) == "dead" or int(operator_state.get("hp", 0)) <= 0:
		return
	var operator_name := str(operator_state.get("display_name", "OPERATOR"))
	if was_sick:
		var recovery := BARK_TEA_RECOVERY if bool(operator_state.get("tea", false)) else ILLNESS_RECOVERY
		operator_state["tea"] = false
		if not meal.is_empty() and _illness_roll() < recovery:
			operator_state["sick"] = false
			lines.append("%s is over the illness." % operator_name)
			return
		operator_state["hp"] = maxi(int(operator_state.get("hp", 0)) - 1, 0)
		lines.append("%s is sick: -1 HP" % operator_name)
		if int(operator_state.get("hp", 0)) <= 0:
			operator_state["status"] = "dead"
			_record_operator_death("illness")
			lines.append("%s died of the illness." % operator_name)
		else:
			new_cards.append({"alert": "%s is sick and lost 1 HP. MEDICINE cures it; rest and food may." % operator_name, "near": "operator", "title": "Sick"})
		return
	var cause := ""
	var meal_type := str(meal.get("type", ""))
	if RAW_MEAL_ILLNESS.has(meal_type) and _illness_roll() < float(RAW_MEAL_ILLNESS[meal_type]):
		cause = "the raw %s" % _default_material_display_name(meal_type).to_upper()
	elif _illness_roll() < get_illness_chance(waste_left_out):
		cause = "weakness" if int(operator_state.get("hp", 0)) <= WEAK_BODY_HP else "the dirt and the WASTE"
	if cause.is_empty():
		return
	operator_state["sick"] = true
	bump_campaign_stat("illnesses")
	lines.append("%s fell sick from %s." % [operator_name, cause])
	new_cards.append({"alert": "%s fell sick from %s. Each night costs 1 HP until it passes. MEDICINE cures it." % [operator_name, cause], "near": "operator", "title": "Sick"})

## MOULD (#19): a WASTE pile that lies out night after night goes mouldy.
## The pile keeps count; after MOULD_NIGHTS one WASTE becomes a MOULD culture.
## Thrown out (or used up) the pile is gone and the count with it.
func _resolve_mould_night(lines: Array[String], new_cards: Array, waste_left_out: int) -> void:
	if waste_left_out <= 0:
		return
	for index in range(material_cards.size()):
		var pile: Dictionary = material_cards[index]
		if str(pile.get("type", "")) != "waste":
			continue
		var nights := int(pile.get("mould_nights", 0)) + 1
		if nights < MOULD_NIGHTS:
			material_cards[index]["mould_nights"] = nights
			return
		material_cards[index]["mould_nights"] = 0
		consume_material_type_quantity("waste", 1)
		var mould := _add_material_to_stack("mould", 1)
		if not mould.is_empty():
			new_cards.append({"id": str(mould.get("id", "")), "near": "operator"})
		lines.append("The old WASTE went mouldy: +1 MOULD")
		return

## BARK TEA (#19): a STEEPING JAR of willow bark in cold water is tea by morning.
func _resolve_steeping_night(lines: Array[String], new_cards: Array) -> void:
	var jars := _get_total_material_quantity("steeping_jar")
	if jars <= 0:
		return
	consume_material_type_quantity("steeping_jar", jars)
	bump_campaign_stat("bark_tea_made", jars)
	var tea := _add_material_to_stack("bark_tea", jars)
	if not tea.is_empty():
		new_cards.append({"id": str(tea.get("id", "")), "near": "operator"})
	lines.append("The bark steeped overnight: +%d BARK TEA" % jars)

func _eat_meal(meals: Array) -> Dictionary:
	for meal_variant in meals:
		var meal: Dictionary = meal_variant
		if consume_material_type_quantity(str(meal.get("type", "")), 1) > 0:
			return meal
	return {}

## Closed nights (#13 goals): a night is closed when that day nobody went out
## (no trip on foot, forage or garden visit: operator_trips; no drone launch),
## and that night everyone ate and no culture starved. The streak and the
## best streak are campaign stats, so they survive saves.
var _night_culture_starved := false

func _record_closed_night(everyone_fed: bool) -> void:
	var stats: Dictionary = Dictionary(campaign.get("stats", {}))
	var trips := int(stats.get("operator_trips", 0))
	var launches := int(stats.get("drone_launches", 0))
	var went_out := trips > int(stats.get("day_start_trips", trips)) or launches > int(stats.get("day_start_launches", launches))
	var streak := 0 if went_out or not everyone_fed or _night_culture_starved else int(stats.get("closed_streak", 0)) + 1
	stats["closed_streak"] = streak
	stats["closed_nights_best"] = maxi(int(stats.get("closed_nights_best", 0)), streak)
	stats["day_start_trips"] = trips
	stats["day_start_launches"] = launches
	campaign["stats"] = stats
	_night_culture_starved = false

func _resolve_night() -> Dictionary:
	var day := get_day()
	var lines: Array[String] = []
	_night_culture_starved = false
	var everyone_fed := true
	var operator_name := str(operator_state.get("display_name", "OPERATOR"))
	var was_sick := is_operator_sick()
	var waste_left_out := _get_total_material_quantity("waste")
	var operator_meal := _eat_meal(OPERATOR_MEALS)
	var operator_hungry := operator_meal.is_empty()
	everyone_fed = not operator_hungry
	if operator_hungry:
		operator_state["hp"] = maxi(int(operator_state.get("hp", 0)) - 1, 0)
		lines.append("%s had nothing to eat: -1 HP" % operator_name)
		if int(operator_state.get("hp", 0)) <= 0:
			operator_state["status"] = "dead"
			_record_operator_death("starved")
			lines.append("%s starved." % operator_name)
	else:
		var max_energy_value := int(operator_state.get("max_energy", OPERATOR_MAX_ENERGY))
		var meal_energy := int(operator_meal.get("energy", 0))
		if was_sick:
			meal_energy = maxi(meal_energy / BalanceData.count("illness.sick_meal_divisor"), 1)  # a sick stomach keeps part
		operator_state["energy"] = mini(int(operator_state.get("energy", 0)) + meal_energy, max_energy_value)
		if int(operator_state.get("hp", 0)) > 0:
			operator_state["status"] = "active"
		lines.append("%s ate %s" % [operator_name, _default_material_display_name(str(operator_meal.get("type", ""))).to_upper()])
	var waste := 0 if operator_hungry else WASTE_PER_OPERATOR_MEAL
	var dogs_lost: Array[String] = []
	for dog_index in range(dog_cards.size() - 1, -1, -1):
		var dog_card: Dictionary = Dictionary(dog_cards[dog_index]).duplicate(true)
		var dog_name := str(dog_card.get("display_name", "DOG"))
		var dog_meal := _eat_meal(DOG_MEALS)
		if dog_meal.is_empty():
			everyone_fed = false
			dog_card["hp"] = maxi(int(dog_card.get("hp", 0)) - 1, 0)
			if int(dog_card.get("hp", 0)) <= 0:
				dog_cards.remove_at(dog_index)
				dogs_lost.append(str(dog_card.get("id", "")))
				lines.append("%s starved and ran off" % dog_name)
				continue
			lines.append("%s went hungry: -1 HP" % dog_name)
		else:
			waste += WASTE_PER_DOG_MEAL
			dog_card["energy"] = mini(int(dog_card.get("energy", 0)) + int(dog_meal.get("energy", 0)), int(dog_card.get("max_energy", DOG_MAX_ENERGY)))
		dog_cards[dog_index] = dog_card
	var new_cards: Array = []
	waste += _resolve_tanks_night(lines, new_cards)
	if waste > 0:
		var had_waste := _get_total_material_quantity("waste") > 0
		var waste_card := _add_material_to_stack("waste", waste)
		if not had_waste and not waste_card.is_empty():
			new_cards.append({"id": str(waste_card.get("id", "")), "near": "operator"})
	_resolve_mushroom_beds_night(lines, new_cards)
	_resolve_jars_night(lines, new_cards)
	_resolve_mould_night(lines, new_cards, waste_left_out)
	_resolve_steeping_night(lines, new_cards)
	_regrow_valley(day)
	_resolve_gardens_night(lines, new_cards)
	# WASTE on the table smells every night until something deals with it.
	var waste_on_table := _get_total_material_quantity("waste")
	if waste_on_table > 0:
		_add_day_leaks({"waste": float(waste_on_table) * WASTE_SMELL_PER_UNIT})
	_resolve_operator_illness_night(lines, new_cards, operator_meal, was_sick, waste_left_out)
	_record_closed_night(everyone_fed)
	var visitor := _roll_night_visitor()
	if not visitor.is_empty():
		lines.append("In the night: %s came to the shelter, drawn by %s" % [str(visitor.get("display_name", "something")).to_upper(), str(visitor.get("drawn_by", "the noise")).to_upper()])
	return {
		"day": day,
		"lines": lines,
		"operator_hungry": operator_hungry,
		"operator_sick": is_operator_sick(),
		"dogs_lost": dogs_lost,
		"food_left": count_food_for_days(),
		"visitor": visitor,
		"new_cards": new_cards,
	}

## WASTE (#13): meals and some cultures leave scraps as a real card. It smells
## at night (night visitors); thrown in the TRASH it smells once, outside.
static var WASTE_PER_OPERATOR_MEAL: int = BalanceData.count("waste.per_operator_meal")
static var WASTE_PER_DOG_MEAL: int = BalanceData.count("waste.per_dog_meal")
static var WASTE_SMELL_PER_UNIT: float = BalanceData.num("waste.smell_per_unit")
static var WASTE_TRASH_SMELL_PER_UNIT: float = BalanceData.num("waste.trash_smell_per_unit")

## Tanks at night (#13): a living culture eats every night (biomass from the
## feed slot, or one GROWTH MEDIUM per MEDIUM_NIGHTS nights). Fed, it works
## toward its recipe's output; unfed two nights in a row, it dies. Returns the
## WASTE the tanks left.
func _resolve_tanks_night(lines: Array[String], new_cards: Array) -> int:
	var waste := 0
	for tank_index in range(crafted_cards.size()):
		var tank: Dictionary = Dictionary(crafted_cards[tank_index]).duplicate(true)
		if str(tank.get("type", "")) != "tank":
			continue
		var slots := _normalize_saved_tank_slots(Dictionary(tank.get("tank_slots", {})))
		var culture: Dictionary = Dictionary(slots.get("culture", {})).duplicate(true)
		if culture.is_empty():
			continue
		var culture_type := str(culture.get("type", ""))
		var culture_name := _default_material_display_name(culture_type).to_upper()
		var diet := TankProcessRulesData.feed_for_culture(culture_type)
		var feed: Dictionary = Dictionary(slots.get("feed", {})).duplicate(true)
		var feed_ok := str(feed.get("type", "")) == diet and int(feed.get("quantity", 0)) > 0
		var fed := false
		if diet == "growth_medium":
			var left := int(tank.get("feed_nights_left", 0))
			if left <= 0 and feed_ok:
				feed["quantity"] = int(feed.get("quantity", 0)) - 1
				slots["feed"] = {} if int(feed.get("quantity", 0)) <= 0 else feed
				left = TankProcessRulesData.MEDIUM_NIGHTS
			if left > 0:
				left -= 1
				fed = true
			tank["feed_nights_left"] = left
		elif feed_ok:
			feed["quantity"] = int(feed.get("quantity", 0)) - 1
			slots["feed"] = {} if int(feed.get("quantity", 0)) <= 0 else feed
			fed = true
		elif diet in TankProcessRulesData.EATS_FROM_TABLE and consume_material_type_quantity(diet, 1) > 0:
			fed = true  # mushrooms take a scrap of WASTE off the table
		if not fed:
			var hunger := int(culture.get("hungry_nights", 0)) + 1
			var alert := ""
			if hunger >= TankProcessRulesData.STARVE_NIGHTS:
				slots["culture"] = {}
				tank["tank_nights"] = 0
				_night_culture_starved = true
				alert = "The %s starved: %d nights without %s." % [culture_name, hunger, _default_material_display_name(diet).to_upper()]
			else:
				culture["hungry_nights"] = hunger
				slots["culture"] = culture
				alert = "The %s went hungry and made nothing. Give it %s today or it dies tonight." % [culture_name, _default_material_display_name(diet).to_upper()]
			lines.append("Tank: " + alert)
			new_cards.append({"alert": alert, "near": "tank:%s" % str(tank.get("id", ""))})
			tank["tank_slots"] = slots
			crafted_cards[tank_index] = tank
			continue
		culture["hungry_nights"] = 0
		slots["culture"] = culture
		if culture_type in TankProcessRulesData.WASTE_CULTURES:
			waste += 1
		if TankProcessRulesData.FERTILISER_CULTURES.has(culture_type):
			var fertiliser_nights := int(tank.get("fertiliser_nights", 0)) + 1
			if fertiliser_nights >= int(TankProcessRulesData.FERTILISER_CULTURES[culture_type]):
				fertiliser_nights = 0
				var fertiliser := _add_material_card({"type": "fertiliser", "quantity": 1, "source_recipe_id": "tank_fertiliser"})
				if not fertiliser.is_empty():
					new_cards.append({"id": str(fertiliser.get("id", "")), "near": "tank:%s" % str(tank.get("id", ""))})
					lines.append("Tank: +1 FERTILISER")
			tank["fertiliser_nights"] = fertiliser_nights
		var spec := TankProcessRulesData.process_for_culture_and_recipe(slots)
		if spec.is_empty():
			tank["tank_nights"] = 0
		else:
			var needed := TankProcessRulesData.nights_for_process(str(spec.get("process_id", "")))
			var done := int(tank.get("tank_nights", 0)) + 1
			if done >= needed:
				done = 0
				var result_type := str(spec.get("result_type", ""))
				var made := _add_material_card({
					"type": result_type,
					"quantity": maxi(int(spec.get("quantity", 1)), 1),
					"source_recipe_id": str(spec.get("process_id", "")),
				})
				if not made.is_empty():
					new_cards.append({"id": str(made.get("id", "")), "near": "tank:%s" % str(tank.get("id", ""))})
					bump_campaign_stat("tank_batches")
					bump_campaign_stat("tank_%s" % result_type)
					lines.append("Tank: +%d %s" % [int(made.get("quantity", 1)), _default_material_display_name(result_type).to_upper()])
			tank["tank_nights"] = done
		tank["tank_slots"] = slots
		tank["tank_batch"] = {}
		crafted_cards[tank_index] = tank
	return waste

## Mushroom beds at night (#13): one feed (WASTE or biomass from its slot,
## or else one WASTE from the table) keeps the spawn fed for 3 nights. Fed,
## it works toward a flush every 2 nights: 1 MUSHROOMS, or 2 if it has BONE
## MEAL, which it eats one a flush. Unfed two nights in a row, the spawn dies.
func _resolve_mushroom_beds_night(lines: Array[String], new_cards: Array) -> void:
	var rules := MachineRulesData.spec("mushroom_bed")
	for bed_index in range(crafted_cards.size()):
		var bed: Dictionary = Dictionary(crafted_cards[bed_index]).duplicate(true)
		if str(bed.get("type", "")) != "mushroom_bed":
			continue
		var slots := MachineRulesData.normalize_slots("mushroom_bed", Dictionary(bed.get("tank_slots", {})))
		var culture: Dictionary = Dictionary(slots.get("culture", {})).duplicate(true)
		if culture.is_empty():
			continue
		var near := "tank:%s" % str(bed.get("id", ""))
		var feed: Dictionary = Dictionary(slots.get("feed", {})).duplicate(true)
		var feed_left := int(bed.get("feed_nights_left", 0))
		if feed_left <= 0:
			if int(feed.get("quantity", 0)) > 0:
				feed["quantity"] = int(feed.get("quantity", 0)) - 1
				slots["feed"] = {} if int(feed.get("quantity", 0)) <= 0 else feed
				feed_left = int(rules.get("feed_lasts", 1))
			elif consume_material_type_quantity(str(rules.get("eats_table", "waste")), 1) > 0:
				feed_left = int(rules.get("feed_lasts", 1))
		var fed := feed_left > 0
		bed["feed_nights_left"] = maxi(feed_left - 1, 0)
		if not fed:
			var hunger := int(culture.get("hungry_nights", 0)) + 1
			var alert := ""
			if hunger >= MachineRulesData.STARVE_NIGHTS:
				slots["culture"] = {}
				bed["tank_nights"] = 0
				_night_culture_starved = true
				alert = "The mushroom spawn died: %d nights without WASTE or BIOMASS." % hunger
			else:
				culture["hungry_nights"] = hunger
				slots["culture"] = culture
				alert = "The mushroom spawn went hungry. Give the bed WASTE or BIOMASS today or it dies tonight."
			lines.append("Mushroom bed: " + alert)
			new_cards.append({"alert": alert, "near": near, "title": "Mushroom bed"})
			bed["tank_slots"] = slots
			crafted_cards[bed_index] = bed
			continue
		culture["hungry_nights"] = 0
		slots["culture"] = culture
		var done := int(bed.get("tank_nights", 0)) + 1
		if done >= MachineRulesData.nights_needed("mushroom_bed"):
			done = 0
			# FERTILISER: eaten one a flush, for a bigger flush.
			var quantity := int(rules.get("output_quantity", 1))
			var fertiliser: Dictionary = Dictionary(slots.get("fertiliser", {})).duplicate(true)
			if int(fertiliser.get("quantity", 0)) > 0:
				fertiliser["quantity"] = int(fertiliser.get("quantity", 0)) - 1
				slots["fertiliser"] = {} if int(fertiliser.get("quantity", 0)) <= 0 else fertiliser
				quantity = int(rules.get("fertilised_quantity", quantity))
			var made := _add_material_card({"type": str(rules.get("output", "mushrooms")), "quantity": quantity, "source_recipe_id": "mushroom_bed"})
			if not made.is_empty():
				new_cards.append({"id": str(made.get("id", "")), "near": near})
				bump_campaign_stat("bed_flushes")
				lines.append("Mushroom bed: +%d MUSHROOMS" % int(made.get("quantity", 1)))
		bed["tank_nights"] = done
		bed["tank_slots"] = slots
		crafted_cards[bed_index] = bed

## FERMENTING JAR (#13): the only cooking. A BACTERIA starter in brine turns
## VEGETABLES or MUSHROOMS into PRESERVES overnight: a stronger meal that keeps
## and is safe to eat (no raw-food sickness). Not alive: nothing to feed.
func _resolve_jars_night(lines: Array[String], new_cards: Array) -> void:
	for jar_index in range(crafted_cards.size()):
		var jar: Dictionary = Dictionary(crafted_cards[jar_index]).duplicate(true)
		if str(jar.get("type", "")) != "fermenting_jar":
			continue
		var slots := MachineRulesData.normalize_slots("fermenting_jar", Dictionary(jar.get("tank_slots", {})))
		var culture: Dictionary = Dictionary(slots.get("culture", {}))
		var food: Dictionary = Dictionary(slots.get("food", {})).duplicate(true)
		var recipe := MachineRulesData.jar_recipe("fermenting_jar", str(culture.get("type", "")), str(food.get("type", "")))
		if recipe.is_empty() or int(food.get("quantity", 0)) < int(recipe.get("food_per_batch", 1)):
			jar["tank_nights"] = 0
			crafted_cards[jar_index] = jar
			continue
		var done := int(jar.get("tank_nights", 0)) + 1
		if done >= int(recipe.get("nights", 1)):
			done = 0
			food["quantity"] = int(food.get("quantity", 0)) - int(recipe.get("food_per_batch", 1))
			slots["food"] = {} if int(food.get("quantity", 0)) <= 0 else food
			var made := _add_material_card({"type": str(recipe.get("output", "preserves")), "quantity": int(recipe.get("quantity", 1)), "source_recipe_id": "fermenting_jar"})
			if not made.is_empty():
				new_cards.append({"id": str(made.get("id", "")), "near": "tank:%s" % str(jar.get("id", ""))})
				bump_campaign_stat("jar_batches")
				lines.append("Fermenting jar: +%d %s" % [int(made.get("quantity", 1)), _default_material_display_name(str(recipe.get("output", ""))).to_upper()])
		jar["tank_nights"] = done
		jar["tank_slots"] = slots
		crafted_cards[jar_index] = jar

func _get_jar_warning(jar: Dictionary) -> String:
	var slots := MachineRulesData.normalize_slots("fermenting_jar", Dictionary(jar.get("tank_slots", {})))
	var culture: Dictionary = Dictionary(slots.get("culture", {}))
	var food: Dictionary = Dictionary(slots.get("food", {}))
	if culture.is_empty():
		return "NEEDS BACTERIA"
	if food.is_empty():
		return "NEEDS FOOD"
	var recipe := MachineRulesData.jar_recipe("fermenting_jar", str(culture.get("type", "")), str(food.get("type", "")))
	if int(food.get("quantity", 0)) < int(recipe.get("food_per_batch", 1)):
		return "NEEDS %d %s" % [int(recipe.get("food_per_batch", 1)), _default_material_display_name(str(food.get("type", ""))).to_upper()]
	return ""

## How many nights the food on the table lasts for the operator and the dogs.
## Bone is dog food only; dogs eat rations when the bone runs out.
func count_food_for_days() -> int:
	var operator_meals := 0
	for meal_variant in OPERATOR_MEALS:
		operator_meals += _get_total_material_quantity(str(Dictionary(meal_variant).get("type", "")))
	var dogs := dog_cards.size()
	if dogs == 0:
		return operator_meals
	var bones := _get_total_material_quantity("bone")
	var days := 0
	while true:
		if operator_meals <= 0:
			break
		operator_meals -= 1
		var fed := 0
		while fed < dogs and bones > 0:
			bones -= 1
			fed += 1
		while fed < dogs and operator_meals > 0:
			operator_meals -= 1
			fed += 1
		days += 1
		if fed < dogs:
			break
	return days

func _add_story_entry(author: String, text: String) -> void:
	if text.is_empty():
		return
	var author_name := author if not author.is_empty() else str(operator_state.get("display_name", "OPERATOR"))
	story_log.append({
		"run_id": active_run_id,
		"year": _get_story_year(),
		"day": _get_story_day(),
		"author": author_name,
		"text": text,
	})
	story_unread = true

## Every deployment opens with its operator's landing line (runs saved before
## the logbook get theirs when they first write something).
func _ensure_story_deploy_entry() -> void:
	if active_run_id.is_empty():
		return
	for entry_variant in story_log:
		if str(Dictionary(entry_variant).get("run_id", "")) == active_run_id:
			return
	_get_story_year()
	story_log.append({
		"run_id": active_run_id,
		"year": int(campaign.get("log_year", StoryLogData.FIRST_DEPLOYMENT_YEAR)),
		"day": 1,
		"author": str(operator_state.get("display_name", "OPERATOR")),
		"text": StoryLogData.deploy_text(str(operator_state.get("profile_id", ""))),
	})
	story_unread = true

## For the journal's LOGBOOK pages: the prelude, then every deployment's lines.
func get_story_log_view() -> Dictionary:
	_ensure_story_deploy_entry()
	var lines: Array = []
	for prelude_variant in StoryLogData.PRELUDE:
		var prelude: Dictionary = prelude_variant
		lines.append({"date": str(prelude.get("date", "")), "author": str(prelude.get("author", "")), "text": str(prelude.get("text", "")), "current": false})
	for entry_variant in story_log:
		var entry: Dictionary = entry_variant
		lines.append({
			"date": "Y%d DAY %d" % [int(entry.get("year", 0)), int(entry.get("day", 1))],
			"author": str(entry.get("author", "")),
			"text": str(entry.get("text", "")),
			"current": str(entry.get("run_id", "")) == active_run_id and not active_run_id.is_empty(),
		})
	return {"lines": lines, "unread": story_unread}

func get_material_total(material_type: String) -> int:
	return _get_total_material_quantity(material_type)

func _get_direction_vector(facing: String) -> Vector2:
	match facing:
		"north":
			return Vector2(0, -1)
		"south":
			return Vector2(0, 1)
		"east":
			return Vector2(1, 0)
		"west":
			return Vector2(-1, 0)
		"northeast":
			return Vector2(1, -1)
		"southeast":
			return Vector2(1, 1)
		"southwest":
			return Vector2(-1, 1)
		"northwest":
			return Vector2(-1, -1)
		_:
			return Vector2.ZERO

func _rotate_facing(facing: String, amount: int) -> String:
	var facings := ["north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"]
	var current_index := facings.find(facing)
	if current_index == -1:
		current_index = 0
	return facings[posmod(current_index + amount, facings.size())]

func _is_inside_grid(position: Vector2) -> bool:
	return position.x >= 0 and position.x < grid_size.x and position.y >= 0 and position.y < grid_size.y

func _discover_at(position: Vector2):
	for object_index in range(outside_objects.size()):
		var object_entry: Dictionary = outside_objects[object_index]
		if Vector2(object_entry.get("position", Vector2(-1, -1))) != position:
			continue
		if bool(object_entry.get("discovered", false)):
			return
		outside_objects[object_index]["discovered"] = true
		return

func _queue_discovery_for_state(state: Dictionary, position: Vector2):
	for object_entry in outside_objects:
		if Vector2(object_entry.get("position", Vector2(-1, -1))) != position:
			continue
		if bool(object_entry.get("discovered", false)):
			return
		var object_id := str(object_entry.get("id", ""))
		if object_id.is_empty():
			return
		var pending_ids: Array = state.get("pending_discovery_ids", []).duplicate()
		if not pending_ids.has(object_id):
			pending_ids.append(object_id)
		state["pending_discovery_ids"] = pending_ids
		return

## A scan sees the valley's places within BUTTERFLY_SCAN_RADIUS; the nearer the
## surer: a place under the drone is always seen, the chance falls evenly to
## nothing just past the radius (0 steps 100%, 1 75%, 2 50%, 3 25%). Places
## seen become known when the drone comes home.
static var BUTTERFLY_SCAN_RADIUS: float = BalanceData.num("drones.butterfly_scan_radius")

static func butterfly_scan_chance(distance: float) -> float:
	return clampf(1.0 - distance / (BUTTERFLY_SCAN_RADIUS + 1.0), 0.0, 1.0)

func _queue_butterfly_scan_findings(state: Dictionary):
	var center := Vector2(state.get("outside_position", get_shelter_position()))
	var pending_cards: Array = Array(state.get("pending_location_cards", [])).duplicate(true)
	var pending_ids := {}
	for pending_variant in pending_cards:
		pending_ids[str(Dictionary(pending_variant).get("id", ""))] = true
	for site_variant in _ensure_valley():
		var site: Dictionary = site_variant
		if bool(site.get("discovered", false)) or pending_ids.has(str(site.get("id", ""))):
			continue
		var distance := _site_position(site).distance_to(center)
		if distance > BUTTERFLY_SCAN_RADIUS:
			continue
		if rng.randf() >= butterfly_scan_chance(distance):
			continue
		pending_cards.append(_site_card(site, "butterfly_scan", 1))
	state["pending_location_cards"] = pending_cards

# --- The valley ---------------------------------------------------------------

## Generates the valley the first time it is needed. A run saved before the
## valley existed keeps its known places where they are.
func _ensure_valley() -> Array:
	if not valley_sites.is_empty():
		return valley_sites
	var keep: Array = []
	for card_variant in location_cards:
		var card: Dictionary = card_variant
		keep.append({
			"type": str(card.get("type", "field")),
			"position": _vector_from_variant(card.get("position", {}), Vector2.ZERO),
			"id": str(card.get("id", "")),
			"display_name": str(card.get("display_name", "")),
			"image_seed": int(card.get("image_seed", 0)),
		})
	var raw := ValleyRulesData.generate(rng.randi(), grid_size, get_shelter_position(), keep)
	for entry_variant in raw:
		var entry: Dictionary = entry_variant
		var site_type := str(entry.get("type", "field"))
		var position: Vector2 = entry.get("position", Vector2.ZERO)
		var site_id := str(entry.get("id", ""))
		var site_name := str(entry.get("display_name", ""))
		if site_name.is_empty():
			site_name = _generate_markov_name(LOCATION_NAME_CORPUS, true)
		var site_seed := int(entry.get("image_seed", 0))
		if site_seed == 0:
			site_seed = rng.randi()
		var residents := int(ValleyRulesData.RESIDENTS.get(site_type, 1))
		valley_sites.append({
			"id": site_id if not site_id.is_empty() else "site_%d_%d" % [int(position.x), int(position.y)],
			"type": site_type,
			"display_name": site_name,
			"image_seed": site_seed,
			"position": _serialize_vector(position),
			"stock": ValleyRulesData.stock_for(Array(LOCATION_SCAVENGE_TABLES.get(site_type, [])), site_type),
			"residents": residents,
			"max_residents": residents,
			"warden": site_type == "tower",
			"discovered": not site_id.is_empty(),
		})
	for site_variant in valley_sites:
		_sync_site_card(Dictionary(site_variant))
	return valley_sites

func _site_position(site: Dictionary) -> Vector2:
	return _vector_from_variant(site.get("position", {}), Vector2.ZERO)

func _find_site_index(site_id: String) -> int:
	if site_id.is_empty():
		return -1
	var sites := _ensure_valley()
	for site_index in range(sites.size()):
		if str(Dictionary(sites[site_index]).get("id", "")) == site_id:
			return site_index
	return -1

func get_valley_site(site_id: String) -> Dictionary:
	var site_index := _find_site_index(site_id)
	if site_index < 0:
		return {}
	return Dictionary(valley_sites[site_index]).duplicate(true)

## The location card of a place, as the table shows it.
func _site_card(site: Dictionary, source: String, survey_level: int) -> Dictionary:
	var stock: Dictionary = Dictionary(site.get("stock", {}))
	var card := {
		"id": str(site.get("id", "")),
		"type": str(site.get("type", "field")),
		"display_name": str(site.get("display_name", "")),
		"image_seed": int(site.get("image_seed", 0)),
		"position": site.get("position", {}),
		"survey_level": survey_level,
		"source": source,
		"richness": ValleyRulesData.richness(stock),
		"depleted": ValleyRulesData.is_depleted(stock),
		"regrows": ValleyRulesData.has_renewable(stock),
		"living_left": ValleyRulesData.has_living_left(stock),
	}
	_apply_garden_card_fields(card, site)
	return card

## Copies a place's stock state onto its known location card.
func _sync_site_card(site: Dictionary) -> void:
	var stock: Dictionary = Dictionary(site.get("stock", {}))
	for card_index in range(location_cards.size()):
		var card: Dictionary = location_cards[card_index]
		if str(card.get("id", "")) != str(site.get("id", "")):
			continue
		card["richness"] = ValleyRulesData.richness(stock)
		card["depleted"] = ValleyRulesData.is_depleted(stock)
		card["regrows"] = ValleyRulesData.has_renewable(stock)
		card["living_left"] = ValleyRulesData.has_living_left(stock)
		_apply_garden_card_fields(card, site)
		location_cards[card_index] = card
		return

func _mark_site_discovered(site_id: String) -> void:
	var site_index := _find_site_index(site_id)
	if site_index >= 0:
		valley_sites[site_index]["discovered"] = true

## Known (discovered = true) or unknown places within radius of center.
func _sites_within(center: Vector2, radius: float, discovered: bool) -> Array:
	var found: Array = []
	for site_variant in _ensure_valley():
		var site: Dictionary = site_variant
		if bool(site.get("discovered", false)) != discovered:
			continue
		if _site_position(site).distance_to(center) <= radius:
			found.append(site)
	return found

## A creature leaves its place to follow someone home; {} when none lives
## there. The WARDEN leaves the tower only once.
func _take_site_resident(site_id: String, source: String, wanted_type: String = "") -> Dictionary:
	var site_index := _find_site_index(site_id)
	if site_index < 0:
		return {}
	var site: Dictionary = valley_sites[site_index]
	var site_type := str(site.get("type", ""))
	var encounter_def: Dictionary = Dictionary(LOCATION_ENCOUNTER_TABLES.get(site_type, {}))
	var types: Array = []
	var site_distance := _site_position(site).distance_to(get_shelter_position())
	if int(site.get("residents", 0)) > 0:
		for type_variant in Array(encounter_def.get("types", [])):
			var type_entry: Dictionary = type_variant
			var resident_type := str(type_entry.get("type", ""))
			if resident_type == "warden":
				continue
			# Big beasts keep away from the shelter at first.
			if resident_type in STRONG_RESIDENTS and site_distance < STRONG_RESIDENT_MIN_DISTANCE:
				continue
			types.append(type_entry)
	if bool(site.get("warden", false)):
		types.append({"type": "warden", "weight": 15})
	if types.is_empty():
		return {}
	var enemy_type := wanted_type
	if enemy_type in STRONG_RESIDENTS and site_distance < STRONG_RESIDENT_MIN_DISTANCE:
		return {}
	if enemy_type.is_empty():
		enemy_type = str(_roll_weighted_material_drop_entry(_get_leak_adjusted_encounter_entries(types)).get("type", ""))
	if enemy_type.is_empty():
		return {}
	if enemy_type == "warden":
		site["warden"] = false
	else:
		site["residents"] = int(site.get("residents", 0)) - 1
	valley_sites[site_index] = site
	return _build_enemy_card_for_type(enemy_type, source)

## Strong creatures live only this far from the shelter, and visit at night
## only from STRONG_VISITOR_MIN_DAY on, so the first days are survivable.
const STRONG_RESIDENTS := ["grizzly"]
static var STRONG_RESIDENT_MIN_DISTANCE: float = BalanceData.num("valley.strong_resident_min_distance")
static var STRONG_VISITOR_MIN_DAY: int = BalanceData.count("night_visits.strong_min_day")

## One night over the valley: living goods grow back, creatures come home.
func _regrow_valley(night: int) -> void:
	var sites := _ensure_valley()
	for site_index in range(sites.size()):
		valley_sites[site_index] = ValleyRulesData.regrow(Dictionary(sites[site_index]), night)
		_sync_site_card(Dictionary(valley_sites[site_index]))

func _get_location_card_at(position: Vector2) -> Dictionary:
	for location_card in location_cards:
		if _vector_from_variant(Dictionary(location_card).get("position", {}), Vector2(-1, -1)) == position:
			return location_card
	return {}

func _attempt_location_pickup(state: Dictionary) -> String:
	var mission_location_id := str(state.get("mission_location_id", ""))
	var mission_location_type := str(state.get("mission_location_type", ""))
	if mission_location_id.is_empty() or mission_location_type.is_empty():
		# No target was assigned (launched from the route table): picking up
		# on a discovered place makes that place the mission's target.
		var here := Vector2(state.get("outside_position", get_shelter_position()))
		var place := _get_location_card_at(here)
		if place.is_empty():
			return "PCK ignored: no known place here"
		mission_location_id = str(place.get("id", ""))
		mission_location_type = str(place.get("type", ""))
		state["mission_location_id"] = mission_location_id
		state["mission_location_type"] = mission_location_type
		state["mission_location_position"] = here
		state["mission_pickups"] = 0
		state["mission_pickup_attempts"] = 0
		state["mission_encounters"] = 0
	var mission_position := _vector_from_variant(state.get("mission_location_position", {}), get_shelter_position())
	var current_position := Vector2(state.get("outside_position", get_shelter_position()))
	if current_position != mission_position:
		return "PCK ignored: not at target"
	var pickup_attempts := int(state.get("mission_pickup_attempts", 0)) + 1
	state["mission_pickup_attempts"] = pickup_attempts
	var pending_drops: Array = Array(state.get("pending_salvage_drops", [])).duplicate(true)
	var message_parts: Array = ["PCK attempt %d at %s" % [pickup_attempts, mission_location_type.to_upper()]]
	# At a pond, field or nest a drone forages: the living stock comes first (#13).
	var prefer: Array = FORAGE_TYPES if mission_location_type in ValleyRulesData.LIVING_PLACES else []
	# The place may have turned into a garden (or back) since the launch.
	mission_location_type = str(get_valley_site(mission_location_id).get("type", mission_location_type))
	var harvest := _harvest_garden_by_drone(mission_location_id)
	if not harvest.is_empty():
		for drop in harvest:
			_add_pending_salvage_drop(pending_drops, drop)
		state["pending_salvage_drops"] = pending_drops
		state["mission_pickups"] = int(state.get("mission_pickups", 0)) + 1
		message_parts.append("harvested the GARDEN: %dx VEGETABLES, %dx SEEDS" % [int(Dictionary(harvest[0]).get("quantity", 0)), int(Dictionary(harvest[1]).get("quantity", 0))])
		var raider := _roll_location_encounter_card("garden", mission_location_id, FOOD_PICKUP_ENCOUNTER_BONUS)
		if not raider.is_empty():
			enemy_cards.append(raider)
			state["mission_encounters"] = int(state.get("mission_encounters", 0)) + 1
			message_parts.append("encounter %s" % str(raider.get("type", "hostile")).replace("_", " ").to_upper())
		return "; ".join(message_parts)
	var drop_entry := _roll_location_scavenge_drop(mission_location_type, pickup_attempts, mission_location_id, [], prefer)
	if not drop_entry.is_empty():
		_add_pending_salvage_drop(pending_drops, drop_entry)
		state["pending_salvage_drops"] = pending_drops
		state["mission_pickups"] = int(state.get("mission_pickups", 0)) + 1
		var drop_kind := str(drop_entry.get("kind", "material"))
		if drop_kind == "power":
			message_parts.append("found POWER UNIT")
		elif drop_kind in ["structure", "crafted", "equipment"]:
			message_parts.append("found %s" % str(drop_entry.get("display_name", drop_entry.get("result", "item"))).to_upper())
		else:
			message_parts.append("found %dx %s" % [
				maxi(int(drop_entry.get("quantity", 1)), 1),
				str(drop_entry.get("type", "material")).to_upper(),
			])
	elif ValleyRulesData.is_depleted(Dictionary(get_valley_site(mission_location_id).get("stock", {}))):
		message_parts.append("picked clean")
	else:
		message_parts.append("no salvage")
	# Food taken from a place draws its creatures (#13).
	var food_bonus := FOOD_PICKUP_ENCOUNTER_BONUS if str(drop_entry.get("type", "")) in FOOD_PICKUP_TYPES else 0.0
	var enemy_card := _roll_location_encounter_card(mission_location_type, mission_location_id, food_bonus)
	if not enemy_card.is_empty():
		enemy_cards.append(enemy_card)
		state["mission_encounters"] = int(state.get("mission_encounters", 0)) + 1
		message_parts.append("encounter %s" % str(enemy_card.get("type", "hostile")).replace("_", " ").to_upper())
	return "; ".join(message_parts)

func _add_pending_salvage_drop(pending_drops: Array, drop_entry: Dictionary) -> void:
	var drop_kind := str(drop_entry.get("kind", ""))
	if drop_kind == "material":
		var material_type := str(drop_entry.get("type", ""))
		for index in range(pending_drops.size()):
			if typeof(pending_drops[index]) != TYPE_DICTIONARY:
				continue
			var existing: Dictionary = Dictionary(pending_drops[index]).duplicate(true)
			if str(existing.get("kind", "")) != "material":
				continue
			if str(existing.get("type", "")) != material_type:
				continue
			existing["quantity"] = maxi(int(existing.get("quantity", 0)), 0) + maxi(int(drop_entry.get("quantity", 0)), 0)
			pending_drops[index] = existing
			return
	pending_drops.append(drop_entry.duplicate(true))

## A pickup at a place: only what its stock still holds, and finds thin out
## as the place empties.
## only_types: take only these (foraging); prefer_types: take these first
## while the place still holds any (a drone at a living place).
func _roll_location_scavenge_drop(location_type: String, pickup_attempts: int = 1, location_id: String = "", only_types: Array = [], prefer_types: Array = [], forced_chance: float = -1.0) -> Dictionary:
	var drop_table: Array = Array(LOCATION_SCAVENGE_TABLES.get(location_type, []))
	var site_index := _find_site_index(location_id)
	var stock: Dictionary = {}
	if site_index >= 0:
		stock = Dictionary(Dictionary(valley_sites[site_index]).get("stock", {}))
		drop_table = ValleyRulesData.available_entries(drop_table, stock)
	if not only_types.is_empty() or not prefer_types.is_empty():
		var wanted := only_types if not only_types.is_empty() else prefer_types
		var filtered: Array = []
		for entry in drop_table:
			if str(Dictionary(entry).get("type", "")) in wanted:
				filtered.append(entry)
		if not filtered.is_empty() or not only_types.is_empty():
			drop_table = filtered
	if drop_table.is_empty():
		return {}
	var scavenge := BalanceData.table("valley.scavenge")
	var base_chance := float(LOCATION_SCAVENGE_CHANCES.get(location_type, scavenge.default_chance))
	if site_index >= 0:
		base_chance *= float(scavenge.poor_floor) + float(scavenge.richness_share) * ValleyRulesData.richness(stock)
	var attempt_penalty := maxf(float(maxi(pickup_attempts - 1, 0)) * float(scavenge.attempt_penalty), 0.0)
	var success_chance := clampf(base_chance - attempt_penalty, float(scavenge.min_chance), float(scavenge.max_chance))
	if forced_chance >= 0.0:
		success_chance = forced_chance
	if rng.randf() > success_chance:
		return {}
	var drop_entry := _roll_weighted_material_drop_entry(drop_table)
	if drop_entry.is_empty():
		return {}
	if site_index >= 0:
		valley_sites[site_index]["stock"] = ValleyRulesData.take(stock, drop_entry)
		_sync_site_card(Dictionary(valley_sites[site_index]))
	var drop_kind := str(drop_entry.get("kind", "material"))
	if drop_kind == "power":
		return {
			"kind": "material",
			"type": "power_unit",
			"display_name": "Power Unit",
			"quantity": CHARGE_MACHINE_TRANSFER_UNITS,
			"source_location_type": location_type,
		}
	if drop_kind == "equipment":
		return {
			"kind": "equipment",
			"type": str(drop_entry.get("type", "")),
			"display_name": str(drop_entry.get("display_name", drop_entry.get("result", "Equipment"))),
			"result": str(drop_entry.get("result", "")),
			"source_location_type": location_type,
		}
	if drop_kind == "crafted":
		drop_kind = "structure"
	if drop_kind == "structure":
		return {
			"kind": "structure",
			"type": str(drop_entry.get("type", "")),
			"display_name": str(drop_entry.get("display_name", drop_entry.get("result", "Item"))),
			"result": str(drop_entry.get("result", "")),
			"source_location_type": location_type,
		}
	var material_type := str(drop_entry.get("type", ""))
	var quantity_min := maxi(int(drop_entry.get("quantity_min", 1)), 1)
	var quantity_max := maxi(int(drop_entry.get("quantity_max", quantity_min)), quantity_min)
	return {
		"kind": "material",
		"type": material_type,
		"display_name": material_type.replace("_", " ").capitalize(),
		"quantity": rng.randi_range(quantity_min, quantity_max),
		"source_location_type": location_type,
	}

func _roll_location_encounter_card(location_type: String, location_id: String, bonus: float = 0.0) -> Dictionary:
	var encounter_def: Dictionary = Dictionary(LOCATION_ENCOUNTER_TABLES.get(location_type, {}))
	if encounter_def.is_empty():
		return {}
	if rng.randf() > clampf(_get_location_encounter_chance(encounter_def) + bonus, 0.0, BalanceData.num("valley.encounter_max_chance")):
		return {}
	if _find_site_index(location_id) >= 0:
		return _take_site_resident(location_id, "location_scavenge:%s:%s" % [location_type, location_id])
	var enemy_entry := _roll_weighted_material_drop_entry(_get_leak_adjusted_encounter_entries(Array(encounter_def.get("types", []))))
	var enemy_type := str(enemy_entry.get("type", ""))
	if enemy_type.is_empty():
		return {}
	return _build_enemy_card_for_type(enemy_type, "location_scavenge:%s:%s" % [location_type, location_id])

func _get_location_encounter_chance(encounter_def: Dictionary) -> float:
	return EncounterWeightRulesData.location_encounter_chance(encounter_def, shelter_leaks)

func _get_leak_adjusted_encounter_entries(type_entries: Array) -> Array:
	return EncounterWeightRulesData.adjusted_entries(type_entries, shelter_leaks)

func _get_enemy_leak_weight_multiplier(enemy_type: String) -> float:
	return EncounterWeightRulesData.enemy_leak_weight_multiplier(enemy_type, shelter_leaks)

func _get_enemy_leak_encounter_bonus(enemy_type: String) -> float:
	return EncounterWeightRulesData.enemy_leak_encounter_bonus(enemy_type, shelter_leaks)

func _get_shelter_leak_ratio(channel: String) -> float:
	return ShelterLeakRulesData.ratio(shelter_leaks, channel)

func _build_enemy_card_for_type(enemy_type: String, source: String = "operator_scan") -> Dictionary:
	var enemy_def := _get_enemy_type_definition(enemy_type)
	return {
		"id": "enemy_%d_%d" % [int(Time.get_unix_time_from_system()), enemy_cards.size()],
		"type": enemy_type,
		"display_name": str(enemy_def.get("label", _default_enemy_display_name(enemy_type))),
		"threat_level": int(enemy_def.get("threat_level", 1)),
		"attack": int(enemy_def.get("attack", 1)),
		"armor": maxi(int(enemy_def.get("armor", 0)), 0),
		"hp": int(enemy_def.get("hp", 3)),
		"source": source,
	}

func _commit_pending_discoveries(state: Dictionary) -> int:
	var pending_ids: Array = state.get("pending_discovery_ids", []).duplicate()
	var discoveries := 0
	for object_id in pending_ids:
		for object_index in range(outside_objects.size()):
			var object_entry: Dictionary = outside_objects[object_index]
			if str(object_entry.get("id", "")) != str(object_id):
				continue
			if not bool(object_entry.get("discovered", false)):
				outside_objects[object_index]["discovered"] = true
				discoveries += 1
			break
	state["pending_discovery_ids"] = []
	var pending_location_cards: Array = Array(state.get("pending_location_cards", [])).duplicate(true)
	for pending_variant in pending_location_cards:
		if typeof(pending_variant) != TYPE_DICTIONARY:
			continue
		var pending_card: Dictionary = Dictionary(pending_variant).duplicate(true)
		var position_key := _serialize_vector(_vector_from_variant(pending_card.get("position", {}), Vector2.ZERO))
		var already_known := false
		for location_card in location_cards:
			if _serialize_vector(_vector_from_variant(location_card.get("position", {}), Vector2.ZERO)) == position_key:
				already_known = true
				break
		if already_known:
			continue
		location_cards.append(pending_card)
		_mark_site_discovered(str(pending_card.get("id", "")))
		discoveries += 1
		bump_campaign_stat("drone_places")
	state["pending_location_cards"] = []
	return discoveries

func _commit_pending_salvage(state: Dictionary) -> Dictionary:
	var pending_drops: Array = Array(state.get("pending_salvage_drops", [])).duplicate(true)
	var committed := 0
	var material_count := 0
	var power_count := 0
	var structure_count := 0
	var aggregated_materials := {}
	for drop_variant in pending_drops:
		if typeof(drop_variant) != TYPE_DICTIONARY:
			continue
		var drop_entry: Dictionary = Dictionary(drop_variant)
		var drop_kind := str(drop_entry.get("kind", ""))
		if drop_kind == "power":
			drop_kind = "material"
			drop_entry["type"] = "power_unit"
			drop_entry["display_name"] = "Power Unit"
			drop_entry["quantity"] = maxi(int(drop_entry.get("quantity", CHARGE_MACHINE_TRANSFER_UNITS)), 1)
		if drop_kind == "equipment":
			var equipment_card := _add_equipment_card({
				"type": str(drop_entry.get("type", "")),
				"display_name": str(drop_entry.get("display_name", drop_entry.get("result", "Equipment"))),
			})
			if equipment_card.is_empty():
				continue
			committed += 1
			structure_count += 1
			continue
		if drop_kind == "crafted":
			drop_kind = "structure"
		if drop_kind == "structure":
			var crafted_card := {
				"id": "structure_%d_%d" % [int(Time.get_unix_time_from_system()), crafted_cards.size()],
				"type": str(drop_entry.get("type", "")),
				"display_name": str(drop_entry.get("display_name", drop_entry.get("result", "Item"))),
				"result": str(drop_entry.get("result", "Crafted Item")),
				"recipe_id": "",
				"formula": "",
				"stored_cards": [],
			}
			crafted_cards.append(crafted_card)
			committed += 1
			structure_count += 1
			continue
		if drop_kind != "material":
			continue
		var material_type := str(drop_entry.get("type", ""))
		if material_type.is_empty():
			continue
		if not aggregated_materials.has(material_type):
			aggregated_materials[material_type] = {
				"type": material_type,
				"display_name": str(drop_entry.get("display_name", material_type.replace("_", " ").capitalize())),
				"quantity": 0,
				"source_location_type": str(drop_entry.get("source_location_type", "")),
			}
		var aggregate_entry: Dictionary = Dictionary(aggregated_materials[material_type]).duplicate(true)
		aggregate_entry["quantity"] = maxi(int(aggregate_entry.get("quantity", 0)), 0) + maxi(int(drop_entry.get("quantity", 1)), 1)
		aggregated_materials[material_type] = aggregate_entry
	for material_type in aggregated_materials.keys():
		var aggregate_entry: Dictionary = Dictionary(aggregated_materials[material_type]).duplicate(true)
		if _append_material_card(aggregate_entry):
			committed += 1
			material_count += 1
	state["pending_salvage_drops"] = []
	if committed > 0:
		bump_campaign_stat("salvage_hauls")
	return {
		"count": committed,
		"materials": material_count,
		"power_units": power_count,
		"structures": structure_count,
	}

func _append_material_card(material_entry: Dictionary) -> bool:
	return not _add_material_card(material_entry).is_empty()

func _build_mission_summary(state: Dictionary, status: String, discoveries: int, salvage: Dictionary = {}) -> String:
	var bot_name := _bot_display_name(_get_bot_index_from_state(state))
	match status:
		"returned":
			var summary_parts: Array = []
			if discoveries > 0:
				var noun := "discovery" if discoveries == 1 else "discoveries"
				summary_parts.append("%d new %s" % [discoveries, noun])
			var salvage_count := int(salvage.get("count", 0))
			if salvage_count > 0:
				var salvage_noun := "salvage item" if salvage_count == 1 else "salvage items"
				summary_parts.append("%d %s" % [salvage_count, salvage_noun])
			if not summary_parts.is_empty():
				return "%s returned with %s" % [bot_name, " and ".join(summary_parts)]
			return "%s returned with no new discoveries" % bot_name
		"stranded":
			return "%s stranded in the field" % bot_name
		"halted":
			return "%s halted in the field" % bot_name
		_:
			return "%s %s" % [bot_name, status]

func _get_bot_index_from_state(state: Dictionary) -> int:
	var bot_id := str(state.get("id", ""))
	for bot_index in range(bot_loadouts.size()):
		if str(bot_loadouts[bot_index].get("id", "")) == bot_id:
			return bot_index
	return -1

func _apply_saved_bot_entry(bot_index: int, bot_entry: Dictionary):
	bot_loadouts[bot_index]["drone_type"] = _normalize_drone_type(str(bot_entry.get("drone_type", str(bot_loadouts[bot_index].get("drone_type", "")))))
	bot_loadouts[bot_index]["loaded_cartridge_id"] = str(bot_entry.get("loaded_cartridge_id", ""))
	if bot_entry.has("engine"):
		bot_loadouts[bot_index]["engine"] = EngineRules.normalize_engine(bot_entry.get("engine", {}))
	else:
		# Saved before engines (#18): keep its loops working with a LOOP ENGINE.
		var legacy_tapes: Array = []
		if not str(bot_entry.get("loaded_cartridge_id", "")).is_empty():
			legacy_tapes.append(str(bot_entry.get("loaded_cartridge_id", "")))
		bot_loadouts[bot_index]["engine"] = EngineRules.make_engine("loop", legacy_tapes)
	bot_loadouts[bot_index]["tape_ptrs"] = Array(bot_entry.get("tape_ptrs", [])).duplicate()
	bot_loadouts[bot_index]["tape_accs"] = Array(bot_entry.get("tape_accs", [])).duplicate()
	bot_loadouts[bot_index]["active_tape"] = int(bot_entry.get("active_tape", 0))
	_sync_engine_tape_alias(bot_loadouts[bot_index])
	bot_loadouts[bot_index]["combat_ptr"] = int(bot_entry.get("combat_ptr", 0))
	var saved_power_charge := int(bot_entry.get("power_charge", bot_entry.get("wound_energy", 0)))
	var saved_max_power := int(bot_entry.get("max_power_charge", bot_entry.get("max_wound_energy", BOT_POWER_CAPACITY)))
	if saved_max_power < BOT_POWER_CAPACITY and saved_power_charge > 0:
		saved_max_power = BOT_POWER_CAPACITY
	saved_max_power = maxi(saved_max_power, BOT_POWER_CAPACITY)
	saved_power_charge = clampi(saved_power_charge, 0, saved_max_power)
	bot_loadouts[bot_index]["power_charge"] = saved_power_charge
	bot_loadouts[bot_index]["power_card_count"] = maxi(int(bot_entry.get("power_card_count", ceili(float(saved_power_charge) / float(BOT_POWER_CAPACITY)))), 0)
	bot_loadouts[bot_index]["max_power_charge"] = saved_max_power
	bot_loadouts[bot_index]["installed_power_slot_index"] = int(bot_entry.get("installed_power_slot_index", -1))
	bot_loadouts[bot_index]["outside_status"] = str(bot_entry.get("outside_status", "cabinet"))
	bot_loadouts[bot_index]["outside_position"] = _vector_from_variant(bot_entry.get("outside_position", {}), get_shelter_position())
	bot_loadouts[bot_index]["outside_facing"] = str(bot_entry.get("outside_facing", START_FACING))
	bot_loadouts[bot_index]["outside_acc"] = int(bot_entry.get("outside_acc", 0))
	bot_loadouts[bot_index]["outside_ptr"] = int(bot_entry.get("outside_ptr", 0))
	bot_loadouts[bot_index]["outside_trail"] = _vector_array_from_variant(bot_entry.get("outside_trail", []))
	bot_loadouts[bot_index]["predicted_trail"] = _vector_array_from_variant(bot_entry.get("predicted_trail", []))
	bot_loadouts[bot_index]["pending_discovery_ids"] = bot_entry.get("pending_discovery_ids", []).duplicate()
	bot_loadouts[bot_index]["pending_location_cards"] = _normalize_saved_location_cards(Array(bot_entry.get("pending_location_cards", [])))
	bot_loadouts[bot_index]["mission_location_id"] = str(bot_entry.get("mission_location_id", ""))
	bot_loadouts[bot_index]["mission_location_type"] = str(bot_entry.get("mission_location_type", ""))
	bot_loadouts[bot_index]["mission_location_position"] = _vector_from_variant(bot_entry.get("mission_location_position", {}), get_shelter_position())
	bot_loadouts[bot_index]["pending_salvage_drops"] = Array(bot_entry.get("pending_salvage_drops", [])).duplicate(true)
	bot_loadouts[bot_index]["mission_pickups"] = maxi(int(bot_entry.get("mission_pickups", 0)), 0)
	bot_loadouts[bot_index]["mission_pickup_attempts"] = maxi(int(bot_entry.get("mission_pickup_attempts", 0)), 0)
	bot_loadouts[bot_index]["mission_encounters"] = maxi(int(bot_entry.get("mission_encounters", 0)), 0)
	bot_loadouts[bot_index]["activity_tick"] = maxi(int(bot_entry.get("activity_tick", 0)), 0)
	bot_loadouts[bot_index]["activity_log"] = Array(bot_entry.get("activity_log", [])).duplicate(true)
	bot_loadouts[bot_index]["last_mission_summary"] = str(bot_entry.get("last_mission_summary", ""))
	bot_loadouts[bot_index]["equipment_slots"] = _normalize_equipment_slots(Array(bot_entry.get("equipment_slots", [])))
	_sync_power_card_count(bot_loadouts[bot_index])

func _normalize_loaded_bot_states() -> bool:
	var changed := false
	for bot_index in range(bot_loadouts.size()):
		var bot_state: Dictionary = bot_loadouts[bot_index].duplicate(true)
		var loaded_id := str(bot_state.get("loaded_cartridge_id", ""))
		var has_cartridge := loaded_id.is_empty() == false and not get_bot_loaded_cartridge(bot_index).is_empty()
		var outside_status := str(bot_state.get("outside_status", "cabinet"))
		var at_shelter := Vector2(bot_state.get("outside_position", get_shelter_position())) == get_shelter_position()
		if not has_cartridge and not loaded_id.is_empty():
			bot_state["loaded_cartridge_id"] = ""
			bot_state["combat_ptr"] = 0
			changed = true
		if outside_status == "active" and not has_cartridge:
			if at_shelter:
				bot_state["outside_status"] = "returned"
				_clear_bot_mission_state(bot_state)
				bot_state["last_mission_summary"] = "%s reset at shelter" % _bot_display_name(bot_index)
			else:
				_set_terminal_status(bot_state, "halted", false)
			changed = true
		elif outside_status == "active" and at_shelter and not str(bot_state.get("mission_location_id", "")).is_empty():
			var trail: Array = Array(bot_state.get("outside_trail", []))
			var did_progress := trail.size() > 1 or int(bot_state.get("mission_pickup_attempts", 0)) > 0 or int(bot_state.get("mission_pickups", 0)) > 0
			if did_progress:
				_set_terminal_status(bot_state, "halted", true)
				changed = true
		bot_loadouts[bot_index] = bot_state
	return changed

func _apply_saved_outside_objects(object_data: Array):
	var defaults := {}
	for object_entry in outside_objects:
		defaults[str(object_entry.get("id", ""))] = object_entry
	for entry in object_data:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var object_id := str(entry.get("id", ""))
		if not defaults.has(object_id):
			continue
		var target: Dictionary = defaults[object_id]
		target["type"] = str(entry.get("type", target.get("type", "")))
		target["position"] = _vector_from_variant(entry.get("position", {}), Vector2(target.get("position", get_shelter_position())))
		target["discovered"] = bool(entry.get("discovered", false))
		defaults[object_id] = target
	outside_objects.clear()
	for key in defaults.keys():
		outside_objects.append(defaults[key])

func _serialize_bot_loadouts() -> Array:
	var data: Array = []
	for bot in bot_loadouts:
		data.append({
			"id": str(bot.get("id", "")),
			"drone_type": str(bot.get("drone_type", "")),
			"loaded_cartridge_id": str(bot.get("loaded_cartridge_id", "")),
			"engine": EngineRules.normalize_engine(bot.get("engine", {})),
			"tape_ptrs": Array(bot.get("tape_ptrs", [])).duplicate(),
			"tape_accs": Array(bot.get("tape_accs", [])).duplicate(),
			"active_tape": int(bot.get("active_tape", 0)),
			"combat_ptr": int(bot.get("combat_ptr", 0)),
			"power_charge": int(bot.get("power_charge", 0)),
			"power_card_count": int(bot.get("power_card_count", 0)),
			"max_power_charge": int(bot.get("max_power_charge", BOT_POWER_CAPACITY)),
			"installed_power_slot_index": int(bot.get("installed_power_slot_index", -1)),
			"outside_status": str(bot.get("outside_status", "cabinet")),
			"outside_position": _serialize_vector(Vector2(bot.get("outside_position", get_shelter_position()))),
			"outside_facing": str(bot.get("outside_facing", START_FACING)),
			"outside_acc": int(bot.get("outside_acc", 0)),
			"outside_ptr": int(bot.get("outside_ptr", 0)),
			"outside_trail": _serialize_vector_array(bot.get("outside_trail", [])),
			"predicted_trail": _serialize_vector_array(bot.get("predicted_trail", [])),
			"pending_discovery_ids": bot.get("pending_discovery_ids", []).duplicate(),
			"pending_location_cards": Array(bot.get("pending_location_cards", [])).duplicate(true),
			"mission_location_id": str(bot.get("mission_location_id", "")),
			"mission_location_type": str(bot.get("mission_location_type", "")),
			"mission_location_position": _serialize_vector(Vector2(bot.get("mission_location_position", get_shelter_position()))),
			"pending_salvage_drops": Array(bot.get("pending_salvage_drops", [])).duplicate(true),
			"mission_pickups": maxi(int(bot.get("mission_pickups", 0)), 0),
			"mission_pickup_attempts": maxi(int(bot.get("mission_pickup_attempts", 0)), 0),
			"mission_encounters": maxi(int(bot.get("mission_encounters", 0)), 0),
			"activity_tick": maxi(int(bot.get("activity_tick", 0)), 0),
			"activity_log": Array(bot.get("activity_log", [])).duplicate(true),
			"last_mission_summary": str(bot.get("last_mission_summary", "")),
			"equipment_slots": _normalize_equipment_slots(Array(bot.get("equipment_slots", []))),
		})
	return data

func _normalize_drone_type(drone_type: String) -> String:
	var normalized := str(drone_type).strip_edges().to_lower()
	if DRONE_TYPE_DEFS.has(normalized):
		return normalized
	return str(START_BOT_TYPES[0])

func get_drone_type_definition(drone_type: String) -> Dictionary:
	var normalized := _normalize_drone_type(drone_type)
	return Dictionary(DRONE_TYPE_DEFS.get(normalized, {})).duplicate(true)

func get_research_drone_types() -> Array:
	var drone_types: Array = []
	for drone_type_variant in DRONE_TYPE_DEFS.keys():
		drone_types.append(str(drone_type_variant))
	drone_types.sort()
	return drone_types

func get_bot_drone_type(bot_index: int) -> String:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return _normalize_drone_type("")
	return _normalize_drone_type(str(bot_loadouts[bot_index].get("drone_type", "")))

func get_bot_display_name(bot_index: int) -> String:
	return _bot_display_name(bot_index)

func _add_bot_loadout_entry(drone_type: String) -> Dictionary:
	var next_index := bot_loadouts.size()
	var bot_entry := _default_bot_state(next_index, drone_type)
	bot_loadouts.append(bot_entry)
	_refresh_bot_predictions()
	return {
		"kind": "drone",
		"bot_index": next_index,
		"drone_type": str(bot_entry.get("drone_type", _normalize_drone_type(drone_type))),
		"display_name": _bot_display_name(next_index),
	}

func _serialize_outside_objects() -> Array:
	var data: Array = []
	for object_entry in outside_objects:
		data.append({
			"id": str(object_entry.get("id", "")),
			"type": str(object_entry.get("type", "")),
			"position": _serialize_vector(Vector2(object_entry.get("position", Vector2.ZERO))),
			"discovered": bool(object_entry.get("discovered", false)),
		})
	return data

func _normalize_saved_location_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var location_type := str(entry.get("type", "site"))
		result.append({
			"id": str(entry.get("id", "")),
			"type": location_type,
			"display_name": str(entry.get("display_name", _default_location_display_name(location_type))),
			"image_seed": int(entry.get("image_seed", entry.get("seed", rng.randi()))),
			"position": _serialize_vector(_vector_from_variant(entry.get("position", {}), Vector2.ZERO)),
			"survey_level": maxi(int(entry.get("survey_level", 1)), 1),
			"source": str(entry.get("source", "operator_scan")),
			"richness": float(entry.get("richness", 1.0)),
			"depleted": bool(entry.get("depleted", false)),
			"regrows": bool(entry.get("regrows", false)),
			"living_left": bool(entry.get("living_left", false)),
		})
		if location_type == "garden":
			result[-1]["garden"] = Dictionary(entry.get("garden", {})).duplicate(true)
	return result

func _normalize_saved_captive_enemy(entry: Dictionary) -> Dictionary:
	if entry.is_empty():
		return {}
	var enemy_type := str(entry.get("type", "hostile_creature"))
	var enemy_def := _get_enemy_type_definition(enemy_type)
	var threat := maxi(int(entry.get("threat_level", int(enemy_def.get("threat_level", 1)))), 1)
	return {
		"id": str(entry.get("id", "enemy_%d" % int(Time.get_unix_time_from_system()))),
		"type": enemy_type,
		"display_name": str(entry.get("display_name", str(enemy_def.get("label", _default_enemy_display_name(enemy_type))))),
		"threat_level": threat,
		"attack": maxi(int(entry.get("attack", int(enemy_def.get("attack", threat)))), 1),
		"armor": maxi(int(entry.get("armor", int(enemy_def.get("armor", 0)))), 0),
		"hp": maxi(int(entry.get("hp", int(enemy_def.get("hp", 3 + threat)))), 1),
		"source": str(entry.get("source", "operator_scan")),
	}

func _normalize_saved_enemy_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var enemy_type := str(entry.get("type", "hostile_creature"))
		var enemy_def := _get_enemy_type_definition(enemy_type)
		var threat := maxi(int(entry.get("threat_level", int(enemy_def.get("threat_level", 1)))), 1)
		result.append({
			"id": str(entry.get("id", "")),
			"type": enemy_type,
			"display_name": str(entry.get("display_name", str(enemy_def.get("label", _default_enemy_display_name(enemy_type))))),
			"threat_level": threat,
			"attack": maxi(int(entry.get("attack", int(enemy_def.get("attack", threat)))), 1),
			"armor": maxi(int(entry.get("armor", int(enemy_def.get("armor", 0)))), 0),
			"hp": maxi(int(entry.get("hp", int(enemy_def.get("hp", 3 + threat)))), 1),
			"source": str(entry.get("source", "operator_scan")),
		})
	return result

func _normalize_saved_dog_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		result.append(_default_dog_card(Dictionary(entry)))
	return result

func _normalize_saved_material_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var material_type := str(entry.get("type", "metal"))
		var display_name := str(entry.get("display_name", _default_material_display_name(material_type)))
		if MachineRulesData.LEGACY_MATERIAL_TYPES.has(material_type):
			material_type = str(MachineRulesData.LEGACY_MATERIAL_TYPES[material_type])
			display_name = _default_material_display_name(material_type)
		var normalized_material := {
			"id": str(entry.get("id", "")),
			"type": material_type,
			"display_name": display_name,
			"quantity": maxi(int(entry.get("quantity", 1)), 1),
			"source_enemy_type": str(entry.get("source_enemy_type", "")),
		}
		if int(entry.get("hungry_nights", 0)) > 0:
			normalized_material["hungry_nights"] = int(entry.get("hungry_nights", 0))
		if int(entry.get("mould_nights", 0)) > 0:
			normalized_material["mould_nights"] = int(entry.get("mould_nights", 0))
		result.append(normalized_material)
	return result

func _normalize_saved_equipment_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var equipment_type := str(entry.get("type", ""))
		var renamed := EngineRules.LEGACY_CARD_TYPES.has(equipment_type)
		equipment_type = str(EngineRules.LEGACY_CARD_TYPES.get(equipment_type, equipment_type))
		var spec := _get_equipment_type_spec(equipment_type)
		if spec.is_empty():
			continue
		var normalized_card := {
			"id": str(entry.get("id", "")),
			"type": equipment_type,
			"display_name": str(spec.get("display_name", "")) if renamed else str(entry.get("display_name", spec.get("display_name", _get_equipment_display_name(equipment_type)))),
			"stats": Dictionary(spec.get("stats", {})).duplicate(true),
		}
		if EngineRules.is_engine_card_type(equipment_type):
			var engine_record := EngineRules.normalize_engine(entry.get("engine", {}))
			if str(engine_record.get("type", "")) != EngineRules.tier_of_card_type(equipment_type):
				engine_record = EngineRules.make_engine(EngineRules.tier_of_card_type(equipment_type))
			normalized_card["engine"] = engine_record
		result.append(normalized_card)
	return result

## Recipes taken out of the game (#13): produce from a place is collected by
## going there (on foot or by drone), never crafted at home. Saved blueprints
## of them turn back into PAPER; crafting refuses them.
## mushrooms_biomass: MUSHROOMS + GROWTH MEDIUM made 1 BIOMASS from 2 (#13).
const RETIRED_RECIPE_IDS := ["pond_algae", "pond_mushrooms", "field_fiber", "mushrooms_biomass"]
var _retired_blueprints_found := 0

func _normalize_saved_blueprint_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var recipe_id := str(entry.get("recipe_id", ""))
		if recipe_id in RETIRED_RECIPE_IDS:
			_retired_blueprints_found += 1
			continue
		var live_recipe := _get_loaded_recipe_by_id(recipe_id)
		var result_name := str(entry.get("result", "Blueprint")).to_upper()
		var formula := str(entry.get("formula", ""))
		var formula_parts: Array = _sanitize_recipe_parts(Array(entry.get("formula_parts", [])).duplicate(true))
		if not live_recipe.is_empty():
			result_name = str(live_recipe.get("result", result_name)).to_upper()
			formula_parts = _sanitize_recipe_parts(Array(live_recipe.get("formula_parts", formula_parts)).duplicate(true))
		elif formula_parts.is_empty():
			formula_parts = _sanitize_recipe_parts(_formula_parts_from_formula_string(formula))
		formula_parts = _normalize_recipe_result_parts(result_name, formula_parts)
		result.append({
			"id": str(entry.get("id", "")),
			"recipe_id": recipe_id,
			"result": result_name,
			"formula": "%s = %s" % [result_name, _join_formula_parts(formula_parts)],
			"formula_parts": formula_parts,
			"subject_key": str(entry.get("subject_key", "")),
		})
	return result

func _normalize_saved_crafted_cards(cards: Array) -> Array:
	var result: Array = []
	for entry in cards:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var result_name := str(entry.get("result", "Crafted Item"))
		var result_type := str(entry.get("type", _result_name_to_type(result_name.to_upper())))
		result.append({
			"id": str(entry.get("id", "")),
			"type": result_type,
			"display_name": str(entry.get("display_name", result_name)),
			"result": result_name,
			"recipe_id": str(entry.get("recipe_id", "")),
			"formula": str(entry.get("formula", "")),
			"stored_cards": _normalize_saved_storage_entries(Array(entry.get("stored_cards", []))),
			# Tanks run by nights (#13): a running seconds batch does not carry over.
			"tank_batch": {},
			"tank_nights": maxi(int(entry.get("tank_nights", 0)), 0),
			"feed_nights_left": maxi(int(entry.get("feed_nights_left", 0)), 0),
			"fertiliser_nights": maxi(int(entry.get("fertiliser_nights", 0)), 0),
			"tank_slots": MachineRulesData.normalize_slots(result_type, Dictionary(entry.get("tank_slots", {}))),
			"captive_enemy": _normalize_saved_captive_enemy(Dictionary(entry.get("captive_enemy", {}))),
	})
	return result

func _normalize_saved_table_cards(structure_entries: Array, mechanism_entries: Array) -> Dictionary:
	var merged: Array = []
	var seen_ids := {}
	var normalized_legacy := false
	for entry_variant in _normalize_saved_crafted_cards(mechanism_entries):
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = Dictionary(entry_variant).duplicate(true)
		if not _is_mechanism_card_type(str(entry.get("type", ""))):
			normalized_legacy = true
			continue
		var entry_id := str(entry.get("id", ""))
		if entry_id.is_empty() or seen_ids.has(entry_id):
			normalized_legacy = true
			continue
		seen_ids[entry_id] = true
		merged.append(entry)
	for entry_variant in _normalize_saved_crafted_cards(structure_entries):
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = Dictionary(entry_variant).duplicate(true)
		var entry_id := str(entry.get("id", ""))
		if entry_id.is_empty():
			normalized_legacy = true
			continue
		var is_mechanism := _is_mechanism_card_type(str(entry.get("type", "")))
		if seen_ids.has(entry_id):
			normalized_legacy = true
			continue
		if is_mechanism:
			normalized_legacy = true
		seen_ids[entry_id] = true
		merged.append(entry)
	return {
		"cards": merged,
		"normalized_legacy": normalized_legacy,
	}

func _normalize_structure_subject_key(subject_key: String) -> String:
	var normalized := subject_key.strip_edges()
	if normalized == "structure_tank":
		return "mechanism_tank"
	if normalized == "structure_leak_detector":
		return "mechanism_leak_detector"
	if normalized.begins_with("crafted_"):
		var legacy_type := normalized.substr("crafted_".length(), normalized.length() - "crafted_".length())
		return "mechanism_%s" % legacy_type if _is_mechanism_card_type(legacy_type) else "structure_%s" % legacy_type
	return normalized

func _normalize_structure_subject_kind(subject_kind: String) -> String:
	var normalized := subject_kind.strip_edges()
	if normalized == "mechanism":
		return "mechanism"
	return "structure" if normalized == "crafted" else normalized

func _normalize_legacy_subject_key(subject_key: String) -> String:
	var normalized := _normalize_structure_subject_key(subject_key)
	if normalized == "resource_spring_charge":
		return "material_power_unit"
	return normalized

func _normalize_legacy_subject_kind(subject_kind: String, subject_type: String = "") -> String:
	var normalized := _normalize_structure_subject_kind(subject_kind)
	if normalized == "resource" and subject_type == "spring_charge":
		return "material"
	return normalized

func _normalize_legacy_subject_type(subject_kind: String, subject_type: String) -> String:
	if _normalize_structure_subject_kind(subject_kind) == "resource" and subject_type == "spring_charge":
		return "power_unit"
	return subject_type

func _default_tank_slots() -> Dictionary:
	return TankProcessRulesData.default_slots()

func _normalize_saved_tank_slots(entry: Dictionary) -> Dictionary:
	return TankProcessRulesData.normalize_slots(entry)

func _migrate_stackable_crafted_cards_to_materials() -> void:
	if crafted_cards.is_empty():
		return
	var remaining_crafted: Array = []
	for entry_variant in crafted_cards:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		var result_name := str(entry.get("result", ""))
		var spec := _get_craft_result_spec(result_name)
		if str(spec.get("kind", "")) == "material":
			_add_material_card({
				"type": str(spec.get("type", _result_name_to_type(result_name))),
				"display_name": str(spec.get("display_name", result_name)),
				"quantity": maxi(int(entry.get("quantity", spec.get("quantity", 1))), 1),
				"source_recipe_id": str(entry.get("recipe_id", "")),
			})
			continue
		remaining_crafted.append(entry.duplicate(true))
	crafted_cards = remaining_crafted

func _migrate_equipment_like_crafted_cards_to_equipment() -> void:
	if crafted_cards.is_empty():
		return
	var remaining_crafted: Array = []
	for entry_variant in crafted_cards:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = Dictionary(entry_variant).duplicate(true)
		var result_name := str(entry.get("result", ""))
		var spec := _get_craft_result_spec(result_name)
		if str(spec.get("kind", "")) == "equipment":
			_add_equipment_card({
				"type": str(spec.get("type", _result_name_to_type(result_name))),
				"display_name": str(spec.get("display_name", result_name)),
			})
			continue
		remaining_crafted.append(entry)
	crafted_cards = remaining_crafted

func _normalize_saved_storage_entries(entries: Array) -> Array:
	var normalized: Array = []
	for entry_variant in entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		var entry_kind := str(entry.get("kind", ""))
		var entry_type := str(entry.get("type", ""))
		if entry_kind == "material":
			var quantity := maxi(int(entry.get("quantity", 0)), 0)
			var material_card := Dictionary(entry.get("card", {}))
			if material_card.is_empty() and (quantity <= 0 or entry_type.is_empty()):
				continue
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "material",
				"type": entry_type,
				"display_name": str(entry.get("display_name", _default_material_display_name(entry_type))),
				"quantity": quantity,
				"card": material_card.duplicate(true),
			})
		elif entry_kind == "location":
			var location_card := Dictionary(entry.get("card", {}))
			if location_card.is_empty() and entry_type.is_empty():
				continue
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "location",
				"type": entry_type,
				"display_name": str(entry.get("display_name", entry_type.capitalize())),
				"card": location_card.duplicate(true),
			})
		elif entry_kind == "dog":
			var dog_card := Dictionary(entry.get("card", {}))
			if dog_card.is_empty():
				continue
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "dog",
				"type": "dog",
				"display_name": str(entry.get("display_name", "Dog")),
				"card": dog_card.duplicate(true),
			})
		elif entry_kind == "mechanism":
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "mechanism",
				"type": entry_type,
				"display_name": str(entry.get("display_name", entry.get("result", "Mechanism"))),
				"result": str(entry.get("result", "TANK")),
				"recipe_id": str(entry.get("recipe_id", "")),
				"formula": str(entry.get("formula", "")),
				"captive_enemy": _normalize_saved_captive_enemy(Dictionary(entry.get("captive_enemy", {}))),
				"card": Dictionary(entry.get("card", {})).duplicate(true),
			})
		elif entry_kind in ["crafted", "structure"]:
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "structure",
				"type": entry_type,
				"display_name": str(entry.get("display_name", entry.get("result", "Item"))),
				"result": str(entry.get("result", "Crafted Item")),
				"recipe_id": str(entry.get("recipe_id", "")),
				"formula": str(entry.get("formula", "")),
				"captive_enemy": _normalize_saved_captive_enemy(Dictionary(entry.get("captive_enemy", {}))),
				"card": Dictionary(entry.get("card", {})).duplicate(true),
			})
		elif entry_kind == "blueprint":
			var blueprint_card := Dictionary(entry.get("card", {}))
			if blueprint_card.is_empty() and str(entry.get("result", "")).is_empty():
				continue
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "blueprint",
				"type": "blueprint",
				"display_name": str(entry.get("display_name", entry.get("result", "Blueprint"))),
				"result": str(entry.get("result", "Blueprint")),
				"recipe_id": str(entry.get("recipe_id", "")),
				"formula": str(entry.get("formula", "")),
				"formula_parts": Array(entry.get("formula_parts", [])).duplicate(true),
				"subject_key": str(entry.get("subject_key", "")),
				"card": blueprint_card.duplicate(true),
			})
		elif entry_kind == "equipment":
			var equipment_card := Dictionary(entry.get("card", {}))
			if equipment_card.is_empty() and entry_type.is_empty():
				continue
			normalized.append({
				"entry_id": str(entry.get("entry_id", "stored_%d" % normalized.size())),
				"kind": "equipment",
				"type": entry_type,
				"display_name": str(entry.get("display_name", _get_equipment_display_name(entry_type))),
				"card": equipment_card.duplicate(true),
			})
	return normalized

func _store_card_in_tool_chest(container_index: int, container: Dictionary, source_kind: String, card_id: String) -> Dictionary:
	var stored_cards := Array(container.get("stored_cards", [])).duplicate(true)
	var entry_id := "stored_%d_%d" % [int(Time.get_unix_time_from_system()), stored_cards.size()]
	match source_kind:
		"material":
			for card_index in range(material_cards.size()):
				var material_card: Dictionary = Dictionary(material_cards[card_index]).duplicate(true)
				if str(material_card.get("id", "")) != card_id:
					continue
				stored_cards.append({
					"entry_id": entry_id,
					"kind": "material",
					"type": str(material_card.get("type", "")),
					"display_name": str(material_card.get("display_name", _default_material_display_name(str(material_card.get("type", ""))))),
					"quantity": maxi(int(material_card.get("quantity", 1)), 1),
					"card": material_card,
				})
				material_cards.remove_at(card_index)
				container["stored_cards"] = stored_cards
				crafted_cards[container_index] = container
				save_programmed_cartridges()
				EventBus.outside_world_changed.emit()
				return {"ok": true, "kind": "material", "message": "%s stored" % str(container.get("display_name", container.get("result", "Storage")))}
			return {"ok": false, "message": "Resource card not found"}
		"blueprint":
			var blueprint_index := _find_blueprint_card_index(card_id)
			if blueprint_index == -1:
				return {"ok": false, "message": "Blueprint card not found"}
			var blueprint_card: Dictionary = Dictionary(blueprint_cards[blueprint_index]).duplicate(true)
			stored_cards.append({
				"entry_id": entry_id,
				"kind": "blueprint",
				"type": "blueprint",
				"display_name": str(blueprint_card.get("result", "Blueprint")),
				"result": str(blueprint_card.get("result", "Blueprint")),
				"recipe_id": str(blueprint_card.get("recipe_id", "")),
				"formula": str(blueprint_card.get("formula", "")),
				"formula_parts": Array(blueprint_card.get("formula_parts", [])).duplicate(true),
				"subject_key": str(blueprint_card.get("subject_key", "")),
				"card": blueprint_card,
			})
			blueprint_cards.remove_at(blueprint_index)
		"equipment":
			var equipment_index := _find_equipment_card_index(card_id)
			if equipment_index == -1:
				return {"ok": false, "message": "Equipment card not found"}
			var equipment_card: Dictionary = Dictionary(equipment_cards[equipment_index]).duplicate(true)
			equipment_card = _empty_engine_card_tapes(equipment_card)
			stored_cards.append({
				"entry_id": entry_id,
				"kind": "equipment",
				"type": str(equipment_card.get("type", "")),
				"display_name": str(equipment_card.get("display_name", _get_equipment_display_name(str(equipment_card.get("type", ""))))),
				"card": equipment_card,
			})
			equipment_cards.remove_at(equipment_index)
		"crafted", "structure":
			var source_index := _find_crafted_card_index(card_id)
			if source_index == -1 or source_index == container_index:
				return {"ok": false, "message": "Structure card not found"}
			var crafted_card := Dictionary(crafted_cards[source_index]).duplicate(true)
			if _is_storage_crafted_type(str(crafted_card.get("type", ""))):
				return {"ok": false, "message": "Cannot nest storage"}
			stored_cards.append({
				"entry_id": entry_id,
				"kind": "structure",
				"type": str(crafted_card.get("type", "")),
				"display_name": str(crafted_card.get("display_name", crafted_card.get("result", "Item"))),
				"result": str(crafted_card.get("result", "")),
				"recipe_id": str(crafted_card.get("recipe_id", "")),
				"formula": str(crafted_card.get("formula", "")),
				"captive_enemy": _normalize_saved_captive_enemy(Dictionary(crafted_card.get("captive_enemy", {}))),
				"card": crafted_card,
			})
			crafted_cards.remove_at(source_index)
			if source_index < container_index:
				container_index -= 1
				container = Dictionary(crafted_cards[container_index])
		_:
			return {"ok": false, "message": "Card type cannot be stored"}
	container["stored_cards"] = stored_cards
	crafted_cards[container_index] = container
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	var normalized_kind := "structure" if source_kind == "crafted" else source_kind
	return {"ok": true, "kind": normalized_kind, "message": "%s stored" % str(container.get("display_name", container.get("result", "Storage")))}

func _normalize_saved_journal_entries(entries: Array) -> Array:
	var result: Array = []
	for entry_variant in entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		var normalized_recipes: Array = []
		for recipe_variant in Array(entry.get("recipes", [])):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			var recipe: Dictionary = recipe_variant
			var recipe_id := str(recipe.get("id", ""))
			var live_recipe := _get_loaded_recipe_by_id(recipe_id)
			var result_name := str(recipe.get("result", "Blueprint")).to_upper()
			var formula := str(recipe.get("formula", ""))
			var formula_parts: Array = _sanitize_recipe_parts(Array(recipe.get("formula_parts", [])).duplicate(true))
			if not live_recipe.is_empty():
				result_name = str(live_recipe.get("result", result_name)).to_upper()
				formula_parts = _sanitize_recipe_parts(Array(live_recipe.get("formula_parts", formula_parts)).duplicate(true))
			elif formula_parts.is_empty():
				formula_parts = _sanitize_recipe_parts(_formula_parts_from_formula_string(formula))
			formula_parts = _normalize_recipe_result_parts(result_name, formula_parts)
			normalized_recipes.append({
				"id": recipe_id,
				"result": result_name,
				"formula_parts": formula_parts,
				"formula": "%s = %s" % [result_name, _join_formula_parts(formula_parts)],
				"subject_key": _normalize_legacy_subject_key(str(recipe.get("subject_key", ""))),
				"unread": bool(recipe.get("unread", false)),
			})
		var raw_subject_kind := str(entry.get("subject_kind", ""))
		var raw_subject_type := str(entry.get("subject_type", ""))
		var subject_key := _normalize_legacy_subject_key(str(entry.get("subject_key", "")))
		result.append({
			"subject_key": subject_key,
			"subject_kind": _normalize_legacy_subject_kind(raw_subject_kind, raw_subject_type),
			"subject_type": _normalize_legacy_subject_type(raw_subject_kind, raw_subject_type),
			"title": _get_normalized_journal_title(entry),
			"description": _get_normalized_journal_description(entry),
			"recipe_ids": _get_related_recipe_ids(subject_key),
			"recipes": normalized_recipes,
			"unread": bool(entry.get("unread", false)),
			"attempts": maxi(int(entry.get("attempts", 0)), 0),
		})
	return result

func _formula_parts_from_formula_string(formula: String) -> Array:
	if formula.is_empty():
		return []
	var rhs := formula
	if formula.contains("="):
		var pieces := formula.split("=", false, 1)
		if pieces.size() == 2:
			rhs = str(pieces[1])
	var parts: Array = []
	for part in rhs.split("+", false):
		var normalized := str(part).strip_edges()
		if not normalized.is_empty():
			parts.append(normalized)
	return parts

func _sanitize_recipe_parts(parts: Array) -> Array:
	var sanitized: Array = []
	for part_variant in parts:
		var normalized := str(part_variant).strip_edges()
		if normalized.is_empty():
			continue
		var upper := normalized.to_upper()
		if upper == "JOURNAL" or upper == "BLUEPRINT":
			continue
		sanitized.append(normalized)
	return sanitized

func _load_recipe_catalog():
	recipe_catalog = {}
	if not FileAccess.file_exists(RECIPE_CATALOG_PATH):
		push_warning("Recipe catalog missing at %s" % RECIPE_CATALOG_PATH)
		return
	var file := FileAccess.open(RECIPE_CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_warning("Failed to open recipe catalog at %s" % RECIPE_CATALOG_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Recipe catalog at %s is not a dictionary" % RECIPE_CATALOG_PATH)
		return
	recipe_catalog = Dictionary(parsed)

func _load_enemy_loot_catalog():
	enemy_loot_catalog = {}
	if not FileAccess.file_exists(ENEMY_LOOT_CATALOG_PATH):
		push_warning("Enemy loot catalog missing at %s" % ENEMY_LOOT_CATALOG_PATH)
		return
	var file := FileAccess.open(ENEMY_LOOT_CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_warning("Failed to open enemy loot catalog at %s" % ENEMY_LOOT_CATALOG_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Enemy loot catalog at %s is not a dictionary" % ENEMY_LOOT_CATALOG_PATH)
		return
	enemy_loot_catalog = Dictionary(parsed)

## A subject's recipes, the ones filed under it first: studying METAL teaches
## the SHOVEL before the long list of things made with metal.
func _get_loaded_research_recipes(subject_key: String) -> Array:
	var own: Array = []
	var related: Array = []
	if subject_key.is_empty() or recipe_catalog.is_empty():
		return own
	for recipe_variant in _get_all_loaded_research_recipes():
		if typeof(recipe_variant) != TYPE_DICTIONARY:
			continue
		var recipe: Dictionary = Dictionary(recipe_variant)
		if not subject_key in _get_recipe_related_subject_keys(recipe):
			continue
		if str(recipe.get("subject_key", "")) == subject_key:
			own.append(recipe.duplicate(true))
		else:
			related.append(recipe.duplicate(true))
	return own + related

func _get_loaded_enemy_loot_table(enemy_type: String) -> Array:
	if enemy_loot_catalog.is_empty():
		return []
	return Array(enemy_loot_catalog.get(enemy_type, [])).duplicate(true)

var _recipe_by_id_cache := {}
func _get_loaded_recipe_by_id(recipe_id: String) -> Dictionary:
	if recipe_id.is_empty() or recipe_catalog.is_empty():
		return {}
	if not _recipe_by_id_cache.has(recipe_id):
		_recipe_by_id_cache[recipe_id] = _find_loaded_recipe_by_id(recipe_id)
	return Dictionary(_recipe_by_id_cache[recipe_id]).duplicate(true)

func _find_loaded_recipe_by_id(recipe_id: String) -> Dictionary:
	for subject_key_variant in recipe_catalog.keys():
		var subject_key := str(subject_key_variant)
		var recipe_list_variant: Variant = recipe_catalog[subject_key_variant]
		if typeof(recipe_list_variant) != TYPE_ARRAY:
			continue
		for recipe_variant in Array(recipe_list_variant):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			var recipe := Dictionary(recipe_variant)
			if str(recipe.get("id", "")) == recipe_id:
				return _build_recipe(
					str(recipe.get("id", "")),
					str(recipe.get("result", "")),
					Array(recipe.get("parts", [])).duplicate(true),
					subject_key,
				)
	return {}

func _get_all_research_subjects() -> Array:
	return ResearchSubjectCatalogData.get_all_research_subjects()

func _get_all_loaded_research_recipes() -> Array:
	var loaded: Array = []
	if recipe_catalog.is_empty():
		return loaded
	for subject_key_variant in recipe_catalog.keys():
		var subject_key := str(subject_key_variant)
		for recipe_variant in Array(recipe_catalog.get(subject_key, [])):
			if typeof(recipe_variant) != TYPE_DICTIONARY:
				continue
			var recipe: Dictionary = Dictionary(recipe_variant)
			loaded.append(_build_recipe(
				str(recipe.get("id", "")),
				str(recipe.get("result", "")),
				Array(recipe.get("parts", [])).duplicate(true),
				subject_key
			))
	return loaded

var _related_ids_cache := {}
func _get_related_recipe_ids(subject_key: String) -> Array:
	if not _related_ids_cache.has(subject_key):
		_related_ids_cache[subject_key] = _find_related_recipe_ids(subject_key)
	return Array(_related_ids_cache[subject_key]).duplicate()

func _find_related_recipe_ids(subject_key: String) -> Array:
	var related_ids: Array[String] = []
	for recipe_variant in _get_all_loaded_research_recipes():
		if typeof(recipe_variant) != TYPE_DICTIONARY:
			continue
		var recipe: Dictionary = Dictionary(recipe_variant)
		if subject_key in _get_recipe_related_subject_keys(recipe):
			var recipe_id := str(recipe.get("id", ""))
			if not recipe_id.is_empty():
				related_ids.append(recipe_id)
	return _dedupe_strings(related_ids)

func _build_journal_recipe_display_list(subject_key: String, discovered_recipes_by_id: Dictionary, related_recipe_ids: Array, discovered_by_key: Dictionary) -> Array:
	var display_recipes: Array = []
	var seen_recipe_ids := {}
	for recipe_id_variant in related_recipe_ids:
		var recipe_id := str(recipe_id_variant)
		if recipe_id.is_empty():
			continue
		var live_recipe := _get_loaded_recipe_by_id(recipe_id)
		if live_recipe.is_empty():
			continue
		seen_recipe_ids[recipe_id] = true
		var discovered_recipe := {}
		if discovered_recipes_by_id.has(recipe_id):
			discovered_recipe = Dictionary(discovered_recipes_by_id[recipe_id]).duplicate(true)
		display_recipes.append(_build_journal_recipe_entry(subject_key, live_recipe, discovered_by_key, discovered_recipe))
	for recipe_id_variant in discovered_recipes_by_id.keys():
		var recipe_id := str(recipe_id_variant)
		if seen_recipe_ids.has(recipe_id):
			continue
		var discovered_recipe: Dictionary = Dictionary(discovered_recipes_by_id[recipe_id]).duplicate(true)
		if subject_key in _get_recipe_related_subject_keys(discovered_recipe):
			display_recipes.append(_build_journal_recipe_entry(subject_key, discovered_recipe, discovered_by_key, discovered_recipe))
	return display_recipes

func _build_journal_recipe_entry(subject_key: String, recipe_source: Dictionary, discovered_by_key: Dictionary, discovered_recipe: Dictionary = {}) -> Dictionary:
	var recipe := recipe_source.duplicate(true)
	var recipe_id := str(recipe.get("id", ""))
	var result_name := str(recipe.get("result", "UNKNOWN")).to_upper()
	var formula_parts: Array = _sanitize_recipe_parts(Array(recipe.get("formula_parts", [])).duplicate(true))
	if formula_parts.is_empty():
		formula_parts = _sanitize_recipe_parts(_formula_parts_from_formula_string(str(recipe.get("formula", ""))))
	formula_parts = _normalize_recipe_result_parts(result_name, formula_parts)
	var state := _get_journal_recipe_state(subject_key, formula_parts, discovered_by_key)
	var formula_text := _build_journal_recipe_formula_text(result_name, formula_parts, discovered_by_key, state)
	return {
		"id": recipe_id,
		"result": result_name,
		"formula_parts": formula_parts,
		"formula": formula_text,
		"subject_key": subject_key,
		"unread": bool(discovered_recipe.get("unread", false)),
		"locked": state == "locked",
		"state": state,
		"copyable": state == "complete",
	}

func _get_journal_recipe_state(subject_key: String, formula_parts: Array, discovered_by_key: Dictionary) -> String:
	return JournalRecipeStateData.get_recipe_state(subject_key, formula_parts, discovered_by_key, Callable(self, "_get_formula_part_subject_key"))

func _build_journal_recipe_formula_text(result_name: String, formula_parts: Array, discovered_by_key: Dictionary, state: String) -> String:
	return JournalRecipeStateData.build_formula_text(
		result_name,
		formula_parts,
		discovered_by_key,
		state,
		Callable(self, "_get_formula_part_subject_key"),
		Callable(self, "_mask_locked_journal_label")
	)

func _build_journal_formula_part_display(part: String, discovered_by_key: Dictionary) -> String:
	return JournalRecipeStateData.build_formula_part_display(part, discovered_by_key, Callable(self, "_get_formula_part_subject_key"))

func _get_recipe_related_subject_keys(recipe: Dictionary) -> Array:
	return JournalCrossrefsData.get_recipe_related_subject_keys(recipe)

func _get_formula_part_subject_key(part: String) -> String:
	return JournalCrossrefsData.get_formula_part_subject_key(part)

func _get_named_subject_key(token: String) -> String:
	return JournalCrossrefsData.get_named_subject_key(token)

func _build_locked_journal_entry(subject_key: String, subject_def: Dictionary) -> Dictionary:
	return JournalEntryBuilderData.build_locked_journal_entry(
		subject_key,
		subject_def,
		Callable(self, "_get_related_recipe_ids"),
		Callable(self, "_mask_locked_journal_label"),
		Callable(self, "_build_locked_journal_recipe_list"),
		Callable(self, "_build_locked_journal_description")
	)

func _build_locked_journal_recipe_list(subject_key: String, live_recipes: Array) -> Array:
	var recipes: Array = []
	for live_recipe_variant in live_recipes:
		if typeof(live_recipe_variant) != TYPE_DICTIONARY:
			continue
		recipes.append(_build_locked_journal_recipe(subject_key, Dictionary(live_recipe_variant)))
	return recipes

func _build_locked_journal_recipe(subject_key: String, live_recipe: Dictionary) -> Dictionary:
	var formula_parts: Array = Array(live_recipe.get("formula_parts", [])).duplicate(true)
	return {
		"id": str(live_recipe.get("id", "")),
		"result": _mask_locked_journal_label(str(live_recipe.get("result", "UNKNOWN"))),
		"formula_parts": formula_parts,
		"formula": _build_locked_formula_text(str(live_recipe.get("result", "UNKNOWN")), formula_parts),
		"subject_key": subject_key,
		"unread": false,
		"locked": true,
	}

func _build_locked_formula_text(result_name: String, formula_parts: Array) -> String:
	return JournalRecipeStateData.build_locked_formula_text(result_name, formula_parts, Callable(self, "_mask_locked_journal_label"))

func _mask_locked_formula_part(part: String) -> String:
	return JournalRecipeStateData.mask_locked_formula_part(part)

func _mask_locked_journal_label(label: String) -> String:
	var normalized := label.strip_edges().replace("_", " ").to_upper()
	if normalized.is_empty():
		return "???"
	var masked := ""
	for char_index in range(normalized.length()):
		var char := normalized.substr(char_index, 1)
		if char == " ":
			masked += char
			continue
		masked += char if char_index % 3 == 0 else "?"
	return masked

func _build_locked_journal_description(subject_def: Dictionary) -> String:
	var recipe_count := Array(subject_def.get("recipes", [])).size()
	if recipe_count <= 0:
		return "Undiscovered notes. The page structure is present, but no stable fragments are readable yet."
	var formula_noun := "formula" if recipe_count == 1 else "formulas"
	return "Undiscovered notes. Fragmented observations suggest %d locked %s under this subject." % [recipe_count, formula_noun]

func _normalize_recipe_result_parts(result_name: String, parts: Array) -> Array:
	var normalized_result := result_name.to_upper()
	if normalized_result != "ENERGY BAR" and normalized_result != "DRY RATIONS":
		return parts
	var filtered: Array = []
	for part_variant in parts:
		var normalized_part := str(part_variant).strip_edges()
		if normalized_part.to_upper() == "PAPER x1".to_upper():
			continue
		filtered.append(normalized_part)
	return filtered

func _get_journal_entry_index(subject_key: String) -> int:
	for entry_index in range(journal_entries.size()):
		if str(journal_entries[entry_index].get("subject_key", "")) == subject_key:
			return entry_index
	return -1

func _get_research_subject_key(subject: Dictionary) -> String:
	var raw_subject_kind := str(subject.get("kind", ""))
	var raw_subject_type := str(subject.get("type", ""))
	var subject_kind := _normalize_legacy_subject_kind(raw_subject_kind, raw_subject_type)
	var subject_type := _normalize_legacy_subject_type(raw_subject_kind, raw_subject_type)
	if subject_kind.is_empty():
		return ""
	match subject_kind:
		"machine":
			return "machine_%s" % subject_type
		"drone":
			return "drone_%s" % subject_type
		"tape":
			return "tape_%s" % subject_type
		"resource":
			return "resource_%s" % subject_type
		"equipment":
			return "equipment_%s" % subject_type
		"location":
			return "location_%s" % subject_type
		"enemy":
			return "enemy_%s" % subject_type
		"material":
			return "material_%s" % subject_type
		"mechanism":
			return "mechanism_%s" % subject_type
		"structure":
			return "structure_%s" % subject_type
		_:
			return "%s_%s" % [subject_kind, subject_type]

func _consume_research_subject(subject: Dictionary) -> Dictionary:
	var raw_subject_kind := str(subject.get("kind", ""))
	var raw_subject_type := str(subject.get("type", ""))
	var subject_kind := _normalize_legacy_subject_kind(raw_subject_kind, raw_subject_type)
	match subject_kind:
		"material":
			var card_id := str(subject.get("card_id", ""))
			if card_id.is_empty():
				return {"consumed": false, "depleted": false}
			for card_index in range(material_cards.size()):
				if str(material_cards[card_index].get("id", "")) != card_id:
					continue
				var quantity := maxi(int(material_cards[card_index].get("quantity", 0)), 0)
				if quantity <= 0:
					return {"consumed": false, "depleted": false}
				quantity -= 1
				if quantity <= 0:
					material_cards.remove_at(card_index)
					return {"consumed": true, "depleted": true}
				material_cards[card_index]["quantity"] = quantity
				return {"consumed": true, "depleted": false}
			return {"consumed": false, "depleted": false}
		"equipment":
			var equipment_card_id := str(subject.get("card_id", ""))
			if equipment_card_id.is_empty():
				return {"consumed": false, "depleted": false}
			for card_index in range(equipment_cards.size()):
				if str(equipment_cards[card_index].get("id", "")) != equipment_card_id:
					continue
				equipment_cards.remove_at(card_index)
				return {"consumed": true, "depleted": true}
			return {"consumed": false, "depleted": false}
		"resource":
			return {"consumed": true, "depleted": false}
		_:
			return {"consumed": true, "depleted": false}

func _get_normalized_journal_title(entry: Dictionary) -> String:
	var subject_def := _get_research_subject_definition({
		"kind": str(entry.get("subject_kind", "")),
		"type": str(entry.get("subject_type", "")),
	})
	var normalized_title := str(subject_def.get("title", ""))
	if not normalized_title.is_empty():
		return normalized_title
	return str(entry.get("title", ""))

func _get_normalized_journal_description(entry: Dictionary) -> String:
	var subject_def := _get_research_subject_definition({
		"kind": str(entry.get("subject_kind", "")),
		"type": str(entry.get("subject_type", "")),
	})
	var normalized_description := str(subject_def.get("description", ""))
	if not normalized_description.is_empty():
		return normalized_description
	return str(entry.get("description", ""))

func _get_research_subject_definition(subject: Dictionary) -> Dictionary:
	return _get_research_definitions().get_definition(subject)

func _get_research_definitions() -> ResearchDefinitionsData:
	if _research_definitions == null:
		_research_definitions = ResearchDefinitionsData.new(
			Callable(self, "_get_loaded_research_recipes"),
			Callable(self, "get_drone_type_definition"),
			Callable(self, "_get_drone_action_command_text"),
			Callable(self, "_get_drone_action_command_code_text"),
			LOCATION_SCAVENGE_TABLES,
			LOCATION_ENCOUNTER_TABLES
		)
	return _research_definitions


func _get_drone_action_command_list(drone_type: String) -> Array:
	var drone_def := get_drone_type_definition(drone_type)
	return Array(drone_def.get("action_commands", []))

func _get_drone_action_command_text(drone_type: String) -> String:
	var command_labels: Array[String] = []
	for command_name_variant in _get_drone_action_command_list(drone_type):
		command_labels.append(str(command_name_variant).to_upper())
	return ", ".join(command_labels)

func _get_drone_action_command_code_text(drone_type: String) -> String:
	var command_specs: Array[String] = []
	for command_name_variant in _get_drone_action_command_list(drone_type):
		var command_name := str(command_name_variant).to_upper()
		var bits := _get_instruction_opcode_bits(command_name)
		if bits.is_empty():
			command_specs.append(command_name)
		else:
			command_specs.append("%s %s" % [command_name, bits])
	return ", ".join(command_specs)

func _get_instruction_opcode_bits(command_name: String) -> String:
	for index in range(32):
		if PunchEncodingData.get_opcode_name(index) == command_name:
			return PunchEncodingData.bits_for_index(index)
	return ""

func _is_drone_command_supported(drone_type: String, instruction_type: String) -> bool:
	if DRONE_SHARED_COMMANDS.has(instruction_type):
		return true
	return _get_drone_action_command_list(drone_type).has(instruction_type)

func _dedupe_strings(values: Array[String]) -> Array[String]:
	return ResearchDefinitionsData._dedupe_strings(values)


func _apply_operator_supply_effect(supply_key: String) -> Dictionary:
	var normalized := supply_key.strip_edges().to_upper().replace("_", " ")
	var energy_gain := 0
	var hp_gain := 0
	var success_message := ""
	# Every food on OPERATOR_MEALS can also be handed over by hand.
	for meal_variant in OPERATOR_MEALS:
		if str(Dictionary(meal_variant).get("type", "")).to_upper().replace("_", " ") == normalized:
			energy_gain = int(Dictionary(meal_variant).get("energy", 0))
			success_message = "Operator fed"
	match normalized:
		_ when energy_gain > 0:
			pass
		"BARK TEA":
			if not is_operator_sick():
				return {"ok": false, "message": "Bark tea treats illness; the operator is not sick"}
			if bool(operator_state.get("tea", false)):
				return {"ok": false, "message": "The operator already drank bark tea tonight"}
			operator_state["tea"] = true
			return {"ok": true, "message": "Operator drank the bark tea: better odds of getting over it tonight"}
		"MEDICINE":
			hp_gain = 2
			success_message = "Operator treated"
			if is_operator_sick():
				operator_state["sick"] = false
				success_message = "Operator cured"
				if int(operator_state.get("hp", 0)) >= int(operator_state.get("max_hp", OPERATOR_MAX_HP)):
					hp_gain = 0
		_:
			return {"ok": false, "message": "%s cannot be used on the operator" % _default_material_display_name(_result_name_to_type(normalized))}
	var current_energy := int(operator_state.get("energy", 0))
	var max_operator_energy := int(operator_state.get("max_energy", OPERATOR_MAX_ENERGY))
	var current_hp := int(operator_state.get("hp", 0))
	var max_operator_hp := int(operator_state.get("max_hp", OPERATOR_MAX_HP))
	if energy_gain > 0:
		if current_energy >= max_operator_energy:
			return {"ok": false, "message": "Operator energy is already full"}
		operator_state["energy"] = mini(current_energy + energy_gain, max_operator_energy)
	if hp_gain > 0:
		if current_hp >= max_operator_hp:
			return {"ok": false, "message": "Operator HP is already full"}
		operator_state["hp"] = mini(current_hp + hp_gain, max_operator_hp)
	if int(operator_state.get("hp", 0)) > 0:
		operator_state["status"] = "active"
	# Raw food handed over can poison too.
	if energy_gain > 0 and not is_operator_sick():
		var raw_type := _result_name_to_type(normalized)
		if RAW_MEAL_ILLNESS.has(raw_type) and _illness_roll() < float(RAW_MEAL_ILLNESS[raw_type]):
			operator_state["sick"] = true
			bump_campaign_stat("illnesses")
			success_message = "Operator fed, and fell sick from the raw %s" % _default_material_display_name(raw_type).to_upper()
	return {"ok": true, "message": success_message}

func _get_craft_result_spec(result_name: String) -> Dictionary:
	var normalized := result_name.strip_edges().to_upper()
	if normalized == "FRESH TAPE":
		return {
			"kind": "blank",
			"type": "blank_tape",
			"display_name": "Fresh Tape",
		}
	if STACKABLE_CRAFT_RESULT_SPECS.has(normalized):
		var spec: Dictionary = Dictionary(STACKABLE_CRAFT_RESULT_SPECS[normalized]).duplicate(true)
		spec["kind"] = "material"
		return spec
	if _is_drone_result_name(normalized):
		var drone_type := _result_name_to_type(normalized).replace("_drone", "")
		var drone_spec := get_drone_type_definition(drone_type)
		if not drone_spec.is_empty():
			return {
				"kind": "drone",
				"type": drone_type,
				"display_name": str(drone_spec.get("display_name", normalized.replace("_", " ").capitalize())),
			}
	if _is_equipment_result_name(normalized):
		var equipment_type := _result_name_to_type(normalized)
		var equipment_spec := _get_equipment_type_spec(equipment_type)
		if not equipment_spec.is_empty():
			return {
				"kind": "equipment",
				"type": equipment_type,
				"display_name": str(equipment_spec.get("display_name", _get_equipment_display_name(equipment_type))),
			}
	if normalized == "TANK":
		return {
			"kind": "mechanism",
			"type": "tank",
			"display_name": "Tank",
		}
	if normalized == "LEAK DETECTOR":
		return {
			"kind": "mechanism",
			"type": "leak_detector",
			"display_name": "Leak Detector",
		}
	if normalized == "MUSHROOM BED":
		return {
			"kind": "mechanism",
			"type": "mushroom_bed",
			"display_name": "Mushroom Bed",
		}
	if normalized == "FERMENTING JAR":
		return {
			"kind": "mechanism",
			"type": "fermenting_jar",
			"display_name": "Fermenting Jar",
		}
	return {
		"kind": "structure",
		"type": _result_name_to_type(normalized),
		"display_name": normalized.replace("_", " ").capitalize(),
	}

func get_tank_process_specs() -> Dictionary:
	return TankProcessRulesData.process_specs()

## Loads a card into a machine's slot (a TANK or a MUSHROOM BED). Feed and
## fertiliser of the same kind top up the slot.
func insert_card_into_tank(tank_id: String, source_kind: String, card_id: String) -> Dictionary:
	if tank_id.is_empty() or card_id.is_empty():
		return {"ok": false, "message": "Load is incomplete"}
	var tank_index := _find_crafted_card_index(tank_id)
	if tank_index == -1:
		return {"ok": false, "message": "Machine not found"}
	var tank_card: Dictionary = Dictionary(crafted_cards[tank_index]).duplicate(true)
	var machine_type := str(tank_card.get("type", ""))
	if not MachineRulesData.is_machine(machine_type):
		return {"ok": false, "message": "Card is not a machine"}
	var machine_label := MachineRulesData.label(machine_type)
	var tank_slots := MachineRulesData.normalize_slots(machine_type, Dictionary(tank_card.get("tank_slots", {})))
	match source_kind:
		"material":
			var material_index := _find_material_card_index(card_id)
			if material_index == -1:
				return {"ok": false, "message": "Material not found"}
			var material_card: Dictionary = Dictionary(material_cards[material_index]).duplicate(true)
			var material_type := str(material_card.get("type", ""))
			var slot_name := MachineRulesData.slot_for_material(machine_type, material_type)
			if slot_name.is_empty():
				return {"ok": false, "message": "%s does not take %s" % [machine_label, _default_material_display_name(material_type).to_upper()]}
			var held: Dictionary = Dictionary(tank_slots.get(slot_name, {}))
			if not held.is_empty():
				if slot_name == "culture" or str(held.get("type", "")) != material_type:
					return {"ok": false, "message": "%s %s slot is occupied" % [machine_label, slot_name]}
				held["quantity"] = int(held.get("quantity", 1)) + maxi(int(material_card.get("quantity", 1)), 1)
				tank_slots[slot_name] = held
			else:
				tank_slots[slot_name] = material_card
			material_cards.remove_at(material_index)
		"blueprint":
			if not MachineRulesData.takes_blueprints(machine_type):
				return {"ok": false, "message": "%s takes no blueprint" % machine_label}
			var blueprint_index := _find_blueprint_card_index(card_id)
			if blueprint_index == -1:
				return {"ok": false, "message": "Blueprint not found"}
			var blueprint_card: Dictionary = Dictionary(blueprint_cards[blueprint_index]).duplicate(true)
			var recipe_result := str(blueprint_card.get("result", "")).to_upper()
			if not TankProcessRulesData.is_tank_recipe_result(recipe_result):
				return {"ok": false, "message": "Blueprint is not a tank recipe"}
			if not Dictionary(tank_slots.get("recipe", {})).is_empty():
				return {"ok": false, "message": "Tank recipe slot is occupied"}
			tank_slots["recipe"] = blueprint_card
			blueprint_cards.remove_at(blueprint_index)
		_:
			return {"ok": false, "message": "Card cannot be loaded into %s" % machine_label}
	tank_card["tank_slots"] = tank_slots
	crafted_cards[tank_index] = tank_card
	save_programmed_cartridges()
	EventBus.outside_world_changed.emit()
	var message := "%s loaded" % machine_label
	if machine_type == "tank":
		# Say what is still missing; the process blueprint is the part people
		# do not know where to find.
		var missing: Array[String] = []
		if Dictionary(tank_slots.get("culture", {})).is_empty():
			missing.append("a culture")
		if Dictionary(tank_slots.get("feed", {})).is_empty():
			missing.append("its feed")
		if Dictionary(tank_slots.get("recipe", {})).is_empty():
			message = "Tank loaded. It needs a process blueprint: study the TANK on the JOURNAL, then COPY one"
		elif not missing.is_empty():
			message = "Tank loaded. Still needs %s" % " and ".join(missing)
	elif machine_type == "fermenting_jar":
		var jar_warning := _get_jar_warning(tank_card)
		if not jar_warning.is_empty():
			message = "%s loaded. %s" % [machine_label, jar_warning.capitalize()]
	elif Dictionary(tank_slots.get("culture", {})).is_empty():
		message = "%s loaded. It needs MUSHROOMS as spawn" % machine_label
	return {
		"ok": true,
		"tank_id": tank_id,
		"message": message,
	}

func _get_tank_process_spec_for_card(tank_card: Dictionary) -> Dictionary:
	var tank_slots := _normalize_saved_tank_slots(Dictionary(tank_card.get("tank_slots", {})))
	return TankProcessRulesData.process_spec_for_slots(tank_slots)

func withdraw_tank_slot(tank_id: String) -> Dictionary:
	if tank_id.is_empty():
		return {}
	var tank_index := _find_crafted_card_index(tank_id)
	if tank_index == -1:
		return {}
	var tank_card: Dictionary = Dictionary(crafted_cards[tank_index]).duplicate(true)
	var machine_type := str(tank_card.get("type", ""))
	if not MachineRulesData.is_machine(machine_type):
		return {}
	var tank_slots := MachineRulesData.normalize_slots(machine_type, Dictionary(tank_card.get("tank_slots", {})))
	var order := MachineRulesData.slot_names(machine_type).duplicate()
	order.reverse()
	for slot_name in order:
		var slot_card: Dictionary = Dictionary(tank_slots.get(slot_name, {})).duplicate(true)
		if slot_card.is_empty():
			continue
		tank_card["tank_nights"] = 0
		tank_slots[slot_name] = {}
		tank_card["tank_slots"] = tank_slots
		crafted_cards[tank_index] = tank_card
		var slot_kind := "material"
		if slot_name == "recipe":
			slot_kind = "blueprint"
			blueprint_cards.append(slot_card)
		else:
			material_cards.append(slot_card)
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
		return {
			"kind": slot_kind,
			"id": str(slot_card.get("id", "")),
			"display_name": str(slot_card.get("display_name", slot_card.get("result", slot_card.get("type", "")))),
			"slot": slot_name,
		}
	return {}

func abort_tank_process_and_unload_all(tank_id: String) -> Dictionary:
	if tank_id.is_empty():
		return {"ok": false, "message": "Tank not found", "cards": []}
	var tank_index := _find_crafted_card_index(tank_id)
	if tank_index == -1:
		return {"ok": false, "message": "Tank not found", "cards": []}
	var tank_card: Dictionary = Dictionary(crafted_cards[tank_index]).duplicate(true)
	var machine_type := str(tank_card.get("type", ""))
	if not MachineRulesData.is_machine(machine_type):
		return {"ok": false, "message": "Card is not a machine", "cards": []}
	var had_active_batch := not Dictionary(tank_card.get("tank_batch", {})).is_empty()
	var tank_slots := MachineRulesData.normalize_slots(machine_type, Dictionary(tank_card.get("tank_slots", {})))
	var unloaded_cards: Array = []
	var unload_order := MachineRulesData.slot_names(machine_type).duplicate()
	unload_order.reverse()
	for slot_name in unload_order:
		var slot_card: Dictionary = Dictionary(tank_slots.get(slot_name, {})).duplicate(true)
		if slot_card.is_empty():
			continue
		tank_slots[slot_name] = {}
		var withdrawn_kind := "material"
		if slot_name == "recipe":
			withdrawn_kind = "blueprint"
			blueprint_cards.append(slot_card)
		else:
			material_cards.append(slot_card)
		unloaded_cards.append({
			"kind": withdrawn_kind,
			"id": str(slot_card.get("id", "")),
			"display_name": str(slot_card.get("display_name", slot_card.get("result", slot_card.get("type", "")))),
			"slot": slot_name,
		})
	tank_card["tank_nights"] = 0
	tank_card["tank_batch"] = {}
	tank_card["tank_slots"] = tank_slots
	if machine_type == "mushroom_bed":
		tank_card["feed_nights_left"] = 0  # emptied: the old compost goes too
	crafted_cards[tank_index] = tank_card
	if had_active_batch or not unloaded_cards.is_empty():
		save_programmed_cartridges()
		EventBus.outside_world_changed.emit()
	return {
		"ok": had_active_batch or not unloaded_cards.is_empty(),
		"stopped": had_active_batch,
		"cards": unloaded_cards,
		"message": "%s unloaded" % MachineRulesData.label(machine_type),
	}

## "" when the culture in this tank has tonight's meal; else what it needs
## ("NEEDS BIOMASS"). Shown on the tank card.
func get_tank_feed_warning(tank_id: String) -> String:
	var index := _find_crafted_card_index(tank_id)
	if index == -1:
		return ""
	var tank: Dictionary = crafted_cards[index]
	var machine_type := str(tank.get("type", ""))
	if machine_type == "mushroom_bed":
		return _get_bed_feed_warning(tank)
	if machine_type == "fermenting_jar":
		return _get_jar_warning(tank)
	var slots := _normalize_saved_tank_slots(Dictionary(tank.get("tank_slots", {})))
	var culture: Dictionary = Dictionary(slots.get("culture", {}))
	if culture.is_empty():
		return ""
	var diet := TankProcessRulesData.feed_for_culture(str(culture.get("type", "")))
	var feed: Dictionary = Dictionary(slots.get("feed", {}))
	if str(feed.get("type", "")) == diet and int(feed.get("quantity", 0)) > 0:
		return ""
	if diet == "growth_medium" and int(tank.get("feed_nights_left", 0)) > 0:
		return ""
	if diet in TankProcessRulesData.EATS_FROM_TABLE and _get_total_material_quantity(diet) > 0:
		return ""
	return "NEEDS %s" % _default_material_display_name(diet).to_upper()

func _get_bed_feed_warning(bed: Dictionary) -> String:
	var slots := MachineRulesData.normalize_slots("mushroom_bed", Dictionary(bed.get("tank_slots", {})))
	if Dictionary(slots.get("culture", {})).is_empty():
		return ""
	var feed: Dictionary = Dictionary(slots.get("feed", {}))
	if int(feed.get("quantity", 0)) > 0 or int(bed.get("feed_nights_left", 0)) > 0:
		return ""
	if _get_total_material_quantity(str(MachineRulesData.spec("mushroom_bed").get("eats_table", ""))) > 0:
		return ""
	# Tonight's meal leaves scraps before the bed eats.
	for meal_variant in OPERATOR_MEALS:
		if _get_total_material_quantity(str(Dictionary(meal_variant).get("type", ""))) > 0:
			return ""
	return "NEEDS WASTE"

func get_active_tank_batches() -> Array:
	var batches: Array = []
	var into_day := fmod(get_run_clock(), DAY_LENGTH_SECONDS)
	for crafted_card_variant in crafted_cards:
		if typeof(crafted_card_variant) != TYPE_DICTIONARY:
			continue
		var tank: Dictionary = crafted_card_variant
		if str(tank.get("type", "")) == "mushroom_bed":
			var bed_batch := _get_bed_batch(tank, into_day)
			if not bed_batch.is_empty():
				batches.append(bed_batch)
			continue
		if str(tank.get("type", "")) == "fermenting_jar":
			if _get_jar_warning(tank).is_empty():
				var jar_slots := MachineRulesData.normalize_slots("fermenting_jar", Dictionary(tank.get("tank_slots", {})))
				var jar_recipe := MachineRulesData.jar_recipe("fermenting_jar", str(Dictionary(jar_slots.get("culture", {})).get("type", "")), str(Dictionary(jar_slots.get("food", {})).get("type", "")))
				var jar_needed := maxi(int(jar_recipe.get("nights", 1)), 1)
				var jar_done := mini(int(tank.get("tank_nights", 0)), jar_needed - 1)
				batches.append({"tank_id": str(tank.get("id", "")), "process_id": "fermenting_jar", "display_name": "Preserves", "duration": float(jar_needed) * DAY_LENGTH_SECONDS, "remaining": maxf(float(jar_needed - jar_done - 1) * DAY_LENGTH_SECONDS + DAY_LENGTH_SECONDS - into_day, 0.0)})
			continue
		if str(tank.get("type", "")) != "tank":
			continue
		var spec := TankProcessRulesData.process_for_culture_and_recipe(Dictionary(tank.get("tank_slots", {})))
		if spec.is_empty():
			continue
		# No bar while tonight's meal is missing: the night would not count.
		if not get_tank_feed_warning(str(tank.get("id", ""))).is_empty():
			continue
		var needed := TankProcessRulesData.nights_for_process(str(spec.get("process_id", "")))
		var done := int(tank.get("tank_nights", 0))
		batches.append({
			"tank_id": str(tank.get("id", "")),
			"process_id": str(spec.get("process_id", "")),
			"display_name": str(spec.get("display_name", "Tank")),
			"duration": float(needed) * DAY_LENGTH_SECONDS,
			"remaining": maxf(float(needed - done - 1) * DAY_LENGTH_SECONDS + DAY_LENGTH_SECONDS - into_day, 0.0),
		})
	return batches

func _get_bed_batch(bed: Dictionary, into_day: float) -> Dictionary:
	var slots := MachineRulesData.normalize_slots("mushroom_bed", Dictionary(bed.get("tank_slots", {})))
	if Dictionary(slots.get("culture", {})).is_empty() or not _get_bed_feed_warning(bed).is_empty():
		return {}
	var needed := MachineRulesData.nights_needed("mushroom_bed")
	var done := mini(int(bed.get("tank_nights", 0)), needed - 1)
	return {
		"tank_id": str(bed.get("id", "")),
		"process_id": "mushroom_bed",
		"display_name": "Mushrooms",
		"duration": float(needed) * DAY_LENGTH_SECONDS,
		"remaining": maxf(float(needed - done - 1) * DAY_LENGTH_SECONDS + DAY_LENGTH_SECONDS - into_day, 0.0),
	}

## Tanks run by nights now (_resolve_tanks_night); nothing starts by the second.
func start_available_tank_processes() -> Array:
	return []

func tick_tank_processes() -> Array:
	return []

func _result_name_to_type(result_name: String) -> String:
	return result_name.strip_edges().to_lower().replace(" ", "_").replace("-", "_")

func _default_material_display_name(material_type: String) -> String:
	return material_type.replace("_", " ").capitalize()

func _add_dog_card(entry: Dictionary = {}) -> Dictionary:
	var dog_card := _default_dog_card(entry)
	dog_cards.append(dog_card)
	return dog_card.duplicate(true)

func _apply_dog_supply_effect(dog_card: Dictionary, supply_key: String) -> Dictionary:
	var normalized := supply_key.strip_edges().to_upper().replace("_", " ")
	var energy_gain := 0
	var hp_gain := 0
	var success_message := ""
	match normalized:
		"BONE":
			energy_gain = 2
			success_message = "Dog fed"
		"DRY RATIONS":
			energy_gain = 3
			success_message = "Dog fed"
		"MEDICINE":
			hp_gain = 2
			success_message = "Dog treated"
		_:
			return {"ok": false, "message": "%s cannot be used on the dog" % _default_material_display_name(_result_name_to_type(normalized))}
	var next_dog := dog_card.duplicate(true)
	var current_energy := int(next_dog.get("energy", 0))
	var max_dog_energy := int(next_dog.get("max_energy", DOG_MAX_ENERGY))
	var current_hp := int(next_dog.get("hp", 0))
	var max_dog_hp := int(next_dog.get("max_hp", DOG_MAX_HP))
	if energy_gain > 0:
		if current_energy >= max_dog_energy:
			return {"ok": false, "message": "Dog energy is already full"}
		next_dog["energy"] = mini(current_energy + energy_gain, max_dog_energy)
	if hp_gain > 0:
		if current_hp >= max_dog_hp:
			return {"ok": false, "message": "Dog HP is already full"}
		next_dog["hp"] = mini(current_hp + hp_gain, max_dog_hp)
	if int(next_dog.get("hp", 0)) > 0:
		next_dog["status"] = "active"
	return {"ok": true, "message": success_message, "dog_card": next_dog}

func _default_equipment_totals() -> Dictionary:
	return {
		"attack": 0,
		"armor": 0,
		"stealth": 0,
		"utility": 0,
	}

func _sum_equipment_slot_totals(slots: Array) -> Dictionary:
	var totals := _default_equipment_totals()
	for slot_variant in slots:
		if typeof(slot_variant) != TYPE_DICTIONARY:
			continue
		var slot_entry := Dictionary(slot_variant)
		var spec := _get_equipment_type_spec(str(slot_entry.get("item_type", "")))
		if spec.is_empty():
			continue
		var stats: Dictionary = Dictionary(spec.get("stats", {}))
		for stat_name in totals.keys():
			totals[stat_name] = int(totals.get(stat_name, 0)) + int(stats.get(stat_name, 0))
	return totals

func _get_equipment_type_spec(equipment_type: String) -> Dictionary:
	if EQUIPMENT_TYPE_SPECS.has(equipment_type):
		return Dictionary(EQUIPMENT_TYPE_SPECS[equipment_type]).duplicate(true)
	return {}

func _get_equipment_display_name(equipment_type: String) -> String:
	var spec := _get_equipment_type_spec(equipment_type)
	if not spec.is_empty():
		return str(spec.get("display_name", equipment_type.replace("_", " ").capitalize()))
	return equipment_type.replace("_", " ").capitalize()

func _is_equipment_result_name(result_name: String) -> bool:
	return not _get_equipment_type_spec(_result_name_to_type(result_name)).is_empty()

func _is_drone_result_name(result_name: String) -> bool:
	var normalized_type := _result_name_to_type(result_name).replace("_drone", "")
	return DRONE_TYPE_DEFS.has(normalized_type)

func _get_equipment_card_type(card_id: String) -> String:
	var index := _find_equipment_card_index(card_id)
	return str(Dictionary(equipment_cards[index]).get("type", "")) if index != -1 else ""

## Ids stay unique when cards are taken out in the same second (the list size
## alone repeats after a card is fitted and another comes out).
var _equipment_serial := 0
func _next_equipment_serial() -> int:
	_equipment_serial += 1
	return equipment_cards.size() * 1000 + _equipment_serial

func _find_equipment_card_index(card_id: String) -> int:
	if card_id.is_empty():
		return -1
	for card_index in range(equipment_cards.size()):
		if str(equipment_cards[card_index].get("id", "")) == card_id:
			return card_index
	return -1

func _add_equipment_card(entry: Dictionary) -> Dictionary:
	var equipment_type := str(entry.get("type", ""))
	equipment_type = str(EngineRules.LEGACY_CARD_TYPES.get(equipment_type, equipment_type))
	var spec := _get_equipment_type_spec(equipment_type)
	if spec.is_empty():
		return {}
	var stats := Dictionary(spec.get("stats", {})).duplicate(true)
	var card := {
		"id": "equipment_%d_%d" % [int(Time.get_unix_time_from_system()), _next_equipment_serial()],
		"type": equipment_type,
		"display_name": str(entry.get("display_name", spec.get("display_name", _get_equipment_display_name(equipment_type)))),
		"stats": stats,
	}
	if EngineRules.is_engine_card_type(equipment_type):
		card["engine"] = EngineRules.make_engine(EngineRules.tier_of_card_type(equipment_type))
	equipment_cards.append(card)
	return card.duplicate(true)

func _equip_equipment_into_slots(card_id: String, slots: Array) -> Dictionary:
	var equipment_index := _find_equipment_card_index(card_id)
	if equipment_index == -1:
		return {"ok": false, "message": "Equipment card not found"}
	var equipment_card := Dictionary(equipment_cards[equipment_index]).duplicate(true)
	var equipment_type := str(equipment_card.get("type", ""))
	var spec := _get_equipment_type_spec(equipment_type)
	if spec.is_empty():
		return {"ok": false, "message": "Unsupported equipment"}
	if EngineRules.is_engine_card_type(equipment_type) or EngineRules.is_sensor_card_type(equipment_type):
		return {"ok": false, "message": "%s fits only into a drone" % str(spec.get("display_name", "It"))}
	var next_slots := _normalize_equipment_slots(slots)
	for slot_index in range(next_slots.size()):
		var slot_entry := Dictionary(next_slots[slot_index]).duplicate(true)
		if not str(slot_entry.get("item_type", "")).is_empty():
			continue
		slot_entry["item_type"] = equipment_type
		slot_entry["display_name"] = str(spec.get("display_name", _get_equipment_display_name(equipment_type)))
		next_slots[slot_index] = slot_entry
		equipment_cards.remove_at(equipment_index)
		return {
			"ok": true,
			"slots": next_slots,
			"slot_index": slot_index,
			"display_name": str(slot_entry.get("display_name", "Equipment")),
			"type": equipment_type,
		}
	return {"ok": false, "message": "No free equipment slot"}

func _unequip_equipment_from_slots(slots: Array, slot_index: int) -> Dictionary:
	var next_slots := _normalize_equipment_slots(slots)
	if slot_index < 0 or slot_index >= next_slots.size():
		return {"ok": false, "message": "Equipment slot not found"}
	var slot_entry := Dictionary(next_slots[slot_index]).duplicate(true)
	var equipment_type := str(slot_entry.get("item_type", ""))
	if equipment_type.is_empty():
		return {"ok": false, "message": "Equipment slot is empty"}
	var display_name := str(slot_entry.get("display_name", ""))
	if display_name.is_empty():
		display_name = _get_equipment_display_name(equipment_type)
	var equipment_card := _add_equipment_card({
		"type": equipment_type,
		"display_name": display_name,
	})
	if equipment_card.is_empty():
		return {"ok": false, "message": "Failed to extract equipment"}
	next_slots[slot_index] = {
		"slot_index": slot_index,
		"item_type": "",
		"display_name": "",
	}
	return {
		"ok": true,
		"slots": next_slots,
		"slot_index": slot_index,
		"display_name": display_name,
		"type": equipment_type,
		"equipment_card": equipment_card,
	}

func _build_recipe(recipe_id: String, result_name: String, parts: Array, subject_key: String) -> Dictionary:
	var normalized_parts: Array = _sanitize_recipe_parts(parts.duplicate(true))
	return {
		"id": recipe_id,
		"result": result_name.to_upper(),
		"formula_parts": normalized_parts,
		"formula": "%s = %s" % [result_name.to_upper(), _join_formula_parts(normalized_parts)],
		"subject_key": subject_key,
	}

func _join_formula_parts(parts: Array) -> String:
	var text_parts: Array[String] = []
	for part_variant in parts:
		text_parts.append(str(part_variant))
	return " + ".join(text_parts)

func _consume_material_quantity(card_id: String, amount: int) -> bool:
	if card_id.is_empty() or amount <= 0:
		return false
	for card_index in range(material_cards.size()):
		var card: Dictionary = material_cards[card_index]
		if str(card.get("id", "")) != card_id:
			continue
		var quantity := maxi(int(card.get("quantity", 0)), 0)
		if quantity < amount:
			return false
		quantity -= amount
		if quantity <= 0:
			material_cards.remove_at(card_index)
		else:
			material_cards[card_index]["quantity"] = quantity
		return true
	return false

func _has_material_quantity(card_id: String, amount: int) -> bool:
	if card_id.is_empty() or amount <= 0:
		return false
	for card_variant in material_cards:
		if typeof(card_variant) != TYPE_DICTIONARY:
			continue
		var card: Dictionary = card_variant
		if str(card.get("id", "")) != card_id:
			continue
		return maxi(int(card.get("quantity", 0)), 0) >= amount
	return false

func _add_material_card(material_entry: Dictionary) -> Dictionary:
	var material_type := str(material_entry.get("type", ""))
	if material_type.is_empty():
		return {}
	var quantity := maxi(int(material_entry.get("quantity", 0)), 0)
	if quantity <= 0:
		return {}
	var card := {
		"id": "material_%d_%d" % [int(Time.get_unix_time_from_system()), material_cards.size()],
		"type": material_type,
		"display_name": str(material_entry.get("display_name", _default_material_display_name(material_type))),
		"quantity": quantity,
		"source_enemy_type": str(material_entry.get("source_enemy_type", "")),
		"source_location_type": str(material_entry.get("source_location_type", "")),
		"source_recipe_id": str(material_entry.get("source_recipe_id", "")),
	}
	material_cards.append(card)
	return card.duplicate(true)

## Adds to the first card of that type on the table (or makes one).
func _add_material_to_stack(material_type: String, quantity: int) -> Dictionary:
	if quantity <= 0:
		return {}
	for index in range(material_cards.size()):
		if str(Dictionary(material_cards[index]).get("type", "")) == material_type and int(Dictionary(material_cards[index]).get("hungry_nights", 0)) == 0:
			material_cards[index]["quantity"] = int(material_cards[index].get("quantity", 0)) + quantity
			return Dictionary(material_cards[index]).duplicate(true)
	return _add_material_card({"type": material_type, "quantity": quantity})

func _get_total_material_quantity(material_type: String) -> int:
	var total := 0
	for material_variant in material_cards:
		if typeof(material_variant) != TYPE_DICTIONARY:
			continue
		var material_card: Dictionary = material_variant
		if str(material_card.get("type", "")) != material_type:
			continue
		total += maxi(int(material_card.get("quantity", 0)), 0)
	return total

func consume_material_type_quantity(material_type: String, amount: int) -> int:
	if material_type.is_empty() or amount <= 0:
		return 0
	var remaining := amount
	var consumed := 0
	for card_index in range(material_cards.size() - 1, -1, -1):
		var material_card: Dictionary = material_cards[card_index]
		if str(material_card.get("type", "")) != material_type:
			continue
		var quantity := maxi(int(material_card.get("quantity", 0)), 0)
		if quantity <= 0:
			continue
		var spend := mini(quantity, remaining)
		quantity -= spend
		remaining -= spend
		consumed += spend
		if quantity <= 0:
			material_cards.remove_at(card_index)
		else:
			material_cards[card_index]["quantity"] = quantity
		if remaining <= 0:
			break
	return consumed

func charge_bot_with_power_units(bot_index: int, max_units: int = BOT_POWER_CAPACITY) -> Dictionary:
	return charge_bot_with_power_units_and_operator_cost(bot_index, max_units, 0)

func charge_bot_with_operator_effort(bot_index: int, charge_units: int = BOT_POWER_CAPACITY, operator_energy_cost: int = 1) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Invalid bot"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "Bot is outside"}
	if not is_run_active():
		return {"ok": false, "message": "Operator unavailable"}
	if int(operator_state.get("energy", 0)) < operator_energy_cost:
		return {"ok": false, "message": "Operator too tired"}
	var max_power_charge := int(bot_loadouts[bot_index].get("max_power_charge", BOT_POWER_CAPACITY))
	var current_power := int(bot_loadouts[bot_index].get("power_charge", 0))
	var added_charge := mini(maxi(charge_units, 0), maxi(max_power_charge - current_power, 0))
	if added_charge <= 0:
		return {"ok": false, "message": "Bot already full"}
	operator_state["energy"] = maxi(int(operator_state.get("energy", 0)) - operator_energy_cost, 0)
	operator_state["status"] = "exhausted" if int(operator_state.get("energy", 0)) <= 0 else "active"
	bot_loadouts[bot_index]["power_charge"] = current_power + added_charge
	_sync_power_card_count(bot_loadouts[bot_index])
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"charged": added_charge,
		"operator_energy_cost": operator_energy_cost,
		"operator_energy": int(operator_state.get("energy", 0)),
		"power_charge": int(bot_loadouts[bot_index].get("power_charge", 0)),
		"message": "%s charged" % _bot_display_name(bot_index),
	}

func charge_bot_with_power_units_and_operator_cost(bot_index: int, max_units: int = BOT_POWER_CAPACITY, operator_energy_cost: int = 0) -> Dictionary:
	if bot_index < 0 or bot_index >= bot_loadouts.size():
		return {"ok": false, "message": "Invalid bot"}
	if not is_bot_available_in_workshop(bot_index):
		return {"ok": false, "message": "Bot is outside"}
	if operator_energy_cost > 0:
		if not is_run_active():
			return {"ok": false, "message": "Operator unavailable"}
		if int(operator_state.get("energy", 0)) < operator_energy_cost:
			return {"ok": false, "message": "Operator too tired"}
	var max_power_charge := int(bot_loadouts[bot_index].get("max_power_charge", BOT_POWER_CAPACITY))
	var current_power := int(bot_loadouts[bot_index].get("power_charge", 0))
	var missing_power := maxi(max_power_charge - current_power, 0)
	if missing_power <= 0:
		return {"ok": false, "message": "Bot already full"}
	var consumed := consume_material_type_quantity("power_unit", mini(missing_power, maxi(max_units, 0)))
	if consumed <= 0:
		return {"ok": false, "message": "No power units"}
	if operator_energy_cost > 0:
		operator_state["energy"] = maxi(int(operator_state.get("energy", 0)) - operator_energy_cost, 0)
		operator_state["status"] = "exhausted" if int(operator_state.get("energy", 0)) <= 0 else "active"
	bot_loadouts[bot_index]["power_charge"] = current_power + consumed
	_sync_power_card_count(bot_loadouts[bot_index])
	_refresh_bot_predictions()
	save_programmed_cartridges()
	EventBus.operator_state_changed.emit(get_operator_state())
	EventBus.bot_loadouts_changed.emit(bot_loadouts)
	EventBus.outside_world_changed.emit()
	return {
		"ok": true,
		"charged": consumed,
		"operator_energy_cost": operator_energy_cost,
		"operator_energy": int(operator_state.get("energy", 0)),
		"power_charge": int(bot_loadouts[bot_index].get("power_charge", 0)),
		"message": "%s charged" % _bot_display_name(bot_index),
	}

func _get_enemy_type_definition(enemy_type: String) -> Dictionary:
	if ENEMY_TYPE_DEFS.has(enemy_type):
		return Dictionary(ENEMY_TYPE_DEFS[enemy_type])
	return {
		"label": enemy_type.replace("_", " ").capitalize(),
		"attack": 1,
		"hp": 3,
		"threat_level": 1,
	}

func _generate_markov_name(corpus: Array, allow_two_words: bool) -> String:
	var base_name := _generate_markov_token(corpus)
	if allow_two_words and rng.randf() < 0.28:
		return "%s %s" % [base_name, _generate_markov_token(corpus)]
	return base_name

func _generate_markov_token(corpus: Array) -> String:
	if corpus.is_empty():
		return "Unknown"
	var chain := {}
	var starters: Array = []
	for sample_variant in corpus:
		var sample := "^" + str(sample_variant).to_lower() + "$"
		for index in range(sample.length() - 1):
			var current_char := sample[index]
			var next_char := sample[index + 1]
			if current_char == "^":
				starters.append(next_char)
			if not chain.has(current_char):
				chain[current_char] = []
			chain[current_char].append(next_char)
	var token := ""
	var current := "^"
	var min_length := 5
	var max_length := 11
	while token.length() < max_length:
		var options: Array = starters if current == "^" else chain.get(current, [])
		if options.is_empty():
			break
		var next_char := str(options[rng.randi() % options.size()])
		if next_char == "$":
			if token.length() >= min_length:
				break
			current = "^"
			continue
		token += next_char
		current = next_char
	if token.is_empty():
		token = str(corpus[0])
	return token.capitalize()

func _default_location_display_name(location_type: String) -> String:
	return location_type.replace("_", " ").capitalize()

func _default_enemy_display_name(enemy_type: String) -> String:
	var enemy_def := _get_enemy_type_definition(enemy_type)
	return str(enemy_def.get("label", enemy_type.replace("_", " ").capitalize()))

func _serialize_vector(vector: Vector2) -> Dictionary:
	return {"x": int(vector.x), "y": int(vector.y)}

func _serialize_vector_array(vectors: Array) -> Array:
	var data: Array = []
	for vector in vectors:
		data.append(_serialize_vector(Vector2(vector)))
	return data

func _vector_from_variant(value: Variant, fallback: Vector2) -> Vector2:
	if typeof(value) == TYPE_DICTIONARY:
		return Vector2(int(value.get("x", fallback.x)), int(value.get("y", fallback.y)))
	if value is Vector2:
		return value
	return fallback

func _vector_array_from_variant(value: Variant) -> Array:
	var result: Array = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for entry in value:
		result.append(_vector_from_variant(entry, get_shelter_position()))
	return result

func _sync_power_card_count(state: Dictionary):
	var power_charge := int(state.get("power_charge", 0))
	if power_charge <= 0:
		state["power_card_count"] = 0
		return
	state["power_card_count"] = maxi(ceili(float(power_charge) / float(BOT_POWER_CAPACITY)), 1)

func _get_first_charged_power_unit_slot_index() -> int:
	for slot_index in range(power_unit_slots.size()):
		if is_power_unit_charged(slot_index):
			return slot_index
	return -1
