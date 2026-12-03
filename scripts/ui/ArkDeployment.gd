extends Control

## ARK DEPLOYMENT: the card table the game starts on.
##
## Cards: the operators the Ark can drop (one per profile, never used up), one
## stamped card per saved deployment (DEPLOYED or R.I.P.), EARTH and TRASH.
## Every card can be moved; positions are kept in the Ark archive.
##
## Stack an operator on EARTH: a DESCENT bar fills, then a fresh operator starts
## a new deployment and a DEPLOYED card continues its own. R.I.P. cards cannot
## go back. Stack a deployment card on TRASH: a SHRED bar fills, then the save
## moves to user://runs/backup. Stack any operator on the EXIT door: a bar
## fills, then the game saves and closes (in a browser, which cannot close its
## own tab, it shows a "saved" screen instead). Pulling the card away cancels
## any of these processes. Click the JOURNAL to read what every deployment
## has recorded; stack it on TRASH to erase the whole archive and start a new
## campaign (everything goes to user://backup, nothing is deleted).

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")
const OperatorProfileArtData := preload("res://scripts/ui/OperatorProfileArt.gd")
const WorkshopStackRuntimeData := preload("res://scripts/ui/WorkshopStackRuntime.gd")
const JournalViewScript := preload("res://scripts/ui/JournalView.gd")
const WORKSHOP_SCENE_PATH := "res://scenes/main/Main.tscn"

const CARD_SIZE := Vector2(128.0, 156.0)
const CARD_GAP := 22.0
const DRAG_THRESHOLD := 4.0
# Share of a card that must cover EARTH or TRASH to count as stacked on it.
const STACK_OVERLAP := 0.30
const DESCENT_SECONDS := 1.6
const SHRED_SECONDS := 1.6
const EXIT_SECONDS := 1.6
const WIPE_SECONDS := 4.0
# Cards that act on an operator card stacked on them.
const TARGET_KINDS := ["earth", "trash", "exit"]

const WALL_DARK := Color(0.08, 0.09, 0.11)
const WALL_MID := Color(0.11, 0.12, 0.15)
const WALL_BAND := Color(0.14, 0.15, 0.18)
const FLOOR := Color(0.20, 0.18, 0.16)
const FLOOR_SEAM := Color(0.28, 0.24, 0.20)
const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const TEXT := Color(0.90, 0.86, 0.76)
const TEXT_MUTED := Color(0.62, 0.57, 0.46)

# Cards in draw order (last = on top). Each: {key, kind, rect, data}.
# kind: profile, run, earth, trash, exit.
var _cards: Array = []
var _drag_key := ""
var _drag_offset := Vector2.ZERO
var _press_point := Vector2.ZERO
var _pressed_key := ""
var _dragging := false
# The running stack process: {key, target ("earth"/"trash"), elapsed, duration}.
var _stack_process: Dictionary = {}
var _message := "Stack an operator on EARTH to deploy, on the EXIT to leave. Drop a deployment on TRASH to shred it. Click the JOURNAL to read."
# Web only: the game is saved and "closed"; a click returns to the Ark.
var _exited := false
var _journal_view: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_on_resized)
	_journal_view = JournalViewScript.new()
	add_child(_journal_view)
	_journal_view.closed.connect(queue_redraw)
	if size.x > CARD_SIZE.x * 4.0:
		_build_cards()

func _get_workspace() -> Rect2:
	return Rect2(Vector2(24.0, 24.0), Vector2(size.x - 48.0, size.y - 48.0)).grow(-12.0)

func _on_resized() -> void:
	if _cards.is_empty():
		_build_cards()
		return
	for card in _cards:
		card["rect"] = Rect2(_clamp_position(Rect2(card["rect"]).position), CARD_SIZE)
	queue_redraw()

# --- cards and layout -------------------------------------------------------

