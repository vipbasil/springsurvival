extends RefCounted

class_name WorkshopOverlayRuntime

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")

static func draw_journal_overlay(
	canvas: Control,
	viewport_size: Vector2,
	page_rect: Rect2,
	entries: Array,
	page_index: int,
	recipe_page_index: int,
	tape: Color,
	panel_border: Color,
	steel_dark: Color,
	text_color: Color,
	tape_shade: Color,
	accent_dim: Color,
	font_size_banner: int,
	font_size_value: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	location_textures: Dictionary,
	wrap_text: Callable,
	draw_outlined_text: Callable,
	draw_unread_badge: Callable,
	draw_entry_preview: Callable
) -> Dictionary:
	var result := {
		"page_index": page_index,
		"recipe_page_index": recipe_page_index,
		"recipe_click_rects": [],
		"index_click_rects": [],
		"related_click_rects": [],
		"recipe_prev_rect": Rect2(),
		"recipe_next_rect": Rect2(),
		"prev_rect": Rect2(),
		"next_rect": Rect2(),
		"index_rect": Rect2(),
		"close_rect": Rect2(),
	}
	canvas.draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.02, 0.02, 0.03, 0.42))
	canvas.draw_rect(page_rect, tape)
	canvas.draw_rect(page_rect.grow(-6.0), Color(0.90, 0.84, 0.71))
	canvas.draw_rect(page_rect, panel_border, false, 2.0)

	var spine_x := page_rect.position.x + page_rect.size.x * 0.5
	var controls_top := page_rect.position.y + 12.0
	var controls_bottom := page_rect.position.y + 38.0
	canvas.draw_line(Vector2(page_rect.position.x + 16.0, controls_bottom), Vector2(page_rect.end.x - 16.0, controls_bottom), Color(0.67, 0.57, 0.35), 1.0)
	canvas.draw_line(Vector2(spine_x, controls_bottom + 10.0), Vector2(spine_x, page_rect.end.y - 34.0), Color(0.67, 0.57, 0.35), 2.0)

	var clamped_page_index := clampi(page_index, 0, maxi(entries.size() - 1, 0))
	result["page_index"] = clamped_page_index
	if find_neighbor_page(entries, clamped_page_index, -1) != clamped_page_index:
		var prev_rect := Rect2(Vector2(page_rect.position.x + 18.0, controls_top), Vector2(28.0, 18.0))
		result["prev_rect"] = prev_rect
		canvas.draw_rect(prev_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(prev_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(prev_rect.position.x, prev_rect.position.y + 14.0), "<", HORIZONTAL_ALIGNMENT_CENTER, prev_rect.size.x, font_size_banner, steel_dark)

	if clamped_page_index != 0:
		var index_rect := Rect2(Vector2(page_rect.position.x + 54.0, controls_top), Vector2(44.0, 18.0))
		result["index_rect"] = index_rect
		canvas.draw_rect(index_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(index_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(index_rect.position.x, index_rect.position.y + 13.0), "INDEX", HORIZONTAL_ALIGNMENT_CENTER, index_rect.size.x, font_size_card_meta + 2, steel_dark)

	if find_neighbor_page(entries, clamped_page_index, 1) != clamped_page_index:
		var next_rect := Rect2(Vector2(page_rect.end.x - 80.0, controls_top), Vector2(28.0, 18.0))
		result["next_rect"] = next_rect
		canvas.draw_rect(next_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(next_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(next_rect.position.x, next_rect.position.y + 14.0), ">", HORIZONTAL_ALIGNMENT_CENTER, next_rect.size.x, font_size_banner, steel_dark)

	var close_rect := Rect2(Vector2(page_rect.end.x - 34.0, page_rect.position.y + 12.0), Vector2(20.0, 20.0))
	result["close_rect"] = close_rect
	canvas.draw_rect(close_rect, Color(0.42, 0.18, 0.16))
	canvas.draw_rect(close_rect.grow(-1.0), Color(0.31, 0.14, 0.13))
	draw_outlined_text.call(close_rect.position + Vector2(0.0, 15.0), "X", HORIZONTAL_ALIGNMENT_CENTER, close_rect.size.x, font_size_banner, text_color, Color(0.12, 0.08, 0.06))

	if entries.is_empty():
		draw_outlined_text.call(Vector2(page_rect.position.x + 32.0, page_rect.position.y + 42.0), "JOURNAL", HORIZONTAL_ALIGNMENT_LEFT, 180.0, font_size_banner, steel_dark, Color(0.95, 0.92, 0.84))
		var empty_lines := Array(wrap_text.call("No research notes yet. Place the operator and another card on the journal to start a research attempt.", page_rect.size.x - 64.0, font_size_value, 4))
		for line_index in range(empty_lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x + 32.0, page_rect.position.y + 94.0 + float(line_index) * 18.0), str(empty_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, page_rect.size.x - 64.0, font_size_value, steel_dark)
		return result

	var entry: Dictionary = Dictionary(entries[clamped_page_index])
	var entry_locked := bool(entry.get("locked", false))
	var left_page := Rect2(page_rect.position + Vector2(20.0, 48.0), Vector2(page_rect.size.x * 0.5 - 32.0, page_rect.size.y - 72.0))
	var right_page := Rect2(Vector2(spine_x + 12.0, page_rect.position.y + 48.0), Vector2(page_rect.size.x * 0.5 - 32.0, page_rect.size.y - 72.0))
	if str(entry.get("subject_kind", "")) == "index":
		result["index_click_rects"] = _draw_journal_index_page(
			canvas,
			left_page,
			right_page,
			entry,
			panel_border,
			steel_dark,
			tape_shade,
			font_size_banner,
			font_size_card_value,
			font_size_card_meta,
			wrap_text,
			draw_outlined_text,
			draw_unread_badge
		)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, entries.size()], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
		return result

	if str(entry.get("subject_kind", "")) == "logbook":
		_draw_journal_logbook_page(canvas, left_page, right_page, entry, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text, draw_unread_badge)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, entries.size()], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
		return result

	if str(entry.get("subject_kind", "")) == "manual":
		_draw_journal_manual_page(canvas, left_page, right_page, entry, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, entries.size()], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
		return result

	if str(entry.get("subject_kind", "")) == "goals":
		_draw_journal_goals_page(canvas, left_page, right_page, entry, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, entries.size()], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
		return result

	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), str(entry.get("title", "ENTRY")), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	if bool(entry.get("unread", false)) and not entry_locked:
		draw_unread_badge.call(Rect2(Vector2(left_page.end.x - 24.0, left_page.position.y - 4.0), Vector2(18.0, 18.0)))
	if str(entry.get("subject_kind", "")) == "operator":
		draw_outlined_text.call(Vector2(right_page.position.x, right_page.position.y + 4.0), "IN MEMORY", HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))

	# A page with HOW IT WORKS notes gets a smaller picture so the text fits.
	var preview_size := Vector2(156.0, 188.0)
	if Array(entry.get("notes_sections", [])).size() > 2:
		preview_size = Vector2(100.0, 120.0)
	var preview_rect := Rect2(Vector2(left_page.position.x + left_page.size.x * 0.5 - preview_size.x * 0.5, left_page.position.y + 28.0), preview_size)
	if entry_locked:
		_draw_locked_journal_entry_preview(
			canvas,
			preview_rect,
			tape,
			panel_border,
			steel_dark,
			accent_dim,
			font_size_banner,
			draw_outlined_text
		)
	else:
		draw_entry_preview.call(preview_rect, entry)
	_draw_journal_entry_sections(
		canvas,
		left_page,
		preview_rect,
		entry,
		steel_dark,
		tape_shade,
		font_size_card_value,
		font_size_card_meta,
		wrap_text
	)

	_draw_journal_study_strip(canvas, left_page, Dictionary(entry.get("study", {})), panel_border, steel_dark, tape_shade, font_size_card_value, font_size_card_meta)

	var recipe_result := _draw_journal_recipe_panel(
		canvas,
		right_page,
		entry,
		recipe_page_index,
		panel_border,
		steel_dark,
		tape_shade,
		text_color,
		font_size_banner,
		font_size_card_value,
		font_size_card_meta,
		location_textures,
		wrap_text,
		draw_outlined_text,
		draw_unread_badge
	)
	result["recipe_page_index"] = int(recipe_result.get("recipe_page_index", recipe_page_index))
	result["recipe_click_rects"] = Array(recipe_result.get("recipe_click_rects", []))
	result["related_click_rects"] = Array(recipe_result.get("related_click_rects", []))
	result["recipe_prev_rect"] = Rect2(recipe_result.get("recipe_prev_rect", Rect2()))
	result["recipe_next_rect"] = Rect2(recipe_result.get("recipe_next_rect", Rect2()))
	canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, entries.size()], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
	return result

