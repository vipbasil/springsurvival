extends Control

## The journal as read on the Ark and at the programming bench: the same pages as on the shelter table
## (INDEX, LOGBOOK, everything known, the FALLEN), for reading only. Recipes
## are turned into blueprints in a shelter, not here.

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")
const WorkshopOverlayRuntimeData := preload("res://scripts/ui/WorkshopOverlayRuntime.gd")
const OperatorProfileArtData := preload("res://scripts/ui/OperatorProfileArt.gd")
const JournalPagesData := preload("res://scripts/ui/JournalPages.gd")

signal closed

const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const STEEL_DARK := Color(0.10, 0.10, 0.11)
const ACCENT_DIM := Color(0.53, 0.43, 0.18)
const TAPE := Color(0.84, 0.78, 0.60)
const TAPE_SHADE := Color(0.68, 0.61, 0.42)
const TEXT := Color(0.92, 0.89, 0.82)
const FONT_SIZE_BANNER := 14
const FONT_SIZE_VALUE := 12
const FONT_SIZE_CARD_META := 6
const FONT_SIZE_CARD_VALUE := 9
const LOCATION_TYPES := ["bunker", "cache", "pond", "crater", "tower", "surveillance_zone", "facility", "field", "dump", "nest", "ruin"]

var _page_index := 0
var _recipe_page_index := 0
var _viewed_subject_key := ""
var _rects: Dictionary = {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

## Opens on the newest LOGBOOK spread.
func open() -> void:
	GameState.use_ark_journal()
	var entries := _entries()
	_page_index = 0
	for index in range(entries.size()):
		if str(Dictionary(entries[index]).get("subject_kind", "")) == "logbook":
			_page_index = index
	_recipe_page_index = 0
	_viewed_subject_key = str(Dictionary(entries[_page_index]).get("subject_key", ""))
	visible = true
	queue_redraw()

## Opens on the first page of one kind (for example "manual" at the bench).
func open_on(subject_kind: String) -> void:
	open()
	var entries := _entries()
	for index in range(entries.size()):
		if str(Dictionary(entries[index]).get("subject_kind", "")) == subject_kind:
			_page_index = index
			_viewed_subject_key = str(Dictionary(entries[index]).get("subject_key", ""))
			break
	queue_redraw()

func close() -> void:
	_commit_read()
	visible = false
	GameState.save_ark_archive()
	closed.emit()

func _entries() -> Array:
	var front_pages: Array = []
	# In a run (the programming bench) the run's GOALS lead, as on the table.
	if GameState.has_active_run():
		front_pages.append(JournalPagesData.build_goals_page())
	front_pages.append_array(JournalPagesData.build_logbook_pages(GameState.get_story_log_view()))
	return JournalPagesData.assemble(front_pages, GameState.get_journal_display_entries())

func _commit_read() -> void:
	if not _viewed_subject_key.is_empty():
		GameState.mark_journal_entry_read(_viewed_subject_key)
	_viewed_subject_key = ""

func _overlay_rect() -> Rect2:
	var overlay_size := Vector2(clampf(size.x - 80.0, 680.0, 860.0), clampf(size.y - 72.0, 480.0, 620.0))
	return Rect2(size * 0.5 - overlay_size * 0.5, overlay_size)

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()  # the unread badge wobbles

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_pressed() and event.is_action("ui_cancel"):
		close()
		accept_event()

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	accept_event()
	var entries := _entries()
	var result: Dictionary = WorkshopOverlayRuntimeData.handle_journal_modal_click(
		event.position,
		_overlay_rect(),
		Rect2(_rects.get("close_rect", Rect2())),
		Rect2(_rects.get("prev_rect", Rect2())),
		Rect2(_rects.get("next_rect", Rect2())),
		Rect2(_rects.get("index_rect", Rect2())),
		Array(_rects.get("index_click_rects", [])),
		Rect2(_rects.get("recipe_prev_rect", Rect2())),
		Rect2(_rects.get("recipe_next_rect", Rect2())),
		Array(_rects.get("recipe_click_rects", [])),
		Array(_rects.get("related_click_rects", [])),
		entries,
		_page_index,
		_recipe_page_index,
		Callable(self, "_find_page_by_subject_key"),
		Callable(self, "_no_blueprint_here")
	)
	var next_page := int(result.get("page_index", _page_index))
	if not bool(result.get("journal_open", true)):
		close()
		return
	if next_page != _page_index:
		_commit_read()
	_page_index = next_page
	_recipe_page_index = int(result.get("recipe_page_index", _recipe_page_index))
	_viewed_subject_key = str(result.get("viewed_subject_key", _viewed_subject_key))
	queue_redraw()

func _find_page_by_subject_key(subject_key: String) -> int:
	var entries := _entries()
	for index in range(entries.size()):
		if str(Dictionary(entries[index]).get("subject_key", "")) == subject_key:
			return index
	return -1

func _no_blueprint_here(_recipe: Dictionary) -> String:
	return ""

func _draw() -> void:
	var textures := {}
	for location_type in LOCATION_TYPES:
		textures[location_type] = WorkshopArtData.get_location_texture(location_type)
	_rects = WorkshopOverlayRuntimeData.draw_journal_overlay(
		self, size, _overlay_rect(), _entries(), _page_index, _recipe_page_index,
		TAPE, PANEL_BORDER, STEEL_DARK, TEXT, TAPE_SHADE, ACCENT_DIM,
		FONT_SIZE_BANNER, FONT_SIZE_VALUE, FONT_SIZE_CARD_VALUE, FONT_SIZE_CARD_META,
		textures,
		Callable(self, "_wrap_text"),
		Callable(self, "_draw_outlined_text"),
		Callable(self, "_draw_unread_badge"),
		Callable(self, "_draw_entry_preview")
	)
	_page_index = int(_rects.get("page_index", _page_index))
	_recipe_page_index = int(_rects.get("recipe_page_index", _recipe_page_index))

func _wrap_text(text: String, max_width: float, font_size: int, max_lines: int) -> Array:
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

func _draw_outlined_text(position: Vector2, text: String, alignment: HorizontalAlignment, width: float, font_size: int, fill: Color, outline: Color) -> void:
	var font := ThemeDB.fallback_font
	for offset in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		draw_string(font, position + offset, text, alignment, width, font_size, outline)
	draw_string(font, position, text, alignment, width, font_size, fill)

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

func _draw_entry_preview(preview_rect: Rect2, entry: Dictionary) -> void:
	var subject_kind := str(entry.get("subject_kind", ""))
	var subject_type := str(entry.get("subject_type", ""))
	var title := str(entry.get("title", subject_type.to_upper()))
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
			var t := {}
			for location_type in LOCATION_TYPES:
				t[location_type] = WorkshopArtData.get_location_texture(location_type)
			WorkshopArtData.draw_location_card(self, preview_rect, {"type": subject_type, "position": {"x": 0, "y": 0}}, t["bunker"], t["cache"], t["pond"], t["crater"], t["tower"], t["surveillance_zone"], t["facility"], t["field"], t["dump"], t["nest"], t["ruin"])
		"enemy":
			WorkshopArtData.draw_enemy_card(self, preview_rect, {"type": subject_type, "display_name": title.capitalize(), "threat_level": 1, "hp": 1})
		"material":
			WorkshopArtData.draw_material_card(self, preview_rect, {"type": subject_type, "quantity": 1})
		"machine":
			WorkshopArtData.draw_machine_card(self, preview_rect, subject_type)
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
			WorkshopArtData.draw_equipment_card(self, preview_rect, {"type": subject_type, "display_name": title})
		"structure":
			WorkshopArtData.draw_structure_card(self, preview_rect, {"type": subject_type, "display_name": title})
		"mechanism":
			WorkshopArtData.draw_mechanism_card(self, preview_rect, {"type": subject_type, "display_name": title})
		_:
			draw_rect(preview_rect, TAPE)
			draw_rect(preview_rect, PANEL_BORDER, false, 1.0)