func _build_cards() -> void:
	_cards.clear()
	var workspace := _get_workspace()
	var profiles: Array = GameState.get_start_operator_profiles()
	for index in range(profiles.size()):
		var profile: Dictionary = Dictionary(profiles[index])
		var default_position := workspace.position + Vector2(16.0 + float(index) * (CARD_SIZE.x + CARD_GAP), 20.0)
		_add_card("profile:%s" % str(profile.get("id", "")), "profile", profile, default_position)
	_add_card("earth", "earth", {}, Vector2(workspace.end.x - CARD_SIZE.x - 40.0, workspace.position.y + 20.0))
	_add_card("trash", "trash", {}, Vector2(workspace.end.x - CARD_SIZE.x - 16.0, workspace.end.y - CARD_SIZE.y - 12.0))
	_add_card("journal", "journal", {}, Vector2(workspace.end.x - CARD_SIZE.x * 2.0 - 80.0, workspace.position.y + 20.0))
	_add_card("exit", "exit", {}, Vector2(workspace.end.x - CARD_SIZE.x - 40.0, workspace.position.y + 20.0 + CARD_SIZE.y + 50.0))
	var run_slot := 0
	for run in GameState.get_saved_runs():
		var run_key := "run:%s" % str(run.get("run_id", ""))
		var default_position := Vector2.ZERO
		if GameState.get_ark_card_position(run_key) == null:
			default_position = _next_free_run_position(run_slot)
			run_slot += 1
		_add_card(run_key, "run", Dictionary(run), default_position)
	queue_redraw()

func _add_card(key: String, kind: String, data: Dictionary, default_position: Vector2) -> void:
	var saved: Variant = GameState.get_ark_card_position(key)
	var position: Vector2 = saved if saved != null else default_position
	_cards.append({"key": key, "kind": kind, "rect": Rect2(_clamp_position(position), CARD_SIZE), "data": data})

## Default spot for a deployment card: the bottom row, left to right, skipping
## spots another card already covers.
func _next_free_run_position(start_slot: int) -> Vector2:
	var workspace := _get_workspace()
	var row_y := workspace.end.y - CARD_SIZE.y - 12.0
	var slot := start_slot
	while true:
		var candidate := Vector2(workspace.position.x + 16.0 + float(slot) * (CARD_SIZE.x + CARD_GAP), row_y)
		if candidate.x + CARD_SIZE.x > workspace.end.x - CARD_SIZE.x - 40.0:
			return Vector2(workspace.position.x + 16.0 + float(start_slot % 6) * 30.0, row_y - 40.0)
		var free := true
		for card in _cards:
			if Rect2(card["rect"]).intersects(Rect2(candidate, CARD_SIZE)):
				free = false
				break
		if free:
			return candidate
		slot += 1
	return Vector2.ZERO

func _clamp_position(position: Vector2) -> Vector2:
	var workspace := _get_workspace()
	return Vector2(
		clampf(position.x, workspace.position.x, maxf(workspace.end.x - CARD_SIZE.x, workspace.position.x)),
		clampf(position.y, workspace.position.y, maxf(workspace.end.y - CARD_SIZE.y, workspace.position.y))
	)

func _find_card(key: String) -> Dictionary:
	for card in _cards:
		if str(card["key"]) == key:
			return card
	return {}

func _card_at(point: Vector2) -> Dictionary:
	for index in range(_cards.size() - 1, -1, -1):
		if Rect2(_cards[index]["rect"]).has_point(point):
			return _cards[index]
	return {}

func _raise(card: Dictionary) -> void:
	_cards.erase(card)
	_cards.append(card)

func _move_card(card: Dictionary, position: Vector2) -> void:
	card["rect"] = Rect2(_clamp_position(position), CARD_SIZE)
	GameState.set_ark_card_position(str(card["key"]), Rect2(card["rect"]).position)

func _is_stacked_on(card: Dictionary, target_key: String) -> bool:
	var target := _find_card(target_key)
	if target.is_empty() or card.is_empty():
		return false
	var overlap := Rect2(card["rect"]).intersection(Rect2(target["rect"])).get_area()
	return overlap >= CARD_SIZE.x * CARD_SIZE.y * STACK_OVERLAP