static func handle_journal_modal_click(
	root_point: Vector2,
	overlay_rect: Rect2,
	close_rect: Rect2,
	prev_rect: Rect2,
	next_rect: Rect2,
	index_rect: Rect2,
	index_click_rects: Array,
	recipe_prev_rect: Rect2,
	recipe_next_rect: Rect2,
	recipe_click_rects: Array,
	related_click_rects: Array,
	entries: Array,
	page_index: int,
	recipe_page_index: int,
	find_page_index_by_subject_key: Callable,
	copy_recipe_blueprint: Callable
) -> Dictionary:
	var result := {
		"journal_open": true,
		"page_index": page_index,
		"recipe_page_index": recipe_page_index,
		"viewed_subject_key": _get_journal_subject_key(entries, page_index),
		"log_message": "",
	}
	if close_rect.has_point(root_point) or not overlay_rect.has_point(root_point):
		result["journal_open"] = false
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = ""
		return result
	if prev_rect.has_point(root_point):
		result["page_index"] = find_neighbor_page(entries, page_index, -1)
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = _get_journal_subject_key(entries, int(result["page_index"]))
		return result
	if next_rect.has_point(root_point):
		result["page_index"] = find_neighbor_page(entries, page_index, 1)
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = _get_journal_subject_key(entries, int(result["page_index"]))
		return result
	if index_rect.has_point(root_point):
		result["page_index"] = 0
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = _get_journal_subject_key(entries, 0)
		return result
	for click_info_variant in index_click_rects:
		if typeof(click_info_variant) != TYPE_DICTIONARY:
			continue
		var click_info: Dictionary = Dictionary(click_info_variant)
		if not Rect2(click_info.get("rect", Rect2())).has_point(root_point):
			continue
		result["page_index"] = int(click_info.get("page_index", 0))
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = _get_journal_subject_key(entries, int(result["page_index"]))
		return result
	if recipe_prev_rect.has_point(root_point):
		result["recipe_page_index"] = maxi(recipe_page_index - 1, 0)
		return result
	if recipe_next_rect.has_point(root_point):
		var current_entry := _get_journal_entry(entries, page_index)
		var page_count := _get_journal_recipe_page_count(current_entry)
		result["recipe_page_index"] = mini(recipe_page_index + 1, page_count - 1)
		return result
	for click_info_variant in recipe_click_rects:
		if typeof(click_info_variant) != TYPE_DICTIONARY:
			continue
		var click_info: Dictionary = Dictionary(click_info_variant)
		var recipe_rect := Rect2(click_info.get("rect", Rect2()))
		if not recipe_rect.has_point(root_point):
			continue
		var recipe: Dictionary = Dictionary(click_info.get("recipe", {}))
		if not bool(recipe.get("copyable", false)):
			return result
		result["log_message"] = str(copy_recipe_blueprint.call(recipe))
		return result
	for click_info_variant in related_click_rects:
		if typeof(click_info_variant) != TYPE_DICTIONARY:
			continue
		var click_info: Dictionary = Dictionary(click_info_variant)
		if not Rect2(click_info.get("rect", Rect2())).has_point(root_point):
			continue
		var subject_key := str(click_info.get("subject_key", ""))
		var target_page_index := int(find_page_index_by_subject_key.call(subject_key))
		if target_page_index == -1:
			return result
		result["page_index"] = target_page_index
		result["recipe_page_index"] = 0
		result["viewed_subject_key"] = _get_journal_subject_key(entries, target_page_index)
		return result
	return result

