extends Control

const BalanceData := preload("res://scripts/data/Balance.gd")

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")
const WorkshopCardRuntimeData := preload("res://scripts/ui/WorkshopCardRuntime.gd")
const WorkshopTableControllerData := preload("res://scripts/ui/WorkshopTableController.gd")
const WorkshopEnemyProcessesData := preload("res://scripts/ui/WorkshopEnemyProcesses.gd")
const WorkshopStorageRuntimeData := preload("res://scripts/ui/WorkshopStorageRuntime.gd")
const WorkshopCombatRuntimeData := preload("res://scripts/ui/WorkshopCombatRuntime.gd")
const WorkshopStateTableRuntimeData := preload("res://scripts/ui/WorkshopStateTableRuntime.gd")
const WorkshopDragDropRuntimeData := preload("res://scripts/ui/WorkshopDragDropRuntime.gd")
const WorkshopUnitInteractionsRuntimeData := preload("res://scripts/ui/WorkshopUnitInteractionsRuntime.gd")
const WorkshopUnitRuntimeData := preload("res://scripts/ui/WorkshopUnitRuntime.gd")
const WorkshopTableCardDataRuntimeData := preload("res://scripts/ui/WorkshopTableCardDataRuntime.gd")
const JournalPagesData := preload("res://scripts/ui/JournalPages.gd")
const JournalNavData := preload("res://scripts/ui/JournalNav.gd")
const WorkshopOverlayRuntimeData := preload("res://scripts/ui/WorkshopOverlayRuntime.gd")
const WorkshopStackRuntimeData := preload("res://scripts/ui/WorkshopStackRuntime.gd")
const StateTableCardRegistryData := preload("res://scripts/data/StateTableCardRegistry.gd")
const PROGRAMMING_SCENE_PATH := "res://scenes/main/ProgrammingMain.tscn"
var MACHINE_CAPACITY: float = BalanceData.num("timings.machine_capacity")
var OUTSIDE_STEP_INTERVAL: float = BalanceData.num("timings.outside_step_seconds")
var CHARGE_PRODUCTION_INTERVAL: float = BalanceData.num("timings.charge_production_seconds")
var SHELTER_LEAK_TICK_INTERVAL: float = BalanceData.num("timings.shelter_leak_tick_seconds")
var ROUTE_SCAN_INTERVAL: float = BalanceData.num("timings.route_scan_seconds")
var JOURNAL_RESEARCH_INTERVAL: float = BalanceData.num("timings.journal_research_seconds")
var STUDY_STEP_SECONDS: float = JOURNAL_RESEARCH_INTERVAL
var BLUEPRINT_CRAFT_INTERVAL: float = BalanceData.num("timings.blueprint_craft_seconds")
var ENEMY_FIGHT_INTERVAL: float = BalanceData.num("timings.enemy_fight_seconds")
var ENEMY_CARD_INTERACTION_INTERVAL: float = BalanceData.num("timings.enemy_card_interaction_seconds")
var ENEMY_WANDER_INTERVAL: float = BalanceData.num("timings.enemy_wander_seconds")
var ENEMY_WANDER_STEP: float = BalanceData.num("timings.enemy_wander_step")
var BOT_RECOVERY_BASE_INTERVAL: float = BalanceData.num("timings.bot_recovery_base_seconds")
var BOT_RECOVERY_PER_TILE_INTERVAL: float = BalanceData.num("timings.bot_recovery_per_tile_seconds")
var BOT_RECOVERY_ENCOUNTER_INTERVAL: float = BalanceData.num("timings.bot_recovery_encounter_seconds")
var ENEMY_CAGE_CAPTURE_BASE_INTERVAL: float = BalanceData.num("timings.cage_capture_seconds")
var DOG_TAMING_BASE_INTERVAL: float = BalanceData.num("timings.dog_taming_seconds")
const ATTACK_FEEDBACK_DURATION := 0.22
const DAMAGE_FEEDBACK_DURATION := 0.30
const JUMP_FEEDBACK_DURATION := 0.26
const RESEARCH_FEEDBACK_DURATION := 0.72
const MERGE_FEEDBACK_DURATION := 0.40
const FLOATING_NUMBER_DURATION := 0.60
const DISCOVERY_BANNER_DURATION := 1.8
const BOT_LOG_PAGE_SIZE := 12
const STORAGE_PAGE_SIZE := 10
const TARGET_MARKER_FEEDBACK_DURATION := 1.6

const WALL_DARK := Color(0.08, 0.09, 0.11)
const WALL_MID := Color(0.11, 0.12, 0.15)
const WALL_BAND := Color(0.14, 0.15, 0.18)
const FLOOR := Color(0.20, 0.18, 0.16)
const FLOOR_SEAM := Color(0.28, 0.24, 0.20)
const PANEL_FILL := Color(0.13, 0.14, 0.16)
const PANEL_INNER := Color(0.16, 0.17, 0.19)
const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const STEEL := Color(0.20, 0.21, 0.24)
const STEEL_LIGHT := Color(0.30, 0.31, 0.35)
const STEEL_DARK := Color(0.10, 0.10, 0.11)
const ACCENT := Color(0.80, 0.66, 0.27)
const ACCENT_DIM := Color(0.53, 0.43, 0.18)
const TAPE := Color(0.84, 0.78, 0.60)
const TAPE_SHADE := Color(0.68, 0.61, 0.42)
const TAPE_HOLE := Color(0.20, 0.18, 0.13)
const TEXT := Color(0.92, 0.89, 0.82)
const GRID := Color(0.32, 0.34, 0.38, 0.85)
const TRAIL := Color(0.78, 0.62, 0.24, 0.85)
const SHADOW := Color(0.0, 0.0, 0.0, 0.24)
const DISK_OFF := Color(0.15, 0.16, 0.18)
const DISK_ON := Color(0.82, 0.67, 0.28)
const DISK_ROUTE := Color(0.39, 0.34, 0.25)
const MACHINE_CARD := Color(0.44, 0.17, 0.15)
const MACHINE_CARD_LIGHT := Color(0.55, 0.23, 0.20)
const MACHINE_CARD_SHADE := Color(0.26, 0.11, 0.10)
const CARD_SIZE := Vector2(128.0, 156.0)
const DRAG_THRESHOLD := 6.0
const DROP_OVERLAP_RATIO := 0.18
const _UNSAVED_POSITION := Vector2(-100000.0, -100000.0)
const ARK_SCENE_PATH := "res://scenes/main/ArkDeployment.tscn"
# After the operator dies, the RUN ENDED plaque shows this long before the Ark.
const RUN_END_TO_ARK_DELAY := 2.5
const ASCENT_SECONDS := 1.6
const FONT_SIZE_REGION := 24
const FONT_SIZE_BANNER := 14
const FONT_SIZE_VALUE := 12
const FONT_SIZE_CARD_TITLE := 8
const FONT_SIZE_CARD_META := 6
const FONT_SIZE_CARD_VALUE := 9
const FONT_SIZE_FLOATING_BASE := 14
const OperatorProfileArtData := preload("res://scripts/ui/OperatorProfileArt.gd")
const BOT_ROUTE_COLORS := [
	Color(0.82, 0.67, 0.28),
	Color(0.60, 0.76, 0.63),
]
const BOT_PREDICT_COLORS := [
	Color(0.82, 0.67, 0.28, 0.28),
	Color(0.60, 0.76, 0.63, 0.28),
]
const WORKSHOP_OPERATOR := {
	"name": "OP. LERA",
	"focus": "MECH / ARCHIVE",
}

@onready var map_region: Control = $MapRegion
@onready var background: ColorRect = $Background

var _outside_step_cooldown := 0.0
var _shelter_leak_tick_cooldown := SHELTER_LEAK_TICK_INTERVAL
var _charge_production_cooldown := CHARGE_PRODUCTION_INTERVAL
var _route_scan_cooldown := ROUTE_SCAN_INTERVAL
var _journal_research_cooldown := JOURNAL_RESEARCH_INTERVAL
var _study_hold_signature := ""
var _study_status: Dictionary = {}
var _study_status_logged := ""
var _blueprint_craft_cooldown := BLUEPRINT_CRAFT_INTERVAL
## Foraging (#13): the operator on a known place card gathers for FORAGE_SECONDS.
var FORAGE_SECONDS: float = BalanceData.num("timings.forage_seconds")
var _forage_location_id := ""
var _forage_cooldown := FORAGE_SECONDS
var _forage_blocked_key := ""
## The blueprint being crafted and how long it takes (recipes differ: rations 90 s).
var _blueprint_craft_key := ""
var _blueprint_craft_duration := BLUEPRINT_CRAFT_INTERVAL
var _enemy_fight_cooldowns := {}
var _enemy_card_interaction_cooldowns := {}
var _enemy_wander_cooldowns := {}
var _bot_recovery_process := {}
var _enemy_cage_capture_process := {}
var _dog_taming_process := {}
var _recovery_warned_bot := -1
var _selected_bot_index := 0
var _drag_candidate := {}
var _active_drag := {}
var _drag_start_root := Vector2.ZERO
var _drag_mouse_root := Vector2.ZERO
var _drag_pickup_offset := Vector2.ZERO
var _current_cursor_shape := Control.CURSOR_ARROW
var _table_machine_position := Vector2.ZERO
var _table_route_position := Vector2.ZERO
var _table_charge_position := Vector2.ZERO
var _table_journal_position := Vector2.ZERO
var _table_operator_position := Vector2.ZERO
var _table_trash_position := Vector2.ZERO
var _table_satellite_position := Vector2.ZERO
# Seconds the operator has sat on the SATELLITE card; at ASCENT_SECONDS the run saves and goes to the Ark.
var _ascent_elapsed := 0.0
var _stack_slot_positions: Array = []
var _stack_slot_positions_frame := -1
var _building_stack_slot_positions := false
# Set by a drop during play, so an operator saved on the satellite stays put
# when the run is continued until the player drops them there again.
var _ascent_armed := false
var _table_drone_positions := {}
var _table_cartridge_positions := {}
var _table_blank_positions := {}
# Cards stacked on the dragged card; they move with it (see _collect_stack_followers).
var _drag_followers: Array = []
var _run_end_elapsed := 0.0
var _table_location_positions := {}
var _table_enemy_positions := {}
var _table_dog_positions := {}
var _table_material_positions := {}
var _table_blueprint_positions := {}
var _table_mechanism_positions := {}
var _table_structure_positions := {}
var _table_equipment_positions := {}
var _combat_card_fx := {}
var _location_marker_fx := {}
var _floating_numbers := []
var _floating_announcements := []
## Feedback bubbles (one per card): {key, anchor, title, text, kind, timer, box}.
var _bubbles: Array = []
## Set when a click closed the journal or a panel: its release is eaten too.
var _swallow_release := false
const BUBBLE_DURATION := 4.0
var _journal_open := false
## Day timer: Space pauses, the speed button cycles x1/x2/x3. Time also stops
## while the journal, the drone log or storage is open.
var _time_paused := false
var _time_speed := 1
var _day_pause_rect := Rect2()
var _day_speed_rect := Rect2()
## Where the reader is in the journal (#7), shared rules with the bench and Ark.
var _journal_nav = JournalNavData.new()
var _journal_hits: Array = []
var _journal_viewed_subject_key := ""
var _campaign_check_cooldown := 0.0
var _bot_log_open := false
var _bot_log_bot_index := 0
var _bot_log_page_index := 0
var _bot_log_prev_rect := Rect2()
var _bot_log_next_rect := Rect2()
var _bot_log_close_rect := Rect2()
var _storage_open := false
var _storage_container_id := ""
var _storage_page_index := 0
var _storage_item_click_rects := []
var _storage_prev_rect := Rect2()
var _storage_next_rect := Rect2()
var _storage_close_rect := Rect2()
var _location_bunker_texture: Texture2D
var _location_cache_texture: Texture2D
var _location_pond_texture: Texture2D
var _location_crater_texture: Texture2D
var _location_tower_texture: Texture2D
var _location_surveillance_texture: Texture2D
var _location_facility_texture: Texture2D
var _location_field_texture: Texture2D
var _location_dump_texture: Texture2D
var _location_nest_texture: Texture2D
var _location_ruin_texture: Texture2D

func _get_state_table_position_store(kind: String) -> Dictionary:
	match StateTableCardRegistryData.normalize_kind(kind):
		"location":
			return _table_location_positions
		"enemy":
			return _table_enemy_positions
		"dog":
			return _table_dog_positions
		"material":
			return _table_material_positions
		"blueprint":
			return _table_blueprint_positions
		"mechanism":
			return _table_mechanism_positions
		"structure":
			return _table_structure_positions
		"equipment":
			return _table_equipment_positions
		_:
			return {}

func _get_default_state_table_card_position(kind: String, visible_index: int, workspace: Rect2) -> Vector2:
	match StateTableCardRegistryData.normalize_kind(kind):
		"location":
			return workspace.position + Vector2(520.0 + float(visible_index) * 18.0, workspace.end.y - 220.0 + absf(float(visible_index) - 1.5) * 6.0)
		"enemy":
			return workspace.position + Vector2(workspace.end.x - 240.0 + float(visible_index) * 14.0, workspace.end.y - 220.0 + absf(float(visible_index) - 1.0) * 6.0)
		"dog":
			return workspace.position + Vector2(workspace.size.x * 0.5 - 180.0 + float(visible_index) * 18.0, workspace.end.y - 214.0 + absf(float(visible_index) - 1.5) * 6.0)
		"material":
			return workspace.position + Vector2(360.0 + float(visible_index) * 16.0, workspace.end.y - 220.0 + absf(float(visible_index) - 1.5) * 6.0)
		"blueprint":
			return workspace.position + Vector2(508.0 + float(visible_index) * 18.0, workspace.end.y - 232.0 + absf(float(visible_index) - 1.5) * 6.0)
		"mechanism":
			return workspace.position + Vector2(600.0 + float(visible_index) * 18.0, workspace.end.y - 210.0 + absf(float(visible_index) - 1.5) * 6.0)
		"structure":
			return workspace.position + Vector2(600.0 + float(visible_index) * 18.0, workspace.end.y - 210.0 + absf(float(visible_index) - 1.5) * 6.0)
		"equipment":
			return workspace.position + Vector2(720.0 + float(visible_index) * 16.0, workspace.end.y - 212.0 + absf(float(visible_index) - 1.5) * 6.0)
		_:
			return workspace.position

# --- Rooms (#21) ---------------------------------------------------------------
# The table shows the room the operator is in. The shelter's fixed machines
# (BENCH, ROUTE TABLE, CHARGE, ARK), drones and tapes stay in the main room;
# the JOURNAL and the TRASH are in every room.
const ROOM_MOVABLE_KINDS := ["location", "material", "blueprint", "mechanism", "structure", "equipment", "dog"]
const ROOM_EXIT_OFFSET := Vector2(32.0, 24.0)
const ROOM_ENTRY_OFFSET := Vector2(220.0, 210.0)
## Set while placing night outputs of a machine in another room.
var _placement_room_override = null
var _room_rename_edit: LineEdit = null

func _current_room() -> String:
	return GameState.get_operator_room()

func _in_main_room() -> bool:
	return _current_room().is_empty()

func _card_room(kind: String, card_id: String) -> String:
	return GameState.get_card_room(GameState.get_state_table_card_layout_key(kind, card_id))

func _card_in_current_room(kind: String, card_id: String) -> bool:
	return _card_room(kind, card_id) == _current_room()

## A fixed machine's rect, or an empty rect far away when the table shows
## another room (so nothing there can touch it).
func _fixed_card_rect(machine: String) -> Rect2:
	if machine == "trash":
		return Rect2(_table_trash_position, CARD_SIZE)  # every room has its TRASH
	if not _in_main_room():
		return Rect2(Vector2(-100000.0, -100000.0), Vector2.ZERO)
	match machine:
		"bench":
			return Rect2(_table_machine_position, CARD_SIZE)
		"route":
			return Rect2(_table_route_position, CARD_SIZE)
		"charge":
			return Rect2(_table_charge_position, CARD_SIZE)
		"trash":
			return Rect2(_table_trash_position, CARD_SIZE)
		"satellite":
			return Rect2(_table_satellite_position, CARD_SIZE)
	return Rect2()

func _room_exit_rect() -> Rect2:
	if _in_main_room():
		return Rect2(Vector2(-100000.0, -100000.0), Vector2.ZERO)
	return Rect2(_get_table_workspace_rect(_rect_in_root(map_region)).position + ROOM_EXIT_OFFSET, CARD_SIZE)

func _room_entry_position() -> Vector2:
	return _get_table_workspace_rect(_rect_in_root(map_region)).position + ROOM_ENTRY_OFFSET

## The door a drop lands on: {"room": target room id, "rect"} or {}.
func _get_room_door_target(drop_rect: Rect2, moving_kind: String, moving_id: String) -> Dictionary:
	if not _in_main_room() and _has_meaningful_overlap(_room_exit_rect(), drop_rect, 0.30):
		return {"room": GameState.get_room_parent(_current_room()), "rect": _room_exit_rect(), "exit": true}
	for card_info in _get_table_visual_cards(_rect_in_root(map_region)):
		if str(card_info.get("kind", "")) != "structure":
			continue
		var room_id := str(Dictionary(card_info.get("card_data", {})).get("id", ""))
		if not GameState.is_room_card(room_id) or (moving_kind == "structure" and room_id == moving_id):
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30):
			return {"room": room_id, "rect": Rect2(card_info.get("rect", Rect2()))}
	return {}

## Moves the dragged card (and the movable cards stacked on it) through a
## door; the operator walking through takes the table with them.
func _try_room_door_drop(kind: String, drop_rect: Rect2) -> bool:
	if kind != "operator" and not kind in ROOM_MOVABLE_KINDS:
		return false
	var moving_id := "" if kind == "operator" else str(_active_drag.get("%s_id" % kind, ""))
	var door := _get_room_door_target(drop_rect, kind, moving_id)
	if door.is_empty():
		return false
	var target := str(door.get("room", ""))
	if kind == "structure" and GameState.is_room_card(moving_id) and GameState.room_contains(moving_id, target):
		_show_bubble("room", Rect2(door.get("rect", Rect2())), "Cannot", "A room cannot go inside itself.")
		return true
	var entry := _room_entry_position()
	if kind == "operator":
		GameState.set_operator_room(target)
		entry += Vector2(CARD_SIZE.x + 40.0, 0.0)  # beside the spot where cards come in
		_table_operator_position = entry
		GameState.set_workshop_card_position("operator_card", entry)
		_drag_followers = []
		EventBus.log_message.emit("The operator walks into %s" % " > ".join(GameState.get_room_path(target)))
		queue_redraw()
		return true
	var moved: Array = [{"kind": kind, "id": moving_id, "offset": Vector2.ZERO}]
	for follower in _drag_followers:
		if str(follower.get("kind", "")) in ROOM_MOVABLE_KINDS:
			moved.append({"kind": str(follower.get("kind", "")), "id": str(follower.get("identifier", "")), "offset": Vector2(follower.get("offset", Vector2.ZERO))})
	_drag_followers = []
	for item in moved:
		var key := GameState.get_state_table_card_layout_key(str(item.kind), str(item.id))
		if str(item.kind) == "structure" and GameState.is_room_card(str(item.id)) and GameState.room_contains(str(item.id), target):
			continue
		GameState.set_card_room(key, target)
		_placement_room_override = target
		_set_state_table_card_position(str(item.kind), str(item.id), entry + Vector2(item.offset))
		_placement_room_override = null
	GameState.save_programmed_cartridges()
	EventBus.log_message.emit("Moved %d card%s into %s" % [moved.size(), "" if moved.size() == 1 else "s", GameState.get_room_name(target)])
	queue_redraw()
	return true

func _open_room_rename(room_id: String, card_rect: Rect2) -> void:
	if _room_rename_edit != null and is_instance_valid(_room_rename_edit):
		_room_rename_edit.queue_free()
	var edit := LineEdit.new()
	edit.text = GameState.get_room_name(room_id)
	edit.max_length = 18
	edit.select_all_on_focus = true
	edit.position = card_rect.position + Vector2(4.0, 4.0)
	edit.size = Vector2(card_rect.size.x - 8.0, 22.0)
	edit.add_theme_font_size_override("font_size", 11)
	add_child(edit)
	edit.grab_focus()
	edit.select_all()
	var finish := func(text: String) -> void:
		if GameState.rename_room(room_id, text):
			EventBus.log_message.emit("Room renamed %s" % GameState.get_room_name(room_id))
		if is_instance_valid(edit):
			edit.queue_free()
		queue_redraw()
	edit.text_submitted.connect(finish)
	edit.focus_exited.connect(func() -> void: finish.call(edit.text))
	_room_rename_edit = edit

func _sync_state_table_card_positions(kind: String, workspace: Rect2) -> void:
	var store := _get_state_table_position_store(kind)
	var valid_ids := {}
	var unsaved_ids: Array[String] = []
	for card_data in GameState.get_state_table_cards(kind):
		var card_id := str(card_data.get("id", ""))
		if card_id.is_empty():
			continue
		valid_ids[card_id] = true
		if not store.has(card_id):
			var layout_key := GameState.get_state_table_card_layout_key(kind, card_id)
			var saved := GameState.get_workshop_card_position(layout_key, _UNSAVED_POSITION)
			if saved == _UNSAVED_POSITION:
				unsaved_ids.append(card_id)
			else:
				store[card_id] = _clamp_table_position(saved, CARD_SIZE, workspace)
	# Cards without a saved position start as a tidy column at the kind's
	# default spot, moved up just enough for the whole column to fit.
	if not unsaved_ids.is_empty():
		var column_positions := WorkshopStackRuntimeData.build_column_positions(
			_get_default_state_table_card_position(kind, 0, workspace),
			unsaved_ids.size(),
			CARD_SIZE,
			workspace
		)
		for column_index in range(unsaved_ids.size()):
			store[unsaved_ids[column_index]] = _clamp_table_position(Vector2(column_positions[column_index]), CARD_SIZE, workspace)
			var new_key := GameState.get_state_table_card_layout_key(kind, unsaved_ids[column_index])
			if not GameState.has_card_room(new_key) and not _in_main_room():
				GameState.set_card_room(new_key, _current_room())
	for card_id in store.keys():
		if not valid_ids.has(card_id):
			store.erase(card_id)

func _append_state_table_visual_cards(cards: Array, kind: String, rect: Rect2) -> void:
	var store := _get_state_table_position_store(kind)
	var id_field := StateTableCardRegistryData.get_id_field(kind)
	for card_data in GameState.get_state_table_cards(kind):
		var card_id := str(card_data.get("id", ""))
		if card_id.is_empty() or _is_dragging_table_card(kind, card_id):
			continue
		if not _card_in_current_room(kind, card_id):
			continue
		var card_pos := Vector2(store.get(card_id, rect.position))
		card_pos += _get_card_feedback_offset(kind, card_id)
		var visual_card := {
			"kind": StateTableCardRegistryData.normalize_kind(kind),
			"rect": Rect2(card_pos, CARD_SIZE),
			"card_data": card_data,
			"z": card_pos.y + CARD_SIZE.y,
		}
		if not id_field.is_empty():
			visual_card[id_field] = card_id
		cards.append(visual_card)

func _set_state_table_card_position(kind: String, card_id: String, position: Vector2) -> void:
	if card_id.is_empty():
		return
	var store := _get_state_table_position_store(kind)
	store[card_id] = position
	var layout_key := GameState.get_state_table_card_layout_key(kind, card_id)
	if not layout_key.is_empty():
		GameState.set_workshop_card_position(layout_key, position)
		# A card placed for the first time lies in the room the table shows
		# (or the room a machine making it stands in).
		if _placement_room_override != null:
			GameState.set_card_room(layout_key, str(_placement_room_override))
		elif not GameState.has_card_room(layout_key) and not _in_main_room():
			GameState.set_card_room(layout_key, _current_room())

func _remove_state_table_card_from_table(kind: String, card_id: String) -> void:
	if card_id.is_empty():
		return
	_get_state_table_position_store(kind).erase(card_id)
	var layout_key := GameState.get_state_table_card_layout_key(kind, card_id)
	if not layout_key.is_empty():
		GameState.clear_workshop_card_position(layout_key)

func _forget_state_table_card(kind: String, card_id: String) -> bool:
	if card_id.is_empty():
		return false
	if not GameState.forget_state_table_card(kind, card_id):
		return false
	_get_state_table_position_store(kind).erase(card_id)
	var layout_key := GameState.get_state_table_card_layout_key(kind, card_id)
	if not layout_key.is_empty():
		GameState.clear_workshop_card_position(layout_key)
	return true

func _set_non_state_table_card_position(kind: String, identifier, position: Vector2) -> void:
	match kind:
		"cartridge":
			_table_cartridge_positions[identifier] = position
			GameState.set_workshop_card_position("cartridge_%s" % str(identifier), position)
		"blank":
			_table_blank_positions[identifier] = position
			GameState.set_workshop_card_position("blank_%d" % int(identifier), position)
		"bot":
			_table_drone_positions[identifier] = position
			GameState.set_workshop_card_position("drone_%d" % int(identifier), position)

func _sync_programmed_cartridge_positions(workspace: Rect2) -> void:
	var valid_cartridge_ids := {}
	var visible_index := 0
	for cartridge_variant in GameState.get_shelf_programmed_cartridges():
		var cartridge: Dictionary = cartridge_variant
		var cartridge_id := str(cartridge.get("id", ""))
		valid_cartridge_ids[cartridge_id] = true
		if not _table_cartridge_positions.has(cartridge_id):
			var fallback := workspace.position + Vector2(36.0 + float(visible_index) * 34.0, workspace.end.y - 190.0 + absf(float(visible_index) - 1.5) * 8.0)
			_table_cartridge_positions[cartridge_id] = _clamp_table_position(
				GameState.get_workshop_card_position("cartridge_%s" % cartridge_id, fallback),
				CARD_SIZE,
				workspace
			)
		visible_index += 1
	for cartridge_id in _table_cartridge_positions.keys():
		if not valid_cartridge_ids.has(cartridge_id):
			_table_cartridge_positions.erase(cartridge_id)

func _sync_blank_card_positions(workspace: Rect2) -> void:
	var valid_blank_indices := {}
	var blank_count := GameState.get_blank_cartridge_count()
	# Unsaved blanks start as one tidy column, left of the TRASH card's default spot.
	var blank_anchor := Vector2(workspace.end.x - CARD_SIZE.x * 2.0 - 50.0, workspace.end.y - CARD_SIZE.y - 20.0)
	var blank_column := WorkshopStackRuntimeData.build_column_positions(blank_anchor, blank_count, CARD_SIZE, workspace)
	for blank_index in range(blank_count):
		valid_blank_indices[blank_index] = true
		if not _table_blank_positions.has(blank_index):
			_table_blank_positions[blank_index] = _clamp_table_position(
				GameState.get_workshop_card_position("blank_%d" % blank_index, Vector2(blank_column[blank_index])),
				CARD_SIZE,
				workspace
			)
	for blank_index in _table_blank_positions.keys():
		if not valid_blank_indices.has(blank_index):
			_table_blank_positions.erase(blank_index)

func _sync_drone_card_positions(workspace: Rect2) -> void:
	var valid_bot_indices := {}
	for bot_index in range(GameState.bot_loadouts.size()):
		valid_bot_indices[bot_index] = true
		if not _table_drone_positions.has(bot_index):
			_table_drone_positions[bot_index] = _clamp_table_position(
				GameState.get_workshop_card_position("drone_%d" % bot_index, workspace.position + Vector2(workspace.size.x - 320.0 + float(bot_index) * 146.0, 34.0)),
				CARD_SIZE,
				workspace
			)
	for stored_bot_index in _table_drone_positions.keys():
		if not valid_bot_indices.has(stored_bot_index):
			_table_drone_positions.erase(stored_bot_index)

func _append_programmed_cartridge_visual_cards(cards: Array, tape_data: Dictionary) -> void:
	for slot in tape_data["programmed_slots"]:
		var cartridge: Dictionary = slot["cartridge"]
		var cartridge_id := str(cartridge.get("id", ""))
		if _is_dragging_table_card("cartridge", cartridge_id):
			continue
		var cartridge_rect := Rect2(slot["rect"])
		cartridge_rect.position += _get_card_feedback_offset("cartridge", cartridge_id)
		cards.append({
			"kind": "cartridge",
			"rect": cartridge_rect,
			"cartridge_id": cartridge_id,
			"label": str(cartridge.get("label", "")),
			"selected": bool(slot["selected"]),
			"z": cartridge_rect.end.y,
		})

func _append_blank_visual_cards(cards: Array, tape_data: Dictionary) -> void:
	for slot in tape_data["blank_slots"]:
		if not bool(slot["filled"]):
			continue
		var blank_index := int(slot["index"])
		if _is_dragging_table_card("blank", blank_index):
			continue
		var blank_rect := Rect2(slot["rect"])
		blank_rect.position += _get_card_feedback_offset("blank", blank_index)
		cards.append({
			"kind": "blank",
			"rect": blank_rect,
			"blank_index": blank_index,
			"z": blank_rect.end.y,
		})

func _append_drone_visual_cards(cards: Array, rect: Rect2) -> void:
	for slot in _get_table_drone_data(rect):
		var bot_index := int(slot["index"])
		if _is_dragging_table_card("bot", bot_index):
			continue
		var moved_slot: Dictionary = slot.duplicate(true)
		var fx_offset := _get_card_feedback_offset("bot", bot_index)
		moved_slot["rect"] = Rect2(Rect2(slot["rect"]).position + fx_offset, Rect2(slot["rect"]).size)
		moved_slot["body_hotspot"] = Rect2(Rect2(slot["body_hotspot"]).position + fx_offset, Rect2(slot["body_hotspot"]).size)
		moved_slot["tape_badge_rect"] = Rect2(Rect2(slot["tape_badge_rect"]).position + fx_offset, Rect2(slot["tape_badge_rect"]).size)
		cards.append({
			"kind": "bot",
			"rect": Rect2(moved_slot["rect"]),
			"bot_index": bot_index,
			"slot": moved_slot,
			"z": Rect2(moved_slot["rect"]).end.y,
		})

func _begin_drag_candidate(root_point: Vector2, rect: Rect2, kind: String, extra: Dictionary = {}) -> void:
	var drag_state := WorkshopCardRuntimeData.begin_drag_candidate(root_point, rect, kind, extra)
	_drag_start_root = Vector2(drag_state.get("drag_start_root", root_point))
	_drag_pickup_offset = Vector2(drag_state.get("drag_pickup_offset", root_point - rect.position))
	_drag_candidate = Dictionary(drag_state.get("payload", {}))