# --- input ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if _exited:
		if event is InputEventMouseButton and event.pressed:
			_exited = false
			_message = "Back on the Ark."
			queue_redraw()
		return
	if event is InputEventMouseMotion:
		if not _pressed_key.is_empty() and not _dragging and event.position.distance_to(_press_point) > DRAG_THRESHOLD:
			_dragging = true
			_drag_key = _pressed_key
			_raise(_find_card(_drag_key))
			if str(_stack_process.get("key", "")) == _drag_key:
				_cancel_stack_process()
		if _dragging:
			var card := _find_card(_drag_key)
			if not card.is_empty():
				card["rect"] = Rect2(_clamp_position(event.position - _drag_offset), CARD_SIZE)
			queue_redraw()
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		var card := _card_at(event.position)
		if card.is_empty():
			return
		_pressed_key = str(card["key"])
		_press_point = event.position
		_drag_offset = event.position - Rect2(card["rect"]).position
		return
	var was_dragging := _dragging
	var key := _drag_key
	var clicked_key := _pressed_key
	_pressed_key = ""
	_drag_key = ""
	_dragging = false
	if was_dragging:
		_on_card_dropped(_find_card(key))
	elif clicked_key == "journal":
		_journal_view.open()
	queue_redraw()

func _on_card_dropped(card: Dictionary) -> void:
	if card.is_empty():
		return
	var kind := str(card["kind"])
	var key := str(card["key"])
	if kind == "journal":
		if _is_stacked_on(card, "trash"):
			_on_stacked(card, "trash")
			return
		_move_card(card, Rect2(card["rect"]).position)
		return
	if not (kind in TARGET_KINDS):
		for target_key in TARGET_KINDS:
			if _is_stacked_on(card, target_key):
				_on_stacked(card, target_key)
				return
	_move_card(card, Rect2(card["rect"]).position)
	if kind in TARGET_KINDS:
		# EARTH, TRASH or the EXIT dropped onto a card counts as that card stacked on it.
		for other in _cards.duplicate():
			if other != card and str(other["kind"]) in ["profile", "run"] and _is_stacked_on(other, key):
				_on_stacked(other, key)
				return

func _on_stacked(card: Dictionary, target_key: String) -> void:
	var target := _find_card(target_key)
	var kind := str(card["kind"])
	var data: Dictionary = card["data"]
	if target_key == "earth" and kind == "run" and str(data.get("status", "")) == "rip":
		_message = "%s rests in the Ark. Their page is kept in the Journal." % str(data.get("name", "This operator"))
		_bounce_off(card, target)
		return
	if target_key == "trash" and kind == "profile":
		_message = "The Ark keeps its operators. Only deployments can be shredded."
		_bounce_off(card, target)
		return
	# Tidy stack: the card sits one stack offset below the target. A target at
	# the table's bottom edge moves up so the stack fits.
	var stacked_end := Rect2(target["rect"]).end.y + WorkshopStackRuntimeData.STACK_OFFSET.y
	var overflow := stacked_end - _get_workspace().end.y
	if overflow > 0.0:
		_move_card(target, Rect2(target["rect"]).position - Vector2(0.0, overflow))
	_raise(card)
	_move_card(card, Rect2(target["rect"]).position + WorkshopStackRuntimeData.STACK_OFFSET)
	_stack_process = {
		"key": str(card["key"]),
		"target": target_key,
		"elapsed": 0.0,
		"duration": {"earth": DESCENT_SECONDS, "trash": SHRED_SECONDS, "exit": EXIT_SECONDS}[target_key],
	}
	if kind == "journal":
		_stack_process["duration"] = WIPE_SECONDS
		_message = "Erasing the whole archive: journal, logbook, every deployment. Pull the JOURNAL away to stop."
		return
	match target_key:
		"earth":
			_message = "Descent: %s." % _card_name(card)
		"trash":
			_message = "Shredding %s's deployment. Pull the card away to stop." % _card_name(card)
		"exit":
			_message = "Saving and leaving. Pull the card away to stop."

