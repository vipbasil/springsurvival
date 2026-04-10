extends RefCounted

class_name WorkshopOverlayRuntime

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