func _ready():
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	background.visible = false
	map_region.position = Vector2.ZERO
	map_region.size = size
	map_region.gui_input.connect(_on_map_gui_input)

	EventBus.automaton_moved.connect(_refresh_labels)
	EventBus.status_changed.connect(_refresh_labels)
	EventBus.ptr_changed.connect(_refresh_labels)
	EventBus.acc_changed.connect(_refresh_labels)
	EventBus.energy_changed.connect(_refresh_labels)
	EventBus.log_message.connect(_on_log_message)
	EventBus.cartridges_changed.connect(_refresh_labels)
	EventBus.cartridge_selected.connect(_on_cartridge_selected)
	EventBus.bot_loadouts_changed.connect(_refresh_labels)
	EventBus.outside_world_changed.connect(_refresh_labels)
	EventBus.operator_state_changed.connect(_refresh_labels)
	_location_bunker_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_bunker.svg")
	_location_cache_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_cache.svg")
	_location_pond_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_pond.svg")
	_location_crater_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_crater.svg")
	_location_tower_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_tower.svg")
	_location_surveillance_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_surveillance_zone.svg")
	_location_facility_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_facility.svg")
	_location_field_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_field.svg")
	_location_dump_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_dump.svg")
	_location_nest_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_nest.svg")
	_location_ruin_texture = WorkshopArtData.load_svg_texture("res://assets/cards/location_ruin.svg")
	if not GameState.has_active_run():
		# Opened without a deployment (e.g. run from the editor): go to the Ark.
		call_deferred("_go_to_ark")
		return
	_refresh_labels()
	queue_redraw()

func _notification(what: int):
	if what == NOTIFICATION_RESIZED:
		if is_instance_valid(map_region):
			map_region.position = Vector2.ZERO
			map_region.size = size
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_set_cursor_shape(Control.CURSOR_ARROW)

func _process(delta: float):
	if _update_ascent(delta):
		return
	if GameState.has_active_run() and not GameState.is_run_active():
		_run_end_elapsed += delta
		if _run_end_elapsed >= RUN_END_TO_ARK_DELAY:
			_go_to_ark()
			return
	_tick_combat_feedback(delta)
	if not GameState.is_run_active():
		return
	if _is_time_stopped():
		return
	delta *= float(_time_speed)
	for night_variant in GameState.advance_run_clock(delta):
		_announce_night(Dictionary(night_variant))
	if not GameState.is_run_active():
		queue_redraw()
		return
	if int(Engine.get_process_frames()) % 10 == 0:
		queue_redraw()
	_campaign_check_cooldown -= delta
	if _campaign_check_cooldown <= 0.0:
		_campaign_check_cooldown = 1.0
		var act_before := GameState.get_current_act()
		var ticked_goals := GameState.update_campaign()
		var act_after := GameState.get_current_act()
		if act_after != act_before:
			# A new act opened: announce it above the JOURNAL.
			_floating_announcements.append({
				"position": Rect2(_table_journal_position, CARD_SIZE).get_center() + Vector2(0.0, -70.0),
				"text": "ACT %d" % (act_after + 1),
				"subtext": str(Dictionary(CampaignGoals.acts()[act_after]).get("title", "")),
				"timer": DISCOVERY_BANNER_DURATION * 1.5,
				"duration": DISCOVERY_BANNER_DURATION * 1.5,
			})
			EventBus.log_message.emit("ACT %d OPENS: %s" % [act_after + 1, str(Dictionary(CampaignGoals.acts()[act_after]).get("title", ""))])
		for goal in ticked_goals:
			EventBus.log_message.emit("GOAL DONE: %s. Reward: %s" % [str(goal.get("title", "")), CampaignGoals.reward_text(goal)])
			_floating_announcements.append({
				"position": Rect2(_table_journal_position, CARD_SIZE).get_center() + Vector2(0.0, -40.0),
				"text": "GOAL DONE",
				"subtext": str(goal.get("title", "")),
				"timer": DISCOVERY_BANNER_DURATION,
				"duration": DISCOVERY_BANNER_DURATION,
			})
			queue_redraw()
	_shelter_leak_tick_cooldown -= delta
	if _shelter_leak_tick_cooldown <= 0.0:
		GameState.tick_shelter_leaks(SHELTER_LEAK_TICK_INTERVAL)
		_shelter_leak_tick_cooldown = SHELTER_LEAK_TICK_INTERVAL
	_tick_charge_machine(delta)
	_tick_route_scan(delta)
	_tick_forage(delta)
	_tick_journal_research(delta)
	_tick_blueprint_crafting(delta)
	_tick_tank_process(delta)
	_tick_bot_recovery(delta)
	_tick_enemy_cage_capture(delta)
	_tick_dog_taming(delta)
	_tick_enemy_fights(delta)
	_tick_enemy_card_interactions(delta)
	_tick_enemy_wander(delta)
	_outside_step_cooldown -= delta
	if _outside_step_cooldown > 0.0:
		return
	_outside_step_cooldown = OUTSIDE_STEP_INTERVAL
	var statuses_before: Array = []
	for bot in GameState.bot_loadouts:
		statuses_before.append(str(Dictionary(bot).get("outside_status", "")))
	GameState.tick_active_bots()
	for bot_index in range(mini(statuses_before.size(), GameState.bot_loadouts.size())):
		if str(statuses_before[bot_index]) != "active":
			continue
		var bot_now: Dictionary = GameState.bot_loadouts[bot_index]
		var status_now := str(bot_now.get("outside_status", ""))
		if status_now == "active":
			continue
		var summary := str(bot_now.get("last_mission_summary", ""))
		if summary.begins_with("Halted:") or status_now != "returned":
			var reason := summary.trim_prefix("Halted: ")
			if not reason.is_empty():
				reason = reason.substr(0, 1).to_upper() + reason.substr(1) + "."
			_show_drone_bubble(bot_index, "Stopped", reason)

func _is_time_stopped() -> bool:
	return _time_paused or _journal_open or _bot_log_open or _storage_open

func _toggle_time_pause() -> void:
	_time_paused = not _time_paused
	queue_redraw()

func _cycle_time_speed() -> void:
	_time_speed = _time_speed % 3 + 1
	queue_redraw()

## The night that ends a day: the meals are in the log, the day shows over the
## operator, and hunger shows as a red line under it.
func _announce_night(night: Dictionary) -> void:
	for line_variant in Array(night.get("lines", [])):
		EventBus.log_message.emit(str(line_variant))
	var food_left := int(night.get("food_left", 0))
	var subtext := "FOOD FOR %d DAY%s" % [food_left, "" if food_left == 1 else "S"]
	if bool(night.get("operator_hungry", false)):
		subtext = "NOTHING TO EAT  -1 HP"
	_floating_announcements.append({
		"position": Vector2(size.x * 0.5, size.y * 0.42),
		"text": "DAY %d" % (int(night.get("day", 1)) + 1) if GameState.is_run_active() else "STARVED",
		"subtext": subtext,
		"timer": DISCOVERY_BANNER_DURATION,
		"duration": DISCOVERY_BANNER_DURATION,
	})
	if bool(night.get("operator_hungry", false)):
		_trigger_research_failure_card_feedback("operator", 0)
	# What the night made: tank outputs land by their tank, the first WASTE by the operator.
	for new_variant in Array(night.get("new_cards", [])):
		var new_card: Dictionary = Dictionary(new_variant)
		var near := str(new_card.get("near", "operator"))
		var source_rect := Rect2(_table_operator_position, CARD_SIZE)
		_placement_room_override = null
		if near.begins_with("tank:"):
			source_rect = Rect2(Vector2(_table_mechanism_positions.get(near.substr(5), _table_operator_position)), CARD_SIZE)
			_placement_room_override = _card_room("mechanism", near.substr(5))
		if new_card.has("alert"):
			# A tank's culture went hungry or starved: say it on the tank.
			_show_bubble(near, source_rect, str(new_card.get("title", "Tank")), str(new_card.get("alert", "")))
			continue
		_place_generated_material_card(str(new_card.get("id", "")), source_rect)
		_placement_room_override = null
	var visitor: Dictionary = Dictionary(night.get("visitor", {}))
	if not str(visitor.get("id", "")).is_empty():
		var door_rect := Rect2(_table_route_position, CARD_SIZE)
		_placement_room_override = ""  # visitors come to the shelter's door, in the main room
		_place_generated_enemy_card(str(visitor.get("id", "")), door_rect)
		_placement_room_override = null
		_floating_announcements.append({
			"position": door_rect.get_center() + Vector2(0.0, CARD_SIZE.y * 0.5 + 24.0),
			"text": "VISITOR",
			"subtext": "%s  -  %s" % [str(visitor.get("display_name", "")).to_upper(), str(visitor.get("drawn_by", "")).to_upper()],
			"timer": DISCOVERY_BANNER_DURATION,
			"duration": DISCOVERY_BANNER_DURATION,
		})
	queue_redraw()

## The day bar in the frame above the table: DAY N, the day's progress, food
## left in days, pause and speed.
func _draw_day_bar() -> void:
	if not GameState.has_active_run():
		return
	var bar_width := 220.0
	var origin := Vector2(size.x * 0.5 - bar_width * 0.5, 27.0)
	var label_rect := Rect2(origin - Vector2(70.0, 0.0), Vector2(64.0, 13.0))
	_draw_outlined_text(label_rect.position + Vector2(0.0, 11.0), "DAY %d" % GameState.get_day(), HORIZONTAL_ALIGNMENT_RIGHT, label_rect.size.x, FONT_SIZE_VALUE, TEXT, STEEL_DARK)
	var bar_rect := Rect2(origin + Vector2(0.0, 2.0), Vector2(bar_width, 9.0))
	draw_rect(bar_rect, STEEL_DARK)
	var progress := GameState.get_day_progress()
	var fill_color := ACCENT if progress < 0.8 else Color("#D56E0C")
	draw_rect(Rect2(bar_rect.position, Vector2(bar_rect.size.x * progress, bar_rect.size.y)).grow(-1.0), fill_color)
	draw_rect(bar_rect, PANEL_BORDER, false, 1.0)
	var food_days := GameState.count_food_for_days()
	var food_color := TEXT if food_days >= 2 else Color(0.90, 0.24, 0.20)
	_draw_outlined_text(bar_rect.position + Vector2(bar_width + 8.0, 9.0), "FOOD %dd" % food_days, HORIZONTAL_ALIGNMENT_LEFT, 70.0, FONT_SIZE_VALUE, food_color, STEEL_DARK)
	_day_pause_rect = Rect2(bar_rect.position + Vector2(bar_width + 78.0, -2.0), Vector2(48.0, 14.0))
	_day_speed_rect = Rect2(_day_pause_rect.position + Vector2(52.0, 0.0), Vector2(26.0, 14.0))
	for button_rect in [_day_pause_rect, _day_speed_rect]:
		draw_rect(button_rect, STEEL)
		draw_rect(button_rect, PANEL_BORDER, false, 1.0)
	var pause_glyph := "PLAY" if _time_paused else "PAUSE"
	_draw_outlined_text(_day_pause_rect.position + Vector2(0.0, 11.0), pause_glyph, HORIZONTAL_ALIGNMENT_CENTER, _day_pause_rect.size.x, FONT_SIZE_VALUE, ACCENT if _time_paused else TEXT, STEEL_DARK)
	_draw_outlined_text(_day_speed_rect.position + Vector2(0.0, 11.0), "x%d" % _time_speed, HORIZONTAL_ALIGNMENT_CENTER, _day_speed_rect.size.x, FONT_SIZE_VALUE, TEXT, STEEL_DARK)
	if _time_paused:
		# The table dims a little and the day bar reads PAUSED.
		draw_rect(Rect2(Vector2(42.0, 42.0), size - Vector2(84.0, 84.0)), Color(0.0, 0.0, 0.0, 0.18))
		draw_rect(bar_rect.grow(-1.0), STEEL_DARK)
		_draw_outlined_text(bar_rect.position + Vector2(0.0, 9.0), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, bar_rect.size.x, FONT_SIZE_CARD_VALUE, ACCENT, STEEL_DARK)

func _tick_charge_machine(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var target_bot := _get_charge_machine_target_bot_index(rect)
	if target_bot == -1 or not _is_charge_machine_operating():
		_charge_production_cooldown = CHARGE_PRODUCTION_INTERVAL
		return
	var charge_rect := _fixed_card_rect("charge")
	_charge_production_cooldown -= delta
	queue_redraw()
	if _charge_production_cooldown > 0.0:
		return
	_charge_production_cooldown = CHARGE_PRODUCTION_INTERVAL
	var charge_result := GameState.charge_bot_with_operator_effort(target_bot, GameState.CHARGE_MACHINE_TRANSFER_UNITS, 1)
	if bool(charge_result.get("ok", false)):
		if int(charge_result.get("charged", 0)) > 0:
			GameState.add_shelter_leaks(GameState.adjust_shelter_leak_updates_for_operator({
				"heat": 5.0,
				"noise": 2.0,
			}))
		_trigger_research_card_feedback("bot", target_bot)
		EventBus.log_message.emit("%s +%d power, operator -%d energy" % [_bot_display_name(target_bot), int(charge_result.get("charged", 0)), int(charge_result.get("operator_energy_cost", 0))])
	queue_redraw()

## The place card the operator forages on: only the operator and that place,
## nothing else in the stack (studying a place at the JOURNAL or crafting at
## the FACILITY also puts the operator on a place card - that is not foraging).
func _get_operator_forage_place(rect: Rect2) -> Dictionary:
	var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
	var place := {}
	for card_info in _get_table_visual_cards(rect):
		var kind := str(card_info.get("kind", ""))
		if kind == "operator":
			continue
		var card_rect := Rect2(card_info.get("rect", Rect2()))
		if not _has_meaningful_overlap(card_rect, operator_rect, 0.30):
			continue
		if kind != "location" or not place.is_empty():
			return {}
		place = card_info
	if place.is_empty():
		return {}
	# Garden work (#13): SEEDS (and FERTILISER) may lie on the place too.
	var stack_ids: Array = []
	var stack_types: Array = []
	for card_info in _get_table_visual_cards(rect):
		var other_kind := str(card_info.get("kind", ""))
		if other_kind in ["operator", "location"]:
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), Rect2(place.get("rect", Rect2())), 0.30):
			var other_type := str(Dictionary(card_info.get("card_data", {})).get("type", ""))
			if other_kind == "material" and other_type in ["seeds", "fertiliser"]:
				stack_ids.append(str(Dictionary(card_info.get("card_data", {})).get("id", "")))
				stack_types.append(other_type)
				continue
			return {}
	place["stack_ids"] = stack_ids
	place["stack_types"] = stack_types
	return place

func location_id_is_garden_work(place: Dictionary) -> bool:
	return str(Dictionary(place.get("card_data", {})).get("type", "")) == "garden" or "seeds" in Array(place.get("stack_types", []))

func _tick_forage(delta: float) -> void:
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var place := {}
	if _active_drag.is_empty() and _get_active_blueprint_craft_state(rect).is_empty():
		place = _get_operator_forage_place(rect)
	var location_id := str(Dictionary(place.get("card_data", {})).get("id", place.get("location_id", "")))
	if place.is_empty() or location_id.is_empty():
		_forage_location_id = ""
		_forage_blocked_key = ""
		_forage_cooldown = FORAGE_SECONDS
		return
	var place_rect := Rect2(place.get("rect", Rect2()))
	var stack_types: Array = Array(place.get("stack_types", []))
	var blocker := GameState.get_forage_blocker(location_id, stack_types)
	if not blocker.is_empty():
		if _forage_blocked_key != location_id + blocker:
			_forage_blocked_key = location_id + blocker
			_show_bubble("forage", place_rect, "Cannot work here" if location_id_is_garden_work(place) else "Cannot forage", blocker)
		_forage_location_id = ""
		_forage_cooldown = FORAGE_SECONDS
		return
	_forage_blocked_key = ""
	if location_id != _forage_location_id:
		_forage_location_id = location_id
		_forage_cooldown = FORAGE_SECONDS
	_forage_cooldown -= delta
	queue_redraw()
	if _forage_cooldown > 0.0:
		return
	_forage_cooldown = FORAGE_SECONDS
	var result := GameState.resolve_operator_forage(location_id, Array(place.get("stack_ids", [])))
	if not bool(result.get("ok", false)):
		_show_bubble("forage", place_rect, "Cannot forage", str(result.get("message", "")))
		return
	var found: Dictionary = Dictionary(result.get("found", {}))
	var found_all: Array = Array(result.get("found_all", []))
	if found_all.is_empty() and not found.is_empty():
		found_all = [found]
	for found_card in found_all:
		if not str(Dictionary(found_card).get("id", "")).is_empty():
			_place_generated_material_card(str(Dictionary(found_card).get("id", "")), place_rect)
	var enemy: Dictionary = Dictionary(result.get("enemy", {}))
	var message := str(result.get("message", ""))
	if not str(enemy.get("id", "")).is_empty():
		_place_generated_enemy_card(str(enemy.get("id", "")), place_rect)
		message += ". %s followed the operator home" % str(enemy.get("display_name", "Something")).to_upper()
	EventBus.log_message.emit(message)
	var garden_action := str(result.get("garden_action", ""))
	var title := "Sowed" if garden_action == "sow" else ("Harvested" if garden_action == "harvest" else ("Foraged" if not found.is_empty() else "Nothing found"))
	_show_bubble("forage", place_rect, title, message + ".", "info" if enemy.is_empty() else "warn")
	queue_redraw()

