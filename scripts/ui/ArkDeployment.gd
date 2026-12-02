extends Control

## ARK DEPLOYMENT: the scene the game starts in.
##
## Top row: the operators the Ark can drop. Clicking one starts a new
## deployment (a new save) and goes to the workshop table.
## Bottom row: every saved deployment as a stamped operator card.
## DEPLOYED cards continue on click; R.I.P. cards are memorials (their story is
## also kept as a page in the Journal). Drop a deployment card on the TRASH and
## click the TRASH to shred it (the file is moved to user://runs/backup).

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")
const OperatorProfileArtData := preload("res://scripts/ui/OperatorProfileArt.gd")
const WORKSHOP_SCENE_PATH := "res://scenes/main/Main.tscn"

const CARD_SIZE := Vector2(128.0, 156.0)
const CARD_GAP := 22.0
const RUNS_PER_PAGE := 6
const SHRED_CONFIRM_MS := 3000
const DRAG_THRESHOLD := 6.0

const WALL_DARK := Color(0.08, 0.09, 0.11)
const WALL_MID := Color(0.11, 0.12, 0.15)
const WALL_BAND := Color(0.14, 0.15, 0.18)
const FLOOR := Color(0.20, 0.18, 0.16)
const FLOOR_SEAM := Color(0.28, 0.24, 0.20)
const PANEL_PAPER := Color(0.95, 0.91, 0.82)
const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const INK_DARK := Color(0.10, 0.10, 0.11)
const INK_MUTED := Color(0.45, 0.40, 0.30)
const STAMP_RIP := OperatorProfileArtData.STAMP_RIP

var _runs: Array = []
var _page := 0
var _profile_rects: Array = []   # {rect, profile_id}
var _run_rects: Array = []       # {rect, run}
var _trash_rect := Rect2()
var _prev_rect := Rect2()
var _next_rect := Rect2()
var _press_run: Dictionary = {}
var _press_point := Vector2.ZERO
var _press_offset := Vector2.ZERO
var _dragging := false
var _mouse := Vector2.ZERO
var _shred_run_id := ""
var _shred_until_ms := 0
var _message := ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_reload_runs()

func _reload_runs() -> void:
	_runs = GameState.get_saved_runs()
	_page = clampi(_page, 0, maxi(_page_count() - 1, 0))
	queue_redraw()

func _page_count() -> int:
	return int(ceili(float(_runs.size()) / float(RUNS_PER_PAGE)))

func _process(_delta: float) -> void:
	if _shred_until_ms > 0 and Time.get_ticks_msec() > _shred_until_ms:
		_shred_until_ms = 0
		_shred_run_id = ""
		queue_redraw()

# --- input ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		if not _press_run.is_empty() and not _dragging and _mouse.distance_to(_press_point) > DRAG_THRESHOLD:
			_dragging = true
		if _dragging:
			queue_redraw()
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	_mouse = event.position
	if event.pressed:
		_on_press(_mouse)
	else:
		_on_release(_mouse)

func _on_press(point: Vector2) -> void:
	if _trash_rect.has_point(point) and _is_shred_armed():
		_confirm_shred()
		return
	if _prev_rect.has_point(point) and _page > 0:
		_page -= 1
		queue_redraw()
		return
	if _next_rect.has_point(point) and _page < _page_count() - 1:
		_page += 1
		queue_redraw()
		return
	for info in _run_rects:
		if Rect2(info["rect"]).has_point(point):
			_press_run = Dictionary(info["run"])
			_press_point = point
			_press_offset = point - Rect2(info["rect"]).position
			_dragging = false
			return
	for info in _profile_rects:
		if Rect2(info["rect"]).has_point(point):
			_deploy(str(info["profile_id"]))
			return

func _on_release(point: Vector2) -> void:
	if _press_run.is_empty():
		return
	var run := _press_run
	var was_dragging := _dragging
	_press_run = {}
	_dragging = false
	if was_dragging:
		if _trash_rect.intersects(Rect2(point - _press_offset, CARD_SIZE)):
			_shred_run_id = str(run.get("run_id", ""))
			_shred_until_ms = Time.get_ticks_msec() + SHRED_CONFIRM_MS
			_message = "Click the TRASH to shred %s's deployment." % str(run.get("name", "this"))
		queue_redraw()
		return
	if str(run.get("status", "")) == "deployed":
		if GameState.continue_run(str(run.get("run_id", ""))):
			get_tree().change_scene_to_file(WORKSHOP_SCENE_PATH)
		return
	_message = "%s rests here. Their page is kept in the Journal." % str(run.get("name", "This operator"))
	queue_redraw()