static func draw_storage_overlay(
	canvas: Control,
	viewport_size: Vector2,
	page_rect: Rect2,
	container_card: Dictionary,
	stored_entries: Array,
	page_index: int,
	page_size: int,
	tape: Color,
	panel_border: Color,
	steel_dark: Color,
	tape_shade: Color,
	text_color: Color,
	font_size_banner: int,
	font_size_value: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	build_overlay_model: Callable,
	wrap_text: Callable,
	draw_outlined_text: Callable,
	draw_structure_card: Callable
) -> Dictionary:
	var result := {
		"storage_open": true,
		"storage_page_index": page_index,
		"item_click_rects": [],
		"prev_rect": Rect2(),
		"next_rect": Rect2(),
		"close_rect": Rect2(),
	}
	canvas.draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.02, 0.02, 0.03, 0.42))
	canvas.draw_rect(page_rect, tape)
	canvas.draw_rect(page_rect.grow(-6.0), Color(0.90, 0.84, 0.71))
	canvas.draw_rect(page_rect, panel_border, false, 2.0)
	var close_rect := Rect2(Vector2(page_rect.end.x - 34.0, page_rect.position.y + 12.0), Vector2(20.0, 20.0))
	result["close_rect"] = close_rect
	canvas.draw_rect(close_rect, Color(0.42, 0.18, 0.16))
	canvas.draw_rect(close_rect.grow(-1.0), Color(0.31, 0.14, 0.13))
	draw_outlined_text.call(close_rect.position + Vector2(0.0, 15.0), "X", HORIZONTAL_ALIGNMENT_CENTER, close_rect.size.x, font_size_banner, text_color, Color(0.12, 0.08, 0.06))
	if container_card.is_empty():
		result["storage_open"] = false
		return result
	var overlay_model: Dictionary = Dictionary(build_overlay_model.call(container_card, stored_entries, page_rect, page_index, page_size))
	result["storage_page_index"] = int(overlay_model.get("page_index", page_index))
	var title := str(overlay_model.get("title", "STORAGE"))
	draw_outlined_text.call(Vector2(page_rect.position.x + 28.0, page_rect.position.y + 34.0), title, HORIZONTAL_ALIGNMENT_LEFT, page_rect.size.x - 56.0, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	var left_rect := Rect2(overlay_model.get("left_rect", Rect2()))
	var right_rect := Rect2(overlay_model.get("right_rect", Rect2()))
	var preview_rect := Rect2(overlay_model.get("preview_rect", Rect2()))
	draw_structure_card.call(preview_rect, container_card)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(left_rect.position.x, left_rect.position.y + 198.0), "STORED %d" % int(overlay_model.get("stored_count", 0)), HORIZONTAL_ALIGNMENT_LEFT, left_rect.size.x, font_size_card_value, steel_dark)
	var storage_lines := Array(wrap_text.call("Archive storage for portable table cards. Hostile enemy cards cannot be stored here. Click any row to withdraw it back to the table.", left_rect.size.x, font_size_card_value, 7))
	for line_index in range(storage_lines.size()):
		canvas.draw_string(ThemeDB.fallback_font, Vector2(left_rect.position.x, left_rect.position.y + 226.0 + float(line_index) * 16.0), str(storage_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, left_rect.size.x, font_size_card_value, steel_dark)
	if stored_entries.is_empty():
		var empty_lines := Array(wrap_text.call("Drop portable cards onto this shelf to archive them. Hostile enemies stay out.", right_rect.size.x, font_size_value, 5))
		for line_index in range(empty_lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(right_rect.position.x, right_rect.position.y + 28.0 + float(line_index) * 18.0), str(empty_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, right_rect.size.x, font_size_value, steel_dark)
		return result
	var page_count := int(overlay_model.get("page_count", 1))
	var click_rects: Array = []
	for row_variant in Array(overlay_model.get("rows", [])):
		var row: Dictionary = Dictionary(row_variant)
		var row_rect := Rect2(row.get("rect", Rect2()))
		canvas.draw_rect(row_rect, Color(0.84, 0.78, 0.62))
		canvas.draw_rect(row_rect, panel_border, false, 1.0)
		var label := str(row.get("label", "ITEM"))
		canvas.draw_string(ThemeDB.fallback_font, Vector2(row_rect.position.x + 8.0, row_rect.position.y + 22.0), label, HORIZONTAL_ALIGNMENT_LEFT, row_rect.size.x - 90.0, font_size_card_value, steel_dark)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(row_rect.end.x - 76.0, row_rect.position.y + 22.0), "WITHDRAW", HORIZONTAL_ALIGNMENT_LEFT, 70.0, font_size_card_meta + 1, tape_shade)
		click_rects.append({"rect": row_rect, "entry_id": str(row.get("entry_id", ""))})
	result["item_click_rects"] = click_rects
	var prev_rect := Rect2(overlay_model.get("prev_rect", Rect2()))
	result["prev_rect"] = prev_rect
	if not prev_rect.is_equal_approx(Rect2()):
		canvas.draw_rect(prev_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(prev_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(prev_rect.position.x, prev_rect.position.y + 14.0), "<", HORIZONTAL_ALIGNMENT_CENTER, prev_rect.size.x, font_size_banner, steel_dark)
	var next_rect := Rect2(overlay_model.get("next_rect", Rect2()))
	result["next_rect"] = next_rect
	if not next_rect.is_equal_approx(Rect2()):
		canvas.draw_rect(next_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(next_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(next_rect.position.x, next_rect.position.y + 14.0), ">", HORIZONTAL_ALIGNMENT_CENTER, next_rect.size.x, font_size_banner, steel_dark)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [int(result.get("storage_page_index", 0)) + 1, page_count], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
	return result

static func draw_bot_log_overlay(
	canvas: Control,
	viewport_size: Vector2,
	page_rect: Rect2,
	bot_name: String,
	entries: Array,
	page_index: int,
	page_size: int,
	tape: Color,
	panel_border: Color,
	steel_dark: Color,
	text_color: Color,
	tape_hole: Color,
	font_size_banner: int,
	font_size_value: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable,
	draw_outlined_text: Callable
) -> Dictionary:
	var result := {
		"page_index": page_index,
		"prev_rect": Rect2(),
		"next_rect": Rect2(),
		"close_rect": Rect2(),
	}
	canvas.draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.02, 0.02, 0.03, 0.42))
	canvas.draw_rect(page_rect, tape)
	canvas.draw_rect(page_rect.grow(-6.0), Color(0.90, 0.84, 0.71))
	canvas.draw_rect(page_rect, panel_border, false, 2.0)
	var close_rect := Rect2(Vector2(page_rect.end.x - 34.0, page_rect.position.y + 12.0), Vector2(20.0, 20.0))
	result["close_rect"] = close_rect
	canvas.draw_rect(close_rect, Color(0.42, 0.18, 0.16))
	canvas.draw_rect(close_rect.grow(-1.0), Color(0.31, 0.14, 0.13))
	draw_outlined_text.call(close_rect.position + Vector2(0.0, 15.0), "X", HORIZONTAL_ALIGNMENT_CENTER, close_rect.size.x, font_size_banner, text_color, Color(0.12, 0.08, 0.06))
	draw_outlined_text.call(Vector2(page_rect.position.x + 28.0, page_rect.position.y + 34.0), "%s LOG" % bot_name.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, page_rect.size.x - 56.0, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	if entries.is_empty():
		var empty_lines := Array(wrap_text.call("No bot activity recorded yet. Load a tape, launch the drone, or run recovery to populate the log.", page_rect.size.x - 56.0, font_size_value, 5))
		for line_index in range(empty_lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x + 28.0, page_rect.position.y + 86.0 + float(line_index) * 18.0), str(empty_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, page_rect.size.x - 56.0, font_size_value, steel_dark)
		return result
	var page_count := maxi(int(ceili(float(entries.size()) / float(page_size))), 1)
	var clamped_page_index := clampi(page_index, 0, page_count - 1)
	result["page_index"] = clamped_page_index
	var start_index := clamped_page_index * page_size
	var end_index := mini(start_index + page_size, entries.size())
	var list_rect := Rect2(page_rect.position + Vector2(24.0, 58.0), Vector2(page_rect.size.x - 48.0, page_rect.size.y - 100.0))
	canvas.draw_rect(list_rect, Color(0.86, 0.80, 0.66))
	canvas.draw_rect(list_rect, panel_border, false, 1.0)
	var row_y := list_rect.position.y + 18.0
	for entry_index in range(start_index, end_index):
		var entry: Dictionary = Dictionary(entries[entry_index])
		var position := Vector2.ZERO
		if typeof(entry.get("position", {})) == TYPE_DICTIONARY:
			var position_data: Dictionary = Dictionary(entry.get("position", {}))
			position = Vector2(int(position_data.get("x", 0)), int(position_data.get("y", 0)))
		var line := "#%03d [%d,%d] EN %d ACC %d %s" % [
			maxi(int(entry.get("tick", 0)), 0),
			int(position.x),
			int(position.y),
			int(entry.get("power_charge", 0)),
			int(entry.get("acc", 0)),
			str(entry.get("message", "")),
		]
		var wrapped_lines := Array(wrap_text.call(line, list_rect.size.x - 16.0, font_size_card_value, 3))
		canvas.draw_string(ThemeDB.fallback_font, Vector2(list_rect.position.x + 8.0, row_y), str(wrapped_lines[0]), HORIZONTAL_ALIGNMENT_LEFT, list_rect.size.x - 16.0, font_size_card_value, steel_dark)
		for wrap_index in range(1, wrapped_lines.size()):
			row_y += 14.0
			canvas.draw_string(ThemeDB.fallback_font, Vector2(list_rect.position.x + 16.0, row_y), str(wrapped_lines[wrap_index]), HORIZONTAL_ALIGNMENT_LEFT, list_rect.size.x - 24.0, font_size_card_value, tape_hole)
		row_y += 12.0
		if entry_index < end_index - 1:
			canvas.draw_line(Vector2(list_rect.position.x + 8.0, row_y), Vector2(list_rect.end.x - 8.0, row_y), Color(0.67, 0.57, 0.35, 0.65), 1.0)
			row_y += 16.0
	if clamped_page_index > 0:
		var prev_rect := Rect2(Vector2(page_rect.position.x + 16.0, page_rect.end.y - 34.0), Vector2(24.0, 18.0))
		result["prev_rect"] = prev_rect
		canvas.draw_rect(prev_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(prev_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(prev_rect.position.x, prev_rect.position.y + 14.0), "<", HORIZONTAL_ALIGNMENT_CENTER, prev_rect.size.x, font_size_banner, steel_dark)
	if clamped_page_index < page_count - 1:
		var next_rect := Rect2(Vector2(page_rect.end.x - 56.0, page_rect.end.y - 34.0), Vector2(24.0, 18.0))
		result["next_rect"] = next_rect
		canvas.draw_rect(next_rect, Color(0.79, 0.72, 0.56))
		canvas.draw_rect(next_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(next_rect.position.x, next_rect.position.y + 14.0), ">", HORIZONTAL_ALIGNMENT_CENTER, next_rect.size.x, font_size_banner, steel_dark)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 18.0), "PAGE %d / %d" % [clamped_page_index + 1, page_count], HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 2, steel_dark)
	return result

static func _draw_journal_index_page(
	canvas: Control,
	left_page: Rect2,
	right_page: Rect2,
	entry: Dictionary,
	panel_border: Color,
	steel_dark: Color,
	_tape_shade: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	_wrap_text: Callable,
	draw_outlined_text: Callable,
	draw_unread_badge: Callable
) -> Array:
	## Rows with an icon each, filling both pages; no explanation text. A
	## family with nothing known yet is dimmed and opens nothing.
	var click_rects: Array = []
	var font := ThemeDB.fallback_font
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), str(entry.get("title", "INDEX")), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	var categories: Array = Array(entry.get("categories", []))
	var per_page := int(ceili(float(categories.size()) / 2.0))
	for category_index in range(categories.size()):
		var category: Dictionary = Dictionary(categories[category_index])
		var page: Rect2 = left_page if category_index < per_page else right_page
		var row := category_index if category_index < per_page else category_index - per_page
		var top_y := page.position.y + 30.0
		var step := minf(84.0, (page.end.y - top_y - 4.0) / float(maxi(per_page, 1)))
		var item_rect := Rect2(Vector2(page.position.x, top_y + float(row) * step), Vector2(page.size.x - 8.0, step - 8.0))
		var known := int(category.get("discovered", 0)) > 0 or str(category.get("kind", "")) in ["logbook", "goals", "manual"]
		var target := int(category.get("page_index", -1))
		var active := known and target >= 0
		canvas.draw_rect(item_rect, Color(0.84, 0.78, 0.62) if active else Color(0.86, 0.81, 0.69))
		canvas.draw_rect(item_rect, panel_border if active else Color(panel_border, 0.35), false, 1.0)
		var icon_rect := Rect2(item_rect.position + Vector2(6.0, 5.0), Vector2(item_rect.size.y - 10.0, item_rect.size.y - 10.0))
		canvas.draw_rect(icon_rect, Color(0.93, 0.88, 0.76) if active else Color(0.88, 0.84, 0.74))
		var texture := WorkshopArtData.get_journal_category_texture(str(category.get("kind", "")))
		if texture != null:
			WorkshopArtData.draw_texture_fit(canvas, texture, icon_rect, 3.0)
			if not active:
				canvas.draw_rect(icon_rect, Color(0.88, 0.84, 0.74, 0.72))
		var ink := steel_dark if active else Color(steel_dark, 0.45)
		var text_x := icon_rect.end.x + 12.0
		var text_w := item_rect.end.x - text_x - 24.0
		canvas.draw_string(font, Vector2(text_x, item_rect.position.y + item_rect.size.y * 0.5 - 2.0), str(category.get("label", "ENTRY")), HORIZONTAL_ALIGNMENT_LEFT, text_w, font_size_card_value + 4, ink)
		var counts := str(category.get("count_text", "%d / %d" % [int(category.get("discovered", 0)), int(category.get("total", 0))]))
		canvas.draw_string(font, Vector2(text_x, item_rect.position.y + item_rect.size.y * 0.5 + 15.0), counts, HORIZONTAL_ALIGNMENT_LEFT, text_w, font_size_card_meta + 3, Color(0.40, 0.48, 0.53) if active else Color(steel_dark, 0.40))
		if bool(category.get("unread", false)) and active:
			draw_unread_badge.call(Rect2(Vector2(item_rect.end.x - 22.0, item_rect.position.y + 6.0), Vector2(16.0, 16.0)), str(category.get("badge", "news")))
		if active:
			click_rects.append({"rect": item_rect, "page_index": target})
	return click_rects