func _bounce_off(card: Dictionary, target: Dictionary) -> void:
	var target_rect := Rect2(target["rect"])
	var aside := target_rect.position + Vector2(-CARD_SIZE.x - CARD_GAP, 0.0)
	if aside.x < _get_workspace().position.x:
		aside = target_rect.position + Vector2(CARD_SIZE.x + CARD_GAP, 0.0)
	_move_card(card, aside)

func _cancel_stack_process() -> void:
	_stack_process = {}
	_message = "Stopped."

func _card_name(card: Dictionary) -> String:
	return str(Dictionary(card["data"]).get("name", "the operator"))

# --- processes --------------------------------------------------------------

func _process(delta: float) -> void:
	if _stack_process.is_empty():
		return
	var card := _find_card(str(_stack_process["key"]))
	if card.is_empty() or not _is_stacked_on(card, str(_stack_process["target"])):
		_cancel_stack_process()
		queue_redraw()
		return
	_stack_process["elapsed"] = float(_stack_process["elapsed"]) + delta
	queue_redraw()
	if float(_stack_process["elapsed"]) < float(_stack_process["duration"]):
		return
	var target := str(_stack_process["target"])
	_stack_process = {}
	match target:
		"earth":
			_deploy(card)
		"trash":
			if str(card["kind"]) == "journal":
				_wipe_archive(card)
			else:
				_shred(card)
		"exit":
			_exit_game(card)

func _deploy(card: Dictionary) -> void:
	var data: Dictionary = card["data"]
	var ok := false
	if str(card["kind"]) == "profile":
		# The operator card stays in the Ark, back beside EARTH.
		_bounce_off(card, _find_card("earth"))
		ok = not GameState.deploy_new_run(str(data.get("id", ""))).is_empty()
	else:
		ok = GameState.continue_run(str(data.get("run_id", "")))
	if not ok:
		_message = "Deployment failed."
		return
	get_tree().change_scene_to_file(WORKSHOP_SCENE_PATH)

## Saves and closes the game. A browser cannot close its own tab, so the web
## build shows the "saved" screen instead.
func _exit_game(card: Dictionary) -> void:
	# The operator card steps back from the door, so it is not on it next launch.
	_bounce_off(card, _find_card("exit"))
	GameState.save_ark_archive()
	if OS.has_feature("web"):
		_exited = true
		_message = ""
		queue_redraw()
		return
	get_tree().quit()

func _shred(card: Dictionary) -> void:
	var data: Dictionary = card["data"]
	if GameState.shred_run(str(data.get("run_id", ""))):
		_cards.erase(card)
		_message = "%s's deployment shredded." % str(data.get("name", "The"))
	else:
		_message = "Could not shred that deployment."

## A new campaign: everything the Ark kept goes to a backup folder.
func _wipe_archive(_card: Dictionary) -> void:
	if not GameState.wipe_ark_archive():
		_message = "Could not erase the archive."
		return
	_build_cards()
	var journal := _find_card("journal")
	if not journal.is_empty():
		_move_card(journal, Rect2(journal["rect"]).position)
	_message = "Archive erased. A new campaign begins: nothing is known yet."

# --- drawing ----------------------------------------------------------------

func _draw() -> void:
	WorkshopArtData.draw_room_shell(self, size, WALL_DARK, WALL_MID, WALL_BAND, FLOOR, FLOOR_SEAM)
	var bay := Rect2(Vector2(24.0, 24.0), Vector2(size.x - 48.0, size.y - 48.0))
	var workspace := _get_workspace()
	draw_rect(bay, Color(0.10, 0.09, 0.08))
	draw_rect(workspace, Color(0.17, 0.14, 0.11))
	draw_rect(workspace.grow(-4.0), Color(0.20, 0.17, 0.13))
	draw_rect(workspace, PANEL_BORDER, false, 2.0)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(bay.position.x, 17.0), "ARK", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, TEXT)
	draw_string(font, Vector2(bay.position.x + 40.0, 17.0), _message, HORIZONTAL_ALIGNMENT_LEFT, bay.size.x - 40.0, 11, TEXT_MUTED)
	for card in _cards:
		_draw_card(card)
	if not _stack_process.is_empty():
		var target := _find_card(str(_stack_process["target"]))
		if not target.is_empty():
			_draw_process_bar(Rect2(target["rect"]), float(_stack_process["elapsed"]) / float(_stack_process["duration"]))
	if _exited:
		_draw_exited_screen()