func _tick_route_scan(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	if not GameState.can_operator_scan_route() or not _is_route_scan_operating():
		_route_scan_cooldown = ROUTE_SCAN_INTERVAL
		return
	var route_rect := _fixed_card_rect("route")
	_route_scan_cooldown -= delta
	queue_redraw()
	if _route_scan_cooldown > 0.0:
		return
	_route_scan_cooldown = ROUTE_SCAN_INTERVAL
	var result: Dictionary = GameState.resolve_operator_scan()
	if result.is_empty():
		return
	var card: Dictionary = result.get("card", {})
	var found: Dictionary = Dictionary(result.get("found", {}))
	if not str(found.get("id", "")).is_empty():
		_place_generated_material_card(str(found.get("id", "")), route_rect)
		EventBus.log_message.emit("Found outside: %s" % str(found.get("display_name", found.get("type", ""))).to_upper())
	match str(result.get("kind", "")):
		"nothing":
			EventBus.log_message.emit(str(result.get("message", "The operator came back with nothing new")))
		"location":
			var location_id := str(card.get("id", ""))
			if not location_id.is_empty():
				_place_generated_location_card(location_id, route_rect)
				EventBus.log_message.emit("Location detected")
		"enemy":
			var enemy_id := str(card.get("id", ""))
			if not enemy_id.is_empty():
				_place_generated_enemy_card(enemy_id, route_rect)
				EventBus.log_message.emit("Something followed the operator home")
	queue_redraw()

## Study at the JOURNAL: while the operator and a subject are stacked on it,
## a step runs every STUDY_STEP_SECONDS. When a study completes, the stack
## must be lifted and put back to start the next one.
func _tick_journal_research(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	if not _active_drag.is_empty() and str(_active_drag.get("kind", "")) in ["operator", "journal_card"]:
		# Lifting the operator (or the journal) ends a finished study's hold.
		_journal_research_cooldown = STUDY_STEP_SECONDS
		_study_hold_signature = ""
		_study_status = {}
		return
	if _journal_open:
		# Reading pauses the study: no energy spent, no accident unseen.
		return
	var subject := _get_journal_research_subject(rect)
	if subject.is_empty():
		_journal_research_cooldown = STUDY_STEP_SECONDS
		_study_hold_signature = ""
		_study_status = {}
		var crowd := _get_journal_research_candidates(rect)
		if crowd.size() > 1:
			_study_status = {"label": "ONE CARD AT A TIME ON THE JOURNAL"}
			if _study_status_logged != "crowd:%d" % crowd.size():
				_study_status_logged = "crowd:%d" % crowd.size()
				_show_bubble("study", Rect2(_table_journal_position, CARD_SIZE), "One card at a time", "%d cards lie on the JOURNAL. Leave only the one to study: a study uses its sample up." % crowd.size(), "warn")
			queue_redraw()
		elif _study_status_logged.begins_with("crowd:"):
			_study_status_logged = ""
		return
	var signature := _get_study_signature(subject)
	if signature == _study_hold_signature:
		return
	_study_hold_signature = ""
	var subject_key := GameState._get_research_subject_key(subject)
	var info: Dictionary = GameState.get_study_info(subject_key)
	_study_status = info.duplicate(true)
	if bool(info.get("done", false)):
		_study_status["label"] = "NOTHING MORE TO LEARN"
		_hold_study(signature, "%s: nothing more to learn." % str(info.get("title", "")))
		return
	if int(GameState.operator_state.get("energy", 0)) <= 0:
		_study_status["label"] = "TOO TIRED · FEED THE OPERATOR"
		_journal_research_cooldown = STUDY_STEP_SECONDS
		if str(_study_status_logged) != "tired:" + subject_key:
			_study_status_logged = "tired:" + subject_key
			EventBus.log_message.emit("The operator is too tired to study. Give them food.")
		queue_redraw()
		return
	_study_status_logged = ""
	_study_status["label"] = "STUDY %s" % str(info.get("title", ""))
	_journal_research_cooldown -= delta
	queue_redraw()
	if _journal_research_cooldown > 0.0:
		return
	_journal_research_cooldown = STUDY_STEP_SECONDS
	var result: Dictionary = GameState.study_journal_subject_step(subject)
	var state := str(result.get("state", ""))
	var accident: Dictionary = Dictionary(result.get("accident", {}))
	if not accident.is_empty():
		_trigger_research_failure_feedback(subject, {"hp_loss": int(accident.get("hp_loss", 1)), "collapsed": bool(accident.get("collapsed", false))})
		var accident_message := "Accident while studying %s: %s (-%d HP)." % [str(result.get("title", "")), str(accident.get("text", "")), int(accident.get("hp_loss", 1))]
		if bool(accident.get("collapsed", false)):
			accident_message += " The operator did not survive."
		EventBus.log_message.emit(accident_message)
	if state == "step" or state == "learned":
		_spawn_floating_feedback(Rect2(_table_operator_position, CARD_SIZE).get_center() + Vector2(-16.0, -18.0), "-1 EN", Color(0.89, 0.71, 0.29), 68.0)
		_study_status["steps"] = int(result.get("steps", 0))
		_study_status["steps_needed"] = int(result.get("steps_needed", 1))
	if state != "learned":
		queue_redraw()
		return
	var recipe: Dictionary = result.get("recipe", {})
	if not recipe.is_empty():
		var blueprint := GameState.create_blueprint_card(recipe)
		var blueprint_id := str(blueprint.get("id", ""))
		if not blueprint_id.is_empty():
			_place_generated_blueprint_card(blueprint_id, Rect2(_table_journal_position, CARD_SIZE))
		_trigger_research_success_feedback(subject, recipe)
		EventBus.log_message.emit("Study complete: %s. Learned %s.%s" % [str(result.get("title", "")), str(recipe.get("result", "a recipe")), _study_sample_note(subject)])
	else:
		_trigger_research_card_feedback("journal_card", 0)
		EventBus.log_message.emit("Study complete: %s noted in the journal.%s" % [str(result.get("title", "")), _study_sample_note(subject)])
	# The subject card may be used up; hold until the stack is put down again.
	_hold_study(_get_study_signature(_get_journal_research_subject(rect)), "")
	_study_status["label"] = "STUDY DONE · LIFT TO STUDY AGAIN"
	queue_redraw()

## " 1 DRY RATIONS used as the sample." for a material studied, else "".
func _study_sample_note(subject: Dictionary) -> String:
	if str(subject.get("kind", "")) != "material":
		return ""
	return " 1 %s used up as the sample." % str(subject.get("type", "")).replace("_", " ").to_upper()

func _hold_study(signature: String, message: String) -> void:
	if _study_hold_signature == signature:
		return
	_study_hold_signature = signature
	_journal_research_cooldown = STUDY_STEP_SECONDS
	if not message.is_empty():
		EventBus.log_message.emit(message)

## Changes whenever the operator or the subject card is moved or swapped.
func _get_study_signature(subject: Dictionary) -> String:
	if subject.is_empty():
		return ""
	return "%s|%s|%s" % [GameState._get_research_subject_key(subject), str(subject.get("source_identifier", "")), str(_table_operator_position)]

func _tick_blueprint_crafting(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var craft_state := _get_active_blueprint_craft_state(rect)
	if craft_state.is_empty():
		_blueprint_craft_cooldown = BLUEPRINT_CRAFT_INTERVAL
		_blueprint_craft_key = ""
		return
	var craft_key := str(craft_state.get("blueprint_id", ""))
	var craft_blocker := GameState.get_blueprint_craft_blocker(craft_key)
	if not craft_blocker.is_empty():
		if _blueprint_craft_key != "blocked:" + craft_key:
			_blueprint_craft_key = "blocked:" + craft_key
			_show_bubble("craft", Rect2(craft_state.get("machine_rect", Rect2(_table_operator_position, CARD_SIZE))), "Cannot start", craft_blocker)
		return
	if craft_key != _blueprint_craft_key:
		_blueprint_craft_key = craft_key
		_blueprint_craft_duration = GameState.get_blueprint_craft_seconds(craft_key)
		_blueprint_craft_cooldown = _blueprint_craft_duration
	_blueprint_craft_cooldown -= delta
	queue_redraw()
	if _blueprint_craft_cooldown > 0.0:
		return
	_blueprint_craft_cooldown = _blueprint_craft_duration
	var crafted_card := GameState.resolve_blueprint_craft(str(craft_state.get("blueprint_id", "")), Array(craft_state.get("material_consumptions", [])))
	if crafted_card.is_empty():
		return
	var crafted_kind := str(crafted_card.get("kind", "structure"))
	if crafted_kind == "blank":
		EventBus.log_message.emit("Fresh tape crafted")
		queue_redraw()
		return
	var crafted_id := str(crafted_card.get("id", ""))
	if crafted_kind == "material" and not crafted_id.is_empty():
		_place_generated_material_card(crafted_id, Rect2(craft_state.get("machine_rect", Rect2())))
		EventBus.log_message.emit("%s crafted" % str(crafted_card.get("display_name", crafted_card.get("result", "Resource"))))
		queue_redraw()
		return
	if crafted_kind == "equipment" and not crafted_id.is_empty():
		_place_generated_equipment_card(crafted_id, Rect2(craft_state.get("machine_rect", Rect2())))
		EventBus.log_message.emit("%s crafted" % str(crafted_card.get("display_name", crafted_card.get("result", "Equipment"))))
		queue_redraw()
		return
	if crafted_kind == "drone":
		var bot_index := int(crafted_card.get("bot_index", -1))
		if bot_index != -1:
			_place_table_card(_table_drone_positions, bot_index, Rect2(craft_state.get("machine_rect", Rect2())).position, CARD_SIZE)
			EventBus.log_message.emit("%s crafted" % str(crafted_card.get("display_name", "Drone")))
			queue_redraw()
			return
	if crafted_kind == "mechanism" and not crafted_id.is_empty():
		_place_generated_mechanism_card(crafted_id, Rect2(craft_state.get("machine_rect", Rect2())))
		EventBus.log_message.emit("%s crafted" % str(crafted_card.get("display_name", crafted_card.get("result", "Mechanism"))))
		queue_redraw()
		return
	if not crafted_id.is_empty():
		_place_generated_structure_card(crafted_id, Rect2(craft_state.get("machine_rect", Rect2())))
		EventBus.log_message.emit("%s crafted" % str(crafted_card.get("display_name", crafted_card.get("result", "Item"))))
	queue_redraw()

func _tick_tank_process(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var started_cycles := false
	for start_variant in GameState.start_available_tank_processes():
		if typeof(start_variant) != TYPE_DICTIONARY:
			continue
		var start_result: Dictionary = start_variant
		var started_tank_id := str(start_result.get("tank_id", ""))
		if not started_tank_id.is_empty():
			_trigger_research_card_feedback("mechanism", started_tank_id)
		started_cycles = true
		EventBus.log_message.emit("Tank cycle started: %s" % str(start_result.get("display_name", "Bioprocess")))
		queue_redraw()
	if started_cycles:
		GameState.add_shelter_leaks(GameState.adjust_shelter_leak_updates_for_operator({
			"heat": 2.0,
			"waste": 3.0,
		}))
	var completions := GameState.tick_tank_processes()
	for completion_variant in completions:
		if typeof(completion_variant) != TYPE_DICTIONARY:
			continue
		var completion: Dictionary = completion_variant
		var tank_id := str(completion.get("tank_id", ""))
		var created_material: Dictionary = Dictionary(completion.get("material", {}))
		var material_id := str(created_material.get("id", ""))
		if material_id.is_empty():
			continue
		var tank_rect := Rect2(_table_mechanism_positions.get(tank_id, Vector2.ZERO), CARD_SIZE)
		_place_generated_material_card(material_id, tank_rect)
		GameState.add_shelter_leaks(GameState.adjust_shelter_leak_updates_for_operator({
			"heat": 1.0,
			"waste": 4.0,
		}))
		if not tank_id.is_empty():
			_trigger_research_card_feedback("mechanism", tank_id)
		EventBus.log_message.emit("Tank output ready: %s" % str(created_material.get("display_name", created_material.get("type", "Resource"))))
		queue_redraw()

func _tick_enemy_cage_capture(delta: float):
	if _enemy_cage_capture_process.is_empty():
		return
	var cage_id := str(_enemy_cage_capture_process.get("cage_id", ""))
	var enemy_id := str(_enemy_cage_capture_process.get("enemy_id", ""))
	if cage_id.is_empty() or enemy_id.is_empty():
		_enemy_cage_capture_process.clear()
		return
	if not GameState.is_enemy_cage_crafted_card(cage_id) or GameState.is_enemy_cage_occupied(cage_id):
		_enemy_cage_capture_process.clear()
		return
	if _get_enemy_card_by_id(enemy_id).is_empty():
		_enemy_cage_capture_process.clear()
		return
	var remaining_cooldown := maxf(float(_enemy_cage_capture_process.get("cooldown", 0.0)) - delta, 0.0)
	_enemy_cage_capture_process["cooldown"] = remaining_cooldown
	queue_redraw()
	if remaining_cooldown > 0.0:
		return
	var result := GameState.resolve_enemy_cage_capture(cage_id, enemy_id)
	var capture_rect := Rect2(_enemy_cage_capture_process.get("rect", Rect2()))
	var enemy_name := str(_enemy_cage_capture_process.get("enemy_name", "Enemy"))
	_enemy_cage_capture_process.clear()
	if result.is_empty() or not bool(result.get("ok", false)):
		EventBus.log_message.emit(str(result.get("message", "Capture failed")))
		return
	if bool(result.get("success", false)):
		_remove_state_table_card_from_table("enemy", enemy_id)
		_enemy_card_interaction_cooldowns.erase(enemy_id)
		_enemy_wander_cooldowns.erase(enemy_id)
		_trigger_research_card_feedback("structure", cage_id)
		_trigger_research_card_feedback("enemy", enemy_id)
		_floating_announcements.append({
			"position": capture_rect.get_center() + Vector2(0.0, -28.0),
			"text": "CAPTURED",
			"subtext": enemy_name,
			"timer": DISCOVERY_BANNER_DURATION,
			"duration": DISCOVERY_BANNER_DURATION,
		})
	else:
		_remove_state_table_card_from_table("structure", cage_id)
		_trigger_research_failure_card_feedback("enemy", enemy_id)
		_floating_announcements.append({
			"position": capture_rect.get_center() + Vector2(0.0, -28.0),
			"text": "CAPTURE FAILED",
			"subtext": "CAGE LOST",
			"timer": DISCOVERY_BANNER_DURATION,
			"duration": DISCOVERY_BANNER_DURATION,
		})
	EventBus.log_message.emit(str(result.get("message", "Capture resolved")))

func _tick_dog_taming(delta: float):
	if _dog_taming_process.is_empty():
		return
	var cage_id := str(_dog_taming_process.get("cage_id", ""))
	var material_id := str(_dog_taming_process.get("material_id", ""))
	if cage_id.is_empty() or material_id.is_empty():
		_dog_taming_process.clear()
		return
	if not GameState.is_wolf_taming_cage(cage_id):
		_dog_taming_process.clear()
		return
	var material_card := _get_material_card_by_id(material_id)
	if material_card.is_empty() or str(material_card.get("type", "")) != "bone":
		_dog_taming_process.clear()
		return
	var remaining_cooldown := maxf(float(_dog_taming_process.get("cooldown", 0.0)) - delta, 0.0)
	_dog_taming_process["cooldown"] = remaining_cooldown
	queue_redraw()
	if remaining_cooldown > 0.0:
		return
	var taming_rect := Rect2(_dog_taming_process.get("rect", Rect2()))
	var result := GameState.resolve_wolf_taming(cage_id, material_id)
	_dog_taming_process.clear()
	if result.is_empty() or not bool(result.get("ok", false)):
		EventBus.log_message.emit(str(result.get("message", "Taming failed")))
		return
	if bool(result.get("removed_material", false)):
		_remove_state_table_card_from_table("material", material_id)
	if bool(result.get("success", false)):
		var dog_card := Dictionary(result.get("dog_card", {}))
		var dog_id := str(dog_card.get("id", ""))
		if not dog_id.is_empty():
			_place_generated_dog_card(dog_id, taming_rect)
		_trigger_research_card_feedback("structure", cage_id)
		_floating_announcements.append({
			"position": taming_rect.get_center() + Vector2(0.0, -28.0),
			"text": "TAMED",
			"subtext": "DOG",
			"timer": DISCOVERY_BANNER_DURATION,
			"duration": DISCOVERY_BANNER_DURATION,
		})
	else:
		_trigger_research_failure_card_feedback("structure", cage_id)
		_floating_announcements.append({
			"position": taming_rect.get_center() + Vector2(0.0, -28.0),
			"text": "TAMING FAILED",
			"subtext": "WOLF RESISTS",
			"timer": DISCOVERY_BANNER_DURATION,
			"duration": DISCOVERY_BANNER_DURATION,
		})
	EventBus.log_message.emit(str(result.get("message", "Taming resolved")))

func _tick_bot_recovery(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var candidate := _get_active_bot_recovery_candidate(rect)
	if candidate.is_empty():
		_bot_recovery_process.clear()
		return
	var bot_index := int(candidate.get("bot_index", -1))
	if bot_index == -1:
		_bot_recovery_process.clear()
		return
	if int(_bot_recovery_process.get("bot_index", -999)) != bot_index:
		# A walk the operator cannot survive does not start: it would cost the
		# rest of their energy and then their life.
		var walk_cost := int(candidate.get("energy_cost", 1))
		var operator_now := GameState.get_operator_state()
		if walk_cost >= int(operator_now.get("energy", 0)) + int(operator_now.get("hp", 0)):
			if _recovery_warned_bot != bot_index:
				_recovery_warned_bot = bot_index
				EventBus.log_message.emit("Too far to fetch %s now: the walk costs %d energy. Eat first." % [_bot_display_name(bot_index), walk_cost])
			return
		_recovery_warned_bot = -1
		var duration := float(candidate.get("duration", BOT_RECOVERY_BASE_INTERVAL))
		_bot_recovery_process = {
			"bot_index": bot_index,
			"rect": Rect2(candidate.get("rect", Rect2())),
			"duration": duration,
			"cooldown": duration,
			"energy_cost": int(candidate.get("energy_cost", 1)),
			"distance": int(candidate.get("distance", 0)),
			"encounter_interval": BOT_RECOVERY_ENCOUNTER_INTERVAL,
			"encounter_cooldown": minf(BOT_RECOVERY_ENCOUNTER_INTERVAL, maxf(duration * 0.5, 1.6)),
			"encounter_rolls": 0,
			"retrieval_from_active": bool(candidate.get("retrieval_from_active", false)),
		}
		GameState.add_shelter_leaks(GameState.adjust_shelter_leak_updates_for_operator({
			"trace": 6.0,
			"noise": 2.0,
		}))
		EventBus.log_message.emit("%s started: %s" % ["Retrieval" if bool(_bot_recovery_process.get("retrieval_from_active", false)) else "Recovery", _bot_display_name(bot_index)])
		queue_redraw()
	var remaining_cooldown := maxf(float(_bot_recovery_process.get("cooldown", 0.0)) - delta, 0.0)
	var remaining_encounter := maxf(float(_bot_recovery_process.get("encounter_cooldown", BOT_RECOVERY_ENCOUNTER_INTERVAL)) - delta, 0.0)
	_bot_recovery_process["cooldown"] = remaining_cooldown
	_bot_recovery_process["encounter_cooldown"] = remaining_encounter
	queue_redraw()
	if remaining_cooldown > 0.0 and remaining_encounter <= 0.0:
		_bot_recovery_process["encounter_cooldown"] = float(_bot_recovery_process.get("encounter_interval", BOT_RECOVERY_ENCOUNTER_INTERVAL))
		var encounter_rolls := int(_bot_recovery_process.get("encounter_rolls", 0))
		_bot_recovery_process["encounter_rolls"] = encounter_rolls + 1
		var encounter_chance := clampf(0.18 + float(int(_bot_recovery_process.get("distance", 0))) * 0.04 + float(encounter_rolls) * 0.08, 0.0, 0.68)
		if randf() <= encounter_chance:
			var enemy_card := GameState.spawn_random_enemy_card("bot_recovery")
			var enemy_id := str(enemy_card.get("id", ""))
			if not enemy_id.is_empty():
				_place_generated_enemy_card(enemy_id, Rect2(candidate.get("rect", Rect2())))
				_trigger_research_failure_card_feedback("operator", 0)
				_trigger_research_failure_card_feedback("bot", bot_index)
				_floating_announcements.append({
					"position": Rect2(candidate.get("rect", Rect2())).get_center() + Vector2(0.0, -30.0),
					"text": "HOSTILE CONTACT",
					"subtext": str(enemy_card.get("display_name", "Hostile")),
					"timer": DISCOVERY_BANNER_DURATION,
					"duration": DISCOVERY_BANNER_DURATION,
				})
				EventBus.log_message.emit("Recovery encounter: %s" % str(enemy_card.get("display_name", "Hostile")))
	if remaining_cooldown > 0.0:
		return
	var result := GameState.resolve_bot_recovery(bot_index)
	_bot_recovery_process.clear()
	if result.is_empty() or not bool(result.get("ok", false)):
		EventBus.log_message.emit(str(result.get("message", "Recovery failed")))
		return
	_trigger_research_card_feedback("operator", 0)
	_trigger_research_card_feedback("bot", bot_index)
	var operator_center := Rect2(_table_operator_position, CARD_SIZE).get_center()
	var energy_loss := int(result.get("energy_loss", 0))
	var hp_loss := int(result.get("hp_loss", 0))
	if energy_loss > 0:
		_spawn_floating_feedback(operator_center + Vector2(-16.0, -18.0), "-%d EN" % energy_loss, Color(0.89, 0.71, 0.29), 68.0)
	if hp_loss > 0:
		_spawn_floating_feedback(operator_center + Vector2(14.0, -6.0), "-%d HP" % hp_loss, Color(0.93, 0.42, 0.34), 68.0)
	var recovery_text := "DRONE RECOVERED"
	if bool(result.get("retrieval_from_active", false)):
		recovery_text = "DRONE RETRIEVED"
	if bool(result.get("collapsed", false)):
		recovery_text = "%s - COLLAPSE" % recovery_text
	_floating_announcements.append({
		"position": Rect2(candidate.get("rect", Rect2())).get_center() + Vector2(0.0, -28.0),
		"text": recovery_text,
		"subtext": str(result.get("bot_name", "Drone")),
		"timer": DISCOVERY_BANNER_DURATION,
		"duration": DISCOVERY_BANNER_DURATION,
	})
	EventBus.log_message.emit(str(result.get("summary", "%s recovered" % _bot_display_name(bot_index))))
	queue_redraw()

func _tick_enemy_fights(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var step_result: Dictionary = WorkshopEnemyProcessesData.step_process_cooldowns(
		_get_enemy_fight_states(rect),
		_enemy_fight_cooldowns,
		ENEMY_FIGHT_INTERVAL,
		delta
	)
	_enemy_fight_cooldowns = Dictionary(step_result.get("cooldowns", _enemy_fight_cooldowns)).duplicate(true)
	if bool(step_result.get("changed", false)):
		queue_redraw()
	for fight_info_variant in Array(step_result.get("ready_states", [])):
		var fight_info: Dictionary = Dictionary(fight_info_variant)
		var enemy_id := str(fight_info.get("enemy_id", ""))
		if enemy_id.is_empty():
			continue
		var result: Dictionary = GameState.resolve_enemy_fight(
			enemy_id,
			bool(fight_info.get("use_operator", false)),
			Array(fight_info.get("bot_indices", [])),
			Array(fight_info.get("dog_ids", []))
		)
		if result.is_empty():
			continue
		var leak_updates := GameState.adjust_shelter_leak_updates_for_operator(WorkshopCombatRuntimeData.build_enemy_fight_leak_updates(result, fight_info))
		GameState.add_shelter_leaks(leak_updates)
		_emit_enemy_fight_feedback(enemy_id, fight_info, result)
		var fight_outcome: Dictionary = WorkshopCombatRuntimeData.build_enemy_fight_outcome(
			result,
			fight_info,
			_table_enemy_positions,
			_table_dog_positions,
			rect.position,
			CARD_SIZE,
			Callable(GameState, "get_state_table_card_layout_key")
		)
		if bool(fight_outcome.get("enemy_removed", false)):
			var drop_id := str(fight_outcome.get("enemy_drop_id", ""))
			var drop_kind := str(fight_outcome.get("enemy_drop_kind", ""))
			_table_enemy_positions.erase(enemy_id)
			_enemy_fight_cooldowns.erase(enemy_id)
			_enemy_card_interaction_cooldowns.erase(enemy_id)
			_enemy_wander_cooldowns.erase(enemy_id)
			EventBus.log_message.emit(str(fight_outcome.get("enemy_message", "%s defeated" % str(result.get("enemy_name", "Hostile")))))
			if not drop_id.is_empty():
				if drop_kind == "equipment":
					_place_generated_equipment_card(drop_id, Rect2(fight_outcome.get("enemy_drop_rect", Rect2())))
				else:
					_place_generated_material_card(drop_id, Rect2(fight_outcome.get("enemy_drop_rect", Rect2())))
				EventBus.log_message.emit("%s dropped" % str(fight_outcome.get("enemy_drop_name", "Material")))
		else:
			EventBus.log_message.emit(str(fight_outcome.get("enemy_message", "%s fought back" % str(result.get("enemy_name", "Hostile")))))
		for dog_outcome_variant in Array(fight_outcome.get("dog_outcomes", [])):
			var dog_outcome: Dictionary = Dictionary(dog_outcome_variant)
			var fallen_dog_id := str(dog_outcome.get("dog_id", ""))
			var dog_drop_id := str(dog_outcome.get("drop_id", ""))
			if not dog_drop_id.is_empty():
				_place_generated_material_card(dog_drop_id, Rect2(dog_outcome.get("drop_rect", Rect2())))
				EventBus.log_message.emit("%s dropped" % str(dog_outcome.get("drop_name", "Material")))
			_table_dog_positions.erase(fallen_dog_id)
			var dog_layout_key := str(dog_outcome.get("layout_key", ""))
			if not dog_layout_key.is_empty():
				GameState.clear_workshop_card_position(dog_layout_key)
			EventBus.log_message.emit("%s died" % str(dog_outcome.get("dog_name", "DOG")))

func _tick_enemy_card_interactions(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var step_result: Dictionary = WorkshopEnemyProcessesData.step_process_cooldowns(
		_get_enemy_card_interaction_states(rect),
		_enemy_card_interaction_cooldowns,
		ENEMY_CARD_INTERACTION_INTERVAL,
		delta
	)
	_enemy_card_interaction_cooldowns = Dictionary(step_result.get("cooldowns", _enemy_card_interaction_cooldowns)).duplicate(true)
	if bool(step_result.get("changed", false)):
		queue_redraw()
	for interaction_info_variant in Array(step_result.get("ready_states", [])):
		_resolve_enemy_card_interaction(Dictionary(interaction_info_variant))

func _resolve_enemy_card_interaction(interaction_info: Dictionary) -> void:
	var result: Dictionary = WorkshopCombatRuntimeData.resolve_enemy_card_interaction(
		interaction_info,
		_table_cartridge_positions,
		_table_blank_positions,
		Callable(self, "_forget_state_table_card"),
		Callable(GameState, "discard_programmed_cartridge"),
		Callable(GameState, "discard_blank_cartridge"),
		Callable(GameState, "clear_workshop_card_position")
	)
	if not bool(result.get("ok", false)):
		return
	_table_cartridge_positions = Dictionary(result.get("table_cartridge_positions", _table_cartridge_positions)).duplicate(true)
	_table_blank_positions = Dictionary(result.get("table_blank_positions", _table_blank_positions)).duplicate(true)
	var target_name := str(result.get("target_name", "Card"))
	var target_rect := Rect2(result.get("target_rect", Rect2()))
	var action_label := str(result.get("action_label", "DESTROYED"))
	_floating_announcements.append({
		"position": target_rect.get_center() + Vector2(0.0, -24.0),
		"text": action_label,
		"subtext": target_name,
		"timer": DISCOVERY_BANNER_DURATION,
		"duration": DISCOVERY_BANNER_DURATION,
	})
	EventBus.log_message.emit(str(result.get("log_message", "")))
	queue_redraw()

func _get_enemy_card_interaction_states(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var result: Dictionary = WorkshopEnemyProcessesData.get_card_interaction_states(
		GameState.get_enemy_cards(),
		_table_enemy_positions,
		rect.position,
		CARD_SIZE,
		_get_enemy_fight_states(rect),
		_enemy_card_interaction_cooldowns,
		ENEMY_CARD_INTERACTION_INTERVAL,
		Callable(self, "_is_card_locked_by_active_process"),
		Callable(self, "_is_dragging_table_card"),
		Callable(self, "_get_enemy_card_interaction_target").bind(rect)
	)
	_enemy_card_interaction_cooldowns = Dictionary(result.get("cooldowns", _enemy_card_interaction_cooldowns)).duplicate(true)
	return Array(result.get("states", []))

func _get_enemy_card_interaction_target(enemy_id: String, enemy_rect: Rect2, rect: Rect2) -> Dictionary:
	return WorkshopEnemyProcessesData.get_card_interaction_target(
		_get_table_visual_cards(rect),
		enemy_id,
		enemy_rect,
		Callable(self, "_has_meaningful_overlap"),
		Callable(self, "_get_enemy_card_interaction_target_id"),
		Callable(self, "_is_card_locked_by_active_process"),
		Callable(self, "_get_enemy_card_interaction_action"),
		Callable(self, "_get_enemy_card_interaction_target_name")
	)

func _get_enemy_card_interaction_action(kind: String) -> String:
	return WorkshopEnemyProcessesData.get_card_interaction_action(kind)

func _get_enemy_card_interaction_target_id(kind: String, card_info: Dictionary):
	return WorkshopEnemyProcessesData.get_card_interaction_target_id(kind, card_info)

func _get_enemy_card_interaction_target_name(kind: String, card_info: Dictionary) -> String:
	return WorkshopEnemyProcessesData.get_card_interaction_target_name(kind, card_info)

func _tick_enemy_wander(delta: float):
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var workspace := _get_table_workspace_rect(rect)
	var step_result: Dictionary = WorkshopEnemyProcessesData.step_process_cooldowns(
		_get_enemy_wander_candidates(rect),
		_enemy_wander_cooldowns,
		ENEMY_WANDER_INTERVAL,
		delta
	)
	_enemy_wander_cooldowns = Dictionary(step_result.get("cooldowns", _enemy_wander_cooldowns)).duplicate(true)
	if bool(step_result.get("changed", false)):
		queue_redraw()
	for candidate_variant in Array(step_result.get("ready_states", [])):
		var candidate: Dictionary = Dictionary(candidate_variant)
		_attempt_enemy_wander(str(candidate.get("enemy_id", "")), Rect2(candidate.get("rect", Rect2())), workspace, rect)

func _attempt_enemy_wander(enemy_id: String, current_rect: Rect2, workspace: Rect2, rect: Rect2) -> void:
	var wander_result: Dictionary = WorkshopEnemyProcessesData.build_wander_result(
		enemy_id,
		current_rect,
		workspace,
		CARD_SIZE,
		ENEMY_WANDER_STEP,
		24,
		Callable(self, "_clamp_table_position"),
		func(candidate_enemy_id: String, candidate_rect: Rect2) -> bool:
			return _enemy_wander_position_is_clear(candidate_enemy_id, candidate_rect, rect),
		Callable(self, "_get_enemy_card_interaction_target").bind(rect)
	)
	if not bool(wander_result.get("moved", false)):
		return
	var best_position := Vector2(wander_result.get("position", current_rect.position))
	_set_state_table_card_position("enemy", enemy_id, best_position)
	_trigger_jump_feedback("enemy", enemy_id)
	_trigger_enemy_landing_unit_feedback(Rect2(best_position, CARD_SIZE), rect)
	var landed_target := Dictionary(wander_result.get("landed_target", {}))
	if not landed_target.is_empty():
		var landed_kind := str(landed_target.get("target_kind", ""))
		var landed_target_id = landed_target.get("target_id", null)
		if landed_target_id != null and landed_kind in ["location", "material", "blueprint", "mechanism", "structure", "equipment", "cartridge", "blank"]:
			_trigger_jump_feedback(landed_kind, landed_target_id)
	queue_redraw()

func _enemy_wander_position_is_clear(enemy_id: String, candidate_rect: Rect2, rect: Rect2) -> bool:
	return WorkshopEnemyProcessesData.wander_position_is_clear(
		enemy_id,
		candidate_rect,
		_get_machine_card_data(rect),
		_get_table_visual_cards(rect),
		Callable(self, "_has_meaningful_overlap")
	)

func _trigger_enemy_landing_unit_feedback(enemy_rect: Rect2, rect: Rect2) -> void:
	var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
	if _has_meaningful_overlap(enemy_rect, operator_rect, 0.18):
		_trigger_jump_feedback("operator", 0)
	for drone_slot_variant in _get_table_drone_data(rect):
		var drone_slot: Dictionary = drone_slot_variant
		if not bool(drone_slot.get("available_in_workshop", false)):
			continue
		if _has_meaningful_overlap(enemy_rect, Rect2(drone_slot.get("rect", Rect2())), 0.18):
			_trigger_jump_feedback("bot", int(drone_slot.get("index", -1)))
	for dog_slot_variant in _get_table_dog_data(rect):
		var dog_slot: Dictionary = dog_slot_variant
		if _has_meaningful_overlap(enemy_rect, Rect2(dog_slot.get("rect", Rect2())), 0.18):
			_trigger_jump_feedback("dog", str(dog_slot.get("dog_id", "")))

func _tick_combat_feedback(delta: float):
	_tick_bubbles(delta)
	var active := false
	for fx_key in _combat_card_fx.keys():
		var tick_result := WorkshopCardRuntimeData.tick_feedback_entry(Dictionary(_combat_card_fx[fx_key]), delta)
		var entry: Dictionary = tick_result.get("entry", {})
		if not bool(tick_result.get("active", false)):
			_combat_card_fx.erase(fx_key)
		else:
			_combat_card_fx[fx_key] = entry
			active = true
	for index in range(_floating_numbers.size() - 1, -1, -1):
		var entry: Dictionary = _floating_numbers[index]
		entry["timer"] = maxf(float(entry.get("timer", FLOATING_NUMBER_DURATION)) - delta, 0.0)
		if float(entry.get("timer", 0.0)) <= 0.0:
			_floating_numbers.remove_at(index)
		else:
			_floating_numbers[index] = entry
			active = true
	for announcement_index in range(_floating_announcements.size() - 1, -1, -1):
		var announcement: Dictionary = _floating_announcements[announcement_index]
		announcement["timer"] = maxf(float(announcement.get("timer", DISCOVERY_BANNER_DURATION)) - delta, 0.0)
		if float(announcement.get("timer", 0.0)) <= 0.0:
			_floating_announcements.remove_at(announcement_index)
		else:
			_floating_announcements[announcement_index] = announcement
			active = true
	for location_id in _location_marker_fx.keys():
		var marker_entry: Dictionary = Dictionary(_location_marker_fx[location_id])
		marker_entry["timer"] = maxf(float(marker_entry.get("timer", TARGET_MARKER_FEEDBACK_DURATION)) - delta, 0.0)
		if float(marker_entry.get("timer", 0.0)) <= 0.0:
			_location_marker_fx.erase(location_id)
		else:
			_location_marker_fx[location_id] = marker_entry
			active = true
	if active:
		queue_redraw()

func _emit_enemy_fight_feedback(enemy_id: String, fight_info: Dictionary, result: Dictionary):
	WorkshopEnemyProcessesData.emit_fight_feedback(
		enemy_id,
		fight_info,
		result,
		Callable(self, "_get_table_card_center"),
		Callable(self, "_trigger_attack_feedback"),
		Callable(self, "_trigger_damage_feedback")
	)

func _trigger_attack_feedback(kind: String, identifier, direction: Vector2, amount: int):
	if amount <= 0:
		return
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "attack", ATTACK_FEEDBACK_DURATION, {
		"attack_dir": direction.normalized() if direction.length() > 0.0 else Vector2.RIGHT,
		"seed": float(fx_key.hash() % 97),
	})
	_floating_numbers.append({
		"position": _get_table_card_center(kind, identifier) + Vector2(0.0, -24.0),
		"value": str(amount),
		"color": Color(0.90, 0.78, 0.36),
		"timer": FLOATING_NUMBER_DURATION,
		"duration": FLOATING_NUMBER_DURATION,
		"width": 32.0,
	})

func _trigger_damage_feedback(kind: String, identifier, amount: int):
	if amount <= 0:
		return
	if (kind == "bot" or kind == "operator") and int(identifier) == -1:
		return
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "damage", DAMAGE_FEEDBACK_DURATION, {
		"seed": float((fx_key.hash() % 131) + 17),
	})
	_floating_numbers.append({
		"position": _get_table_card_center(kind, identifier) + Vector2(0.0, -8.0),
		"value": str(amount),
		"color": Color(0.93, 0.42, 0.34),
		"timer": FLOATING_NUMBER_DURATION,
		"duration": FLOATING_NUMBER_DURATION,
		"width": 32.0,
	})

func _trigger_jump_feedback(kind: String, identifier) -> void:
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "jump", JUMP_FEEDBACK_DURATION, {
		"seed": float((fx_key.hash() % 173) + 29),
	})

func _trigger_research_card_feedback(kind: String, identifier) -> void:
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "research", RESEARCH_FEEDBACK_DURATION)

func _trigger_merge_feedback(kind: String, identifier, added_quantity: int) -> void:
	if added_quantity <= 0:
		return
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "merge", MERGE_FEEDBACK_DURATION, {
		"seed": float((fx_key.hash() % 149) + 11),
	})
	_spawn_floating_feedback(
		_get_table_card_center(kind, identifier) + Vector2(0.0, -18.0),
		"+%d" % added_quantity,
		Color(0.86, 0.78, 0.42),
		40.0,
		0.70
	)

func _emit_equipment_total_feedback(kind: String, identifier, before_totals: Dictionary, after_totals: Dictionary) -> void:
	var attack_delta := int(after_totals.get("attack", 0)) - int(before_totals.get("attack", 0))
	var armor_delta := int(after_totals.get("armor", 0)) - int(before_totals.get("armor", 0))
	var stealth_delta := int(after_totals.get("stealth", 0)) - int(before_totals.get("stealth", 0))
	var utility_delta := int(after_totals.get("utility", 0)) - int(before_totals.get("utility", 0))
	if attack_delta == 0 and armor_delta == 0 and stealth_delta == 0 and utility_delta == 0:
		return
	if attack_delta > 0 or armor_delta > 0 or stealth_delta > 0 or utility_delta > 0:
		_trigger_research_card_feedback(kind, identifier)
	if attack_delta < 0 or armor_delta < 0 or stealth_delta < 0 or utility_delta < 0:
		_trigger_research_failure_card_feedback(kind, identifier)
	var base_position := _get_table_card_center(kind, identifier) + Vector2(0.0, -18.0)
	var stat_feedback := [
		{"delta": attack_delta, "label": "ATK", "offset": Vector2(-20.0, -8.0), "width": 60.0},
		{"delta": armor_delta, "label": "ARM", "offset": Vector2(18.0, 2.0), "width": 64.0},
		{"delta": stealth_delta, "label": "STL", "offset": Vector2(-18.0, 12.0), "width": 60.0},
		{"delta": utility_delta, "label": "UTL", "offset": Vector2(18.0, 22.0), "width": 60.0},
	]
	for feedback_variant in stat_feedback:
		var feedback: Dictionary = feedback_variant
		var delta := int(feedback.get("delta", 0))
		if delta == 0:
			continue
		_spawn_floating_feedback(
			base_position + Vector2(feedback.get("offset", Vector2.ZERO)),
			"%s %s" % [_format_signed_delta(delta), str(feedback.get("label", "STAT"))],
			Color(0.86, 0.78, 0.42) if delta > 0 else Color(0.93, 0.42, 0.34),
			float(feedback.get("width", 60.0)),
			0.72
		)

func _format_signed_delta(value: int) -> String:
	return "+%d" % value if value >= 0 else str(value)

func _trigger_research_success_feedback(subject: Dictionary, recipe: Dictionary) -> void:
	_trigger_research_card_feedback("journal_card", 0)
	_trigger_research_card_feedback("operator", 0)
	var source_kind := str(subject.get("source_kind", ""))
	if not source_kind.is_empty():
		_trigger_research_card_feedback(source_kind, subject.get("source_identifier", 0))
	_floating_announcements.append({
		"position": Rect2(_table_journal_position, CARD_SIZE).get_center() + Vector2(0.0, -28.0),
		"text": "NEW DISCOVERY",
		"subtext": str(recipe.get("result", "")),
		"timer": DISCOVERY_BANNER_DURATION,
		"duration": DISCOVERY_BANNER_DURATION,
	})

func _trigger_research_failure_feedback(subject: Dictionary, penalty: Dictionary) -> void:
	_trigger_research_failure_card_feedback("journal_card", 0)
	_trigger_research_failure_card_feedback("operator", 0)
	var source_kind := str(subject.get("source_kind", ""))
	if not source_kind.is_empty():
		_trigger_research_failure_card_feedback(source_kind, subject.get("source_identifier", 0))
	var operator_center := Rect2(_table_operator_position, CARD_SIZE).get_center()
	var energy_loss := int(penalty.get("energy_loss", 0))
	var hp_loss := int(penalty.get("hp_loss", 0))
	if energy_loss > 0:
		_spawn_floating_feedback(operator_center + Vector2(-16.0, -18.0), "-%d EN" % energy_loss, Color(0.89, 0.71, 0.29), 68.0)
	if hp_loss > 0:
		_spawn_floating_feedback(operator_center + Vector2(14.0, -6.0), "-%d HP" % hp_loss, Color(0.93, 0.42, 0.34), 68.0)
	var fail_text := "ACCIDENT"
	if bool(penalty.get("collapsed", false)):
		fail_text = "ACCIDENT - OPERATOR LOST"
	_floating_announcements.append({
		"position": Rect2(_table_journal_position, CARD_SIZE).get_center() + Vector2(0.0, -28.0),
		"text": fail_text,
		"subtext": "",
		"timer": DISCOVERY_BANNER_DURATION,
		"duration": DISCOVERY_BANNER_DURATION,
	})

func _trigger_research_failure_card_feedback(kind: String, identifier) -> void:
	var fx_key := _get_card_fx_key(kind, identifier)
	_combat_card_fx[fx_key] = WorkshopCardRuntimeData.set_feedback_phase(Dictionary(_combat_card_fx.get(fx_key, {})), "failure", DAMAGE_FEEDBACK_DURATION * 1.9, {
		"seed": float((fx_key.hash() % 179) + 29),
	})

func _spawn_floating_feedback(position: Vector2, value: String, color: Color, width: float = 32.0, duration: float = FLOATING_NUMBER_DURATION) -> void:
	_floating_numbers.append({
		"position": position,
		"value": value,
		"color": color,
		"timer": duration,
		"duration": duration,
		"width": width,
	})

func _trigger_location_target_feedback(location_id: String) -> void:
	if location_id.is_empty():
		return
	_location_marker_fx[location_id] = {
		"timer": TARGET_MARKER_FEEDBACK_DURATION,
		"duration": TARGET_MARKER_FEEDBACK_DURATION,
		"seed": float(location_id.hash() % 97),
	}

func _draw_location_target_card_pulse(card_rect: Rect2, location_id: String) -> void:
	var feedback_entry: Dictionary = Dictionary(_location_marker_fx.get(location_id, {}))
	if feedback_entry.is_empty():
		return
	var duration := maxf(float(feedback_entry.get("duration", TARGET_MARKER_FEEDBACK_DURATION)), 0.001)
	var progress := 1.0 - float(feedback_entry.get("timer", TARGET_MARKER_FEEDBACK_DURATION)) / duration
	var pulse_scale := 2.0 + sin(progress * TAU * 3.0) * 2.0
	var pulse_alpha := clampf(0.28 - progress * 0.12, 0.08, 0.28)
	var outer_rect := card_rect.grow(pulse_scale + 4.0)
	var inner_rect := card_rect.grow(pulse_scale)
	draw_rect(outer_rect, Color(0.93, 0.80, 0.34, pulse_alpha * 0.45), false, 2.0)
	draw_rect(inner_rect, Color(0.97, 0.88, 0.52, pulse_alpha), false, 1.6)

func _get_card_fx_key(kind: String, identifier) -> String:
	return "%s:%s" % [kind, str(identifier)]

func _get_card_feedback_offset(kind: String, identifier) -> Vector2:
	var entry: Dictionary = _combat_card_fx.get(_get_card_fx_key(kind, identifier), {})
	if entry.is_empty():
		return Vector2.ZERO
	var offset := Vector2.ZERO
	var attack_timer := float(entry.get("attack_timer", 0.0))
	var attack_duration := maxf(float(entry.get("attack_duration", ATTACK_FEEDBACK_DURATION)), 0.001)
	if attack_timer > 0.0:
		var attack_progress := 1.0 - attack_timer / attack_duration
		offset += Vector2(entry.get("attack_dir", Vector2.RIGHT)) * (sin(attack_progress * PI) * 9.0)
	var damage_timer := float(entry.get("damage_timer", 0.0))
	var damage_duration := maxf(float(entry.get("damage_duration", DAMAGE_FEEDBACK_DURATION)), 0.001)
	if damage_timer > 0.0:
		var damage_progress := 1.0 - damage_timer / damage_duration
		var amplitude := (1.0 - damage_progress) * 5.0
		var seed := float(entry.get("seed", 1.0))
		offset += Vector2(
			sin(damage_progress * 28.0 + seed),
			cos(damage_progress * 23.0 + seed * 0.7)
		) * amplitude
	var research_timer := float(entry.get("research_timer", 0.0))
	var research_duration := maxf(float(entry.get("research_duration", RESEARCH_FEEDBACK_DURATION)), 0.001)
	if research_timer > 0.0:
		var research_progress := 1.0 - research_timer / research_duration
		offset += Vector2(
			sin(research_progress * TAU * 4.0) * 3.0,
			cos(research_progress * TAU * 2.0) * 1.4
		)
	var merge_timer := float(entry.get("merge_timer", 0.0))
	var merge_duration := maxf(float(entry.get("merge_duration", MERGE_FEEDBACK_DURATION)), 0.001)
	if merge_timer > 0.0:
		var merge_progress := 1.0 - merge_timer / merge_duration
		offset += Vector2(
			sin(merge_progress * TAU * 3.0) * 4.0,
			cos(merge_progress * TAU * 2.0) * 0.9
		)
	var failure_timer := float(entry.get("failure_timer", 0.0))
	var failure_duration := maxf(float(entry.get("failure_duration", DAMAGE_FEEDBACK_DURATION * 1.9)), 0.001)
	if failure_timer > 0.0:
		var failure_progress := 1.0 - failure_timer / failure_duration
		var amplitude := (1.0 - failure_progress) * 8.5
		var fail_seed := float(entry.get("seed", 3.0))
		offset += Vector2(
			sin(failure_progress * 41.0 + fail_seed),
			cos(failure_progress * 37.0 + fail_seed * 1.2)
		) * amplitude
	var jump_timer := float(entry.get("jump_timer", 0.0))
	var jump_duration := maxf(float(entry.get("jump_duration", JUMP_FEEDBACK_DURATION)), 0.001)
	if jump_timer > 0.0:
		var jump_progress := 1.0 - jump_timer / jump_duration
		var jump_amplitude := (1.0 - jump_progress) * 6.5
		var jump_seed := float(entry.get("seed", 11.0))
		offset += Vector2(
			sin(jump_progress * TAU * 7.0 + jump_seed),
			cos(jump_progress * TAU * 5.0 + jump_seed * 0.9)
		) * jump_amplitude
		offset += Vector2(0.0, -sin(clampf(jump_progress, 0.0, 1.0) * PI) * 5.0)
	return offset

func _get_table_card_center(kind: String, identifier) -> Vector2:
	return WorkshopUnitRuntimeData.get_table_card_center(
		kind,
		identifier,
		_table_operator_position,
		_table_drone_positions,
		_table_dog_positions,
		_table_enemy_positions,
		_table_material_positions,
		CARD_SIZE
	)

func _is_charge_machine_operating() -> bool:
	if not GameState.is_run_active():
		return false
	if int(GameState.get_operator_state().get("energy", 0)) <= 0:
		return false
	var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
	var charge_rect := _fixed_card_rect("charge")
	return _has_meaningful_overlap(charge_rect, operator_rect, 0.30)

func _get_charge_machine_target_bot_index(rect: Rect2) -> int:
	_ensure_table_layout(rect)
	return WorkshopUnitRuntimeData.get_charge_machine_target_bot_index(
		_get_table_drone_data(rect),
		_fixed_card_rect("charge").position,
		CARD_SIZE,
		GameState.BOT_POWER_CAPACITY,
		Callable(self, "_has_meaningful_overlap")
	)

func _is_route_scan_operating() -> bool:
	var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
	var route_rect := _fixed_card_rect("route")
	return _has_meaningful_overlap(route_rect, operator_rect, 0.30)

func _is_journal_research_operating() -> bool:
	if not _get_journal_research_subject(_rect_in_root(map_region)).is_empty():
		var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
		var journal_rect := Rect2(_table_journal_position, CARD_SIZE)
		return _has_meaningful_overlap(journal_rect, operator_rect, 0.30)
	return false

func _get_active_bot_recovery_candidate(rect: Rect2) -> Dictionary:
	_ensure_table_layout(rect)
	return WorkshopUnitRuntimeData.get_active_bot_recovery_candidate(
		_table_operator_position,
		_get_table_drone_data(rect),
		Callable(self, "_has_meaningful_overlap"),
		Callable(GameState, "can_operator_retrieve_bot"),
		Callable(GameState, "get_bot_recovery_distance"),
		Callable(GameState, "get_bot_recovery_energy_cost"),
		Callable(self, "_get_bot_recovery_duration")
	)

func _get_bot_recovery_duration(distance: int) -> float:
	return WorkshopUnitRuntimeData.get_bot_recovery_duration(distance, BOT_RECOVERY_BASE_INTERVAL, BOT_RECOVERY_PER_TILE_INTERVAL)

## The cards lying on the JOURNAL that could be studied (the operator and the
## journal itself aside). Empty unless the operator is on the journal too.
func _get_journal_research_candidates(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var journal_rect := Rect2(_table_journal_position, CARD_SIZE)
	var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
	if not _has_meaningful_overlap(journal_rect, operator_rect, 0.30):
		return []
	var found: Array = []
	for card_info in _get_table_visual_cards(rect):
		var kind := str(Dictionary(card_info).get("kind", ""))
		if kind in ["journal_card", "operator", "trash_card", "satellite_card", "blueprint"]:
			continue
		if _has_meaningful_overlap(journal_rect, Rect2(Dictionary(card_info).get("rect", Rect2())), 0.30):
			found.append(card_info)
	return found

## What the operator studies: the one card on the JOURNAL. With more than one
## card there, nothing: a study uses its sample up, so it must never pick a
## card the player did not mean (one carried along in a stack).
func _get_journal_research_subject(rect: Rect2) -> Dictionary:
	var candidates := _get_journal_research_candidates(rect)
	if candidates.size() != 1:
		return {}
	return _build_research_subject_from_card(Dictionary(candidates[0]))

func _build_research_subject_from_card(card_info: Dictionary) -> Dictionary:
	var kind := str(card_info.get("kind", ""))
	match kind:
		"location":
			var location_card: Dictionary = card_info.get("card_data", {})
			return {"kind": "location", "type": str(location_card.get("type", "")), "source_kind": "location", "source_identifier": str(location_card.get("id", ""))}
		"enemy":
			return {}
		"material":
			var material_card: Dictionary = card_info.get("card_data", {})
			return {
				"kind": "material",
				"type": str(material_card.get("type", "")),
				"card_id": str(material_card.get("id", "")),
				"source_kind": "material",
				"source_identifier": str(material_card.get("id", "")),
				"requires_quantity": true,
			}
		"equipment":
			var equipment_card: Dictionary = card_info.get("card_data", {})
			return {
				"kind": "equipment",
				"type": str(equipment_card.get("type", "")),
				"card_id": str(equipment_card.get("id", "")),
				"source_kind": "equipment",
				"source_identifier": str(equipment_card.get("id", "")),
			}
		"structure":
			var crafted_card: Dictionary = card_info.get("card_data", {})
			var crafted_id := str(crafted_card.get("id", ""))
			if crafted_id.is_empty() or not GameState.is_enemy_cage_occupied(crafted_id):
				return {}
			var captive_enemy := GameState.get_caged_enemy(crafted_id)
			if captive_enemy.is_empty():
				return {}
			return {
				"kind": "enemy",
				"type": str(captive_enemy.get("type", "")),
				"source_kind": "structure",
				"source_identifier": crafted_id,
			}
		"mechanism":
			var mechanism_card: Dictionary = card_info.get("card_data", {})
			return {
				"kind": "mechanism",
				"type": str(mechanism_card.get("type", "")),
				"source_kind": "mechanism",
				"source_identifier": str(mechanism_card.get("id", "")),
			}
		"bot":
			var slot: Dictionary = card_info.get("slot", {})
			return {"kind": "drone", "type": str(slot.get("drone_type", "spider")), "source_kind": "bot", "source_identifier": int(card_info.get("bot_index", -1))}
		"cartridge":
			return {"kind": "tape", "type": "programmed", "source_kind": "cartridge", "source_identifier": str(card_info.get("cartridge_id", ""))}
		"blank":
			return {"kind": "tape", "type": "blank", "source_kind": "blank", "source_identifier": int(card_info.get("blank_index", -1))}
		"bench_card":
			return {"kind": "machine", "type": "bench", "source_kind": "bench_card", "source_identifier": 0}
		"route_card":
			return {"kind": "machine", "type": "route", "source_kind": "route_card", "source_identifier": 0}
		"charge_card":
			return {"kind": "machine", "type": "charge", "source_kind": "charge_card", "source_identifier": 0}
		"trash_card":
			return {"kind": "machine", "type": "trash", "source_kind": "trash_card", "source_identifier": 0}
		_:
			return {}

func _get_active_blueprint_craft_state(rect: Rect2) -> Dictionary:
	_ensure_table_layout(rect)
	var machine_specs := [
		{"token": "BENCH", "rect": _fixed_card_rect("bench")},
		{"token": "ROUTE TABLE", "rect": _fixed_card_rect("route")},
		{"token": "CHARGE MACHINE", "rect": _fixed_card_rect("charge")},
		{"token": "JOURNAL", "rect": Rect2(_table_journal_position, CARD_SIZE)},
		{"token": "TRASH", "rect": _fixed_card_rect("trash")},
	]
	var visual_cards := _get_table_visual_cards(rect)
	var candidate_states: Array = []
	for machine_spec_variant in machine_specs:
		var machine_spec: Dictionary = machine_spec_variant
		var machine_rect := Rect2(machine_spec.get("rect", Rect2()))
		var overlapping_cards: Array = []
		var operator_present := false
		for card_info in visual_cards:
			var kind := str(card_info.get("kind", ""))
			if kind in ["bench_card", "route_card", "charge_card", "journal_card", "trash_card", "satellite_card"]:
				continue
			if not _has_meaningful_overlap(machine_rect, Rect2(card_info.get("rect", Rect2())), 0.30):
				continue
			if kind == "operator":
				operator_present = true
			overlapping_cards.append(card_info)
		for card_info in overlapping_cards:
			if str(card_info.get("kind", "")) != "blueprint":
				continue
			var craft_state := _build_blueprint_craft_state(Dictionary(card_info.get("card_data", {})), overlapping_cards, operator_present, str(machine_spec.get("token", "")), machine_rect)
			if not craft_state.is_empty():
				craft_state["blueprint_z"] = float(Rect2(card_info.get("rect", Rect2())).end.y)
				candidate_states.append(craft_state)
	for blueprint_info in visual_cards:
		if str(blueprint_info.get("kind", "")) != "blueprint":
			continue
		var blueprint_rect := Rect2(blueprint_info.get("rect", Rect2()))
		var overlapping_cards: Array = []
		var operator_present := false
		for card_info in visual_cards:
			if not _has_meaningful_overlap(blueprint_rect, Rect2(card_info.get("rect", Rect2())), 0.30):
				continue
			if str(card_info.get("kind", "")) == "operator":
				operator_present = true
			overlapping_cards.append(card_info)
		var blueprint_craft_state := _build_blueprint_craft_state(Dictionary(blueprint_info.get("card_data", {})), overlapping_cards, operator_present, "", blueprint_rect)
		if not blueprint_craft_state.is_empty():
			blueprint_craft_state["blueprint_z"] = float(blueprint_rect.end.y)
			candidate_states.append(blueprint_craft_state)
	if candidate_states.is_empty():
		return {}
	candidate_states.sort_custom(func(a: Dictionary, b: Dictionary): return float(a.get("blueprint_z", 0.0)) > float(b.get("blueprint_z", 0.0)))
	return Dictionary(candidate_states[0]).duplicate(true)

func _get_active_tank_process_state(rect: Rect2) -> Dictionary:
	return {}

func _build_tank_process_candidate(visual_cards: Array, tank_rect: Rect2, crafted_card: Dictionary, process_id: String, spec: Dictionary) -> Dictionary:
	return {}

func _build_blueprint_craft_state(blueprint_card: Dictionary, overlapping_cards: Array, operator_present: bool, machine_token: String, machine_rect: Rect2) -> Dictionary:
	var formula_parts: Array = _get_blueprint_formula_parts(blueprint_card)
	if formula_parts.is_empty():
		return {}
	if str(blueprint_card.get("result", "")).to_upper() == "FRESH TAPE" and not GameState.has_empty_blank_cartridge_slot():
		return {}
	# Tank processes ("tank_*" recipes) run inside a TANK over time; the
	# blueprint goes into the tank, so it never crafts on the table.
	if str(blueprint_card.get("recipe_id", "")).begins_with("tank_"):
		return {}
	var requires_operator := false
	var required_machine := ""
	var material_requirements := {}
	var required_subject_tokens: Array = []
	for part_variant in formula_parts:
		var part := str(part_variant).strip_edges().to_upper()
		if part == "BLUEPRINT":
			continue
		if part == "OPERATOR":
			requires_operator = true
			continue
		if part in ["BENCH", "ROUTE TABLE", "CHARGE MACHINE", "JOURNAL", "TRASH"]:
			required_machine = part
			continue
		var parsed_requirement := _parse_material_requirement(part)
		if not parsed_requirement.is_empty():
			material_requirements[str(parsed_requirement.get("type", ""))] = int(parsed_requirement.get("quantity", 1))
			continue
		required_subject_tokens.append(part)
	if not required_machine.is_empty() and required_machine != machine_token:
		return {}
	if requires_operator and not operator_present:
		return {}
	for token_variant in required_subject_tokens:
		var token := str(token_variant)
		var token_found := false
		for card_info in overlapping_cards:
			if _card_satisfies_blueprint_token(Dictionary(card_info), token):
				token_found = true
				break
		if not token_found:
			return {}
	var material_cards_by_type := {}
	for card_info in overlapping_cards:
		if str(card_info.get("kind", "")) != "material":
			continue
		var card_data: Dictionary = card_info.get("card_data", {})
		var material_type := str(card_data.get("type", ""))
		if not material_cards_by_type.has(material_type):
			material_cards_by_type[material_type] = []
		var bucket: Array = material_cards_by_type[material_type]
		bucket.append(card_data.duplicate(true))
		material_cards_by_type[material_type] = bucket
	var material_consumptions: Array = []
	for material_type in material_requirements.keys():
		var needed := int(material_requirements[material_type])
		var available_cards: Array = material_cards_by_type.get(material_type, [])
		var collected := 0
		for available_variant in available_cards:
			var available_card: Dictionary = available_variant
			if collected >= needed:
				break
			var card_quantity := maxi(int(available_card.get("quantity", 0)), 0)
			if card_quantity <= 0:
				continue
			var used_quantity := mini(needed - collected, card_quantity)
			material_consumptions.append({
				"card_id": str(available_card.get("id", "")),
				"quantity": used_quantity,
			})
			collected += used_quantity
		if collected < needed:
			return {}
	return {
		"machine_rect": machine_rect,
		"machine_token": machine_token,
		"blueprint_id": str(blueprint_card.get("id", "")),
		"material_consumptions": material_consumptions,
	}

func _get_blueprint_formula_parts(blueprint_card: Dictionary) -> Array:
	var formula_parts: Array = Array(blueprint_card.get("formula_parts", [])).duplicate(true)
	if not formula_parts.is_empty():
		return formula_parts
	var formula := str(blueprint_card.get("formula", ""))
	if formula.is_empty():
		return []
	var rhs := formula
	if formula.contains("="):
		var pieces := formula.split("=", false, 1)
		if pieces.size() == 2:
			rhs = str(pieces[1])
	var parsed_parts: Array = []
	for part in rhs.split("+", false):
		var normalized := str(part).strip_edges()
		if not normalized.is_empty():
			parsed_parts.append(normalized)
	return parsed_parts

func _card_satisfies_blueprint_token(card_info: Dictionary, token: String) -> bool:
	var kind := str(card_info.get("kind", ""))
	match kind:
		"location":
			var location_card: Dictionary = card_info.get("card_data", {})
			return _tokenize_subject_name(str(location_card.get("type", ""))) == token
		"enemy":
			var enemy_card: Dictionary = card_info.get("card_data", {})
			return _tokenize_subject_name(str(enemy_card.get("type", ""))) == token
		"bot":
			var slot: Dictionary = card_info.get("slot", {})
			return _tokenize_subject_name("%s drone" % str(slot.get("drone_type", "spider"))) == token
		"cartridge":
			return token == "PROGRAMMED TAPE"
		"blank":
			return token == "BLANK TAPE"
		_:
			return false

func _tokenize_subject_name(raw_name: String) -> String:
	return raw_name.replace("_", " ").strip_edges().to_upper()

func _parse_material_requirement(part: String) -> Dictionary:
	var normalized := part.strip_edges().to_upper()
	var quantity := 1
	var material_name := normalized
	if normalized.contains(" X"):
		var pieces := normalized.split(" X")
		if pieces.size() == 2:
			material_name = str(pieces[0]).strip_edges()
			quantity = maxi(str(pieces[1]).to_int(), 1)
	var material_map := {
		"METAL": "metal",
		"SPRING": "spring",
		"BIOMASS": "biomass",
		"FIBER": "fiber",
		"HIDE": "hide",
		"BONE": "bone",
		"PAPER": "paper",
		"DRY RATIONS": "dry_rations",
		"MEDICINE": "medicine",
		"GROWTH MEDIUM": "growth_medium",
		"MUSHROOMS": "mushrooms",
		"ALGAE": "algae",
		"BACTERIA": "bacteria",
		"MEALWORMS": "mealworms",
		"FERTILISER": "fertiliser",
		"VEGETABLES": "vegetables",
		"SEEDS": "seeds",
		"PRESERVES": "preserves",
		"WASTE": "waste",
		"MOULD": "mould",
		"POWER UNIT": "power_unit",
	}
	if not material_map.has(material_name):
		return {}
	return {
		"type": str(material_map[material_name]),
		"quantity": quantity,
	}

func _input(event: InputEvent):
	# An open book or panel takes every click and key, including the one that
	# closes it: nothing may fall through onto the table underneath.
	if _journal_open:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var modal_click: InputEventMouseButton = event
			_handle_journal_modal_click(modal_click.position)
			queue_redraw()
		elif event is InputEventKey and event.pressed and not event.echo:
			_handle_journal_key(event as InputEventKey)
			queue_redraw()
		if event is InputEventMouseButton or event is InputEventKey:
			get_viewport().set_input_as_handled()
			_swallow_release = event is InputEventMouseButton and event.pressed
		return
	if _bot_log_open:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var log_click: InputEventMouseButton = event
			_handle_bot_log_modal_click(log_click.position)
			queue_redraw()
		if event is InputEventMouseButton:
			get_viewport().set_input_as_handled()
			_swallow_release = event.pressed
		return
	if _storage_open:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var storage_click: InputEventMouseButton = event
			_handle_storage_modal_click(storage_click.position)
			queue_redraw()
		if event is InputEventMouseButton:
			get_viewport().set_input_as_handled()
			_swallow_release = event.pressed
		return
	# The button release of the click that closed a book belongs to that click.
	if _swallow_release and event is InputEventMouseButton and not event.pressed:
		_swallow_release = false
		get_viewport().set_input_as_handled()
		return
	if not GameState.is_run_active():
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_SPACE:
		_toggle_time_pause()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and _active_drag.is_empty():
		var day_click := (event as InputEventMouseButton).position
		if _day_pause_rect.has_point(day_click):
			_toggle_time_pause()
			get_viewport().set_input_as_handled()
			return
		if _day_speed_rect.has_point(day_click):
			_cycle_time_speed()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and _active_drag.is_empty():
		if _open_journal_for_card_at((event as InputEventMouseButton).position):
			queue_redraw()
		return
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		_drag_mouse_root = motion.position
		if not _drag_candidate.is_empty() and _active_drag.is_empty() and _drag_start_root.distance_to(_drag_mouse_root) > DRAG_THRESHOLD:
			_active_drag = _drag_candidate.duplicate(true)
			_drag_followers = _collect_stack_followers(_active_drag)
			_drop_bubbles_on_dragged_cards()
			_update_cursor_state(_drag_mouse_root)
			queue_redraw()
		elif not _active_drag.is_empty():
			_update_cursor_state(_drag_mouse_root)
			queue_redraw()
		else:
			_update_cursor_state(_drag_mouse_root)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		var mouse_button: InputEventMouseButton = event
		_drag_mouse_root = mouse_button.position
		if not _active_drag.is_empty():
			var lead_kind := str(_active_drag.get("kind", ""))
			var lead_id = WorkshopStackRuntimeData.get_drag_identifier(_active_drag)
			var table_before := _snapshot_table_positions()
			var drag_info := _active_drag.duplicate(true)
			var drop_rect := _get_drop_rect(_drag_mouse_root)
			_stack_slot_positions_frame = -1
			_complete_drag(_drag_mouse_root)
			_stack_slot_positions_frame = -1
			_place_stack_followers(lead_kind, lead_id)
			_stack_slot_positions_frame = -1
			if lead_kind == "operator" or lead_kind == "satellite_card":
				_ascent_armed = true
			_active_drag.clear()
			_drag_candidate.clear()
			_drag_pickup_offset = Vector2.ZERO
			# After the drop and its followers have landed (the table's card list
			# skips the card still being dragged).
			_stack_slot_positions_frame = -1
			_try_journal_lookup_drop(drag_info, drop_rect, table_before)
			_update_cursor_state(_drag_mouse_root)
			queue_redraw()
		elif not _drag_candidate.is_empty():
			_complete_click_candidate(_drag_candidate)
			_drag_candidate.clear()
			_drag_pickup_offset = Vector2.ZERO
			_update_cursor_state(_drag_mouse_root)
			queue_redraw()

func _draw():
	WorkshopArtData.draw_room_shell(self, size, WALL_DARK, WALL_MID, WALL_BAND, FLOOR, FLOOR_SEAM)
	_draw_map_bay(Rect2(Vector2(24.0, 24.0), Vector2(size.x - 48.0, size.y - 48.0)))
	_draw_drag_overlay()
	if not _active_drag.is_empty():
		_draw_card_overlays(_rect_in_root(map_region), true)
	_draw_floating_numbers()
	_draw_floating_announcements()
	_draw_bubbles()
	if _journal_open:
		_draw_journal_overlay()
	if _bot_log_open:
		_draw_bot_log_overlay()
	if _storage_open:
		_draw_storage_overlay()
	if not GameState.is_run_active():
		_draw_run_end_overlay()

## Puts a run's first SATELLITE card on an empty spot of the table (right side
## first), so it does not land on a card the player already placed there.
func _place_new_satellite_card() -> void:
	var rect := _rect_in_root(map_region)
	var workspace := _get_table_workspace_rect(rect)
	var occupied: Array = []
	for card_info in _get_table_visual_cards(rect):
		if str(card_info.get("kind", "")) != "satellite_card":
			occupied.append(Rect2(card_info.get("rect", Rect2())))
	var step := 16.0
	var x := workspace.end.x - CARD_SIZE.x - 12.0
	while x >= workspace.position.x:
		var y := workspace.position.y + 12.0
		while y + CARD_SIZE.y <= workspace.end.y:
			var candidate := Rect2(Vector2(x, y), CARD_SIZE)
			var free := true
			for other in occupied:
				if Rect2(other).intersects(candidate):
					free = false
					break
			if free:
				_set_table_card_position("satellite_card", 0, candidate.position)
				queue_redraw()
				return
			y += step
		x -= step
	_set_table_card_position("satellite_card", 0, _table_satellite_position)

## The operator dropped onto the SATELLITE card (or the satellite onto the
## operator) and left there for ASCENT_SECONDS saves the run and goes back up
## to the Ark. Returns true once the scene is changing.
func _update_ascent(delta: float) -> bool:
	var on_satellite := _ascent_armed and GameState.is_run_active() \
		and not _is_dragging_table_card("operator", 0) \
		and not _is_dragging_table_card("satellite_card", 0) \
		and _has_meaningful_overlap(_fixed_card_rect("satellite"), Rect2(_table_operator_position, CARD_SIZE), 0.30)
	if not on_satellite:
		_ascent_armed = _ascent_armed and (_is_dragging_table_card("operator", 0) or _is_dragging_table_card("satellite_card", 0))
		if _ascent_elapsed > 0.0:
			_ascent_elapsed = 0.0
			queue_redraw()
		return false
	_ascent_elapsed += delta
	queue_redraw()
	if _ascent_elapsed < ASCENT_SECONDS:
		return false
	_ascent_elapsed = 0.0
	_ascent_armed = false
	_go_to_ark()
	return true

## Saves the deployment and returns to the Ark deployment scene.
func _go_to_ark() -> void:
	GameState.leave_run()
	get_tree().change_scene_to_file(ARK_SCENE_PATH)

func _open_programming_scene():
	var blocker := _get_programming_bench_blocker()
	if not blocker.is_empty():
		EventBus.log_message.emit(blocker)
		return
	get_tree().change_scene_to_file(PROGRAMMING_SCENE_PATH)

func _refresh_labels(_value = null):
	queue_redraw()

func _on_log_message(message: String):
	queue_redraw()

func _get_programming_bench_blocker() -> String:
	if not GameState.has_blank_cartridge_available():
		return "No blank cartridge available"
	return ""

func _on_cartridge_selected(_cartridge_id: String):
	queue_redraw()

func _get_table_workspace_rect(rect: Rect2) -> Rect2:
	return rect.grow(-18.0)

func _clamp_table_position(position: Vector2, size: Vector2, workspace: Rect2) -> Vector2:
	return Vector2(
		clampf(position.x, workspace.position.x, workspace.end.x - size.x),
		clampf(position.y, workspace.position.y, workspace.end.y - size.y)
	)

func _ensure_table_layout(rect: Rect2):
	var workspace := _get_table_workspace_rect(rect)
	_table_machine_position = _clamp_table_position(
		GameState.get_workshop_card_position("machine_bench", workspace.position + Vector2(32.0, 24.0)) if _table_machine_position == Vector2.ZERO else _table_machine_position,
		CARD_SIZE,
		workspace
	)
	_table_route_position = _clamp_table_position(
		GameState.get_workshop_card_position("machine_route", workspace.position + Vector2(200.0, 24.0)) if _table_route_position == Vector2.ZERO else _table_route_position,
		CARD_SIZE,
		workspace
	)
	_table_charge_position = _clamp_table_position(
		GameState.get_workshop_card_position("machine_charge", workspace.position + Vector2(368.0, 24.0)) if _table_charge_position == Vector2.ZERO else _table_charge_position,
		CARD_SIZE,
		workspace
	)
	_table_journal_position = _clamp_table_position(
		GameState.get_workshop_card_position("machine_journal", workspace.position + Vector2(536.0, 24.0)) if _table_journal_position == Vector2.ZERO else _table_journal_position,
		CARD_SIZE,
		workspace
	)
	_table_operator_position = _clamp_table_position(
		GameState.get_workshop_card_position("operator_card", workspace.position + Vector2(704.0, 24.0)) if _table_operator_position == Vector2.ZERO else _table_operator_position,
		CARD_SIZE,
		workspace
	)
	_table_trash_position = _clamp_table_position(
		GameState.get_workshop_card_position("trash_card", Vector2(workspace.end.x - CARD_SIZE.x - 20.0, workspace.end.y - CARD_SIZE.y - 20.0)) if _table_trash_position == Vector2.ZERO else _table_trash_position,
		CARD_SIZE,
		workspace
	)
	if _table_satellite_position == Vector2.ZERO:
		var satellite_default := Vector2(workspace.end.x - CARD_SIZE.x - 20.0, workspace.position.y + workspace.size.y * 0.5 - CARD_SIZE.y * 0.5)
		if GameState.get_workshop_card_position("satellite_card", _UNSAVED_POSITION) == _UNSAVED_POSITION:
			# First time in this run (saves from before the satellite existed):
			# look for an empty spot once the other cards are laid out.
			call_deferred("_place_new_satellite_card")
		_table_satellite_position = _clamp_table_position(GameState.get_workshop_card_position("satellite_card", satellite_default), CARD_SIZE, workspace)

	_sync_drone_card_positions(workspace)
	_sync_programmed_cartridge_positions(workspace)
	_sync_blank_card_positions(workspace)

	for kind in WorkshopCardRuntimeData.STATE_TABLE_CARD_KINDS:
		_sync_state_table_card_positions(kind, workspace)

func _on_map_gui_input(event: InputEvent):
	if _journal_open:
		return
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		var root_point := map_region.global_position - global_position + motion.position
		_update_cursor_state(root_point)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_event: InputEventMouseButton = event
		var root_point := map_region.global_position - global_position + mouse_event.position
		if _dismiss_bubble_at(root_point):
			return
		_ensure_table_layout(_rect_in_root(map_region))
		var tape_data := _get_tape_hand_data(_rect_in_root(map_region))
		var drone_data := _get_table_drone_data(_rect_in_root(map_region))
		var dog_data := _get_table_dog_data(_rect_in_root(map_region))
		if _has_occupied_equipment_slot_at_point(root_point, drone_data, dog_data):
			if mouse_event.double_click:
				_try_extract_equipment_at_point(root_point, drone_data, dog_data)
			_drag_candidate.clear()
			return
		var engine_hit := _get_drone_engine_hit(root_point, drone_data)
		if not engine_hit.is_empty():
			if mouse_event.double_click:
				_extract_engine_part(engine_hit)
			_drag_candidate.clear()
			return
		var badge_hit := WorkshopTableControllerData.get_top_tape_badge_at_point(drone_data, root_point)
		if not badge_hit.is_empty():
			var badge_drag_state := WorkshopTableControllerData.build_badge_drag_state(root_point, badge_hit)
			if not badge_drag_state.is_empty():
				_selected_bot_index = int(badge_hit["index"])
				_drag_start_root = Vector2(badge_drag_state.get("drag_start_root", root_point))
				_drag_pickup_offset = Vector2(badge_drag_state.get("drag_pickup_offset", Vector2(18.0, 24.0)))
				_drag_candidate = badge_drag_state
			return
		var top_card := WorkshopTableControllerData.get_top_table_card_at_point(_get_table_visual_cards(_rect_in_root(map_region)), root_point)
		if not top_card.is_empty():
			var top_kind := str(top_card.get("kind", ""))
			var top_card_data: Dictionary = Dictionary(top_card.get("card_data", {}))
			var top_identifier = null
			match top_kind:
				"enemy":
					top_identifier = str(top_card.get("enemy_id", ""))
				"mechanism":
					top_identifier = str(top_card.get("mechanism_id", ""))
				"structure":
					top_identifier = str(top_card.get("structure_id", ""))
				"material":
					top_identifier = str(top_card.get("material_id", ""))
			var allow_tank_abort := mouse_event.double_click and top_kind == "mechanism" and str(top_card_data.get("type", "")) in ["tank", "fermenting_jar", "mushroom_bed"]
			if _is_card_locked_by_active_process(top_kind, top_identifier) and not allow_tank_abort:
				_drag_candidate.clear()
				return
			if mouse_event.double_click and top_kind == "structure" and GameState.is_room_card(top_identifier):
				_drag_candidate.clear()
				_open_room_rename(top_identifier, Rect2(top_card.get("rect", Rect2())))
				return
			if mouse_event.double_click and top_kind in ["structure", "mechanism"]:
				var crafted_id := str(top_card.get("%s_id" % top_kind, ""))
				if top_kind == "mechanism":
					var tank_unload_result: Dictionary = GameState.abort_tank_process_and_unload_all(crafted_id)
					if bool(tank_unload_result.get("ok", false)):
						var tank_rect := Rect2(top_card.get("rect", Rect2()))
						var unloaded_cards := Array(tank_unload_result.get("cards", []))
						for unloaded_index in range(unloaded_cards.size()):
							if typeof(unloaded_cards[unloaded_index]) != TYPE_DICTIONARY:
								continue
							var withdrawn_card: Dictionary = Dictionary(unloaded_cards[unloaded_index]).duplicate(true)
							var eject_rect := Rect2(tank_rect)
							eject_rect.position += Vector2(14.0 * float(unloaded_index), 10.0 * float(unloaded_index))
							_place_withdrawn_storage_card(withdrawn_card, eject_rect)
						EventBus.log_message.emit(str(tank_unload_result.get("message", "Tank unloaded")))
						return
				if not crafted_id.is_empty() and GameState.is_tool_chest_crafted_card(crafted_id):
					var withdrawn := GameState.withdraw_latest_crafted_storage_item(crafted_id)
					if not withdrawn.is_empty():
						_place_withdrawn_storage_card(withdrawn, Rect2(top_card.get("rect", Rect2())))
						EventBus.log_message.emit("%s withdrawn" % str(withdrawn.get("display_name", withdrawn.get("result", "Stored item"))))
					return
				if not crafted_id.is_empty() and GameState.is_enemy_cage_occupied(crafted_id):
					var release_result: Dictionary = GameState.release_enemy_from_cage(crafted_id)
					if bool(release_result.get("ok", false)):
						var enemy: Dictionary = Dictionary(release_result.get("enemy", {}))
						var enemy_id := str(enemy.get("id", ""))
						if not enemy_id.is_empty():
							_place_generated_enemy_card(enemy_id, Rect2(top_card.get("rect", Rect2())))
					EventBus.log_message.emit(str(release_result.get("message", "Enemy released")))
					return
			var top_drag_state := WorkshopTableControllerData.build_top_card_drag_state(root_point, top_card)
			if not top_drag_state.is_empty():
				match top_kind:
					"cartridge":
						GameState.select_programmed_cartridge(str(top_card.get("cartridge_id", "")))
					"bot":
						_selected_bot_index = int(top_card.get("bot_index", 0))
				_drag_start_root = Vector2(top_drag_state.get("drag_start_root", root_point))
				_drag_pickup_offset = Vector2(top_drag_state.get("drag_pickup_offset", root_point - Rect2(top_card["rect"]).position))
				_drag_candidate = top_drag_state
				return

func _complete_click_candidate(candidate: Dictionary):
	match str(candidate.get("kind", "")):
		"bot":
			_selected_bot_index = int(candidate.get("bot_index", 0))
			_bot_log_bot_index = _selected_bot_index
			_bot_log_page_index = _get_latest_bot_log_page_index(_bot_log_bot_index)
			_bot_log_open = true
		"bench_card":
			EventBus.log_message.emit("Drop a blank tape on the BENCH to punch a program")
		"journal_card":
			_bot_log_open = false
			_storage_open = false
			_open_journal_on("")
		"structure":
			var crafted_id := str(candidate.get("structure_id", ""))
			if crafted_id.is_empty() or not GameState.is_archive_shelf_crafted_card(crafted_id):
				return
			_journal_open = false
			_bot_log_open = false
			_storage_open = true
			_storage_container_id = crafted_id
			_storage_page_index = 0

func _complete_drag(drop_root: Vector2):
	match str(_active_drag.get("kind", "")):
		"cartridge":
			_complete_cartridge_drag(drop_root)
		"bot":
			_complete_bot_drag(drop_root)
		"blank":
			_complete_blank_drag(drop_root)
		"location":
			_complete_table_card_drag("location", drop_root, CARD_SIZE)
		"enemy":
			_complete_table_card_drag("enemy", drop_root, CARD_SIZE)
		"material":
			_complete_table_card_drag("material", drop_root, CARD_SIZE)
		"blueprint":
			_complete_table_card_drag("blueprint", drop_root, CARD_SIZE)
		"mechanism":
			_complete_table_card_drag("mechanism", drop_root, CARD_SIZE)
		"structure":
			_complete_table_card_drag("structure", drop_root, CARD_SIZE)
		"dog":
			_complete_table_card_drag("dog", drop_root, CARD_SIZE)
		"equipment":
			_complete_table_card_drag("equipment", drop_root, CARD_SIZE)
		"operator":
			_complete_table_card_drag("operator", drop_root, CARD_SIZE)
		"bench_card":
			_complete_machine_card_drag("bench", drop_root, CARD_SIZE)
		"route_card":
			_complete_machine_card_drag("route", drop_root, CARD_SIZE)
		"charge_card":
			_complete_machine_card_drag("charge", drop_root, CARD_SIZE)
		"journal_card":
			_complete_machine_card_drag("journal", drop_root, CARD_SIZE)
		"trash_card":
			_complete_machine_card_drag("trash", drop_root, CARD_SIZE)
		"satellite_card":
			_complete_machine_card_drag("satellite", drop_root, CARD_SIZE)

const TABLE_POSITION_STORES := [
	"_table_drone_positions", "_table_cartridge_positions", "_table_blank_positions",
	"_table_location_positions", "_table_enemy_positions", "_table_dog_positions",
	"_table_material_positions", "_table_blueprint_positions", "_table_mechanism_positions",
	"_table_structure_positions", "_table_equipment_positions",
	"_table_machine_position", "_table_route_position", "_table_charge_position",
	"_table_journal_position", "_table_operator_position", "_table_trash_position",
	"_table_satellite_position",
]

func _snapshot_table_positions() -> Dictionary:
	var snapshot := {}
	for store in TABLE_POSITION_STORES:
		var value: Variant = get(store)
		if value is Dictionary:
			snapshot[store] = Dictionary(value).duplicate(true)
		else:
			snapshot[store] = value
	return snapshot

func _restore_table_positions(snapshot: Dictionary) -> void:
	for store in snapshot.keys():
		set(str(store), snapshot[store])

## A card dropped on the JOURNAL without the operator is a lookup: the journal
## opens at that card's page and the card goes back where it was (so a later
## operator drop cannot silently study it). A card with no page yet stays, as
## the start of a study, and the log says how to study it. With the operator
## on the JOURNAL nothing changes: that is a study.
func _try_journal_lookup_drop(drag_info: Dictionary, drop_rect: Rect2, table_before: Dictionary) -> void:
	var kind := str(drag_info.get("kind", ""))
	if kind in ["", "operator", "journal_card", "trash_card", "satellite_card", "enemy", "dog"]:
		return
	if not is_instance_valid(map_region):
		return
	var rect := _rect_in_root(map_region)
	_ensure_table_layout(rect)
	var journal_rect := Rect2(_table_journal_position, CARD_SIZE)
	if not _has_meaningful_overlap(journal_rect, drop_rect, 0.30):
		return
	if _has_meaningful_overlap(journal_rect, Rect2(_table_operator_position, CARD_SIZE), 0.30):
		return
	var card_info := _find_dropped_table_card(rect, drag_info)
	if card_info.is_empty():
		return
	var subject_key := _get_journal_key_for_card(card_info)
	var entry: Dictionary = JournalNavData.find_entry(_get_journal_display_entries(), subject_key)
	if entry.is_empty():
		return
	var study: Dictionary = Dictionary(entry.get("study", {}))
	var nothing_to_learn := study.is_empty() or bool(study.get("done", false)) or int(study.get("unlearned", 0)) <= 0
	if kind == "blueprint" or (not bool(entry.get("locked", false)) and nothing_to_learn):
		if bool(entry.get("locked", false)):
			return
		_restore_table_positions(table_before)
		_open_journal_on(subject_key)
		return
	# Still something to learn: the card stays as the start of a study.
	EventBus.log_message.emit("Add the operator to the JOURNAL to study %s" % str(entry.get("title", "it")))

## The journal subject of a table card, or "". A blueprint gives the subject
## it makes.
func _get_journal_key_for_card(card_info: Dictionary) -> String:
	var subject_key := ""
	if str(card_info.get("kind", "")) == "blueprint":
		subject_key = GameState._get_named_subject_key(str(Dictionary(card_info.get("card_data", {})).get("result", "")))
	else:
		var subject := _build_research_subject_from_card(card_info)
		if subject.is_empty():
			return ""
		subject_key = GameState._get_research_subject_key(subject)
	return subject_key

## Right-click a card on the table: read its journal page (if it has one).
func _open_journal_for_card_at(root_point: Vector2) -> bool:
	if not is_instance_valid(map_region):
		return false
	var top_card := _get_top_table_card_at_point(_rect_in_root(map_region), root_point)
	if top_card.is_empty():
		return false
	var kind := str(top_card.get("kind", ""))
	if kind == "journal_card":
		_open_journal_on("")
		return true
	var subject_key := _get_journal_key_for_card(top_card)
	var entry: Dictionary = JournalNavData.find_entry(_get_journal_display_entries(), subject_key)
	if entry.is_empty():
		return false
	if bool(entry.get("locked", false)):
		# No page yet: show its section, where it waits as a "?".
		_open_journal_on("")
		_journal_nav.open_section(JournalNavData.section_of_kind(str(entry.get("subject_kind", ""))), false)
		_journal_viewed_subject_key = ""
		return true
	_open_journal_on(subject_key)
	return true

func _find_dropped_table_card(rect: Rect2, drag_info: Dictionary) -> Dictionary:
	var kind := str(drag_info.get("kind", ""))
	for card_variant in _get_table_visual_cards(rect):
		var card_info: Dictionary = card_variant
		if str(card_info.get("kind", "")) != kind:
			continue
		match kind:
			"bot":
				if int(card_info.get("bot_index", -1)) == int(drag_info.get("bot_index", -2)):
					return card_info
			"cartridge":
				if str(card_info.get("cartridge_id", "")) == str(drag_info.get("cartridge_id", "-")):
					return card_info
			"blank":
				if int(card_info.get("blank_index", -1)) == int(drag_info.get("blank_index", -2)):
					return card_info
			"bench_card", "route_card", "charge_card":
				return card_info
			_:
				var id_key := "%s_id" % kind
				if str(card_info.get(id_key, "")) == str(drag_info.get(id_key, "-")):
					return card_info
	return {}

func _update_cursor_state(root_point: Vector2):
	_set_cursor_shape(_cursor_shape_for_point(root_point))

func _set_cursor_shape(shape: int):
	if _current_cursor_shape == shape:
		return
	_current_cursor_shape = shape
	mouse_default_cursor_shape = shape
	map_region.mouse_default_cursor_shape = shape
	Input.set_default_cursor_shape(shape)

func _cursor_shape_for_point(root_point: Vector2) -> int:
	if not _active_drag.is_empty():
		return Control.CURSOR_CAN_DROP if _is_valid_drop_target(root_point) else Control.CURSOR_DRAG

	_ensure_table_layout(_rect_in_root(map_region))
	var drone_slots := _get_table_drone_data(_rect_in_root(map_region))
	var dog_slots := _get_table_dog_data(_rect_in_root(map_region))
	if _has_occupied_equipment_slot_at_point(root_point, drone_slots, dog_slots):
		return Control.CURSOR_POINTING_HAND
	if not _get_top_tape_badge_at_point(drone_slots, root_point).is_empty():
		return Control.CURSOR_POINTING_HAND
	var top_card := _get_top_table_card_at_point(_rect_in_root(map_region), root_point)
	if not top_card.is_empty():
		return Control.CURSOR_POINTING_HAND

	return Control.CURSOR_ARROW

func _get_operator_card_name() -> String:
	var operator_state := GameState.get_operator_state()
	var display_name := str(operator_state.get("display_name", "")).strip_edges()
	if display_name.is_empty():
		return str(WORKSHOP_OPERATOR["name"])
	return display_name

func _get_operator_card_focus() -> String:
	var operator_state := GameState.get_operator_state()
	var focus := str(operator_state.get("focus", "")).strip_edges()
	if focus.is_empty():
		return str(WORKSHOP_OPERATOR["focus"])
	return focus

func _get_operator_profile_photo(profile_id: String) -> Texture2D:
	return OperatorProfileArtData.get_photo(profile_id)

func _get_current_operator_photo() -> Texture2D:
	var operator_state := GameState.get_operator_state()
	return _get_operator_profile_photo(str(operator_state.get("profile_id", "")))

func _is_valid_drop_target(root_point: Vector2) -> bool:
	var drop_rect := _get_drop_rect(root_point)
	return WorkshopTableControllerData.is_valid_drop_target(_active_drag, drop_rect, {
		"has_drop_drone": _get_drop_drone_index_for_rect(drop_rect) != -1,
		"in_tape_hand": _is_rect_in_tape_hand(drop_rect),
		"in_recycle_zone": _is_rect_in_recycle_zone(drop_rect),
		"in_table_workspace": _is_rect_in_table_workspace(drop_rect),
		"in_route_machine": _is_rect_in_route_machine(drop_rect),
		"in_charge_machine": _is_rect_in_charge_machine(drop_rect),
		"overlaps_operator": _has_meaningful_overlap(Rect2(_table_operator_position, CARD_SIZE), drop_rect, 0.30),
	})

func _complete_cartridge_drag(drop_root: Vector2):
	var cartridge_id := str(_active_drag.get("cartridge_id", ""))
	var drop_rect := _get_drop_rect(drop_root)
	var tape_target := _get_drop_drone_index_for_rect(drop_rect)
	if tape_target != -1:
		var load_blocker := GameState.get_cartridge_load_blocker(tape_target, cartridge_id)
		if not load_blocker.is_empty():
			_show_drone_bubble(tape_target, "Tape not loaded", load_blocker)
			EventBus.log_message.emit(load_blocker)
			return
	var cartridge_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_cartridge_drop(
		cartridge_id,
		_active_drag,
		drop_rect,
		_get_drop_drone_index_for_rect(drop_rect),
		_is_rect_in_tape_hand(drop_rect),
		_is_rect_in_recycle_zone(drop_rect),
		_is_rect_in_table_workspace(drop_rect),
		Callable(GameState, "load_cartridge_into_bot"),
		Callable(GameState, "unload_bot_cartridge"),
		Callable(GameState, "recycle_programmed_cartridge")
	)
	if not bool(cartridge_drop_result.get("handled", false)):
		return
	match str(cartridge_drop_result.get("action", "")):
		"loaded":
			var target_bot := int(cartridge_drop_result.get("target_bot", -1))
			_selected_bot_index = target_bot
			EventBus.log_message.emit("%s loaded" % _bot_display_name(target_bot))
			var unreadable := GameState.get_tape_unreadable_note(target_bot, cartridge_id)
			if not unreadable.is_empty():
				_show_drone_bubble(target_bot, "Loaded, but", unreadable)
			else:
				var engine := GameState.get_bot_engine(target_bot)
				var tape_ids: Array = Array(engine.get("tapes", []))
				_show_drone_bubble(target_bot, "Tape loaded", "%s is in tape slot %d of %d." % [
					str(GameState.get_bot_loaded_cartridge(target_bot).get("label", "The tape")), tape_ids.rfind(cartridge_id) + 1, tape_ids.size()], "info")
			return
		"unloaded":
			var source_bot := int(cartridge_drop_result.get("source_bot", -1))
			_place_table_card(_table_cartridge_positions, cartridge_id, drop_root, CARD_SIZE, true)
			EventBus.log_message.emit("%s unloaded" % _bot_display_name(source_bot))
			return
		"recycled":
			EventBus.log_message.emit("Tape card recycled into blank stock")
			return
		"table_place":
			_place_table_card(_table_cartridge_positions, cartridge_id, drop_root, CARD_SIZE, true)
			return

func _complete_bot_drag(drop_root: Vector2):
	var bot_index := int(_active_drag.get("bot_index", -1))
	var drop_rect := _get_drop_rect(drop_root)
	var bot_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_bot_drop(
		bot_index,
		drop_rect,
		_get_drop_location_target_for_rect(drop_rect),
		_is_rect_in_route_machine(drop_rect),
		_is_rect_in_table_workspace(drop_rect),
		Callable(GameState, "get_bot_launch_blocker"),
		Callable(GameState, "launch_bot_to_location"),
		Callable(GameState, "can_recover_bot"),
		Callable(GameState, "launch_bot")
	)
	if not bool(bot_drop_result.get("handled", false)):
		return
	_selected_bot_index = bot_index
	match str(bot_drop_result.get("action", "")):
		"recover_prompt", "blocked":
			EventBus.log_message.emit(str(bot_drop_result.get("message", "")))
			if str(bot_drop_result.get("action", "")) == "blocked":
				_show_drone_bubble(bot_index, "Cannot launch", str(bot_drop_result.get("message", "")))
			else:
				_show_drone_bubble(bot_index, "Recovery", str(bot_drop_result.get("message", "")), "info")
			return
		"launched":
			EventBus.log_message.emit("%s launched" % _bot_display_name(bot_index))
			return
		"table_place":
			_place_table_card(_table_drone_positions, bot_index, drop_root, CARD_SIZE, true)

func _complete_blank_drag(drop_root: Vector2):
	var blank_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_blank_drop(
		_is_rect_in_table_workspace(_get_drop_rect(drop_root)),
		int(_active_drag.get("blank_index", -1))
	)
	if not bool(blank_drop_result.get("handled", false)):
		return
	# A blank tape dropped on the BENCH goes into the punch machine. It stays
	# where it was on the table: punched and saved, it becomes a tape card;
	# left empty, it is still a blank.
	if _has_meaningful_overlap(_fixed_card_rect("bench"), _get_drop_rect(drop_root), 0.30):
		_open_programming_scene()
		return
	var blank_index := int(_active_drag.get("blank_index", -1))
	_place_table_card(_table_blank_positions, blank_index, drop_root, CARD_SIZE, true)

func _complete_table_card_drag(kind: String, drop_root: Vector2, card_size: Vector2):
	var drop_rect := _get_drop_rect(drop_root)
	if _try_room_door_drop(kind, drop_rect):
		return
	if kind in WorkshopCardRuntimeData.STATE_TABLE_CARD_RECYCLE_MESSAGES and _is_rect_in_recycle_zone(drop_rect):
		var recycled_card_id := str(_active_drag.get("%s_id" % kind, ""))
		if recycled_card_id.is_empty():
			return
		if _forget_state_table_card(kind, recycled_card_id):
			EventBus.log_message.emit(str(WorkshopCardRuntimeData.STATE_TABLE_CARD_RECYCLE_MESSAGES[kind]))
		return
	if kind == "equipment":
		var equipment_id := str(_active_drag.get("equipment_id", ""))
		var equipment_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_equipment_drop(
			equipment_id,
			drop_rect,
			Rect2(_table_operator_position, CARD_SIZE),
			_get_table_drone_data(_rect_in_root(map_region)),
			_get_table_dog_data(_rect_in_root(map_region)),
			Callable(self, "_has_meaningful_overlap"),
			Callable(GameState, "get_operator_equipment_totals"),
			Callable(GameState, "equip_equipment_on_operator"),
			Callable(GameState, "get_bot_equipment_totals"),
			Callable(GameState, "equip_equipment_on_bot"),
			Callable(GameState, "get_dog_combat_totals"),
			Callable(GameState, "equip_equipment_on_dog")
		)
		if bool(equipment_drop_result.get("handled", false)):
			_bubble_equipment_result(equipment_drop_result)
			if bool(equipment_drop_result.get("ok", false)):
				_remove_state_table_card_from_table("equipment", equipment_id)
				var target_kind := str(equipment_drop_result.get("target_kind", ""))
				var target_id = equipment_drop_result.get("target_id", null)
				var before_totals: Dictionary = Dictionary(equipment_drop_result.get("before_totals", {}))
				match target_kind:
					"operator":
						_emit_equipment_total_feedback("operator", 0, before_totals, GameState.get_operator_equipment_totals())
					"bot":
						_emit_equipment_total_feedback("bot", int(target_id), before_totals, GameState.get_bot_equipment_totals(int(target_id)))
						var old_engine := Dictionary(equipment_drop_result.get("engine_card", {}))
						if not str(old_engine.get("id", "")).is_empty():
							_place_generated_equipment_card(str(old_engine.get("id", "")), Rect2(equipment_drop_result.get("card_rect", Rect2(_table_operator_position, CARD_SIZE))))
					"dog":
						_emit_equipment_total_feedback("dog", str(target_id), before_totals, GameState.get_dog_combat_totals(str(target_id)))
			EventBus.log_message.emit(str(equipment_drop_result.get("message", "Equipment handled")))
			return
	if kind == "enemy":
		var enemy_id := str(_active_drag.get("enemy_id", ""))
		var enemy_capture_result: Dictionary = WorkshopDragDropRuntimeData.handle_enemy_capture_start(
			enemy_id,
			Dictionary(_active_drag.get("card_data", {})),
			_get_enemy_cage_target(drop_rect, enemy_id),
			not _enemy_cage_capture_process.is_empty()
		)
		if bool(enemy_capture_result.get("handled", false)):
			if not bool(enemy_capture_result.get("ok", false)):
				EventBus.log_message.emit(str(enemy_capture_result.get("message", "Capture already in progress")))
				return
			var cage_id := str(enemy_capture_result.get("cage_id", ""))
			var cage_rect := Rect2(enemy_capture_result.get("cage_rect", Rect2()))
			_set_state_table_card_position("enemy", enemy_id, cage_rect.position)
			_start_enemy_cage_capture_process(cage_id, enemy_id, cage_rect, Dictionary(enemy_capture_result.get("enemy_card", {})))
			return
	if kind == "structure":
		var crafted_id := str(_active_drag.get("structure_id", ""))
		var structure_capture_result: Dictionary = WorkshopDragDropRuntimeData.handle_empty_cage_capture_start(
			crafted_id,
			_get_capture_enemy_target(drop_rect, crafted_id),
			GameState.is_enemy_cage_crafted_card(crafted_id),
			GameState.is_enemy_cage_occupied(crafted_id),
			not _enemy_cage_capture_process.is_empty()
		)
		if bool(structure_capture_result.get("handled", false)):
			if not bool(structure_capture_result.get("ok", false)):
				EventBus.log_message.emit(str(structure_capture_result.get("message", "Capture already in progress")))
				return
			var enemy_id := str(structure_capture_result.get("enemy_id", ""))
			var enemy_rect := Rect2(structure_capture_result.get("enemy_rect", Rect2()))
			_set_state_table_card_position("structure", crafted_id, enemy_rect.position)
			_start_enemy_cage_capture_process(crafted_id, enemy_id, enemy_rect, Dictionary(structure_capture_result.get("enemy_card", {})))
			return
	if kind == "material":
		var material_id := str(_active_drag.get("material_id", ""))
		var material_card: Dictionary = Dictionary(_active_drag.get("card_data", {})).duplicate(true)
		var material_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_material_drop(
			material_id,
			material_card,
			drop_rect,
			Rect2(_table_operator_position, CARD_SIZE),
			_get_table_drone_data(_rect_in_root(map_region)),
			_get_table_dog_data(_rect_in_root(map_region)),
			_get_tank_target(drop_rect),
			_get_wolf_taming_cage_target(drop_rect),
			not _dog_taming_process.is_empty(),
			Callable(self, "_has_meaningful_overlap"),
			Callable(GameState, "use_material_card_on_bot"),
			Callable(GameState, "insert_card_into_tank"),
			Callable(GameState, "use_material_card_on_operator"),
			Callable(GameState, "use_material_card_on_dog")
		)
		if bool(material_drop_result.get("handled", false)):
			if str(material_drop_result.get("action", "")) == "tame":
				if not bool(material_drop_result.get("ok", false)):
					EventBus.log_message.emit(str(material_drop_result.get("message", "Taming already in progress")))
					return
				var taming_cage_id := str(material_drop_result.get("taming_cage_id", ""))
				var taming_cage_rect := Rect2(material_drop_result.get("taming_cage_rect", Rect2()))
				_set_state_table_card_position("material", material_id, taming_cage_rect.position)
				_start_dog_taming_process(taming_cage_id, material_id, taming_cage_rect)
				return
			if bool(material_drop_result.get("ok", false)) and bool(material_drop_result.get("removed", false)):
				_remove_state_table_card_from_table("material", material_id)
			var material_action := str(material_drop_result.get("action", ""))
			if str(material_drop_result.get("target_kind", "")) == "bot" and bool(material_drop_result.get("ok", false)):
				var bot_index := int(material_drop_result.get("target_id", -1))
				_trigger_research_card_feedback("bot", bot_index)
				EventBus.log_message.emit("%s +%d power" % [_bot_display_name(bot_index), int(material_drop_result.get("charged", 0))])
				return
			if str(material_drop_result.get("material_type", "")) == "power_unit" and not bool(material_drop_result.get("ok", false)):
				EventBus.log_message.emit(str(material_drop_result.get("message", "Drone charge failed")))
				return
			if bool(material_drop_result.get("ok", false)) or material_action in ["tank", "operator", "dog"]:
				EventBus.log_message.emit(str(material_drop_result.get("message", "Supply used")))
				return
	if kind == "blueprint":
		var blueprint_id := str(_active_drag.get("blueprint_id", ""))
		var blueprint_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_blueprint_drop(
			blueprint_id,
			_get_tank_target(drop_rect),
			Callable(GameState, "insert_card_into_tank")
		)
		if bool(blueprint_drop_result.get("handled", false)):
			if bool(blueprint_drop_result.get("ok", false)):
				_remove_state_table_card_from_table("blueprint", blueprint_id)
			EventBus.log_message.emit(str(blueprint_drop_result.get("message", "Tank loaded")))
			return
	if kind == "structure":
		var structure_id := str(_active_drag.get("structure_id", ""))
		var structure_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_structure_drop(
			structure_id,
			drop_rect,
			Rect2(_table_operator_position, CARD_SIZE),
			_get_table_dog_data(_rect_in_root(map_region)),
			Callable(self, "_has_meaningful_overlap"),
			Callable(GameState, "use_crafted_card_on_operator"),
			Callable(GameState, "use_crafted_card_on_dog")
		)
		if bool(structure_drop_result.get("handled", false)):
			if bool(structure_drop_result.get("removed", false)):
				_remove_state_table_card_from_table("structure", structure_id)
			EventBus.log_message.emit(str(structure_drop_result.get("message", "Supply used")))
			return
	if kind in ["location", "dog", "material", "blueprint", "mechanism", "structure", "equipment"]:
		var storage_target := _get_storage_target(kind, drop_rect)
		if not storage_target.is_empty():
			var source_card_id := str(_active_drag.get("%s_id" % kind, ""))
			var storage_result: Dictionary = WorkshopDragDropRuntimeData.handle_state_card_storage_drop(
				kind,
				source_card_id,
				storage_target,
				Callable(GameState, "store_card_in_crafted_storage"),
				Callable(self, "_remove_state_table_card_from_table")
			)
			if bool(storage_result.get("handled", false)):
				EventBus.log_message.emit(str(storage_result.get("message", "Stored")))
				return
	if not _is_rect_in_table_workspace(_get_drop_rect(drop_root)):
		return
	var workspace := _get_table_workspace_rect(_rect_in_root(map_region))
	var clamped := _clamp_table_position(drop_root - _drag_pickup_offset, card_size, workspace)
	if kind == "operator":
		clamped = _snap_drop_to_stack(clamped, card_size)
		_table_operator_position = clamped
		GameState.set_workshop_card_position("operator_card", clamped)
	elif kind in ["location", "enemy", "material", "blueprint", "mechanism", "structure", "dog", "equipment"]:
		var state_card_id := str(_active_drag.get("%s_id" % kind, ""))
		var workspace_drop_result: Dictionary = WorkshopDragDropRuntimeData.handle_state_card_workspace_drop(
			kind,
			state_card_id,
			Dictionary(_active_drag.get("card_data", {})),
			_get_material_card_by_id(state_card_id),
			clamped,
			card_size,
			Callable(self, "_get_material_merge_target"),
			Callable(GameState, "merge_material_cards"),
			Callable(self, "_remove_state_table_card_from_table"),
			Callable(self, "_set_dropped_state_card_position")
		)
		if bool(workspace_drop_result.get("merged", false)):
			var merged: Dictionary = Dictionary(workspace_drop_result.get("merged_card", {}))
			var target_material_id := str(workspace_drop_result.get("target_material_id", ""))
			_trigger_merge_feedback("material", target_material_id, int(workspace_drop_result.get("added_quantity", 0)))
			EventBus.log_message.emit("%s merged to %dx" % [
				str(merged.get("type", "resource")).capitalize(),
				int(merged.get("quantity", 0)),
			])
			return
		if bool(workspace_drop_result.get("handled", false)):
			return
	elif kind == "trash":
		clamped = _snap_drop_to_stack(clamped, card_size)
		_table_trash_position = clamped
		GameState.set_workshop_card_position("trash_card", clamped)

func _get_capture_enemy_target(drop_rect: Rect2, source_cage_id: String) -> Dictionary:
	if source_cage_id.is_empty():
		return {}
	var table_rect := _rect_in_root(map_region)
	for card_info in _get_table_visual_cards(table_rect):
		if str(card_info.get("kind", "")) != "enemy":
			continue
		var enemy_id := str(card_info.get("enemy_id", ""))
		if enemy_id.is_empty() or _is_card_locked_by_active_process("enemy", enemy_id):
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30):
			return card_info
	return {}

func _get_enemy_cage_target(drop_rect: Rect2, source_enemy_id: String) -> Dictionary:
	if source_enemy_id.is_empty():
		return {}
	var table_rect := _rect_in_root(map_region)
	for card_info in _get_table_visual_cards(table_rect):
		if str(card_info.get("kind", "")) != "structure":
			continue
		var crafted_id := str(card_info.get("structure_id", ""))
		if crafted_id.is_empty() or not GameState.is_enemy_cage_crafted_card(crafted_id):
			continue
		if GameState.is_enemy_cage_occupied(crafted_id) or _is_card_locked_by_active_process("structure", crafted_id):
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30):
			return card_info
	return {}

func _get_storage_target(source_kind: String, drop_rect: Rect2) -> Dictionary:
	return WorkshopStorageRuntimeData.get_storage_target(
		_get_table_visual_cards(_rect_in_root(map_region)),
		source_kind,
		str(_active_drag.get("%s_id" % source_kind, "")),
		drop_rect,
		Callable(self, "_has_meaningful_overlap"),
		Callable(GameState, "is_storage_crafted_card"),
		Callable(GameState, "is_tool_chest_crafted_card")
	)

func _get_tank_target(drop_rect: Rect2) -> Dictionary:
	var table_rect := _rect_in_root(map_region)
	for card_info in _get_table_visual_cards(table_rect):
		if str(card_info.get("kind", "")) != "mechanism":
			continue
		var mechanism_id := str(card_info.get("mechanism_id", ""))
		var mechanism_card: Dictionary = Dictionary(card_info.get("card_data", {}))
		if mechanism_id.is_empty() or not (str(mechanism_card.get("type", "")) in ["tank", "mushroom_bed", "fermenting_jar"]):
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30):
			return card_info
	return {}

func _get_material_merge_target(source_material_id: String, source_type: String, drop_rect: Rect2) -> Dictionary:
	if source_material_id.is_empty() or source_type.is_empty():
		return {}
	var table_rect := _rect_in_root(map_region)
	var drop_center := drop_rect.get_center()
	for card_info in _get_table_visual_cards(table_rect):
		if str(card_info.get("kind", "")) != "material":
			continue
		var target_material_id := str(card_info.get("material_id", ""))
		if target_material_id.is_empty() or target_material_id == source_material_id:
			continue
		var target_card: Dictionary = Dictionary(card_info.get("card_data", {}))
		if str(target_card.get("type", "")) != source_type:
			continue
		var target_rect := Rect2(card_info.get("rect", Rect2()))
		if target_rect == Rect2():
			continue
		if target_rect.has_point(drop_center) or _has_meaningful_overlap(target_rect, drop_rect, 0.12) or target_rect.grow(10.0).intersects(drop_rect):
			return card_info
	return {}

func _get_drop_location_target_for_rect(drop_rect: Rect2) -> Dictionary:
	return WorkshopUnitInteractionsRuntimeData.get_drop_location_target(
		_get_table_visual_cards(_rect_in_root(map_region)),
		drop_rect,
		Callable(self, "_has_meaningful_overlap")
	)

func _get_drop_drone_index_for_rect(drop_rect: Rect2) -> int:
	return WorkshopUnitInteractionsRuntimeData.get_drop_drone_index(
		_get_table_drone_data(_rect_in_root(map_region)),
		drop_rect,
		CARD_SIZE,
		DROP_OVERLAP_RATIO
	)

func _get_wolf_taming_cage_target(drop_rect: Rect2) -> Dictionary:
	var table_rect := _rect_in_root(map_region)
	for card_info in _get_table_visual_cards(table_rect):
		if str(card_info.get("kind", "")) != "structure":
			continue
		var crafted_id := str(card_info.get("structure_id", ""))
		if crafted_id.is_empty() or not GameState.is_wolf_taming_cage(crafted_id):
			continue
		if _is_card_locked_by_active_process("structure", crafted_id):
			continue
		if _has_meaningful_overlap(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30):
			return card_info
	return {}

func _is_point_in_tape_hand(root_point: Vector2) -> bool:
	return Rect2(_get_tape_hand_data(_rect_in_root(map_region))["hand_zone"]).has_point(root_point)

func _is_point_in_table_workspace(root_point: Vector2) -> bool:
	return _get_table_workspace_rect(_rect_in_root(map_region)).has_point(root_point)

func _is_point_in_route_machine(root_point: Vector2) -> bool:
	return Rect2(_get_machine_card_data(_rect_in_root(map_region))["route_rect"]).has_point(root_point)

func _is_point_in_charge_machine(root_point: Vector2) -> bool:
	return Rect2(_get_machine_card_data(_rect_in_root(map_region))["charge_rect"]).has_point(root_point)

func _is_point_in_recycle_zone(root_point: Vector2) -> bool:
	var recycle_rect := Rect2(_get_tape_hand_data(_rect_in_root(map_region))["recycle_hotspot"])
	return recycle_rect.has_point(root_point)

func _get_drop_rect(drop_root: Vector2) -> Rect2:
	return Rect2(drop_root - _drag_pickup_offset, CARD_SIZE)

func _is_rect_in_tape_hand(drop_rect: Rect2) -> bool:
	return Rect2(_get_tape_hand_data(_rect_in_root(map_region))["hand_zone"]).intersects(drop_rect)

func _is_rect_in_table_workspace(drop_rect: Rect2) -> bool:
	return _get_table_workspace_rect(_rect_in_root(map_region)).intersects(drop_rect)

func _is_rect_in_route_machine(drop_rect: Rect2) -> bool:
	return _has_meaningful_overlap(Rect2(_get_machine_card_data(_rect_in_root(map_region))["route_rect"]), drop_rect)

func _is_rect_in_charge_machine(drop_rect: Rect2) -> bool:
	return _has_meaningful_overlap(Rect2(_get_machine_card_data(_rect_in_root(map_region))["charge_rect"]), drop_rect)

func _is_rect_in_recycle_zone(drop_rect: Rect2) -> bool:
	return _has_meaningful_overlap(Rect2(_get_tape_hand_data(_rect_in_root(map_region))["recycle_hotspot"]), drop_rect)

func _has_meaningful_overlap(target_rect: Rect2, drop_rect: Rect2, min_ratio: float = DROP_OVERLAP_RATIO) -> bool:
	var overlap := target_rect.intersection(drop_rect)
	if overlap.size.x * overlap.size.y >= CARD_SIZE.x * CARD_SIZE.y * min_ratio:
		return true
	# Cards deep in one tidy column still count as stacked on each other.
	if absf(target_rect.position.x - drop_rect.position.x) >= WorkshopStackRuntimeData.SLOT_TOLERANCE:
		return false
	return WorkshopStackRuntimeData.is_in_same_column(_get_stack_slot_positions(), target_rect, drop_rect)

## Top-left corners of the table's cards, rebuilt once per frame for the
## column test above.
func _get_stack_slot_positions() -> Array:
	var frame := Engine.get_process_frames()
	if frame != _stack_slot_positions_frame or _building_stack_slot_positions:
		if _building_stack_slot_positions:
			return _stack_slot_positions
		_building_stack_slot_positions = true
		_stack_slot_positions = []
		for card_info in _get_table_visual_cards(_rect_in_root(map_region)):
			_stack_slot_positions.append(Rect2(card_info.get("rect", Rect2())).position)
		_stack_slot_positions_frame = frame
		_building_stack_slot_positions = false
	return _stack_slot_positions

# --- Stacks -----------------------------------------------------------------
# Rules live in WorkshopStackRuntime; this file owns positions and saving.
# Moving any card moves it together with every card stacked on top of it.

func _collect_stack_followers(drag_state: Dictionary) -> Array:
	return WorkshopStackRuntimeData.collect_followers(
		_get_table_visual_cards(_rect_in_root(map_region)),
		drag_state,
		Callable(self, "_is_card_locked_by_active_process")
	)

func _place_stack_followers(lead_kind: String, lead_id) -> void:
	var followers := _drag_followers
	_drag_followers = []
	if followers.is_empty():
		return
	var lead_position = _get_table_card_position(lead_kind, lead_id)
	if lead_position == null:
		# The lead card left the table (stored, merged, equipped, loaded...):
		# the cards that were on it stay where they were.
		return
	var workspace := _get_table_workspace_rect(_rect_in_root(map_region))
	for follower in followers:
		var target := _clamp_table_position(Vector2(lead_position) + Vector2(follower.get("offset", Vector2.ZERO)), CARD_SIZE, workspace)
		_set_table_card_position(str(follower.get("kind", "")), follower.get("identifier"), target)

func _get_table_card_position(kind: String, identifier):
	match kind:
		"bench_card":
			return _table_machine_position
		"route_card":
			return _table_route_position
		"charge_card":
			return _table_charge_position
		"journal_card":
			return _table_journal_position
		"trash_card":
			return _table_trash_position
		"satellite_card":
			return _table_satellite_position
		"operator":
			return _table_operator_position
		"cartridge":
			return _table_cartridge_positions.get(str(identifier))
		"blank":
			return _table_blank_positions.get(int(identifier))
		"bot":
			return _table_drone_positions.get(int(identifier))
		_:
			return _get_state_table_position_store(kind).get(str(identifier))

func _set_table_card_position(kind: String, identifier, position: Vector2) -> void:
	_stack_slot_positions_frame = -1
	match kind:
		"bench_card":
			_table_machine_position = position
			GameState.set_workshop_card_position("machine_bench", position)
		"route_card":
			_table_route_position = position
			GameState.set_workshop_card_position("machine_route", position)
		"charge_card":
			_table_charge_position = position
			GameState.set_workshop_card_position("machine_charge", position)
		"journal_card":
			_table_journal_position = position
			GameState.set_workshop_card_position("machine_journal", position)
		"trash_card":
			_table_trash_position = position
			GameState.set_workshop_card_position("trash_card", position)
		"satellite_card":
			_table_satellite_position = position
			GameState.set_workshop_card_position("satellite_card", position)
		"operator":
			_table_operator_position = position
			GameState.set_workshop_card_position("operator_card", position)
		"cartridge":
			_set_non_state_table_card_position("cartridge", str(identifier), position)
		"blank":
			_set_non_state_table_card_position("blank", int(identifier), position)
		"bot":
			_set_non_state_table_card_position("bot", int(identifier), position)
		_:
			_set_state_table_card_position(kind, str(identifier), position)

# Dropping a card onto another card snaps it into that card's column (see
# WorkshopStackRuntime.find_stack_position). exclude_* skips a card that is not
# placed yet, such as a freshly generated one.
func _snap_drop_to_stack(position: Vector2, card_size: Vector2, exclude_kind: String = "", exclude_id: String = "") -> Vector2:
	var table_rect := _rect_in_root(map_region)
	var cards: Array = []
	for card_info in _get_table_visual_cards(table_rect):
		if not exclude_kind.is_empty() and str(card_info.get("kind", "")) == exclude_kind and str(WorkshopStackRuntimeData.get_visual_card_identifier(card_info)) == exclude_id:
			continue
		cards.append(card_info)
	var snapped := WorkshopStackRuntimeData.find_stack_position(cards, position, card_size, Callable(self, "_has_meaningful_overlap"))
	if snapped == position:
		return position
	return _clamp_table_position(snapped, card_size, _get_table_workspace_rect(table_rect))

func _set_dropped_state_card_position(kind: String, card_id: String, position: Vector2) -> void:
	_set_state_table_card_position(kind, card_id, _snap_drop_to_stack(position, CARD_SIZE))

# Cards created during play land next to their source as before; if that spot
# is on another card, they join that card's column instead of hiding it.
func _set_generated_state_card_position(kind: String, card_id: String, position: Vector2) -> void:
	var normalized := StateTableCardRegistryData.normalize_kind(kind)
	_set_state_table_card_position(kind, card_id, _snap_drop_to_stack(position, CARD_SIZE, normalized, card_id))

func _place_table_card(store: Dictionary, key, drop_root: Vector2, card_size: Vector2, snap_to_stack: bool = false):
	var workspace := _get_table_workspace_rect(_rect_in_root(map_region))
	var clamped := _clamp_table_position(drop_root - _drag_pickup_offset, card_size, workspace)
	if snap_to_stack:
		clamped = _snap_drop_to_stack(clamped, card_size)
	store[key] = clamped
	if store == _table_cartridge_positions:
		_set_non_state_table_card_position("cartridge", key, clamped)
	elif store == _table_blank_positions:
		_set_non_state_table_card_position("blank", key, clamped)
	elif store == _table_drone_positions:
		_set_non_state_table_card_position("bot", key, clamped)
	elif store == _table_location_positions:
		_set_state_table_card_position("location", str(key), clamped)
	elif store == _table_enemy_positions:
		_set_state_table_card_position("enemy", str(key), clamped)
	elif store == _table_material_positions:
		_set_state_table_card_position("material", str(key), clamped)
	elif store == _table_blueprint_positions:
		_set_state_table_card_position("blueprint", str(key), clamped)
	elif store == _table_mechanism_positions:
		_set_state_table_card_position("mechanism", str(key), clamped)
	elif store == _table_structure_positions:
		_set_state_table_card_position("structure", str(key), clamped)

func _try_autostack_generated_material(_kind: String, material_id: String, generated_rect: Rect2) -> bool:
	var live_material_card := _get_material_card_by_id(material_id)
	var material_type := str(live_material_card.get("type", ""))
	var generated_quantity := maxi(int(live_material_card.get("quantity", 0)), 0)
	var merge_target := _get_material_merge_target(material_id, material_type, generated_rect)
	if not merge_target.is_empty():
		var target_material_id := str(merge_target.get("material_id", ""))
		var merged := GameState.merge_material_cards(material_id, target_material_id)
		if not merged.is_empty():
			_remove_state_table_card_from_table("material", material_id)
			_trigger_merge_feedback("material", target_material_id, generated_quantity)
			return true
	return false

func _place_generated_location_card(location_id: String, route_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"location",
		location_id,
		route_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

## A new creature lands on open table near where it came in, not on top of
## the others: putting the operator on one should not start a fight with a
## pile. From there it wanders like the rest.
func _place_generated_enemy_card(enemy_id: String, route_rect: Rect2):
	var rect := _rect_in_root(map_region)
	var workspace := _get_table_workspace_rect(rect)
	var taken: Array = []
	for card_info in _get_table_visual_cards(rect):
		var kind := str(card_info.get("kind", ""))
		if kind == "enemy" or kind == "operator" or kind == "dog":
			taken.append(Rect2(card_info.get("rect", Rect2())).grow(-6.0))
	var start := Vector2(route_rect.end.x + 12.0, route_rect.end.y - 28.0)
	var step := CARD_SIZE * 0.75
	for ring in range(0, 6):
		for dy in range(-ring, ring + 1):
			for dx in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var candidate := Vector2(_clamp_table_position(start + Vector2(dx * step.x, dy * step.y), CARD_SIZE, workspace))
				var candidate_rect := Rect2(candidate, CARD_SIZE)
				var free := true
				for other in taken:
					if Rect2(other).intersects(candidate_rect):
						free = false
						break
				if free:
					_set_generated_state_card_position("enemy", enemy_id, candidate)
					return
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"enemy",
		enemy_id,
		route_rect,
		workspace,
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_generated_material_card(material_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"material",
		material_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position"),
		Callable(self, "_try_autostack_generated_material")
	)

func _place_generated_blueprint_card(blueprint_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"blueprint",
		blueprint_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_generated_structure_card(crafted_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"structure",
		crafted_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_generated_mechanism_card(mechanism_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"mechanism",
		mechanism_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_generated_equipment_card(equipment_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"equipment",
		equipment_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_generated_dog_card(dog_id: String, source_rect: Rect2):
	WorkshopStateTableRuntimeData.place_generated_state_card(
		"dog",
		dog_id,
		source_rect,
		_get_table_workspace_rect(_rect_in_root(map_region)),
		CARD_SIZE,
		Callable(self, "_clamp_table_position"),
		Callable(self, "_set_generated_state_card_position")
	)

func _place_withdrawn_storage_card(withdrawn: Dictionary, source_rect: Rect2) -> void:
	WorkshopStorageRuntimeData.place_withdrawn_storage_card(
		withdrawn,
		source_rect,
		Callable(self, "_place_generated_location_card"),
		Callable(self, "_place_generated_material_card"),
		Callable(self, "_place_generated_dog_card"),
		Callable(self, "_place_generated_mechanism_card"),
		Callable(self, "_place_generated_structure_card"),
		Callable(self, "_place_generated_blueprint_card"),
		Callable(self, "_place_generated_equipment_card")
	)

func _get_equipment_slot_rects_for_card(card_rect: Rect2) -> Array:
	var face_rect := card_rect.grow(-3.0)
	var art_rect := Rect2(Vector2(face_rect.position.x + 12.0, face_rect.position.y + 18.0), Vector2(face_rect.size.x - 24.0, 86.0))
	var row_rect := Rect2(Vector2(art_rect.position.x + 18.0, art_rect.end.y - 30.0), Vector2(art_rect.size.x - 36.0, 24.0))
	var slot_count: int = 3
	var gap: float = 4.0
	var cell_side: float = floor(minf(row_rect.size.y, (row_rect.size.x - gap * float(slot_count - 1)) / float(slot_count)))
	if cell_side < 8.0:
		return []
	var row_width: float = cell_side * float(slot_count) + gap * float(slot_count - 1)
	var start: Vector2 = Vector2(row_rect.position.x + (row_rect.size.x - row_width) * 0.5, row_rect.position.y + (row_rect.size.y - cell_side) * 0.5)
	var slot_rects: Array = []
	for slot_index in range(slot_count):
		slot_rects.append(Rect2(start + Vector2(float(slot_index) * (cell_side + gap), 0.0), Vector2.ONE * cell_side))
	return slot_rects

func _get_occupied_equipment_slot_hit(root_point: Vector2, slots: Array, slot_rects: Array) -> Dictionary:
	return WorkshopUnitInteractionsRuntimeData.get_occupied_equipment_slot_hit(root_point, slots, slot_rects)

func _get_operator_equipment_slot_hit(root_point: Vector2) -> Dictionary:
	return _get_occupied_equipment_slot_hit(
		root_point,
		Array(GameState.operator_state.get("equipment_slots", [])),
		_get_equipment_slot_rects_for_card(Rect2(_table_operator_position, CARD_SIZE))
	)

func _get_drone_equipment_slot_hit(root_point: Vector2, drone_data: Array) -> Dictionary:
	return WorkshopUnitInteractionsRuntimeData.get_drone_equipment_slot_hit(root_point, drone_data)

func _get_dog_equipment_slot_hit(root_point: Vector2, dog_data: Array) -> Dictionary:
	return WorkshopUnitInteractionsRuntimeData.get_dog_equipment_slot_hit(root_point, dog_data)

func _has_occupied_equipment_slot_at_point(root_point: Vector2, drone_data: Array, dog_data: Array = []) -> bool:
	return WorkshopUnitInteractionsRuntimeData.has_occupied_equipment_slot_at_point(
		root_point,
		Array(GameState.operator_state.get("equipment_slots", [])),
		_get_equipment_slot_rects_for_card(Rect2(_table_operator_position, CARD_SIZE)),
		drone_data,
		dog_data
	)

## Bubbles for equipment, engines and sensors dropped on a unit: a refusal
## always; a fitted engine or sensor as a short note.
func _bubble_equipment_result(drop_result: Dictionary) -> void:
	var ok := bool(drop_result.get("ok", false))
	var message := str(drop_result.get("message", ""))
	var target_kind := str(drop_result.get("target_kind", ""))
	var is_engine_part := message.contains("ENGINE") or message.contains("sensor slot") or message.contains("engine")
	if ok and not is_engine_part:
		return
	var title := ("Fitted" if ok else "Does not fit")
	var kind := "info" if ok else "warn"
	match target_kind:
		"bot":
			_show_drone_bubble(int(drop_result.get("target_id", -1)), title, message, kind)
		"operator":
			_show_bubble("operator", Rect2(_table_operator_position, CARD_SIZE), title, message, kind)
		"dog":
			for dog_variant in _get_table_dog_data(_rect_in_root(map_region)):
				var dog: Dictionary = Dictionary(dog_variant)
				if str(dog.get("dog_id", "")) == str(drop_result.get("target_id", "")):
					_show_bubble("dog_%s" % str(dog.get("dog_id", "")), Rect2(dog.get("rect", Rect2())), title, message, kind)

## The engine plate or a filled sensor chip on a drone card at home.
func _get_drone_engine_hit(root_point: Vector2, drone_data: Array) -> Dictionary:
	for slot_variant in drone_data:
		var slot: Dictionary = Dictionary(slot_variant)
		if not bool(slot.get("available_in_workshop", false)):
			continue
		var card_rect := Rect2(slot.get("rect", Rect2()))
		var engine: Dictionary = Dictionary(slot.get("engine", {}))
		if str(engine.get("type", "")).is_empty():
			continue
		var sensors: Array = Array(engine.get("sensors", []))
		var chips: Array = WorkshopArt.sensor_chip_rects(card_rect, sensors.size())
		for index in range(sensors.size()):
			if Rect2(chips[index]).has_point(root_point) and not str(sensors[index]).is_empty():
				return {"bot_index": int(slot.get("index", -1)), "part": "sensor", "slot": index, "card_rect": card_rect}
		if WorkshopArt.engine_plate_rect(card_rect).has_point(root_point):
			return {"bot_index": int(slot.get("index", -1)), "part": "engine", "card_rect": card_rect}
	return {}

func _extract_engine_part(hit: Dictionary) -> void:
	var bot_index := int(hit.get("bot_index", -1))
	var result: Dictionary
	if str(hit.get("part", "")) == "sensor":
		result = GameState.extract_sensor_from_bot(bot_index, int(hit.get("slot", -1)))
	else:
		result = GameState.extract_engine_from_bot(bot_index)
	if bool(result.get("ok", false)):
		var card: Dictionary = Dictionary(result.get("engine_card", result.get("equipment_card", {})))
		if not str(card.get("id", "")).is_empty():
			_place_generated_equipment_card(str(card.get("id", "")), Rect2(hit.get("card_rect", Rect2())))
	else:
		_show_drone_bubble(bot_index, "Not taken out", str(result.get("message", "")))
	EventBus.log_message.emit(str(result.get("message", "")))

func _try_extract_equipment_at_point(root_point: Vector2, drone_data: Array, dog_data: Array = []) -> bool:
	var extraction_result: Dictionary = WorkshopUnitInteractionsRuntimeData.extract_equipment_at_point(
		root_point,
		Array(GameState.operator_state.get("equipment_slots", [])),
		_get_equipment_slot_rects_for_card(Rect2(_table_operator_position, CARD_SIZE)),
		drone_data,
		dog_data,
		Callable(GameState, "get_operator_equipment_totals"),
		Callable(GameState, "unequip_equipment_on_operator"),
		Callable(GameState, "get_bot_equipment_totals"),
		Callable(GameState, "unequip_equipment_on_bot"),
		Callable(GameState, "get_dog_combat_totals"),
		Callable(GameState, "unequip_equipment_on_dog")
	)
	if not bool(extraction_result.get("handled", false)):
		return false
	var target_kind := str(extraction_result.get("target_kind", ""))
	var target_id = extraction_result.get("target_id", null)
	var before_totals: Dictionary = Dictionary(extraction_result.get("before_totals", {}))
	var action_result: Dictionary = Dictionary(extraction_result.get("result", {}))
	if bool(action_result.get("ok", false)):
		var equipment_card := Dictionary(action_result.get("equipment_card", {}))
		var equipment_id := str(equipment_card.get("id", ""))
		if not equipment_id.is_empty():
			var source_rect := Rect2(_table_operator_position, CARD_SIZE) if target_kind == "operator" else Rect2(extraction_result.get("card_rect", Rect2()))
			_place_generated_equipment_card(equipment_id, source_rect)
		match target_kind:
			"operator":
				_emit_equipment_total_feedback("operator", 0, before_totals, GameState.get_operator_equipment_totals())
			"bot":
				_emit_equipment_total_feedback("bot", int(target_id), before_totals, GameState.get_bot_equipment_totals(int(target_id)))
			"dog":
				_emit_equipment_total_feedback("dog", str(target_id), before_totals, GameState.get_dog_combat_totals(str(target_id)))
	EventBus.log_message.emit(str(action_result.get("message", "Equipment handled")))
	return true

func _complete_machine_card_drag(kind: String, drop_root: Vector2, card_size: Vector2):
	if not _is_point_in_table_workspace(drop_root):
		return
	var workspace := _get_table_workspace_rect(_rect_in_root(map_region))
	var clamped := _snap_drop_to_stack(_clamp_table_position(drop_root - _drag_pickup_offset, card_size, workspace), card_size)
	if kind == "bench":
		_table_machine_position = clamped
		GameState.set_workshop_card_position("machine_bench", clamped)
	elif kind == "route":
		_table_route_position = clamped
		GameState.set_workshop_card_position("machine_route", clamped)
	elif kind == "charge":
		_table_charge_position = clamped
		GameState.set_workshop_card_position("machine_charge", clamped)
	elif kind == "journal":
		_table_journal_position = clamped
		GameState.set_workshop_card_position("machine_journal", clamped)
	elif kind == "trash":
		_table_trash_position = clamped
		GameState.set_workshop_card_position("trash_card", clamped)
	elif kind == "satellite":
		_table_satellite_position = clamped
		GameState.set_workshop_card_position("satellite_card", clamped)

func _draw_table_visual_card(card_info: Dictionary) -> void:
	match str(card_info.get("kind", "")):
		"bench_card":
			WorkshopArtData.draw_machine_card(self, Rect2(card_info["rect"]), "bench")
		"route_card":
			WorkshopArtData.draw_machine_card(self, Rect2(card_info["rect"]), "route", Callable(self, "_draw_route_card_overlay"))
		"charge_card":
			WorkshopArtData.draw_machine_card(self, Rect2(card_info["rect"]), "charge")
		"journal_card":
			WorkshopArtData.draw_machine_card(self, Rect2(card_info["rect"]), "journal")
		"operator":
			var operator_card_state := GameState.get_operator_state()
			operator_card_state["equipment_totals"] = GameState.get_operator_equipment_totals()
			WorkshopArtData.draw_operator_card(self, Rect2(card_info["rect"]), operator_card_state, _get_operator_card_name(), _get_operator_card_focus(), _get_current_operator_photo())
		"cartridge":
			WorkshopArtData.draw_tape_card(self, Rect2(card_info["rect"]), true, str(card_info.get("label", "")), bool(card_info.get("selected", false)))
		"blank":
			WorkshopArtData.draw_tape_card(self, Rect2(card_info["rect"]), false, "", false)
		"location":
			_draw_location_target_card_pulse(Rect2(card_info["rect"]), str(Dictionary(card_info["card_data"]).get("id", "")))
			WorkshopArtData.draw_location_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]), _location_bunker_texture, _location_cache_texture, _location_pond_texture, _location_crater_texture, _location_tower_texture, _location_surveillance_texture, _location_facility_texture, _location_field_texture, _location_dump_texture, _location_nest_texture, _location_ruin_texture)
		"enemy":
			WorkshopArtData.draw_enemy_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]))
		"material":
			WorkshopArtData.draw_material_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]))
		"dog":
			var dog_card_state := Dictionary(card_info["card_data"]).duplicate(true)
			var dog_id := str(dog_card_state.get("id", ""))
			dog_card_state["equipment_totals"] = GameState.get_dog_combat_totals(dog_id)
			WorkshopArtData.draw_dog_card(self, Rect2(card_info["rect"]), dog_card_state)
		"equipment":
			WorkshopArtData.draw_equipment_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]))
		"blueprint":
			WorkshopArtData.draw_blueprint_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]))
		"mechanism":
			var mechanism_card_state := Dictionary(card_info["card_data"]).duplicate(true)
			if str(mechanism_card_state.get("type", "")) == "leak_detector":
				mechanism_card_state["shelter_leaks"] = GameState.get_shelter_leaks()
			if str(mechanism_card_state.get("type", "")) in ["tank", "mushroom_bed", "fermenting_jar"]:
				mechanism_card_state["feed_warning"] = GameState.get_tank_feed_warning(str(mechanism_card_state.get("id", "")))
			WorkshopArtData.draw_mechanism_card(self, Rect2(card_info["rect"]), mechanism_card_state)
		"structure":
			WorkshopArtData.draw_structure_card(self, Rect2(card_info["rect"]), Dictionary(card_info["card_data"]))
		"bot":
			_draw_table_drone_card(Dictionary(card_info["slot"]))
		"trash_card":
			WorkshopArtData.draw_trash_card(self, Rect2(card_info["rect"]), _active_drag.is_empty() == false and _is_point_in_recycle_zone(_drag_mouse_root))
		"satellite_card":
			WorkshopArtData.draw_satellite_card(self, Rect2(card_info["rect"]), _ascent_elapsed > 0.0)