## GOALS: the current goal with how to do it and its reward on the left; the
## campaign list on the right - done goals ticked, the next ones by title.
static func _draw_journal_goals_page(
	canvas: Control,
	left_page: Rect2,
	right_page: Rect2,
	entry: Dictionary,
	panel_border: Color,
	steel_dark: Color,
	tape_shade: Color,
	accent_dim: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable,
	draw_outlined_text: Callable
) -> void:
	var font := ThemeDB.fallback_font
	var goals: Array = Array(entry.get("goals", []))
	var current := int(entry.get("goal_index", 0))
	var paper_hi := Color(0.96, 0.92, 0.84)
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), "GOALS", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, paper_hi)
	draw_outlined_text.call(Vector2(right_page.position.x, right_page.position.y + 4.0), "CAMPAIGN  %d / %d" % [mini(current, goals.size()), goals.size()], HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, paper_hi)
	var y := left_page.position.y + 44.0
	if current >= goals.size():
		canvas.draw_string(font, Vector2(left_page.position.x, y), "Every goal is done.", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_value + 2, steel_dark)
	else:
		var goal: Dictionary = Dictionary(goals[current])
		canvas.draw_string(font, Vector2(left_page.position.x, y), "NOW  -  " + CampaignGoals.act_title(goal), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_meta + 2, tape_shade)
		var card := Rect2(Vector2(left_page.position.x, y + 8.0), Vector2(left_page.size.x - 8.0, 0.0))
		var how_lines := Array(wrap_text.call(str(goal.get("how", "")), card.size.x - 20.0, font_size_card_value + 1, 8))
		card.size.y = 44.0 + float(how_lines.size()) * 18.0 + 48.0
		canvas.draw_rect(card, Color(0.84, 0.78, 0.62))
		canvas.draw_rect(card, panel_border, false, 2.0)
		canvas.draw_string(font, Vector2(card.position.x + 10.0, card.position.y + 26.0), str(goal.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 20.0, font_size_banner, steel_dark)
		for line_index in range(how_lines.size()):
			canvas.draw_string(font, Vector2(card.position.x + 10.0, card.position.y + 50.0 + float(line_index) * 18.0), str(how_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 20.0, font_size_card_value + 1, steel_dark)
		var reward_y := card.end.y - 16.0
		canvas.draw_line(Vector2(card.position.x + 10.0, reward_y - 22.0), Vector2(card.end.x - 10.0, reward_y - 22.0), tape_shade, 1.0)
		canvas.draw_string(font, Vector2(card.position.x + 10.0, reward_y), "REWARD  " + CampaignGoals.reward_text(goal), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 20.0, font_size_card_value + 1, accent_dim)
		# Optional goals still open, under the current one.
		var side_y := card.end.y + 24.0
		var side_done: Array = Array(entry.get("side_done", []))
		for side_variant in Array(entry.get("side_goals", [])):
			var side_goal: Dictionary = side_variant
			if side_done.has(str(side_goal.get("id", ""))):
				continue
			canvas.draw_string(font, Vector2(left_page.position.x, side_y), "ALSO, IF YOU WANT:  " + str(side_goal.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_meta + 2, tape_shade)
			var side_lines := Array(wrap_text.call(str(side_goal.get("how", "")), left_page.size.x - 8.0, font_size_card_value, 3))
			for side_line_index in range(side_lines.size()):
				canvas.draw_string(font, Vector2(left_page.position.x, side_y + 18.0 + float(side_line_index) * 16.0), str(side_lines[side_line_index]), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x - 8.0, font_size_card_value, Color(steel_dark, 0.75))
			side_y += 26.0 + float(side_lines.size()) * 16.0
	canvas.draw_string(font, Vector2(left_page.position.x, left_page.end.y - 10.0), "Goals tick themselves; rewards land on the table.", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_meta + 2, tape_shade)
	# Campaign list: last done goals, the current one, then what comes next.
	var row_height := 22.0
	var max_rows := int((right_page.size.y - 44.0) / row_height)
	var first := clampi(current - 4, 0, maxi(goals.size() - max_rows, 0))
	var row_y := right_page.position.y + 40.0
	var last_act := -1
	var rows_used := 0
	for goal_index in range(first, goals.size()):
		var goal: Dictionary = Dictionary(goals[goal_index])
		var goal_act := int(goal.get("act", -1))
		if goal_act != last_act:
			last_act = goal_act
			if rows_used + 2 > max_rows:
				break
			canvas.draw_string(font, Vector2(right_page.position.x, row_y), CampaignGoals.act_title(goal), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_card_meta + 2, accent_dim)
			row_y += row_height
			rows_used += 1
		if rows_used >= max_rows:
			break
		rows_used += 1
		var box := Rect2(Vector2(right_page.position.x, row_y - 12.0), Vector2(13.0, 13.0))
		var title := str(goal.get("title", ""))
		if goal_index < current:
			canvas.draw_rect(box, panel_border, false, 1.5)
			canvas.draw_line(box.position + Vector2(2.0, 7.0), box.position + Vector2(5.5, 11.0), steel_dark, 2.0)
			canvas.draw_line(box.position + Vector2(5.5, 11.0), box.position + Vector2(12.0, 1.0), steel_dark, 2.0)
			canvas.draw_string(font, Vector2(box.end.x + 8.0, row_y), title, HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 30.0, font_size_card_value, tape_shade)
		elif goal_index == current:
			canvas.draw_rect(Rect2(Vector2(right_page.position.x - 4.0, row_y - 16.0), Vector2(right_page.size.x - 4.0, row_height)), Color(0.84, 0.78, 0.62))
			canvas.draw_rect(box, steel_dark, false, 2.0)
			canvas.draw_string(font, Vector2(box.end.x + 8.0, row_y), title, HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 30.0, font_size_card_value + 1, steel_dark)
		else:
			canvas.draw_rect(box, tape_shade, false, 1.0)
			canvas.draw_string(font, Vector2(box.end.x + 8.0, row_y), title, HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 30.0, font_size_card_value, Color(steel_dark, 0.55))
		row_y += row_height

## LOGBOOK: dated lines in order, left page then right page. The Ark's lines
## are in the accent ink; the current operator's lines are marked in the margin.
static func _draw_journal_logbook_page(
	canvas: Control,
	left_page: Rect2,
	right_page: Rect2,
	entry: Dictionary,
	panel_border: Color,
	steel_dark: Color,
	tape_shade: Color,
	accent_dim: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable,
	draw_outlined_text: Callable,
	draw_unread_badge: Callable
) -> void:
	var font := ThemeDB.fallback_font
	var paper_hi := Color(0.96, 0.92, 0.84)
	var spread := int(entry.get("log_spread", 1))
	var spreads := int(entry.get("log_spreads", 1))
	var heading := "LOGBOOK" if spreads <= 1 else "LOGBOOK  %d / %d" % [spread, spreads]
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), heading, HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, paper_hi)
	if bool(entry.get("unread", false)):
		draw_unread_badge.call(Rect2(Vector2(left_page.end.x - 24.0, left_page.position.y - 4.0), Vector2(18.0, 18.0)))
	var lines: Array = Array(entry.get("log_lines", []))
	var per_side := int(entry.get("log_lines_per_side", 5))
	var line_height := 17.0
	var text_size := font_size_card_value
	for side in range(2):
		var page: Rect2 = left_page if side == 0 else right_page
		var y := page.position.y + (40.0 if side == 0 else 18.0)
		for line_index in range(side * per_side, mini(lines.size(), (side + 1) * per_side)):
			var line: Dictionary = Dictionary(lines[line_index])
			var author := str(line.get("author", ""))
			var ink := accent_dim if author == "ARK" else steel_dark
			if bool(line.get("current", false)):
				canvas.draw_rect(Rect2(Vector2(page.position.x - 8.0, y - 12.0), Vector2(3.0, line_height * 3.6)), accent_dim)
			canvas.draw_string(font, Vector2(page.position.x, y), "%s  ·  %s" % [str(line.get("date", "")), author], HORIZONTAL_ALIGNMENT_LEFT, page.size.x - 8.0, font_size_card_meta + 2, tape_shade)
			y += line_height
			var text_lines := Array(wrap_text.call(str(line.get("text", "")), page.size.x - 12.0, text_size, 4))
			for text_line in text_lines:
				canvas.draw_string(font, Vector2(page.position.x, y), str(text_line), HORIZONTAL_ALIGNMENT_LEFT, page.size.x - 12.0, text_size, ink)
				y += line_height
			y += 10.0
			canvas.draw_line(Vector2(page.position.x, y - 14.0), Vector2(page.position.x + 40.0, y - 14.0), Color(tape_shade, 0.5), 1.0)

## A MANUAL spread: items {holes?, head, text} down each page. Holes are the
## command's 5-hole punch pattern, drawn as on the tape (filled = punched).
static func _draw_journal_manual_page(
	canvas: Control,
	left_page: Rect2,
	right_page: Rect2,
	entry: Dictionary,
	steel_dark: Color,
	tape_shade: Color,
	accent_dim: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable,
	draw_outlined_text: Callable
) -> void:
	var font := ThemeDB.fallback_font
	var paper_hi := Color(0.96, 0.92, 0.84)
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), str(entry.get("title", "MANUAL")), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, paper_hi)
	var line_height := 15.0
	for side in range(2):
		var page: Rect2 = left_page if side == 0 else right_page
		var items: Array = Array(entry.get("manual_left" if side == 0 else "manual_right", []))
		var y := page.position.y + (40.0 if side == 0 else 18.0)
		for item_variant in items:
			var item: Dictionary = Dictionary(item_variant)
			var x := page.position.x
			var hole_bits := str(item.get("holes", ""))
			if not hole_bits.is_empty():
				for bit_index in range(hole_bits.length()):
					var center := Vector2(x + 5.0 + float(bit_index) * 11.0, y - 4.0)
					if hole_bits.substr(bit_index, 1) == "1":
						canvas.draw_circle(center, 4.0, steel_dark)
					else:
						canvas.draw_arc(center, 4.0, 0.0, TAU, 12, tape_shade, 1.0)
				x += 62.0
			canvas.draw_string(font, Vector2(x, y), str(item.get("head", "")), HORIZONTAL_ALIGNMENT_LEFT, page.end.x - x - 8.0, font_size_card_value + 1, accent_dim)
			y += line_height + 1.0
			for paragraph in str(item.get("text", "")).split("\n"):
				for text_line in Array(wrap_text.call(str(paragraph), page.size.x - 12.0, font_size_card_meta + 3, 6)):
					if y > page.end.y - 30.0:
						break
					canvas.draw_string(font, Vector2(page.position.x, y), str(text_line), HORIZONTAL_ALIGNMENT_LEFT, page.size.x - 12.0, font_size_card_meta + 3, steel_dark)
					y += line_height - 2.0
			y += 9.0