func _deploy(profile_id: String) -> void:
	if GameState.deploy_new_run(profile_id).is_empty():
		_message = "Deployment failed."
		queue_redraw()
		return
	get_tree().change_scene_to_file(WORKSHOP_SCENE_PATH)

func _is_shred_armed() -> bool:
	return not _shred_run_id.is_empty() and Time.get_ticks_msec() <= _shred_until_ms

func _confirm_shred() -> void:
	var run_id := _shred_run_id
	_shred_run_id = ""
	_shred_until_ms = 0
	_message = "Deployment shredded." if GameState.shred_run(run_id) else "Could not shred that deployment."
	_reload_runs()

# --- drawing ----------------------------------------------------------------

func _draw() -> void:
	WorkshopArtData.draw_room_shell(self, size, WALL_DARK, WALL_MID, WALL_BAND, FLOOR, FLOOR_SEAM)
	var panel := Rect2(Vector2(40.0, 30.0), Vector2(size.x - 80.0, size.y - 60.0))
	draw_rect(panel, PANEL_BORDER)
	draw_rect(panel.grow(-4.0), PANEL_PAPER)
	draw_rect(panel, PANEL_BORDER, false, 3.0)
	var left := panel.position.x + 24.0
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(left, panel.position.y + 34.0), "ARK DEPLOYMENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK_DARK)
	draw_string(font, Vector2(left, panel.position.y + 56.0), "Choose an operator to drop to the surface, or continue a deployment below.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK_DARK)
	_draw_profiles(Vector2(left, panel.position.y + 76.0))
	_draw_runs(Vector2(left, panel.position.y + 352.0), panel)
	if not _message.is_empty():
		draw_string(font, Vector2(left, panel.end.y - 14.0), _message, HORIZONTAL_ALIGNMENT_LEFT, panel.size.x - 220.0, 11, INK_MUTED)
	if _dragging and not _press_run.is_empty():
		_draw_run_card(Rect2(_mouse - _press_offset, CARD_SIZE), _press_run)

func _draw_profiles(origin: Vector2) -> void:
	_profile_rects.clear()
	var font := ThemeDB.fallback_font
	draw_string(font, origin + Vector2(0.0, 12.0), "DEPLOY", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK_MUTED)
	var profiles: Array = GameState.get_start_operator_profiles()
	for index in range(profiles.size()):
		var profile: Dictionary = Dictionary(profiles[index])
		var card_rect := Rect2(origin + Vector2(float(index) * (CARD_SIZE.x + CARD_GAP + 40.0), 22.0), CARD_SIZE)
		var preview := OperatorProfileArtData.build_preview_state(profile, GameState.OPERATOR_MAX_ENERGY, GameState.OPERATOR_MAX_HP)
		WorkshopArtData.draw_operator_card(self, card_rect, preview, str(profile.get("name", "OPERATOR")), str(profile.get("focus", "")), OperatorProfileArtData.get_photo(str(profile.get("id", ""))))
		var text_width := CARD_SIZE.x + 36.0
		var text_x := card_rect.position.x - 18.0
		var lines := _wrap(str(profile.get("focus", "")), text_width, 10, 1) + _wrap(OperatorProfileArtData.build_starter_text(profile), text_width, 9, 3)
		for line_index in range(lines.size()):
			var size_px := 10 if line_index == 0 else 9
			var color := INK_DARK if line_index == 0 else INK_MUTED
			draw_string(font, Vector2(text_x, card_rect.end.y + 16.0 + float(line_index) * 13.0), lines[line_index], HORIZONTAL_ALIGNMENT_CENTER, text_width, size_px, color)
		_profile_rects.append({"rect": card_rect, "profile_id": str(profile.get("id", ""))})

func _draw_runs(origin: Vector2, panel: Rect2) -> void:
	_run_rects.clear()
	var font := ThemeDB.fallback_font
	var heading := "DEPLOYMENTS" if not _runs.is_empty() else "DEPLOYMENTS  ·  none yet"
	draw_string(font, origin + Vector2(0.0, 12.0), heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK_MUTED)
	var start := _page * RUNS_PER_PAGE
	for slot in range(RUNS_PER_PAGE):
		var run_index := start + slot
		if run_index >= _runs.size():
			break
		var run: Dictionary = Dictionary(_runs[run_index])
		var card_rect := Rect2(origin + Vector2(float(slot) * (CARD_SIZE.x + CARD_GAP), 22.0), CARD_SIZE)
		if _dragging and str(_press_run.get("run_id", "")) == str(run.get("run_id", "")):
			draw_rect(card_rect, Color(0.0, 0.0, 0.0, 0.08))
			draw_rect(card_rect, INK_MUTED, false, 1.0)
		else:
			_draw_run_card(card_rect, run)
		var played := "last %s" % _short_date(str(run.get("last_played", "")))
		draw_string(font, Vector2(card_rect.position.x, card_rect.end.y + 14.0), played, HORIZONTAL_ALIGNMENT_CENTER, CARD_SIZE.x, 9, INK_MUTED)
		_run_rects.append({"rect": card_rect, "run": run})
	if _page_count() > 1:
		var pager_y := origin.y + 22.0 + CARD_SIZE.y + 30.0
		_prev_rect = Rect2(Vector2(origin.x, pager_y), Vector2(28.0, 18.0))
		_next_rect = Rect2(Vector2(origin.x + 120.0, pager_y), Vector2(28.0, 18.0))
		draw_string(font, _prev_rect.position + Vector2(4.0, 13.0), "<", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK_DARK if _page > 0 else INK_MUTED)
		draw_string(font, Vector2(origin.x + 30.0, pager_y + 13.0), "%d / %d" % [_page + 1, _page_count()], HORIZONTAL_ALIGNMENT_CENTER, 88.0, 11, INK_MUTED)
		draw_string(font, _next_rect.position + Vector2(8.0, 13.0), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK_DARK if _page < _page_count() - 1 else INK_MUTED)
	else:
		_prev_rect = Rect2()
		_next_rect = Rect2()
	_trash_rect = Rect2(Vector2(panel.end.x - CARD_SIZE.x - 24.0, origin.y + 22.0), CARD_SIZE)
	var trash_hot := _is_shred_armed() or (_dragging and _trash_rect.intersects(Rect2(_mouse - _press_offset, CARD_SIZE)))
	WorkshopArtData.draw_trash_card(self, _trash_rect, false)
	if trash_hot:
		draw_rect(_trash_rect.grow(4.0), STAMP_RIP, false, 3.0)
	var trash_hint := "CLICK TO SHRED" if _is_shred_armed() else "drop a card to shred"
	draw_string(font, Vector2(_trash_rect.position.x, _trash_rect.end.y + 14.0), trash_hint, HORIZONTAL_ALIGNMENT_CENTER, CARD_SIZE.x, 9, STAMP_RIP if _is_shred_armed() else INK_MUTED)

func _draw_run_card(card_rect: Rect2, run: Dictionary) -> void:
	var state: Dictionary = Dictionary(run.get("operator_state", {})).duplicate(true)
	state["equipment_totals"] = state.get("equipment_totals", {"attack": 0, "armor": 0, "stealth": 0, "utility": 0})
	WorkshopArtData.draw_operator_card(self, card_rect, state, str(run.get("name", "OPERATOR")), str(run.get("focus", "")), OperatorProfileArtData.get_photo(str(run.get("profile_id", ""))))
	OperatorProfileArtData.draw_stamp(self, card_rect, run, str(run.get("status", "")) == "rip")

# --- text helpers -----------------------------------------------------------

static func _short_date(iso: String) -> String:
	return OperatorProfileArtData.short_date(iso)

func _wrap(text: String, width: float, font_size: int, max_lines: int) -> Array:
	var font := ThemeDB.fallback_font
	var lines: Array = []
	var current := ""
	for word in text.split(" ", false):
		var candidate := word if current.is_empty() else current + " " + word
		if font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width:
			current = candidate
			continue
		if not current.is_empty():
			lines.append(current)
		current = word
		if lines.size() >= max_lines:
			break
	if not current.is_empty() and lines.size() < max_lines:
		lines.append(current)
	return lines