func _draw_map_bay(rect: Rect2):
	var workspace := _get_table_workspace_rect(rect)
	_ensure_table_layout(rect)
	draw_rect(rect, Color(0.10, 0.09, 0.08))
	draw_rect(workspace, Color(0.17, 0.14, 0.11))
	draw_rect(workspace.grow(-4.0), Color(0.20, 0.17, 0.13))
	draw_rect(workspace, PANEL_BORDER, false, 2.0)
	# The day bar sits in the frame under the cards: a card moved to the top
	# edge covers it, not the other way round.
	_draw_day_bar()
	_draw_room_frame(workspace)
	for card_info in _get_table_visual_cards(rect):
		_draw_table_visual_card(card_info)
	_draw_card_overlays(rect, false)

## In a room: the path at the top and the door back out (a fixed card under
## the others: drop the operator or a card on it to go one room up).
func _draw_room_frame(workspace: Rect2) -> void:
	if _in_main_room():
		return
	var font := ThemeDB.fallback_font
	var path := " > ".join(GameState.get_room_path(_current_room()))
	draw_string(font, Vector2(workspace.position.x + 8.0, workspace.position.y - 7.0), path, HORIZONTAL_ALIGNMENT_LEFT, workspace.size.x * 0.32, 12, Color(0.96, 0.91, 0.79))
	var parent := GameState.get_room_parent(_current_room())
	WorkshopArtData.draw_structure_card(self, _room_exit_rect(), {"id": "", "type": "room", "result": "ROOM", "room_name": "BACK: %s" % GameState.get_room_name(parent)})