## Foot of a subject's left page: how far the study is, how risky it is, and
## how much is still unknown.
static func _draw_journal_study_strip(canvas: Control, left_page: Rect2, study: Dictionary, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_card_value: int, font_size_card_meta: int) -> void:
	if study.is_empty():
		return
	var font := ThemeDB.fallback_font
	var strip := Rect2(Vector2(left_page.position.x, left_page.end.y - 48.0), Vector2(left_page.size.x - 8.0, 40.0))
	canvas.draw_rect(strip, Color(0.84, 0.78, 0.62))
	canvas.draw_rect(strip, panel_border, false, 1.0)
	var risk := str(study.get("risk", "safe"))
	var risk_ink: Color = {"safe": Color(0.13, 0.27, 0.55), "risky": Color(0.70, 0.40, 0.05), "dangerous": Color(0.70, 0.11, 0.09)}.get(risk, steel_dark)
	var unlearned := int(study.get("unlearned", 0))
	var done := bool(study.get("done", false))
	var status := "ALL RECIPES KNOWN" if done else ("%d RECIPE%s UNKNOWN" % [unlearned, "" if unlearned == 1 else "S"] if unlearned > 0 else "NOTES ONLY")
	canvas.draw_string(font, Vector2(strip.position.x + 8.0, strip.position.y + 15.0), "STUDY", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_value + 1, steel_dark)
	canvas.draw_string(font, Vector2(strip.position.x + 56.0, strip.position.y + 15.0), risk.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_value + 1, risk_ink)
	canvas.draw_string(font, Vector2(strip.position.x, strip.position.y + 15.0), status, HORIZONTAL_ALIGNMENT_RIGHT, strip.size.x - 8.0, font_size_card_value, steel_dark)
	if done:
		return
	var needed := maxi(int(study.get("steps_needed", 1)), 1)
	var steps := int(study.get("steps", 0))
	var bar := Rect2(Vector2(strip.position.x + 8.0, strip.end.y - 14.0), Vector2(strip.size.x - 100.0, 8.0))
	canvas.draw_rect(bar, Color(0.93, 0.88, 0.76))
	var fill := clampf(float(steps) / float(needed), 0.0, 1.0)
	if fill > 0.0:
		canvas.draw_rect(Rect2(bar.position, Vector2(bar.size.x * fill, bar.size.y)), steel_dark)
	canvas.draw_rect(bar, panel_border, false, 1.0)
	canvas.draw_string(font, Vector2(strip.position.x, strip.end.y - 6.0), "%d / %d STEPS" % [steps, needed], HORIZONTAL_ALIGNMENT_RIGHT, strip.size.x - 8.0, font_size_card_meta + 2, tape_shade)