func _draw_exited_screen() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.94))
	var font := ThemeDB.fallback_font
	var center_y := size.y * 0.5
	draw_string(font, Vector2(0.0, center_y - 10.0), "GAME SAVED", HORIZONTAL_ALIGNMENT_CENTER, size.x, 26, Color(0.62, 0.82, 0.90))
	draw_string(font, Vector2(0.0, center_y + 20.0), "You can close this tab, or click to return to the Ark.", HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, TEXT_MUTED)

func _draw_card(card: Dictionary) -> void:
	var rect := Rect2(card["rect"])
	var data: Dictionary = card["data"]
	match str(card["kind"]):
		"profile":
			var preview := OperatorProfileArtData.build_preview_state(data, GameState.OPERATOR_MAX_ENERGY, GameState.OPERATOR_MAX_HP)
			WorkshopArtData.draw_operator_card(self, rect, preview, str(data.get("name", "OPERATOR")), str(data.get("focus", "")), OperatorProfileArtData.get_photo(str(data.get("id", ""))))
		"run":
			var state: Dictionary = Dictionary(data.get("operator_state", {})).duplicate(true)
			state["equipment_totals"] = state.get("equipment_totals", {"attack": 0, "armor": 0, "stealth": 0, "utility": 0})
			WorkshopArtData.draw_operator_card(self, rect, state, str(data.get("name", "OPERATOR")), str(data.get("focus", "")), OperatorProfileArtData.get_photo(str(data.get("profile_id", ""))))
			OperatorProfileArtData.draw_stamp(self, rect, data, str(data.get("status", "")) == "rip")
		"earth":
			WorkshopArtData.draw_earth_card(self, rect, str(_stack_process.get("target", "")) == "earth")
		"trash":
			WorkshopArtData.draw_trash_card(self, rect, false)
		"exit":
			WorkshopArtData.draw_exit_card(self, rect, str(_stack_process.get("target", "")) == "exit")
		"journal":
			WorkshopArtData.draw_machine_card(self, rect, "journal")
			if GameState.story_unread:
				_draw_unread_mark(Rect2(Vector2(rect.end.x - 22.0, rect.position.y + 4.0), Vector2(16.0, 16.0)))

func _draw_process_bar(card_rect: Rect2, progress: float) -> void:
	var bar_rect := Rect2(Vector2(card_rect.position.x + 10.0, card_rect.position.y - 12.0), Vector2(card_rect.size.x - 20.0, 8.0))
	var fill_rect := Rect2(bar_rect.position + Vector2(1.0, 1.0), Vector2((bar_rect.size.x - 2.0) * clampf(progress, 0.0, 1.0), bar_rect.size.y - 2.0))
	draw_rect(bar_rect, Color(0.06, 0.06, 0.07))
	draw_rect(bar_rect.grow(-1.0), Color(0.16, 0.16, 0.17))
	draw_rect(bar_rect, PANEL_BORDER, false, 1.0)
	if fill_rect.size.x > 0.0:
		draw_rect(fill_rect, Color(0.94, 0.94, 0.88))

func _draw_unread_mark(rect: Rect2) -> void:
	draw_rect(rect, Color(0.83, 0.22, 0.18))
	draw_rect(rect, Color(0.18, 0.08, 0.07), false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, rect.end.y - 3.0), "!", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13, Color(0.92, 0.89, 0.82))