## Progress bars, the JOURNAL's sign and the study label. A card being
## dragged (and the stack on it) takes its overlays along: those are drawn
## after the dragged cards, moved by the drag (moving = true).
func _draw_card_overlays(rect: Rect2, moving: bool) -> void:
	for process_info in _get_active_process_overlays(rect):
		var shift := _drag_shift_for(Rect2(process_info["rect"]))
		if (shift != Vector2.ZERO) == moving:
			_draw_process_bar(Rect2(Rect2(process_info["rect"]).position + shift, Rect2(process_info["rect"]).size), float(process_info["progress"]))
	if _ascent_elapsed > 0.0 and not moving:
		_draw_process_bar(_fixed_card_rect("satellite"), _ascent_elapsed / ASCENT_SECONDS)
	var journal_shift := _drag_shift_for(Rect2(_table_journal_position, CARD_SIZE))
	if (journal_shift != Vector2.ZERO) != moving:
		return
	var journal_origin := _table_journal_position + journal_shift
	var badge_style := GameState.get_journal_badge_style()
	if not badge_style.is_empty():
		_draw_unread_badge(Rect2(Vector2(journal_origin.x + CARD_SIZE.x - 18.0, journal_origin.y - 6.0), Vector2(18.0, 18.0)), badge_style)
	_draw_study_label(journal_origin)