static func _draw_journal_entry_sections(
	canvas: Control,
	left_page: Rect2,
	preview_rect: Rect2,
	entry: Dictionary,
	steel_dark: Color,
	tape_shade: Color,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable
) -> void:
	var lower_rect := Rect2(Vector2(left_page.position.x, preview_rect.end.y + 14.0), Vector2(left_page.size.x, left_page.end.y - (preview_rect.end.y + 24.0) - 48.0))
	var sections: Array = Array(entry.get("notes_sections", []))
	if sections.is_empty():
		sections = [{"title": "SUMMARY", "text": str(entry.get("description", ""))}]
	_draw_journal_section_list(canvas, lower_rect, sections, 0, 6, steel_dark, tape_shade, font_size_card_value, font_size_card_meta, wrap_text)

static func _draw_journal_section_list(
	canvas: Control,
	rect: Rect2,
	sections: Array,
	start_index: int,
	max_sections: int,
	steel_dark: Color,
	tape_shade: Color,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable
) -> int:
	var y := rect.position.y
	var drawn := 0
	for section_index in range(start_index, sections.size()):
		if drawn >= max_sections:
			return section_index
		var section: Dictionary = Dictionary(sections[section_index])
		var title := str(section.get("title", "NOTES"))
		var text := str(section.get("text", "")).strip_edges()
		if text.is_empty():
			continue
		canvas.draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, y + 12.0), title, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x, font_size_card_meta + 2, tape_shade)
		# "\n" starts a new line (the TANK's process table); a section may allow more lines.
		var max_lines := int(section.get("max_lines", 4 if rect.size.y > 120.0 else 3))
		var lines: Array = []
		for paragraph in text.split("\n"):
			if lines.size() >= max_lines:
				break
			lines.append_array(Array(wrap_text.call(paragraph, rect.size.x - 4.0, font_size_card_value, max_lines - lines.size())))
		for line_index in range(lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, y + 28.0 + float(line_index) * 15.0), str(lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 4.0, font_size_card_value, steel_dark)
		y += 28.0 + float(lines.size()) * 15.0 + 8.0
		drawn += 1
	return sections.size()