## While a stack is dragged: how far a card at `rect` has moved (zero for a
## card that is not part of the dragged stack).
func _drag_shift_for(rect: Rect2) -> Vector2:
	if _active_drag.is_empty():
		return Vector2.ZERO
	var lead := Rect2(_active_drag.get("rect", Rect2()))
	if lead == Rect2():
		return Vector2.ZERO
	var delta := (_drag_mouse_root - _drag_pickup_offset) - lead.position
	if rect.position.is_equal_approx(lead.position):
		return delta
	for follower in _drag_followers:
		if Rect2(Dictionary(Dictionary(follower).get("card_info", {})).get("rect", Rect2())).position.is_equal_approx(rect.position):
			return delta
	return Vector2.ZERO

func _draw_drag_overlay():
	if _active_drag.is_empty():
		return
	var drag_kind := str(_active_drag.get("kind", ""))
	var tape_data := _get_tape_hand_data(_rect_in_root(map_region))
	var tape_rect: Rect2 = tape_data["hand_zone"]
	var drone_slots := _get_table_drone_data(_rect_in_root(map_region))
	var dog_slots := _get_table_dog_data(_rect_in_root(map_region))
	if drag_kind == "cartridge":
		var drag_rect := _get_drop_rect(_drag_mouse_root)
		if _is_rect_in_tape_hand(drag_rect) and str(_active_drag.get("source", "")) == "bot":
			draw_rect(tape_rect.grow(4.0), Color(0.80, 0.66, 0.27, 0.10))
		if _is_rect_in_recycle_zone(drag_rect):
			draw_rect(Rect2(tape_data["recycle_hotspot"]).grow(3.0), Color(0.66, 0.28, 0.18, 0.20))
		for slot in drone_slots:
			if Rect2(slot["rect"]).intersects(drag_rect) and bool(slot["available_in_workshop"]):
				draw_rect(Rect2(slot["rect"]).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
	elif drag_kind == "bot":
		var drag_rect := _get_drop_rect(_drag_mouse_root)
		if _is_rect_in_route_machine(drag_rect):
			draw_rect(Rect2(_get_machine_card_data(_rect_in_root(map_region))["route_rect"]).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
		if _is_rect_in_charge_machine(drag_rect):
			draw_rect(Rect2(_get_machine_card_data(_rect_in_root(map_region))["charge_rect"]).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
	elif drag_kind == "equipment":
		var drag_rect := _get_drop_rect(_drag_mouse_root)
		if _has_meaningful_overlap(Rect2(_table_operator_position, CARD_SIZE), drag_rect, 0.18):
			draw_rect(Rect2(_table_operator_position, CARD_SIZE).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
		for slot in drone_slots:
			if not bool(slot.get("available_in_workshop", false)):
				continue
			if Rect2(slot["rect"]).intersects(drag_rect):
				draw_rect(Rect2(slot["rect"]).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
		for dog_slot_variant in dog_slots:
			var dog_slot: Dictionary = dog_slot_variant
			if Rect2(dog_slot.get("rect", Rect2())).intersects(drag_rect):
				draw_rect(Rect2(dog_slot.get("rect", Rect2())).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
	elif drag_kind == "material":
		var material_drag_rect := _get_drop_rect(_drag_mouse_root)
		var drag_material: Dictionary = Dictionary(_active_drag.get("card_data", {}))
		var tank_target := _get_tank_target(material_drag_rect)
		if not tank_target.is_empty():
			draw_rect(Rect2(tank_target.get("rect", Rect2())).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
		if str(drag_material.get("type", "")) == "bone":
			var taming_target := _get_wolf_taming_cage_target(material_drag_rect)
			if not taming_target.is_empty():
				draw_rect(Rect2(taming_target.get("rect", Rect2())).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
		for dog_slot_variant in dog_slots:
			var dog_slot: Dictionary = dog_slot_variant
			if Rect2(dog_slot.get("rect", Rect2())).intersects(material_drag_rect):
				draw_rect(Rect2(dog_slot.get("rect", Rect2())).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))
	elif drag_kind == "blueprint":
		var blueprint_drag_rect := _get_drop_rect(_drag_mouse_root)
		var blueprint_tank_target := _get_tank_target(blueprint_drag_rect)
		if not blueprint_tank_target.is_empty():
			draw_rect(Rect2(blueprint_tank_target.get("rect", Rect2())).grow(6.0), Color(0.80, 0.66, 0.27, 0.12))

	var preview_rect := Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE)
	if drag_kind == "cartridge":
		var preview_label := ""
		var cartridge_id := str(_active_drag.get("cartridge_id", ""))
		if not cartridge_id.is_empty():
			var cartridge := GameState.get_programmed_cartridge_by_id(cartridge_id)
			preview_label = str(cartridge.get("label", ""))
		WorkshopArtData.draw_tape_card(self, preview_rect, true, preview_label, false)
	elif drag_kind == "bot":
		var drag_drone_slots: Array = _get_table_drone_data(_rect_in_root(map_region))
		var slot: Dictionary = drag_drone_slots[int(_active_drag.get("bot_index", 0))]
		var moved_slot: Dictionary = slot.duplicate(true)
		moved_slot["rect"] = Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE)
		moved_slot["body_hotspot"] = moved_slot["rect"]
		moved_slot["tape_badge_rect"] = Rect2(Vector2(moved_slot["rect"].position.x + 14.0, moved_slot["rect"].position.y + 22.0), Vector2(48.0, 16.0))
		_draw_table_drone_card(moved_slot)
	elif drag_kind == "blank":
		WorkshopArtData.draw_tape_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), false, "", false)
	elif drag_kind == "location":
		WorkshopArtData.draw_location_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})), _location_bunker_texture, _location_cache_texture, _location_pond_texture, _location_crater_texture, _location_tower_texture, _location_surveillance_texture, _location_facility_texture, _location_field_texture, _location_dump_texture, _location_nest_texture, _location_ruin_texture)
	elif drag_kind == "enemy":
		WorkshopArtData.draw_enemy_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "material":
		WorkshopArtData.draw_material_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "dog":
		var dog_preview_state := Dictionary(_active_drag.get("card_data", {})).duplicate(true)
		var dog_preview_id := str(dog_preview_state.get("id", ""))
		dog_preview_state["equipment_totals"] = GameState.get_dog_combat_totals(dog_preview_id)
		WorkshopArtData.draw_dog_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), dog_preview_state)
	elif drag_kind == "equipment":
		WorkshopArtData.draw_equipment_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "blueprint":
		WorkshopArtData.draw_blueprint_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "mechanism":
		WorkshopArtData.draw_mechanism_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "structure":
		WorkshopArtData.draw_structure_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), Dictionary(_active_drag.get("card_data", {})))
	elif drag_kind == "operator":
		var operator_drag_state := GameState.get_operator_state()
		operator_drag_state["equipment_totals"] = GameState.get_operator_equipment_totals()
		WorkshopArtData.draw_operator_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), operator_drag_state, _get_operator_card_name(), _get_operator_card_focus(), _get_current_operator_photo())
	elif drag_kind == "trash_card":
		WorkshopArtData.draw_trash_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), false)
	elif drag_kind == "satellite_card":
		WorkshopArtData.draw_satellite_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), false)
	elif drag_kind == "bench_card":
		WorkshopArtData.draw_machine_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), "bench")
	elif drag_kind == "route_card":
		WorkshopArtData.draw_machine_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), "route", Callable(self, "_draw_route_card_overlay"))
	elif drag_kind == "charge_card":
		WorkshopArtData.draw_machine_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), "charge")
	elif drag_kind == "journal_card":
		WorkshopArtData.draw_machine_card(self, Rect2(_drag_mouse_root - _drag_pickup_offset, CARD_SIZE), "journal")
	for follower in _drag_followers:
		var follower_card := Dictionary(follower.get("card_info", {}))
		var follower_target := preview_rect.position + Vector2(follower.get("offset", Vector2.ZERO))
		_draw_table_visual_card(WorkshopStackRuntimeData.shift_visual_card(follower_card, follower_target - Rect2(follower_card.get("rect", Rect2())).position))