static func _draw_journal_recipe_panel(
	canvas: Control,
	right_page: Rect2,
	entry: Dictionary,
	recipe_page_index: int,
	panel_border: Color,
	steel_dark: Color,
	tape_shade: Color,
	text_color: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	location_textures: Dictionary,
	wrap_text: Callable,
	draw_outlined_text: Callable,
	draw_unread_badge: Callable
) -> Dictionary:
	var result := {
		"recipe_page_index": recipe_page_index,
		"recipe_click_rects": [],
		"related_click_rects": [],
		"recipe_prev_rect": Rect2(),
		"recipe_next_rect": Rect2(),
	}
	if str(entry.get("subject_kind", "")) == "operator":
		var epitaph_lines := Array(wrap_text.call(str(entry.get("description", "")), right_page.size.x - 16.0, font_size_card_value + 1, 8))
		for line_index in range(epitaph_lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(right_page.position.x, right_page.position.y + 44.0 + float(line_index) * 18.0), str(epitaph_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 16.0, font_size_card_value + 1, steel_dark)
		return result
	var recipe_click_rects: Array = []
	var related_click_rects: Array = []
	var recipes: Array = Array(entry.get("recipes", []))
	var related_subjects: Array = Array(entry.get("related_subjects", []))
	draw_outlined_text.call(Vector2(right_page.position.x, right_page.position.y + 4.0), "RECIPES", HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	var page_size := 1
	var recipe_card_height := 136.0
	var recipes_panel_height := recipe_card_height
	if recipes.is_empty():
		var no_result_lines := Array(wrap_text.call("No stable formula recorded yet. Further research may still fail, but can surface a usable blueprint.", right_page.size.x - 16.0, font_size_card_value, 6))
		for line_index in range(no_result_lines.size()):
			canvas.draw_string(ThemeDB.fallback_font, Vector2(right_page.position.x, right_page.position.y + 40.0 + float(line_index) * 16.0), str(no_result_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 16.0, font_size_card_value, steel_dark)
	else:
		var page_count := maxi(int(ceili(float(recipes.size()) / float(page_size))), 1)
		var clamped_recipe_page_index := clampi(recipe_page_index, 0, page_count - 1)
		result["recipe_page_index"] = clamped_recipe_page_index
		var start_index := clamped_recipe_page_index * page_size
		var end_index := mini(start_index + page_size, recipes.size())
		for recipe_index in range(start_index, end_index):
			var recipe: Dictionary = Dictionary(recipes[recipe_index])
			var recipe_state := str(recipe.get("state", "locked"))
			var recipe_locked := recipe_state == "locked"
			var recipe_partial := recipe_state == "partial"
			var recipe_complete := recipe_state == "complete"
			var recipe_rect := Rect2(Vector2(right_page.position.x, right_page.position.y + 36.0), Vector2(right_page.size.x - 10.0, recipe_card_height))
			var fill := Color(0.78, 0.73, 0.60)
			if recipe_complete:
				fill = Color(0.84, 0.78, 0.62)
			elif recipe_partial:
				fill = Color(0.81, 0.75, 0.58)
			canvas.draw_rect(recipe_rect, fill)
			canvas.draw_rect(recipe_rect, panel_border, false, 1.0)
			var result_name := str(recipe.get("result", "UNKNOWN"))
			var state_label := "LOCKED"
			var state_color := Color(0.72, 0.68, 0.60)
			if recipe_partial:
				state_label = "PARTIAL"
				state_color = Color(0.74, 0.58, 0.24)
			elif recipe_complete:
				state_label = "COMPLETE"
				state_color = Color(0.36, 0.54, 0.28)
			var state_rect := Rect2(Vector2(recipe_rect.end.x - 72.0, recipe_rect.position.y + 6.0), Vector2(66.0, 16.0))
			canvas.draw_rect(state_rect, state_color)
			canvas.draw_rect(state_rect, panel_border, false, 1.0)
			canvas.draw_string(ThemeDB.fallback_font, Vector2(state_rect.position.x, state_rect.position.y + 12.0), state_label, HORIZONTAL_ALIGNMENT_CENTER, state_rect.size.x, font_size_card_meta + 1, text_color)
			canvas.draw_string(ThemeDB.fallback_font, Vector2(recipe_rect.position.x + 8.0, recipe_rect.position.y + 16.0), result_name, HORIZONTAL_ALIGNMENT_LEFT, recipe_rect.size.x - 88.0, font_size_card_value + 2, steel_dark)
			canvas.draw_string(ThemeDB.fallback_font, Vector2(recipe_rect.position.x + 8.0, recipe_rect.position.y + 32.0), "REQUIRES", HORIZONTAL_ALIGNMENT_LEFT, recipe_rect.size.x - 16.0, font_size_card_meta + 2, tape_shade)
			var formula_rect := Rect2(Vector2(recipe_rect.position.x + 8.0, recipe_rect.position.y + 40.0), Vector2(recipe_rect.size.x - 16.0, 62.0))
			canvas.draw_rect(formula_rect, Color(0.90, 0.84, 0.70))
			canvas.draw_rect(formula_rect.grow(-1.0), Color(0.94, 0.89, 0.76))
			canvas.draw_rect(formula_rect, panel_border, false, 1.0)
			var recipe_formula_parts: Array = Array(recipe.get("formula_parts", []))
			if recipe_formula_parts.is_empty():
				recipe_formula_parts = Array(recipe.get("parts", []))
			WorkshopArtData.draw_formula_token_chips(canvas, formula_rect.grow(-6.0), recipe_formula_parts, location_textures)
			var action_rect := Rect2(Vector2(recipe_rect.position.x + 8.0, recipe_rect.end.y - 24.0), Vector2(recipe_rect.size.x - 16.0, 16.0))
			var action_fill := Color(0.76, 0.71, 0.58)
			var action_text := "RESEARCH REQUIRED"
			if recipe_partial:
				action_fill = Color(0.77, 0.70, 0.54)
				action_text = "MORE SUBJECTS NEEDED"
			elif recipe_complete:
				action_fill = Color(0.72, 0.78, 0.58)
				action_text = "COPY BLUEPRINT"
			canvas.draw_rect(action_rect, action_fill)
			canvas.draw_rect(action_rect, panel_border, false, 1.0)
			canvas.draw_string(ThemeDB.fallback_font, Vector2(action_rect.position.x, action_rect.position.y + 12.0), action_text, HORIZONTAL_ALIGNMENT_CENTER, action_rect.size.x, font_size_card_meta + 2, steel_dark)
			if bool(recipe.get("unread", false)) and not recipe_locked:
				draw_unread_badge.call(Rect2(Vector2(state_rect.position.x - 20.0, state_rect.position.y + 1.0), Vector2(14.0, 14.0)))
			if recipe_complete:
				recipe_click_rects.append({"rect": action_rect, "recipe": recipe})
		if page_count > 1:
			if clamped_recipe_page_index > 0:
				var recipe_prev_rect := Rect2(Vector2(right_page.position.x, right_page.position.y + 36.0 + recipes_panel_height + 6.0), Vector2(22.0, 16.0))
				result["recipe_prev_rect"] = recipe_prev_rect
				canvas.draw_rect(recipe_prev_rect, Color(0.79, 0.72, 0.56))
				canvas.draw_rect(recipe_prev_rect, panel_border, false, 1.0)
				canvas.draw_string(ThemeDB.fallback_font, Vector2(recipe_prev_rect.position.x, recipe_prev_rect.position.y + 13.0), "<", HORIZONTAL_ALIGNMENT_CENTER, recipe_prev_rect.size.x, font_size_card_meta + 1, steel_dark)
			if clamped_recipe_page_index < page_count - 1:
				var recipe_next_rect := Rect2(Vector2(right_page.end.x - 32.0, right_page.position.y + 36.0 + recipes_panel_height + 6.0), Vector2(22.0, 16.0))
				result["recipe_next_rect"] = recipe_next_rect
				canvas.draw_rect(recipe_next_rect, Color(0.79, 0.72, 0.56))
				canvas.draw_rect(recipe_next_rect, panel_border, false, 1.0)
				canvas.draw_string(ThemeDB.fallback_font, Vector2(recipe_next_rect.position.x, recipe_next_rect.position.y + 13.0), ">", HORIZONTAL_ALIGNMENT_CENTER, recipe_next_rect.size.x, font_size_card_meta + 1, steel_dark)
			canvas.draw_string(ThemeDB.fallback_font, Vector2(right_page.position.x, right_page.position.y + 36.0 + recipes_panel_height + 19.0), "RECIPE %d / %d" % [clamped_recipe_page_index + 1, page_count], HORIZONTAL_ALIGNMENT_CENTER, right_page.size.x - 10.0, font_size_card_meta + 2, steel_dark)
	# RELATED sits below the recipe pager (it used to cover "RECIPE n / m").
	var related_panel := Rect2(Vector2(right_page.position.x, right_page.position.y + 214.0), Vector2(right_page.size.x - 10.0, right_page.size.y - 222.0))
	result["recipe_click_rects"] = recipe_click_rects
	draw_outlined_text.call(Vector2(related_panel.position.x, related_panel.position.y + 4.0), "RELATED", HORIZONTAL_ALIGNMENT_LEFT, related_panel.size.x, font_size_banner, steel_dark, Color(0.96, 0.92, 0.84))
	# Known subjects get a row each; unknown ones are only counted.
	var known_related: Array = []
	var unknown_count := 0
	for related_variant in related_subjects:
		var related_entry: Dictionary = Dictionary(related_variant)
		if bool(related_entry.get("locked", false)):
			unknown_count += 1
		else:
			known_related.append(related_entry)
	if known_related.is_empty() and unknown_count == 0:
		canvas.draw_string(ThemeDB.fallback_font, Vector2(related_panel.position.x, related_panel.position.y + 28.0), "No cross-references yet.", HORIZONTAL_ALIGNMENT_LEFT, related_panel.size.x, font_size_card_value, tape_shade)
		return result
	var row_height := 24.0
	var row_gap := 4.0
	var top_y := related_panel.position.y + 22.0
	var max_items := mini(known_related.size(), maxi(int((related_panel.end.y - top_y - 22.0) / (row_height + row_gap)), 1))
	for related_index in range(max_items):
		var related_entry: Dictionary = Dictionary(known_related[related_index])
		var cell_rect := Rect2(Vector2(related_panel.position.x, top_y + float(related_index) * (row_height + row_gap)), Vector2(related_panel.size.x, row_height))
		canvas.draw_rect(cell_rect, Color(0.84, 0.78, 0.62))
		canvas.draw_rect(cell_rect, panel_border, false, 1.0)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(cell_rect.position.x + 8.0, cell_rect.position.y + 16.0), str(related_entry.get("title", "ENTRY")), HORIZONTAL_ALIGNMENT_LEFT, cell_rect.size.x - 60.0, font_size_card_meta + 3, steel_dark)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(cell_rect.end.x - 22.0, cell_rect.position.y + 17.0), ">", HORIZONTAL_ALIGNMENT_CENTER, 16.0, font_size_banner, steel_dark)
		if bool(related_entry.get("unread", false)):
			draw_unread_badge.call(Rect2(Vector2(cell_rect.end.x - 42.0, cell_rect.position.y + 5.0), Vector2(14.0, 14.0)))
		related_click_rects.append({"rect": cell_rect, "subject_key": str(related_entry.get("subject_key", ""))})
	var footer := []
	if known_related.size() > max_items:
		footer.append("+%d MORE KNOWN" % (known_related.size() - max_items))
	if unknown_count > 0:
		footer.append("%d NOT YET KNOWN" % unknown_count)
	if not footer.is_empty():
		canvas.draw_string(ThemeDB.fallback_font, Vector2(related_panel.position.x, top_y + float(max_items) * (row_height + row_gap) + 12.0), "  ·  ".join(footer), HORIZONTAL_ALIGNMENT_LEFT, related_panel.size.x, font_size_card_meta + 2, tape_shade)
	result["related_click_rects"] = related_click_rects
	return result

static func _draw_locked_journal_entry_preview(
	canvas: Control,
	preview_rect: Rect2,
	tape: Color,
	panel_border: Color,
	steel_dark: Color,
	accent_dim: Color,
	font_size_banner: int,
	draw_outlined_text: Callable
) -> void:
	canvas.draw_rect(preview_rect, tape)
	canvas.draw_rect(preview_rect.grow(-6.0), Color(0.89, 0.83, 0.70))
	canvas.draw_rect(preview_rect, panel_border, false, 1.0)
	var inner_rect := preview_rect.grow(-18.0)
	canvas.draw_rect(inner_rect, Color(0.78, 0.72, 0.58))
	canvas.draw_rect(inner_rect, panel_border, false, 1.0)
	var lock_body_rect := Rect2(Vector2(inner_rect.position.x + inner_rect.size.x * 0.5 - 18.0, inner_rect.position.y + 54.0), Vector2(36.0, 28.0))
	canvas.draw_rect(lock_body_rect, steel_dark)
	canvas.draw_arc(Vector2(lock_body_rect.position.x + 18.0, lock_body_rect.position.y + 2.0), 10.0, PI, TAU, 16, steel_dark, 4.0)
	draw_outlined_text.call(Vector2(inner_rect.position.x, inner_rect.position.y + 100.0), "LOCKED", HORIZONTAL_ALIGNMENT_CENTER, inner_rect.size.x, font_size_banner, steel_dark, Color(0.95, 0.92, 0.84))
	draw_outlined_text.call(Vector2(inner_rect.position.x, inner_rect.position.y + 132.0), "??", HORIZONTAL_ALIGNMENT_CENTER, inner_rect.size.x, font_size_banner + 6, accent_dim, Color(0.95, 0.92, 0.84))

static func _get_journal_entry(entries: Array, page_index: int) -> Dictionary:
	if entries.is_empty():
		return {}
	var clamped_page_index := clampi(page_index, 0, entries.size() - 1)
	if typeof(entries[clamped_page_index]) != TYPE_DICTIONARY:
		return {}
	return Dictionary(entries[clamped_page_index])

static func _get_journal_recipe_page_count(entry: Dictionary) -> int:
	return maxi(int(ceili(float(Array(entry.get("recipes", [])).size()) / 1.0)), 1)

static func _get_journal_subject_key(entries: Array, page_index: int) -> String:
	return str(_get_journal_entry(entries, page_index).get("subject_key", ""))

## The next page in direction (-1 / +1) that is not a locked "??" page; the
## same page when there is none.
static func find_neighbor_page(entries: Array, page_index: int, direction: int) -> int:
	var index := page_index + direction
	while index >= 0 and index < entries.size():
		var entry: Variant = entries[index]
		if typeof(entry) == TYPE_DICTIONARY and not bool(Dictionary(entry).get("locked", false)):
			return index
		index += direction
	return page_index