func _get_active_process_overlays(rect: Rect2) -> Array:
	var overlays: Array = []
	for process_state in _get_active_process_states(rect):
		overlays.append(WorkshopCardRuntimeData.build_process_overlay(
			Rect2(process_state.get("rect", Rect2())),
			float(process_state.get("cooldown", 0.0)),
			float(process_state.get("duration", 0.001))
		))
	return overlays

func _draw_route_card_overlay(display_rect: Rect2):
	var grid_size: Vector2 = GameState.grid_size
	var cells_x: int = int(grid_size.x)
	var cells_y: int = int(grid_size.y)
	var cell_size := minf((display_rect.size.x - 12.0) / float(cells_x), (display_rect.size.y - 12.0) / float(cells_y))
	var grid_display_size := Vector2(cell_size * cells_x, cell_size * cells_y)
	var origin := display_rect.position + (display_rect.size - grid_display_size) * 0.5
	for y in range(cells_y):
		for x in range(cells_x):
			var center := origin + Vector2((float(x) + 0.5) * cell_size, (float(y) + 0.5) * cell_size)
			draw_circle(center, cell_size * 0.18, Color(0.64, 0.58, 0.40, 0.20))
			draw_circle(center, cell_size * 0.10, TAPE_HOLE)
	_draw_shelter_marker(origin, cell_size)
	_draw_discovery_markers(origin, cell_size)
	_draw_outside_bot_routes(origin, cell_size)

func _draw_process_bar(card_rect: Rect2, progress: float):
	var bar_rect := Rect2(
		Vector2(card_rect.position.x + 10.0, card_rect.position.y - 12.0),
		Vector2(card_rect.size.x - 20.0, 8.0)
	)
	var fill_rect := Rect2(bar_rect.position + Vector2(1.0, 1.0), Vector2((bar_rect.size.x - 2.0) * clampf(progress, 0.0, 1.0), bar_rect.size.y - 2.0))
	draw_rect(bar_rect, Color(0.06, 0.06, 0.07))
	draw_rect(bar_rect.grow(-1.0), Color(0.16, 0.16, 0.17))
	draw_rect(bar_rect, PANEL_BORDER, false, 1.0)
	if fill_rect.size.x > 0.0:
		draw_rect(fill_rect, Color(0.94, 0.94, 0.88))

func _get_active_process_states(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var states: Array = []
	if _is_charge_machine_operating() and _get_charge_machine_target_bot_index(rect) != -1:
		states.append({
			"rect": _fixed_card_rect("charge"),
			"cooldown": _charge_production_cooldown,
			"duration": CHARGE_PRODUCTION_INTERVAL,
		})
	if not _forage_location_id.is_empty():
		var forage_place := _get_operator_forage_place(rect)
		if not forage_place.is_empty():
			states.append({
				"rect": Rect2(forage_place.get("rect", Rect2())),
				"cooldown": _forage_cooldown,
				"duration": FORAGE_SECONDS,
			})
	if _is_route_scan_operating() and GameState.can_operator_scan_route():
		states.append({
			"rect": _fixed_card_rect("route"),
			"cooldown": _route_scan_cooldown,
			"duration": ROUTE_SCAN_INTERVAL,
		})
	if _is_journal_research_operating() and not _study_status.is_empty():
		var steps_needed := maxf(float(_study_status.get("steps_needed", 1)), 1.0)
		var step_part := 0.0 if _study_hold_signature != "" or int(GameState.operator_state.get("energy", 0)) <= 0 else 1.0 - _journal_research_cooldown / STUDY_STEP_SECONDS
		var progress := 1.0 if _study_hold_signature != "" else clampf((float(_study_status.get("steps", 0)) + step_part) / steps_needed, 0.0, 1.0)
		states.append({
			"rect": Rect2(_table_journal_position, CARD_SIZE),
			"cooldown": 1.0 - progress,
			"duration": 1.0,
		})
	if not _bot_recovery_process.is_empty():
		states.append({
			"rect": Rect2(_bot_recovery_process.get("rect", Rect2())),
			"cooldown": float(_bot_recovery_process.get("cooldown", 0.0)),
			"duration": float(_bot_recovery_process.get("duration", BOT_RECOVERY_BASE_INTERVAL)),
		})
	if not _enemy_cage_capture_process.is_empty():
		states.append({
			"rect": Rect2(_enemy_cage_capture_process.get("rect", Rect2())),
			"cooldown": float(_enemy_cage_capture_process.get("cooldown", 0.0)),
			"duration": float(_enemy_cage_capture_process.get("duration", ENEMY_CAGE_CAPTURE_BASE_INTERVAL)),
		})
	if not _dog_taming_process.is_empty():
		states.append({
			"rect": Rect2(_dog_taming_process.get("rect", Rect2())),
			"cooldown": float(_dog_taming_process.get("cooldown", 0.0)),
			"duration": float(_dog_taming_process.get("duration", DOG_TAMING_BASE_INTERVAL)),
		})
	for tank_batch_variant in GameState.get_active_tank_batches():
		if typeof(tank_batch_variant) != TYPE_DICTIONARY:
			continue
		var tank_batch: Dictionary = tank_batch_variant
		var tank_id := str(tank_batch.get("tank_id", ""))
		if tank_id.is_empty():
			continue
		var tank_rect := Rect2(Vector2(_table_mechanism_positions.get(tank_id, rect.position)), CARD_SIZE)
		states.append({
			"rect": tank_rect,
			"cooldown": float(tank_batch.get("remaining", 0.0)),
			"duration": float(tank_batch.get("duration", 0.001)),
		})
	var craft_state := _get_active_blueprint_craft_state(rect)
	if not craft_state.is_empty():
		states.append({
			"rect": Rect2(craft_state.get("machine_rect", Rect2())),
			"cooldown": _blueprint_craft_cooldown,
			"duration": _blueprint_craft_duration,
		})
	for fight_info in _get_enemy_fight_states(rect):
		var enemy_id := str(fight_info.get("enemy_id", ""))
		if enemy_id.is_empty():
			continue
		states.append({
			"rect": Rect2(fight_info.get("rect", Rect2())),
			"cooldown": float(_enemy_fight_cooldowns.get(enemy_id, ENEMY_FIGHT_INTERVAL)),
			"duration": ENEMY_FIGHT_INTERVAL,
		})
	for interaction_info in _get_enemy_card_interaction_states(rect):
		var interaction_enemy_id := str(interaction_info.get("enemy_id", ""))
		if interaction_enemy_id.is_empty():
			continue
		states.append({
			"rect": Rect2(interaction_info.get("rect", Rect2())),
			"cooldown": float(_enemy_card_interaction_cooldowns.get(interaction_enemy_id, ENEMY_CARD_INTERACTION_INTERVAL)),
			"duration": ENEMY_CARD_INTERACTION_INTERVAL,
		})
	for wander_candidate_variant in _get_enemy_wander_candidates(rect):
		if typeof(wander_candidate_variant) != TYPE_DICTIONARY:
			continue
		var wander_candidate: Dictionary = wander_candidate_variant
		var wander_enemy_id := str(wander_candidate.get("enemy_id", ""))
		if wander_enemy_id.is_empty():
			continue
		states.append({
			"rect": Rect2(wander_candidate.get("rect", Rect2())),
			"cooldown": float(_enemy_wander_cooldowns.get(wander_enemy_id, ENEMY_WANDER_INTERVAL)),
			"duration": ENEMY_WANDER_INTERVAL,
		})
	return states

func _draw_floating_numbers():
	for entry in _floating_numbers:
		var timer := float(entry.get("timer", FLOATING_NUMBER_DURATION))
		var duration := maxf(float(entry.get("duration", FLOATING_NUMBER_DURATION)), 0.001)
		var progress := 1.0 - timer / duration
		var position := Vector2(entry.get("position", Vector2.ZERO)) + Vector2(0.0, -20.0 * progress)
		var color := Color(entry.get("color", TEXT))
		color.a = clampf(1.0 - progress * 0.8, 0.0, 1.0)
		var outline := Color(0.08, 0.07, 0.06, color.a)
		var font_size := maxi(int(round(lerpf(FONT_SIZE_FLOATING_BASE + 2.0, float(FONT_SIZE_FLOATING_BASE), progress))), FONT_SIZE_FLOATING_BASE)
		_draw_outlined_text(position + Vector2(0.0, 1.0), str(entry.get("value", "")), HORIZONTAL_ALIGNMENT_CENTER, float(entry.get("width", 32.0)), font_size, color, outline)

## Says why something did not happen (or what did) on the card it is about.
## One bubble at a time: it answers the last action, so a new one replaces it
## (bubbles on neighbouring cards would cover each other).
func _show_bubble(key: String, anchor: Rect2, title: String, text: String, kind: String = "warn") -> void:
	_bubbles.clear()
	_bubbles.append({"key": key, "anchor": anchor, "title": title, "text": text, "kind": kind, "timer": BUBBLE_DURATION, "box": Rect2()})
	queue_redraw()

func _show_drone_bubble(bot_index: int, title: String, text: String, kind: String = "warn") -> void:
	for slot_variant in _get_table_drone_data(_rect_in_root(map_region)):
		var slot: Dictionary = Dictionary(slot_variant)
		if int(slot.get("index", -1)) == bot_index:
			_show_bubble("bot_%d" % bot_index, Rect2(slot.get("rect", Rect2())), title, text, kind)
			return

## A bubble belongs to the card it points at: picking that card (or the stack
## it sits in) up takes the bubble away instead of leaving it in the air.
func _drop_bubbles_on_dragged_cards() -> void:
	if _bubbles.is_empty():
		return
	var lifted: Array = [Rect2(_active_drag.get("rect", Rect2()))]
	for follower in _drag_followers:
		lifted.append(Rect2(Dictionary(follower).get("rect", Rect2(Rect2(_active_drag.get("rect", Rect2())).position + Vector2(Dictionary(follower).get("offset", Vector2.ZERO)), CARD_SIZE))))
	for index in range(_bubbles.size() - 1, -1, -1):
		var anchor := Rect2(Dictionary(_bubbles[index]).get("anchor", Rect2()))
		for lifted_rect in lifted:
			if anchor.size.x > 0.0 and _has_meaningful_overlap(anchor, Rect2(lifted_rect), 0.30):
				_bubbles.remove_at(index)
				break
	queue_redraw()

func _tick_bubbles(delta: float) -> void:
	if _bubbles.is_empty():
		return
	for index in range(_bubbles.size() - 1, -1, -1):
		var bubble: Dictionary = _bubbles[index]
		bubble["timer"] = float(bubble.get("timer", 0.0)) - delta
		if float(bubble["timer"]) <= 0.0:
			_bubbles.remove_at(index)
		else:
			_bubbles[index] = bubble
	queue_redraw()

func _draw_bubbles() -> void:
	var bounds := _rect_in_root(map_region)
	for index in range(_bubbles.size()):
		var bubble: Dictionary = _bubbles[index]
		var alpha := clampf(float(bubble.get("timer", 0.0)) / 0.5, 0.0, 1.0)
		bubble["box"] = WorkshopArtData.draw_feedback_bubble(self, Rect2(bubble.get("anchor", Rect2())), bounds, str(bubble.get("title", "")), str(bubble.get("text", "")), str(bubble.get("kind", "warn")), alpha)
		_bubbles[index] = bubble

## A click on a bubble closes it (and does nothing else).
func _dismiss_bubble_at(root_point: Vector2) -> bool:
	for index in range(_bubbles.size() - 1, -1, -1):
		if Rect2(Dictionary(_bubbles[index]).get("box", Rect2())).has_point(root_point):
			_bubbles.remove_at(index)
			queue_redraw()
			return true
	return false

func _draw_floating_announcements():
	for entry in _floating_announcements:
		var timer := float(entry.get("timer", DISCOVERY_BANNER_DURATION))
		var duration := maxf(float(entry.get("duration", DISCOVERY_BANNER_DURATION)), 0.001)
		var progress := 1.0 - timer / duration
		# position is the centre: the text box is 220 wide.
		var position := Vector2(entry.get("position", Vector2.ZERO)) + Vector2(-110.0, -18.0 * progress)
		var color := Color(0.90, 0.24, 0.20, clampf(1.0 - progress * 0.9, 0.0, 1.0))
		var outline := Color(0.12, 0.05, 0.05, color.a)
		_draw_outlined_text(position, str(entry.get("text", "")), HORIZONTAL_ALIGNMENT_CENTER, 220.0, FONT_SIZE_BANNER + 2, color, outline)
		var subtext := str(entry.get("subtext", ""))
		if not subtext.is_empty():
			_draw_outlined_text(position + Vector2(0.0, 16.0), subtext, HORIZONTAL_ALIGNMENT_CENTER, 220.0, FONT_SIZE_CARD_VALUE + 1, Color(0.95, 0.90, 0.81, color.a), outline)

func _draw_unread_badge(rect: Rect2, style: String = "news") -> void:
	## "news" = a red "!" (new journal notes); "goal_done" = an ochre "!" (a goal
	## was reached); "goal_new" = a steel "?" (a new goal to read).
	var wobble := sin(Time.get_ticks_msec() * 0.012) * 1.5
	var badge_rect := Rect2(rect.position + Vector2(wobble, 0.0), rect.size)
	var fill := Color(0.83, 0.22, 0.18)
	var edge := Color(0.65, 0.14, 0.12)
	var glyph := "!"
	match style:
		"goal_done":
			fill = Color("#D56E0C")
			edge = Color("#02273D")
		"goal_new":
			fill = Color("#678B9F")
			edge = Color("#02273D")
			glyph = "?"
	draw_rect(badge_rect, edge)
	draw_rect(badge_rect.grow(-1.0), fill)
	draw_rect(badge_rect, Color(0.18, 0.08, 0.07), false, 1.0)
	_draw_outlined_text(badge_rect.position + Vector2(0.0, badge_rect.size.y - 4.0), glyph, HORIZONTAL_ALIGNMENT_CENTER, badge_rect.size.x, FONT_SIZE_BANNER + 1, TEXT, Color(0.18, 0.08, 0.07))

func _commit_current_journal_page_read() -> void:
	if _journal_viewed_subject_key.is_empty():
		return
	GameState.mark_journal_entry_read(_journal_viewed_subject_key)
	_journal_viewed_subject_key = ""

func _get_current_journal_subject_key() -> String:
	return str(_journal_nav.current_entry(_get_journal_display_entries()).get("subject_key", ""))

func _get_journal_display_entries() -> Array:
	var front_pages: Array = [_build_journal_goals_entry()]
	front_pages.append_array(JournalPagesData.build_logbook_pages(GameState.get_story_log_view()))
	return JournalPagesData.assemble(front_pages, GameState.get_journal_display_entries())

func _build_journal_goals_entry() -> Dictionary:
	return JournalPagesData.build_goals_page()

func _draw_run_end_overlay():
	var overlay_rect := Rect2(Vector2.ZERO, size)
	draw_rect(overlay_rect, Color(0.0, 0.0, 0.0, 0.28))
	var plaque_rect := Rect2(Vector2(size.x * 0.5 - 120.0, 36.0), Vector2(240.0, 30.0))
	draw_rect(plaque_rect, Color(0.28, 0.10, 0.10))
	draw_rect(plaque_rect.grow(-2.0), Color(0.18, 0.08, 0.08))
	draw_rect(plaque_rect, PANEL_BORDER, false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(plaque_rect.position.x, plaque_rect.position.y + 20.0), "RUN ENDED", HORIZONTAL_ALIGNMENT_CENTER, plaque_rect.size.x, FONT_SIZE_BANNER, TEXT)

func _get_journal_overlay_rect() -> Rect2:
	var overlay_size := Vector2(
		clampf(size.x - 80.0, 680.0, 860.0),
		clampf(size.y - 72.0, 480.0, 620.0)
	)
	return Rect2(size * 0.5 - overlay_size * 0.5, overlay_size)

func _get_bot_log_overlay_rect() -> Rect2:
	return Rect2(Vector2(size.x * 0.5 - 320.0, size.y * 0.5 - 220.0), Vector2(640.0, 440.0))

func _get_storage_overlay_rect() -> Rect2:
	return Rect2(Vector2(size.x * 0.5 - 320.0, size.y * 0.5 - 220.0), Vector2(640.0, 440.0))

func _get_latest_bot_log_page_index(bot_index: int) -> int:
	var entries := GameState.get_bot_activity_log(bot_index)
	if entries.is_empty():
		return 0
	return maxi(int(ceili(float(entries.size()) / float(BOT_LOG_PAGE_SIZE))) - 1, 0)

func _handle_journal_modal_click(root_point: Vector2):
	var entries := _get_journal_display_entries()
	var hit := WorkshopOverlayRuntimeData.journal_hit_at(_journal_hits, root_point)
	if hit.is_empty():
		# A click beside the book (not on a tab) closes it.
		if not _get_journal_overlay_rect().has_point(root_point):
			_close_journal()
		return
	var outcome: Dictionary = WorkshopOverlayRuntimeData.apply_journal_hit(_journal_nav, hit, entries)
	if bool(outcome.get("close", false)):
		_close_journal()
		return
	var recipe: Dictionary = Dictionary(outcome.get("copy", {}))
	if not recipe.is_empty():
		var copy_message := _copy_journal_recipe_blueprint(recipe).strip_edges()
		if not copy_message.is_empty():
			EventBus.log_message.emit(copy_message)
	_journal_after_move()

## After the reader moved: the page they left counts as read.
func _journal_after_move() -> void:
	var now_key := _get_current_journal_subject_key()
	if now_key != _journal_viewed_subject_key:
		_commit_current_journal_page_read()
		_journal_viewed_subject_key = now_key
	queue_redraw()

func _copy_journal_recipe_blueprint(recipe: Dictionary) -> String:
	var blueprint := GameState.create_blueprint_card(recipe)
	var blueprint_id := str(blueprint.get("id", ""))
	if blueprint_id.is_empty():
		return ""
	_place_generated_blueprint_card(blueprint_id, Rect2(_table_journal_position, CARD_SIZE))
	return "%s copied as blueprint" % str(blueprint.get("result", "Blueprint"))

func _handle_bot_log_modal_click(root_point: Vector2):
	var overlay_rect := _get_bot_log_overlay_rect()
	if _bot_log_close_rect.has_point(root_point) or not overlay_rect.has_point(root_point):
		_bot_log_open = false
		return
	if _bot_log_prev_rect.has_point(root_point):
		_bot_log_page_index = maxi(_bot_log_page_index - 1, 0)
		return
	if _bot_log_next_rect.has_point(root_point):
		_bot_log_page_index = mini(_bot_log_page_index + 1, _get_latest_bot_log_page_index(_bot_log_bot_index))
		return

func _handle_storage_modal_click(root_point: Vector2):
	var result: Dictionary = WorkshopStorageRuntimeData.handle_storage_modal_click(
		root_point,
		_get_storage_overlay_rect(),
		_storage_close_rect,
		_storage_prev_rect,
		_storage_next_rect,
		_storage_item_click_rects,
		_storage_page_index,
		_storage_container_id,
		STORAGE_PAGE_SIZE,
		Rect2(Vector2(_table_structure_positions.get(_storage_container_id, Vector2(size.x * 0.5 - CARD_SIZE.x * 0.5, size.y * 0.5 - CARD_SIZE.y * 0.5))), CARD_SIZE),
		Callable(GameState, "get_crafted_storage_contents"),
		Callable(GameState, "withdraw_crafted_storage_item"),
		Callable(self, "_place_withdrawn_storage_card")
	)
	_storage_open = bool(result.get("storage_open", _storage_open))
	_storage_page_index = int(result.get("storage_page_index", _storage_page_index))
	if bool(result.get("clear_click_rects", false)):
		_storage_item_click_rects.clear()
	var log_message := str(result.get("log_message", "")).strip_edges()
	if not log_message.is_empty():
		EventBus.log_message.emit(log_message)

func _draw_journal_overlay():
	_journal_hits = WorkshopOverlayRuntimeData.draw_journal_book(
		self,
		size,
		_get_journal_overlay_rect(),
		_journal_nav,
		_get_journal_display_entries(),
		true,
		TAPE,
		PANEL_BORDER,
		STEEL_DARK,
		TEXT,
		TAPE_SHADE,
		ACCENT_DIM,
		FONT_SIZE_BANNER,
		FONT_SIZE_VALUE,
		FONT_SIZE_CARD_VALUE,
		FONT_SIZE_CARD_META,
		{
			"bunker": _location_bunker_texture,
			"cache": _location_cache_texture,
			"pond": _location_pond_texture,
			"crater": _location_crater_texture,
			"tower": _location_tower_texture,
			"surveillance_zone": _location_surveillance_texture,
			"facility": _location_facility_texture,
			"field": _location_field_texture,
			"garden": WorkshopArtData.get_location_texture("garden"),
			"dump": _location_dump_texture,
			"nest": _location_nest_texture,
			"ruin": _location_ruin_texture,
		},
		Callable(self, "_wrap_journal_text"),
		Callable(self, "_draw_outlined_text"),
		Callable(self, "_draw_unread_badge"),
		Callable(self, "_draw_journal_entry_preview")
	)

## Opens the journal: on a subject's page, or (key "") where the reader left
## it - the GOALS on the first opening.
func _open_journal_on(subject_key: String) -> void:
	_bot_log_open = false
	_storage_open = false
	_journal_open = true
	_journal_nav.clear_history()
	if not subject_key.is_empty():
		_journal_nav.open_subject(_get_journal_display_entries(), subject_key, false)
	_journal_viewed_subject_key = _get_current_journal_subject_key()
	queue_redraw()

func _journal_go_back() -> void:
	if _journal_nav.back():
		_journal_after_move()

func _close_journal() -> void:
	_commit_current_journal_page_read()
	_journal_open = false
	_journal_nav.clear_history()
	_journal_hits.clear()

func _handle_journal_key(key_event: InputEventKey) -> void:
	var entries := _get_journal_display_entries()
	match key_event.keycode:
		KEY_ESCAPE:
			_close_journal()
		KEY_LEFT:
			_journal_nav.step(entries, -1)
			_journal_after_move()
		KEY_RIGHT:
			_journal_nav.step(entries, 1)
			_journal_after_move()
		KEY_BACKSPACE:
			_journal_go_back()

func _draw_bot_log_overlay():
	_bot_log_prev_rect = Rect2()
	_bot_log_next_rect = Rect2()
	_bot_log_close_rect = Rect2()
	var page_rect := _get_bot_log_overlay_rect()
	var draw_result: Dictionary = WorkshopOverlayRuntimeData.draw_bot_log_overlay(
		self,
		size,
		page_rect,
		_bot_display_name(_bot_log_bot_index),
		GameState.get_bot_activity_log(_bot_log_bot_index),
		_bot_log_page_index,
		BOT_LOG_PAGE_SIZE,
		TAPE,
		PANEL_BORDER,
		STEEL_DARK,
		TEXT,
		TAPE_HOLE,
		FONT_SIZE_BANNER,
		FONT_SIZE_VALUE,
		FONT_SIZE_CARD_VALUE,
		FONT_SIZE_CARD_META,
		Callable(self, "_wrap_journal_text"),
		Callable(self, "_draw_outlined_text")
	)
	_bot_log_page_index = int(draw_result.get("page_index", _bot_log_page_index))
	_bot_log_prev_rect = Rect2(draw_result.get("prev_rect", Rect2()))
	_bot_log_next_rect = Rect2(draw_result.get("next_rect", Rect2()))
	_bot_log_close_rect = Rect2(draw_result.get("close_rect", Rect2()))

## A tank works over nights now: it can be moved while it runs.
func _is_card_locked_by_active_process(kind: String, identifier) -> bool:
	if not _enemy_cage_capture_process.is_empty():
		match kind:
			"enemy":
				if str(identifier) == str(_enemy_cage_capture_process.get("enemy_id", "")):
					return true
			"structure":
				if str(identifier) == str(_enemy_cage_capture_process.get("cage_id", "")):
					return true
	if not _dog_taming_process.is_empty():
		match kind:
			"material":
				if str(identifier) == str(_dog_taming_process.get("material_id", "")):
					return true
			"structure":
				if str(identifier) == str(_dog_taming_process.get("cage_id", "")):
					return true
	return false

func _get_enemy_card_by_id(enemy_id: String) -> Dictionary:
	if enemy_id.is_empty():
		return {}
	for enemy_card_variant in GameState.get_state_table_cards("enemy"):
		if typeof(enemy_card_variant) != TYPE_DICTIONARY:
			continue
		var enemy_card: Dictionary = enemy_card_variant
		if str(enemy_card.get("id", "")) == enemy_id:
			return Dictionary(enemy_card).duplicate(true)
	return {}

func _get_material_card_by_id(material_id: String) -> Dictionary:
	if material_id.is_empty():
		return {}
	for material_card_variant in GameState.get_state_table_cards("material"):
		if typeof(material_card_variant) != TYPE_DICTIONARY:
			continue
		var material_card: Dictionary = material_card_variant
		if str(material_card.get("id", "")) == material_id:
			return Dictionary(material_card).duplicate(true)
	return {}

func _get_dog_card_by_id(dog_id: String) -> Dictionary:
	if dog_id.is_empty():
		return {}
	for dog_card_variant in GameState.get_state_table_cards("dog"):
		if typeof(dog_card_variant) != TYPE_DICTIONARY:
			continue
		var dog_card: Dictionary = dog_card_variant
		if str(dog_card.get("id", "")) == dog_id:
			return Dictionary(dog_card).duplicate(true)
	return {}

func _start_enemy_cage_capture_process(cage_id: String, enemy_id: String, process_rect: Rect2, enemy_card: Dictionary) -> void:
	if cage_id.is_empty() or enemy_id.is_empty() or enemy_card.is_empty():
		return
	var enemy_hp := maxi(int(enemy_card.get("hp", 1)), 1)
	var enemy_attack := maxi(int(enemy_card.get("attack", 1)), 1)
	var duration := ENEMY_CAGE_CAPTURE_BASE_INTERVAL + float(enemy_hp) * 0.32 + float(enemy_attack) * 0.45
	_enemy_cage_capture_process = {
		"cage_id": cage_id,
		"enemy_id": enemy_id,
		"enemy_name": str(enemy_card.get("display_name", "Enemy")),
		"rect": process_rect,
		"duration": duration,
		"cooldown": duration,
	}
	EventBus.log_message.emit("Capture started: %s" % str(enemy_card.get("display_name", "Enemy")))
	queue_redraw()

func _start_dog_taming_process(cage_id: String, material_id: String, process_rect: Rect2) -> void:
	if cage_id.is_empty() or material_id.is_empty():
		return
	var captive_enemy := GameState.get_caged_enemy(cage_id)
	var enemy_hp := maxi(int(captive_enemy.get("hp", 1)), 1)
	var enemy_attack := maxi(int(captive_enemy.get("attack", 1)), 1)
	var duration := DOG_TAMING_BASE_INTERVAL + float(enemy_hp) * 0.35 + float(enemy_attack) * 0.40
	_dog_taming_process = {
		"cage_id": cage_id,
		"material_id": material_id,
		"rect": process_rect,
		"duration": duration,
		"cooldown": duration,
	}
	EventBus.log_message.emit("Taming started: captured wolf")
	queue_redraw()

func _draw_storage_overlay():
	_storage_item_click_rects.clear()
	_storage_prev_rect = Rect2()
	_storage_next_rect = Rect2()
	_storage_close_rect = Rect2()
	var page_rect := _get_storage_overlay_rect()
	var container_card := WorkshopStorageRuntimeData.get_structure_card_by_id(GameState.get_crafted_cards(), _storage_container_id)
	var stored_entries := GameState.get_crafted_storage_contents(_storage_container_id)
	var draw_result: Dictionary = WorkshopOverlayRuntimeData.draw_storage_overlay(
		self,
		size,
		page_rect,
		container_card,
		stored_entries,
		_storage_page_index,
		STORAGE_PAGE_SIZE,
		TAPE,
		PANEL_BORDER,
		STEEL_DARK,
		TAPE_SHADE,
		TEXT,
		FONT_SIZE_BANNER,
		FONT_SIZE_VALUE,
		FONT_SIZE_CARD_VALUE,
		FONT_SIZE_CARD_META,
		Callable(WorkshopStorageRuntimeData, "build_storage_overlay_model"),
		Callable(self, "_wrap_journal_text"),
		Callable(self, "_draw_outlined_text"),
		func(preview_rect: Rect2, card: Dictionary) -> void:
			WorkshopArtData.draw_structure_card(self, preview_rect, card)
	)
	_storage_open = bool(draw_result.get("storage_open", _storage_open))
	_storage_page_index = int(draw_result.get("storage_page_index", _storage_page_index))
	_storage_item_click_rects = Array(draw_result.get("item_click_rects", []))
	_storage_prev_rect = Rect2(draw_result.get("prev_rect", Rect2()))
	_storage_next_rect = Rect2(draw_result.get("next_rect", Rect2()))
	_storage_close_rect = Rect2(draw_result.get("close_rect", Rect2()))

func _draw_journal_entry_preview(preview_rect: Rect2, entry: Dictionary):
	var subject_kind := str(entry.get("subject_kind", ""))
	var subject_type := str(entry.get("subject_type", ""))
	match subject_kind:
		"operator":
			var memorial: Dictionary = Dictionary(entry.get("memorial", {}))
			var state := OperatorProfileArtData.build_preview_state({}, GameState.OPERATOR_MAX_ENERGY, GameState.OPERATOR_MAX_HP)
			state["hp"] = 0
			state["energy"] = 0
			state["status"] = "dead"
			WorkshopArtData.draw_operator_card(self, preview_rect, state, str(memorial.get("name", "OPERATOR")), str(memorial.get("focus", "")), OperatorProfileArtData.get_photo(subject_type))
			OperatorProfileArtData.draw_stamp(self, preview_rect, memorial, true)
		"location":
			WorkshopArtData.draw_location_card(self, preview_rect, {"type": subject_type, "position": {"x": 0, "y": 0}}, _location_bunker_texture, _location_cache_texture, _location_pond_texture, _location_crater_texture, _location_tower_texture, _location_surveillance_texture, _location_facility_texture, _location_field_texture, _location_dump_texture, _location_nest_texture, _location_ruin_texture)
		"enemy":
			WorkshopArtData.draw_enemy_card(self, preview_rect, {"type": subject_type, "display_name": str(entry.get("title", subject_type)).capitalize(), "threat_level": 1, "hp": 1})
		"material":
			WorkshopArtData.draw_material_card(self, preview_rect, {"type": subject_type, "quantity": 1})
		"machine":
			WorkshopArtData.draw_machine_card(self, preview_rect, subject_type if subject_type != "route" else "route", Callable(self, "_draw_route_card_overlay"))
		"drone":
			WorkshopArtData.draw_table_drone_card(self, preview_rect, {
				"index": 0,
				"drone_type": subject_type,
				"rect": preview_rect,
				"body_hotspot": preview_rect,
				"loaded_cartridge": {},
				"power_charge": 0,
				"power_card_count": 0,
				"available_in_workshop": true,
				"outside_status": "cabinet",
				"tape_badge_rect": Rect2(Vector2(preview_rect.position.x + 14.0, preview_rect.position.y + 22.0), Vector2(48.0, 16.0)),
			}, false, false)
		"tape":
			WorkshopArtData.draw_tape_card(self, preview_rect, subject_type == "programmed", subject_type.to_upper(), false)
		"resource":
			WorkshopArtData.draw_material_card(self, preview_rect, {"type": "power_unit", "quantity": GameState.CHARGE_MACHINE_TRANSFER_UNITS})
		"equipment":
			WorkshopArtData.draw_equipment_card(self, preview_rect, {"type": subject_type, "display_name": str(entry.get("title", subject_type.to_upper()))})
		"structure":
			WorkshopArtData.draw_structure_card(self, preview_rect, {"type": subject_type, "display_name": str(entry.get("title", subject_type.to_upper()))})
		"mechanism":
			WorkshopArtData.draw_mechanism_card(self, preview_rect, {"type": subject_type, "display_name": str(entry.get("title", subject_type.to_upper()))})
		_:
			draw_rect(preview_rect, TAPE)
			draw_rect(preview_rect, PANEL_BORDER, false, 1.0)
func _wrap_journal_text(text: String, max_width: float, font_size: int, max_lines: int) -> Array:
	var font := ThemeDB.fallback_font
	var words := text.split(" ")
	var lines: Array = []
	var current_line := ""
	for word in words:
		var proposal := word if current_line.is_empty() else "%s %s" % [current_line, word]
		if font.get_string_size(proposal, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			current_line = proposal
			continue
		if not current_line.is_empty():
			lines.append(current_line)
			if lines.size() >= max_lines:
				break
		current_line = word
	if lines.size() < max_lines and not current_line.is_empty():
		lines.append(current_line)
	if lines.size() > max_lines:
		lines = lines.slice(0, max_lines)
	if words.size() > 0 and lines.size() == max_lines:
		var last_index := lines.size() - 1
		if not str(lines[last_index]).ends_with("..."):
			lines[last_index] = str(lines[last_index]) + "..."
	return lines

func _draw_outlined_text(position: Vector2, text: String, alignment: HorizontalAlignment, width: float, font_size: int, fill: Color, outline: Color):
	var font := ThemeDB.fallback_font
	for offset in [
		Vector2(-1.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(0.0, -1.0),
		Vector2(0.0, 1.0),
		Vector2(-1.0, -1.0),
		Vector2(1.0, -1.0),
		Vector2(-1.0, 1.0),
		Vector2(1.0, 1.0),
	]:
		draw_string(font, position + offset, text, alignment, width, font_size, outline)
	draw_string(font, position, text, alignment, width, font_size, fill)

func _get_machine_card_data(rect: Rect2) -> Dictionary:
	_ensure_table_layout(rect)
	return {
		"bench_rect": _fixed_card_rect("bench"),
		"route_rect": _fixed_card_rect("route"),
		"charge_rect": _fixed_card_rect("charge"),
		"journal_rect": Rect2(_table_journal_position, CARD_SIZE),
	}

func _get_table_visual_cards(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var cards: Array = []
	var machine_cards := _get_machine_card_data(rect)
	if _in_main_room() and not _is_dragging_table_card("bench_card", 0):
		var bench_rect := Rect2(machine_cards["bench_rect"])
		bench_rect.position += _get_card_feedback_offset("bench_card", 0)
		cards.append({
			"kind": "bench_card",
			"rect": bench_rect,
			"z": bench_rect.end.y,
		})
	if _in_main_room() and not _is_dragging_table_card("route_card", 0):
		var route_rect := Rect2(machine_cards["route_rect"])
		route_rect.position += _get_card_feedback_offset("route_card", 0)
		cards.append({
			"kind": "route_card",
			"rect": route_rect,
			"z": route_rect.end.y,
		})
	if _in_main_room() and not _is_dragging_table_card("charge_card", 0):
		var charge_rect := Rect2(machine_cards["charge_rect"])
		charge_rect.position += _get_card_feedback_offset("charge_card", 0)
		cards.append({
			"kind": "charge_card",
			"rect": charge_rect,
			"z": charge_rect.end.y,
		})
	if not _is_dragging_table_card("journal_card", 0):
		var journal_rect := Rect2(machine_cards["journal_rect"])
		journal_rect.position += _get_card_feedback_offset("journal_card", 0)
		cards.append({
			"kind": "journal_card",
			"rect": journal_rect,
			"z": journal_rect.end.y,
		})
	if not _is_dragging_table_card("operator", 0):
		var operator_rect := Rect2(_table_operator_position, CARD_SIZE)
		operator_rect.position += _get_card_feedback_offset("operator", 0)
		cards.append({
			"kind": "operator",
			"rect": operator_rect,
			"z": operator_rect.end.y,
		})
	if not _is_dragging_table_card("trash_card", 0):
		var trash_rect := _fixed_card_rect("trash")
		trash_rect.position += _get_card_feedback_offset("trash_card", 0)
		cards.append({
			"kind": "trash_card",
			"rect": trash_rect,
			"z": trash_rect.end.y,
		})
	if _in_main_room() and not _is_dragging_table_card("satellite_card", 0):
		var satellite_rect := _fixed_card_rect("satellite")
		cards.append({
			"kind": "satellite_card",
			"rect": satellite_rect,
			"z": satellite_rect.end.y,
		})
	for kind in WorkshopCardRuntimeData.STATE_TABLE_CARD_KINDS:
		_append_state_table_visual_cards(cards, kind, rect)
	var tape_data := _get_tape_hand_data(rect)
	_append_programmed_cartridge_visual_cards(cards, tape_data)
	_append_blank_visual_cards(cards, tape_data)
	_append_drone_visual_cards(cards, rect)
	cards.sort_custom(func(a: Dictionary, b: Dictionary): return float(a["z"]) < float(b["z"]))
	return cards

func _get_top_tape_badge_at_point(drone_slots: Array, root_point: Vector2) -> Dictionary:
	return WorkshopTableControllerData.get_top_tape_badge_at_point(drone_slots, root_point)

func _get_top_table_card_at_point(rect: Rect2, root_point: Vector2) -> Dictionary:
	return WorkshopTableControllerData.get_top_table_card_at_point(_get_table_visual_cards(rect), root_point)

func _is_dragging_table_card(kind: String, identifier) -> bool:
	if WorkshopTableControllerData.is_dragging_table_card(_active_drag, kind, identifier):
		return true
	if _active_drag.is_empty():
		return false
	return WorkshopStackRuntimeData.is_follower(_drag_followers, kind, identifier)

func _draw_table_drone_card(slot: Dictionary):
	var card_index: int = int(slot["index"])
	var card_rect: Rect2 = slot["rect"]
	var body_hotspot: Rect2 = slot["body_hotspot"]
	var is_selected := card_index == _selected_bot_index
	var drag_ready := not _active_drag.is_empty() and bool(slot["available_in_workshop"]) and Rect2(body_hotspot).has_point(_drag_mouse_root)
	WorkshopArtData.draw_table_drone_card(self, card_rect, slot, is_selected, drag_ready)

func _get_tape_hand_data(rect: Rect2) -> Dictionary:
	_ensure_table_layout(rect)
	var hand_zone: Rect2 = _get_table_workspace_rect(rect)
	var programmed_slots: Array = []
	if not _in_main_room():
		# Tapes stay in the main room.
		return {"hand_zone": hand_zone, "programmed_slots": [], "blank_slots": [], "recycle_hotspot": _fixed_card_rect("trash")}
	var blank_slots: Array = []
	for cartridge_variant in GameState.get_shelf_programmed_cartridges():
		var cartridge: Dictionary = cartridge_variant
		var cartridge_id := str(cartridge.get("id", ""))
		programmed_slots.append({
			"rect": Rect2(Vector2(_table_cartridge_positions.get(cartridge_id, hand_zone.position)), CARD_SIZE),
			"cartridge": cartridge,
			"selected": cartridge_id == GameState.selected_cartridge_id,
		})
	for blank_index in range(GameState.get_blank_cartridge_count()):
		blank_slots.append({
			"index": blank_index,
			"rect": Rect2(Vector2(_table_blank_positions.get(blank_index, hand_zone.position)), CARD_SIZE),
			"filled": true,
		})
	var recycle_rect := _fixed_card_rect("trash")
	return {
		"hand_zone": hand_zone,
		"programmed_slots": programmed_slots,
		"blank_slots": blank_slots,
		"recycle_hotspot": recycle_rect,
	}

func _get_table_drone_data(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	if not _in_main_room():
		return []  # drones stay in the main room
	return WorkshopTableCardDataRuntimeData.build_table_drone_data(
		GameState.bot_loadouts,
		_table_drone_positions,
		_get_table_workspace_rect(rect).position,
		CARD_SIZE,
		GameState.BOT_POWER_CAPACITY,
		Callable(GameState, "get_bot_drone_type"),
		Callable(GameState, "is_bot_available_in_workshop"),
		Callable(self, "_get_equipment_slot_rects_for_card"),
		Callable(GameState, "get_bot_loaded_cartridge"),
		Callable(GameState, "get_bot_equipment_totals")
	)

func _get_table_dog_data(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	return WorkshopTableCardDataRuntimeData.build_table_dog_data(
		GameState.get_dog_cards(),
		_table_dog_positions,
		rect.position,
		CARD_SIZE,
		Callable(self, "_get_equipment_slot_rects_for_card"),
		Callable(GameState, "get_dog_combat_totals")
	)

func _get_enemy_fight_states(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var fight_state_result: Dictionary = WorkshopEnemyProcessesData.get_fight_states(
		GameState.get_enemy_cards(),
		_table_enemy_positions,
		rect.position,
		_table_operator_position,
		CARD_SIZE,
		_get_table_drone_data(rect),
		_get_table_dog_data(rect),
		_enemy_fight_cooldowns,
		ENEMY_FIGHT_INTERVAL,
		Callable(self, "_has_meaningful_overlap")
	)
	_enemy_fight_cooldowns = Dictionary(fight_state_result.get("cooldowns", _enemy_fight_cooldowns)).duplicate(true)
	return Array(fight_state_result.get("states", []))

func _get_enemy_wander_candidates(rect: Rect2) -> Array:
	_ensure_table_layout(rect)
	var result: Dictionary = WorkshopEnemyProcessesData.get_wander_candidates(
		GameState.get_enemy_cards(),
		_table_enemy_positions,
		rect.position,
		CARD_SIZE,
		_get_enemy_fight_states(rect),
		_get_enemy_card_interaction_states(rect),
		_enemy_wander_cooldowns,
		ENEMY_WANDER_INTERVAL,
		Callable(self, "_is_card_locked_by_active_process"),
		Callable(self, "_is_dragging_table_card")
	)
	_enemy_wander_cooldowns = Dictionary(result.get("cooldowns", _enemy_wander_cooldowns)).duplicate(true)
	return Array(result.get("candidates", []))

func _draw_shelter_marker(origin: Vector2, cell_size: float):
	var shelter_center: Vector2 = origin + (GameState.get_shelter_position() + Vector2.ONE * 0.5) * cell_size
	var shelter_rect := Rect2(shelter_center - Vector2(5.0, 4.0), Vector2(10.0, 8.0))
	draw_rect(shelter_rect, STEEL_DARK)
	draw_rect(shelter_rect.grow(-1.0), TAPE)
	draw_line(shelter_center + Vector2(0.0, -7.0), shelter_center + Vector2(0.0, 7.0), PANEL_BORDER, 1.0)

func _is_location_target_active(location_id: String) -> bool:
	if location_id.is_empty():
		return false
	for bot_state in GameState.bot_loadouts:
		if str(bot_state.get("outside_status", "cabinet")) != "active":
			continue
		if str(bot_state.get("mission_location_id", "")) == location_id:
			return true
	return false

func _get_location_mission_progress(location_id: String) -> Dictionary:
	if location_id.is_empty():
		return {}
	var shelter := GameState.get_shelter_position()
	for bot_state in GameState.bot_loadouts:
		if str(bot_state.get("outside_status", "cabinet")) != "active":
			continue
		if str(bot_state.get("mission_location_id", "")) != location_id:
			continue
		var target := Vector2(bot_state.get("mission_location_position", shelter))
		var current := Vector2(bot_state.get("outside_position", shelter))
		var total_leg := maxf(target.distance_to(shelter), 1.0)
		var progress := 0.0
		var pickup_attempts := int(bot_state.get("mission_pickup_attempts", 0))
		if pickup_attempts <= 0:
			progress = 0.08 + 0.42 * clampf(1.0 - current.distance_to(target) / total_leg, 0.0, 1.0)
		else:
			progress = 0.55 + 0.40 * clampf(1.0 - current.distance_to(shelter) / total_leg, 0.0, 1.0)
		return {
			"active": true,
			"progress": clampf(progress, 0.0, 0.98),
			"pickup_attempts": pickup_attempts,
			"bot_id": str(bot_state.get("id", "")),
		}
	return {}

func _draw_location_marker_progress(center: Vector2, cell_size: float, progress: float) -> void:
	var bar_width := maxf(cell_size * 0.84, 10.0)
	var bar_height := 3.0
	var bar_rect := Rect2(
		Vector2(center.x - bar_width * 0.5, center.y + cell_size * 0.42),
		Vector2(bar_width, bar_height)
	)
	draw_rect(bar_rect, Color(0.12, 0.11, 0.09, 0.95))
	draw_rect(bar_rect.grow(-1.0), Color(0.34, 0.30, 0.20, 0.85))
	var fill_width := maxf((bar_rect.size.x - 2.0) * clampf(progress, 0.0, 1.0), 0.0)
	if fill_width > 0.0:
		var fill_rect := Rect2(bar_rect.position + Vector2(1.0, 1.0), Vector2(fill_width, bar_rect.size.y - 2.0))
		draw_rect(fill_rect, Color(0.97, 0.86, 0.42, 0.95))
	draw_rect(bar_rect, Color(0.62, 0.53, 0.28, 1.0), false, 1.0)

func _draw_discovery_markers(origin: Vector2, cell_size: float):
	for object_entry in GameState.get_discovered_outside_objects():
		var position := Vector2(object_entry.get("position", Vector2.ZERO))
		var location_id := str(object_entry.get("id", ""))
		var center := origin + (position + Vector2.ONE * 0.5) * cell_size
		var mission_state := _get_location_mission_progress(location_id)
		var active_target := bool(mission_state.get("active", false))
		var feedback_entry: Dictionary = Dictionary(_location_marker_fx.get(location_id, {}))
		var should_pulse := active_target or not feedback_entry.is_empty()
		if should_pulse:
			var duration := maxf(float(feedback_entry.get("duration", TARGET_MARKER_FEEDBACK_DURATION)), 0.001)
			var timer := float(feedback_entry.get("timer", TARGET_MARKER_FEEDBACK_DURATION))
			var progress := 1.0 - timer / duration
			if active_target and feedback_entry.is_empty():
				progress = fmod(float(Time.get_ticks_msec()) * 0.0022, 1.0)
			var pulse_radius := (cell_size * 0.34) + sin(progress * TAU * 2.0) * (cell_size * 0.12)
			var pulse_fill := Color(0.95, 0.78, 0.23, 0.22 if active_target else 0.16)
			var pulse_stroke := Color(0.98, 0.88, 0.48, 0.95 if active_target else 0.72)
			draw_circle(center, pulse_radius, pulse_fill)
			draw_arc(center, pulse_radius + 1.8, 0.0, TAU, 28, pulse_stroke, 1.8)
		var fill_color := TAPE_SHADE
		var detail_color := TAPE_HOLE
		var accent_color := ACCENT_DIM
		if active_target:
			fill_color = Color(0.95, 0.76, 0.24)
			detail_color = STEEL_DARK
			accent_color = Color(0.99, 0.90, 0.60)
		var object_type := str(object_entry.get("type", ""))
		match object_type:
			"resource", "cache", "field", "garden", "pond", "facility", "dump", "bunker":
				draw_circle(center, 3.8 if active_target else 3.4, fill_color)
				draw_circle(center, 1.7 if active_target else 1.6, detail_color)
				draw_line(center + Vector2(-4.0, 0.0), center + Vector2(4.0, 0.0), accent_color, 1.0)
				draw_line(center + Vector2(0.0, -4.0), center + Vector2(0.0, 4.0), accent_color, 1.0)
			"hazard", "crater", "anomaly_zone":
				draw_circle(center, 3.5 if active_target else 3.2, fill_color)
				draw_line(center + Vector2(-3.6, -3.6), center + Vector2(3.6, 3.6), detail_color, 1.2)
				draw_line(center + Vector2(-3.6, 3.6), center + Vector2(3.6, -3.6), detail_color, 1.2)
			"landmark", "tower", "bridge", "road_node":
				var tower_size := Vector2(6.6, 6.6) if active_target else Vector2(6.0, 6.0)
				draw_rect(Rect2(center - tower_size * 0.5, tower_size), fill_color)
				draw_rect(Rect2(center - Vector2(1.2, 1.2), Vector2(2.4, 2.4)), detail_color)
				draw_rect(Rect2(center - tower_size * 0.5, tower_size), accent_color, false, 1.0)
			"surveillance", "surveillance_zone", "nest":
				var triangle := PackedVector2Array([
					center + Vector2(0.0, -4.5),
					center + Vector2(4.0, 3.5),
					center + Vector2(-4.0, 3.5),
				])
				draw_colored_polygon(triangle, fill_color)
				draw_line(triangle[0], triangle[1], detail_color, 1.0)
				draw_line(triangle[1], triangle[2], detail_color, 1.0)
				draw_line(triangle[2], triangle[0], detail_color, 1.0)
				draw_circle(center + Vector2(0.0, 0.8), 1.1, detail_color)
			_:
				draw_circle(center, 3.1 if active_target else 2.8, fill_color)
				draw_circle(center, 1.2 if active_target else 1.1, detail_color)
		if active_target:
			_draw_location_marker_progress(center, cell_size, float(mission_state.get("progress", 0.0)))

func _draw_outside_bot_routes(origin: Vector2, cell_size: float):
	for bot_index in range(GameState.bot_loadouts.size()):
		var bot_state: Dictionary = GameState.bot_loadouts[bot_index]
		var outside_status := str(bot_state.get("outside_status", "cabinet"))
		var route_color: Color = BOT_ROUTE_COLORS[bot_index % BOT_ROUTE_COLORS.size()]
		var predict_color: Color = BOT_PREDICT_COLORS[bot_index % BOT_PREDICT_COLORS.size()]
		var trail: Array = bot_state.get("outside_trail", [])
		var predicted: Array = bot_state.get("predicted_trail", [])
		if outside_status != "cabinet" and outside_status != "returned":
			_draw_path_segments(origin, cell_size, trail, route_color, 2.2, 3.0)
		if outside_status == "cabinet" and not predicted.is_empty():
			var prelaunch_path: Array = [GameState.get_shelter_position()]
			prelaunch_path.append_array(predicted)
			_draw_path_segments(origin, cell_size, prelaunch_path, predict_color, 1.2, 2.2)
			continue
		if outside_status == "returned":
			continue
		if not trail.is_empty():
			var future_path: Array = [trail[-1]]
			future_path.append_array(predicted)
			_draw_path_segments(origin, cell_size, future_path, predict_color, 1.2, 2.2)
		if outside_status == "cabinet":
			continue
		var bot_position := Vector2(bot_state.get("outside_position", GameState.get_shelter_position()))
		var bot_center := origin + (bot_position + Vector2.ONE * 0.5) * cell_size
		draw_circle(bot_center, cell_size * 0.24, STEEL_DARK)
		draw_circle(bot_center, cell_size * 0.19, route_color if outside_status == "active" else TAPE_SHADE)
		draw_line(bot_center, bot_center + _facing_vector(str(bot_state.get("outside_facing", "north"))) * (cell_size * 0.28), TEXT, 1.6)

func _draw_path_segments(origin: Vector2, cell_size: float, path: Array, color: Color, width: float, disk_radius: float):
	if path.is_empty():
		return
	for point_index in range(path.size()):
		var position := Vector2(path[point_index])
		var center := origin + (position + Vector2.ONE * 0.5) * cell_size
		draw_circle(center, disk_radius, color)
		if point_index == 0:
			continue
		var previous_position := Vector2(path[point_index - 1])
		var previous_center := origin + (previous_position + Vector2.ONE * 0.5) * cell_size
		draw_line(previous_center, center, color, width)

func _bot_display_name(bot_index: int) -> String:
	return GameState.get_bot_display_name(bot_index)

func _facing_vector(facing: String) -> Vector2:
	match facing:
		"north":
			return Vector2(0.0, -1.0)
		"south":
			return Vector2(0.0, 1.0)
		"east":
			return Vector2(1.0, 0.0)
		"west":
			return Vector2(-1.0, 0.0)
		"north_east":
			return Vector2(1.0, -1.0).normalized()
		"south_east":
			return Vector2(1.0, 1.0).normalized()
		"south_west":
			return Vector2(-1.0, 1.0).normalized()
		"north_west":
			return Vector2(-1.0, -1.0).normalized()
		_:
			return Vector2.ZERO

func _rect_in_root(control: Control) -> Rect2:
	return Rect2(control.global_position - global_position, control.size)

## Above the JOURNAL card while studying: what, the risk, and the state.
## The study in progress, as a plaque under the JOURNAL stack (#8): what is
## studied, the steps and the risk (the progress bar is the card's own); the
## card being studied gets an ochre header.
func _draw_study_label(journal_origin: Vector2) -> void:
	if _study_status.is_empty() or _journal_open or not _is_journal_research_operating():
		return
	var card_rect := Rect2(journal_origin, CARD_SIZE)
	var risk := str(_study_status.get("risk", "safe"))
	var label := str(_study_status.get("label", ""))
	var steps := int(_study_status.get("steps", 0))
	var needed := maxi(int(_study_status.get("steps_needed", 1)), 1)
	# Under the JOURNAL stack (it often sits on the top row, under the day bar).
	var stack_bottom := card_rect.end.y
	var studied_rect := _get_studied_card_rect()
	if studied_rect.size.x > 0.0:
		stack_bottom = maxf(stack_bottom, studied_rect.end.y)
	stack_bottom = maxf(stack_bottom, Rect2(_table_operator_position, CARD_SIZE).end.y if _has_meaningful_overlap(card_rect, Rect2(_table_operator_position, CARD_SIZE), 0.30) else stack_bottom)
	var plaque := Rect2(Vector2(card_rect.position.x - 26.0, stack_bottom + 6.0), Vector2(card_rect.size.x + 52.0, 46.0))
	draw_rect(plaque, Color("#02273D"))
	draw_rect(plaque, Color("#D56E0C") if risk != "safe" else Color("#678B9F"), false, 2.0)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(plaque.position.x + 8.0, plaque.position.y + 17.0), label, HORIZONTAL_ALIGNMENT_LEFT, plaque.size.x - 60.0, 12, Color("#F6E8C9"))
	draw_string(font, Vector2(plaque.position.x, plaque.position.y + 17.0), "%d/%d" % [steps, needed], HORIZONTAL_ALIGNMENT_RIGHT, plaque.size.x - 8.0, 12, Color("#F6E8C9"))
	draw_string(font, Vector2(plaque.position.x + 8.0, plaque.position.y + 36.0), risk.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 80.0, 10, Color("#D56E0C") if risk != "safe" else Color("#A9BFCB"))
	# The progress itself is the JOURNAL card's bar, like every other process.
	var studied := _get_studied_card_rect()
	if studied.size.x > 0.0:
		draw_rect(Rect2(studied.position + Vector2(3.0, 3.0), Vector2(studied.size.x - 6.0, 13.0)), Color(0.835, 0.431, 0.047, 0.55))

func _get_studied_card_rect() -> Rect2:
	if not is_instance_valid(map_region):
		return Rect2()
	var rect := _rect_in_root(map_region)
	var journal_rect := Rect2(_table_journal_position, CARD_SIZE)
	var cards := _get_table_visual_cards(rect)
	for card_index in range(cards.size() - 1, -1, -1):
		var card_info: Dictionary = cards[card_index]
		if str(card_info.get("kind", "")) in ["journal_card", "operator", "trash_card", "satellite_card", "blueprint"]:
			continue
		if _has_meaningful_overlap(journal_rect, Rect2(card_info.get("rect", Rect2())), 0.30):
			return Rect2(card_info.get("rect", Rect2()))
	return Rect2()
