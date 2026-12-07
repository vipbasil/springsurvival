extends RefCounted

class_name WorkshopOverlayRuntime

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")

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
		canvas.draw_rect(card, JN_PANEL)
		canvas.draw_rect(Rect2(card.position, Vector2(4.0, card.size.y)), JN_OCHRE)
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
			canvas.draw_rect(Rect2(Vector2(right_page.position.x - 4.0, row_y - 16.0), Vector2(right_page.size.x - 4.0, row_height)), JN_PANEL)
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
	panel_border: Color,
	steel_dark: Color,
	tape_shade: Color,
	accent_dim: Color,
	font_size_banner: int,
	font_size_card_value: int,
	font_size_card_meta: int,
	wrap_text: Callable,
	draw_outlined_text: Callable
) -> Array:
	var hits: Array = []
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
			if item.has("link"):
				# A chapter on the CONTENTS page.
				var row := Rect2(Vector2(page.position.x, y - 14.0), Vector2(page.size.x - 8.0, 30.0))
				canvas.draw_rect(row, JN_PANEL)
				canvas.draw_rect(row, Color(panel_border, 0.6), false, 1.0)
				canvas.draw_string(font, Vector2(row.position.x + 10.0, row.position.y + 20.0), str(item.get("head", "")), HORIZONTAL_ALIGNMENT_LEFT, row.size.x - 40.0, font_size_card_value + 3, steel_dark)
				canvas.draw_string(font, Vector2(row.end.x - 22.0, row.position.y + 21.0), ">", HORIZONTAL_ALIGNMENT_CENTER, 16.0, font_size_banner, steel_dark)
				hits.append({"rect": row, "action": "open", "arg": str(item.get("link", ""))})
				y += 38.0
				continue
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
					if y > page.end.y - 60.0:
						break
					canvas.draw_string(font, Vector2(page.position.x, y), str(text_line), HORIZONTAL_ALIGNMENT_LEFT, page.size.x - 12.0, font_size_card_meta + 3, steel_dark)
					y += line_height - 2.0
			y += 9.0
	var see: Array = Array(entry.get("see_links", []))
	if not see.is_empty():
		hits.append_array(_draw_journal_chip_line(canvas, Vector2(right_page.position.x, right_page.end.y - 50.0), right_page.end.x, "SEE", see, panel_border, steel_dark, tape_shade, font_size_card_meta, 2))
	return hits

## Foot of a subject's left page: how far the study is, how risky it is, and
## how much is still unknown.
static func _draw_journal_study_strip(canvas: Control, left_page: Rect2, study: Dictionary, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_card_value: int, font_size_card_meta: int) -> void:
	if study.is_empty():
		return
	var font := ThemeDB.fallback_font
	var strip := Rect2(Vector2(left_page.position.x, left_page.end.y - 48.0), Vector2(left_page.size.x - 8.0, 40.0))
	canvas.draw_rect(strip, JN_PANEL)
	canvas.draw_rect(strip, panel_border, false, 1.0)
	var risk := str(study.get("risk", "safe"))
	var risk_ink: Color = {"safe": JN_STEEL, "risky": JN_OCHRE, "dangerous": JN_OCHRE}.get(risk, steel_dark)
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
	canvas.draw_rect(bar, JOURNAL_PAPER)
	var fill := clampf(float(steps) / float(needed), 0.0, 1.0)
	if fill > 0.0:
		canvas.draw_rect(Rect2(bar.position, Vector2(bar.size.x * fill, bar.size.y)), steel_dark)
	canvas.draw_rect(bar, panel_border, false, 1.0)
	canvas.draw_string(font, Vector2(strip.position.x, strip.end.y - 6.0), "%d / %d STEPS" % [steps, needed], HORIZONTAL_ALIGNMENT_RIGHT, strip.size.x - 8.0, font_size_card_meta + 2, tape_shade)

# --- The journal book (#7): edge tabs, breadcrumb, section grids ------------

const JournalNavData := preload("res://scripts/ui/JournalNav.gd")
const JOURNAL_TAB_WIDTH := 84.0
## Graphics pass (#8): the card palette only. Navy for text and frames, steel
## for secondary things, ochre only for actions, new things and risk.
const JN_NAVY := Color("#02273D")
const JN_STEEL := Color("#678B9F")
const JN_OCHRE := Color("#D56E0C")
const JN_CREAM := Color("#F6E8C9")
const JN_PANEL := Color(0.404, 0.545, 0.624, 0.14)
const JOURNAL_PAPER := JN_CREAM
const JOURNAL_PAPER_HI := JN_CREAM
const JOURNAL_TAB_IDLE := JN_STEEL
const JOURNAL_OCHRE := JN_OCHRE

## Draws the whole journal for a JournalNav place. Returns the click targets:
## [{rect, action, arg}] with actions close, back, prev, next, tab (section),
## open (subject_key), recipe_prev, recipe_next, copy (recipe).
static func draw_journal_book(
	canvas: Control,
	viewport_size: Vector2,
	page_rect: Rect2,
	nav: RefCounted,
	entries: Array,
	can_copy: bool,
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
) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	# One palette and three type sizes (~16 / 12 / 10) for the whole book.
	tape = JN_NAVY
	panel_border = JN_NAVY
	steel_dark = JN_NAVY
	tape_shade = JN_STEEL
	accent_dim = JN_OCHRE
	font_size_banner = 16
	font_size_card_value = 11
	font_size_card_meta = 7
	# New things: a quiet ochre dot, not a wobbling red "!".
	draw_unread_badge = func(rect: Rect2, _style: String = "news") -> void:
		canvas.draw_circle(rect.get_center(), 5.0, JN_OCHRE)
		canvas.draw_arc(rect.get_center(), 5.0, 0.0, TAU, 14, JN_NAVY, 1.0)
	canvas.draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.01, 0.02, 0.04, 0.64))
	# Tabs first, so the page covers their inner edge; the open tab is drawn
	# over the page edge to join it.
	var tab_x := page_rect.end.x - 6.0
	var tab_count := JournalNavData.SECTIONS.size()
	var tab_step := minf(58.0, (page_rect.size.y - 24.0) / float(tab_count))
	var open_tab := Rect2()
	for index in range(tab_count):
		var spec: Dictionary = Dictionary(JournalNavData.SECTIONS[index])
		var section_id := str(spec.get("id", ""))
		var tab := Rect2(Vector2(tab_x, page_rect.position.y + 12.0 + float(index) * tab_step), Vector2(JOURNAL_TAB_WIDTH, tab_step - 4.0))
		var is_open := section_id == str(nav.section)
		if is_open:
			open_tab = tab
			# The open tab is clickable too: it goes back to this section's index.
			hits.append({"rect": tab, "action": "tab", "arg": section_id})
			continue
		canvas.draw_rect(tab, JOURNAL_TAB_IDLE)
		canvas.draw_rect(tab, panel_border, false, 1.0)
		_draw_journal_tab_label(canvas, tab, spec, entries, JN_CREAM, font_size_card_value, font_size_card_meta)
		hits.append({"rect": tab, "action": "tab", "arg": section_id})
	canvas.draw_rect(page_rect, tape)
	canvas.draw_rect(page_rect.grow(-6.0), JOURNAL_PAPER)
	canvas.draw_rect(page_rect, panel_border, false, 2.0)
	if open_tab.size.x > 0.0:
		var joined := Rect2(open_tab.position - Vector2(8.0, 0.0), open_tab.size + Vector2(8.0, 0.0))
		# The open tab is the page itself, reaching out over the edge.
		canvas.draw_rect(joined, JOURNAL_PAPER)
		canvas.draw_rect(joined, panel_border, false, 1.0)
		canvas.draw_rect(Rect2(joined.position + Vector2(0.0, 1.0), Vector2(10.0, joined.size.y - 2.0)), JOURNAL_PAPER)
		_draw_journal_tab_label(canvas, open_tab, JournalNavData.section_def(str(nav.section)), entries, steel_dark, font_size_card_value, font_size_card_meta)

	var spine_x := page_rect.position.x + page_rect.size.x * 0.5
	var controls_top := page_rect.position.y + 12.0
	var controls_bottom := page_rect.position.y + 38.0
	canvas.draw_line(Vector2(page_rect.position.x + 16.0, controls_bottom), Vector2(page_rect.end.x - 16.0, controls_bottom), JN_STEEL, 1.0)
	canvas.draw_line(Vector2(spine_x, controls_bottom + 10.0), Vector2(spine_x, page_rect.end.y - 20.0), JN_STEEL, 2.0)

	# Top bar: BACK, < breadcrumb >, X.
	if not Array(nav.history).is_empty():
		var back_rect := Rect2(Vector2(page_rect.position.x + 18.0, controls_top), Vector2(56.0, 20.0))
		_draw_journal_button(canvas, back_rect, "BACK", panel_border, steel_dark, font_size_card_meta + 3)
		hits.append({"rect": back_rect, "action": "back", "arg": null})
	var crumb_left := page_rect.position.x + 120.0
	var crumb_right := page_rect.end.x - 120.0
	if nav.can_step(entries, -1):
		var prev_rect := Rect2(Vector2(crumb_left - 34.0, controls_top), Vector2(28.0, 20.0))
		_draw_journal_button(canvas, prev_rect, "<", panel_border, steel_dark, font_size_banner)
		hits.append({"rect": prev_rect, "action": "prev", "arg": null})
	if nav.can_step(entries, 1):
		var next_rect := Rect2(Vector2(crumb_right + 6.0, controls_top), Vector2(28.0, 20.0))
		_draw_journal_button(canvas, next_rect, ">", panel_border, steel_dark, font_size_banner)
		hits.append({"rect": next_rect, "action": "next", "arg": null})
	canvas.draw_string(font, Vector2(crumb_left, controls_top + 15.0), str(nav.breadcrumb(entries)), HORIZONTAL_ALIGNMENT_CENTER, crumb_right - crumb_left, font_size_card_value + 2, steel_dark)
	var close_rect := Rect2(Vector2(page_rect.end.x - 34.0, controls_top), Vector2(20.0, 20.0))
	canvas.draw_rect(close_rect, JN_NAVY)
	canvas.draw_string(font, Vector2(close_rect.position.x, close_rect.position.y + 15.0), "X", HORIZONTAL_ALIGNMENT_CENTER, close_rect.size.x, 14, JOURNAL_PAPER)
	hits.append({"rect": close_rect, "action": "close", "arg": null})

	var left_page := Rect2(page_rect.position + Vector2(20.0, 48.0), Vector2(page_rect.size.x * 0.5 - 32.0, page_rect.size.y - 64.0))
	var right_page := Rect2(Vector2(spine_x + 12.0, page_rect.position.y + 48.0), Vector2(page_rect.size.x * 0.5 - 32.0, page_rect.size.y - 64.0))
	var entry: Dictionary = nav.current_entry(entries)
	if entry.is_empty():
		if JournalNavData.is_text_section(str(nav.section)):
			var empty_lines := Array(wrap_text.call("Nothing written here yet.", left_page.size.x, font_size_value, 3))
			for line_index in range(empty_lines.size()):
				canvas.draw_string(font, Vector2(left_page.position.x, left_page.position.y + 30.0 + float(line_index) * 18.0), str(empty_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_value, steel_dark)
			return hits
		hits.append_array(_draw_journal_section_grid(canvas, left_page, right_page, nav, entries, panel_border, steel_dark, tape_shade, font_size_card_value, font_size_card_meta, wrap_text, draw_unread_badge, draw_entry_preview))
		return hits
	match str(entry.get("subject_kind", "")):
		"logbook":
			_draw_journal_logbook_page(canvas, left_page, right_page, entry, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text, draw_unread_badge)
			return hits
		"manual":
			hits.append_array(_draw_journal_manual_page(canvas, left_page, right_page, entry, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text))
			_draw_journal_note(canvas, page_rect, nav, font_size_card_meta)
			return hits
		"goals":
			_draw_journal_goals_page(canvas, left_page, right_page, entry, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text)
			hits.append_array(_draw_journal_chip_line(canvas, Vector2(left_page.position.x, left_page.end.y - 84.0), left_page.end.x, "ABOUT", Array(entry.get("see", [])), panel_border, steel_dark, tape_shade, font_size_card_meta))
			_draw_journal_note(canvas, page_rect, nav, font_size_card_meta)
			return hits
		"now":
			hits.append_array(_draw_journal_now_page(canvas, left_page, right_page, entry, entries, panel_border, steel_dark, tape_shade, accent_dim, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text))
			_draw_journal_note(canvas, page_rect, nav, font_size_card_meta)
			return hits
	# A subject page.
	hits.append_array(_draw_journal_subject_page(canvas, left_page, right_page, nav, entry, can_copy, panel_border, steel_dark, tape_shade, font_size_banner, font_size_card_value, font_size_card_meta, wrap_text, draw_outlined_text, draw_entry_preview))
	_draw_journal_note(canvas, page_rect, nav, font_size_card_meta)
	return hits

## One line under the pages for what a click could not do (an unknown link).
static func _draw_journal_note(canvas: Control, page_rect: Rect2, nav: RefCounted, font_size_card_meta: int) -> void:
	if not str(nav.note).is_empty():
		canvas.draw_string(ThemeDB.fallback_font, Vector2(page_rect.position.x, page_rect.end.y - 8.0), str(nav.note), HORIZONTAL_ALIGNMENT_CENTER, page_rect.size.x, font_size_card_meta + 3, JN_OCHRE)

## LABEL chip chip chip..., wrapping; returns the hits.
static func _draw_journal_chip_line(canvas: Control, origin: Vector2, right_edge: float, label: String, links: Array, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_card_meta: int, max_lines: int = 3) -> Array:
	var hits: Array = []
	if links.is_empty():
		return hits
	var font := ThemeDB.fallback_font
	var label_w := 0.0
	if not label.is_empty():
		canvas.draw_string(font, Vector2(origin.x, origin.y + 13.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_meta + 2, tape_shade)
		label_w = 72.0
	var x := origin.x + label_w
	var y := origin.y
	var lines := 1
	for link_variant in links:
		var link: Dictionary = Dictionary(link_variant)
		var width := _journal_chip_width(link, font_size_card_meta + 3)
		if x + width > right_edge - 4.0 and x > origin.x + label_w:
			lines += 1
			if lines > max_lines:
				break
			x = origin.x + label_w
			y += 22.0
		var chip := draw_journal_chip(canvas, Vector2(x, y), link, steel_dark, panel_border, font_size_card_meta + 3)
		hits.append(_journal_link_hit(chip, link))
		x = chip.end.x + 6.0
	return hits

static func _journal_chip_width(link: Dictionary, font_size: int) -> float:
	var font := ThemeDB.fallback_font
	if not bool(link.get("known", false)):
		return 6.0 + font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 6.0
	return 6.0 + 17.0 + font.get_string_size(str(link.get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 6.0 + 24.0

## NOW: the current goal and what it is about, what is being studied; NEW
## pages, what can be made now, what can be studied now - all as links.
static func _draw_journal_now_page(canvas: Control, left_page: Rect2, right_page: Rect2, entry: Dictionary, entries: Array, panel_border: Color, steel_dark: Color, tape_shade: Color, accent_dim: Color, font_size_banner: int, font_size_card_value: int, font_size_card_meta: int, wrap_text: Callable, draw_outlined_text: Callable) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	var goals_entry := {}
	var new_links: Array = []
	var make_links: Array = []
	var study_links: Array = []
	var studying: Array = []
	for other_variant in entries:
		var other: Dictionary = Dictionary(other_variant)
		var kind := str(other.get("subject_kind", ""))
		if kind == "goals":
			goals_entry = other
			continue
		if kind in ["now", "manual", "logbook"] or bool(other.get("locked", false)):
			continue
		var link := {"key": str(other.get("subject_key", "")), "label": str(other.get("title", "")).to_upper(), "known": true, "kind": kind}
		if bool(other.get("unread", false)):
			new_links.append(link)
		for row in Array(other.get("make_it", [])):
			if bool(Dictionary(row).get("ready", false)):
				make_links.append(link)
				break
		var study: Dictionary = Dictionary(other.get("study", {}))
		if int(study.get("steps", 0)) > 0 and not bool(study.get("done", false)):
			studying.append({"link": link, "study": study})
		elif bool(other.get("on_table", false)) and int(study.get("unlearned", 0)) > 0:
			study_links.append(link)
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), "NOW", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
	var y := left_page.position.y + 30.0
	if not goals_entry.is_empty():
		var goals: Array = Array(goals_entry.get("goals", []))
		var goal_index := int(goals_entry.get("goal_index", 0))
		var box := Rect2(Vector2(left_page.position.x, y), Vector2(left_page.size.x - 8.0, 150.0))
		canvas.draw_rect(box, JN_PANEL)
		if goal_index < goals.size():
			var goal: Dictionary = Dictionary(goals[goal_index])
			canvas.draw_string(font, Vector2(box.position.x + 10.0, box.position.y + 16.0), "GOAL  %d / %d" % [goal_index + 1, goals.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_meta + 2, tape_shade)
			canvas.draw_string(font, Vector2(box.position.x + 10.0, box.position.y + 34.0), str(goal.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 20.0, font_size_card_value + 4, steel_dark)
			var how_lines := Array(wrap_text.call(str(goal.get("how", "")), box.size.x - 20.0, font_size_card_meta + 3, 5))
			for line_index in range(how_lines.size()):
				canvas.draw_string(font, Vector2(box.position.x + 10.0, box.position.y + 52.0 + float(line_index) * 13.0), str(how_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 20.0, font_size_card_meta + 3, steel_dark)
			var next_titles: Array = []
			for next_index in range(goal_index + 1, mini(goal_index + 3, goals.size())):
				next_titles.append(str(Dictionary(goals[next_index]).get("title", "")))
			if not next_titles.is_empty():
				canvas.draw_string(font, Vector2(box.position.x + 10.0, box.end.y - 10.0), "NEXT: " + "  ·  ".join(next_titles), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 20.0, font_size_card_meta + 2, tape_shade)
		else:
			canvas.draw_string(font, Vector2(box.position.x + 10.0, box.position.y + 34.0), "Every goal is done.", HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 20.0, font_size_card_value + 2, steel_dark)
		var all_goals := Rect2(Vector2(box.end.x - 78.0, box.position.y + 6.0), Vector2(72.0, 18.0))
		_draw_journal_button(canvas, all_goals, "ALL GOALS", panel_border, steel_dark, font_size_card_meta + 2)
		hits.append({"rect": all_goals, "action": "tab", "arg": "goals"})
		y = box.end.y + 8.0
		hits.append_array(_draw_journal_chip_line(canvas, Vector2(left_page.position.x, y), left_page.end.x, "ABOUT", Array(entry.get("goal_see", [])), panel_border, steel_dark, tape_shade, font_size_card_meta, 2))
		y += 52.0
	else:
		var hint := Array(wrap_text.call("No shelter in this deployment. The LOG holds what happened; the sections hold what is known.", left_page.size.x - 8.0, font_size_card_value + 1, 4))
		for line in hint:
			canvas.draw_string(font, Vector2(left_page.position.x, y + 12.0), str(line), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x - 8.0, font_size_card_value + 1, steel_dark)
			y += 16.0
		y += 16.0
	canvas.draw_string(font, Vector2(left_page.position.x, y + 12.0), "STUDYING", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_value + 2, accent_dim)
	y += 20.0
	if studying.is_empty():
		canvas.draw_string(font, Vector2(left_page.position.x, y + 12.0), "Nothing. Put the operator and a card on the JOURNAL.", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x - 8.0, font_size_card_meta + 3, tape_shade)
	for item in studying.slice(0, 4):
		var study: Dictionary = Dictionary(Dictionary(item).get("study", {}))
		var chip := draw_journal_chip(canvas, Vector2(left_page.position.x, y), Dictionary(Dictionary(item).get("link", {})), steel_dark, panel_border, font_size_card_meta + 3)
		hits.append(_journal_link_hit(chip, Dictionary(Dictionary(item).get("link", {}))))
		canvas.draw_string(font, Vector2(chip.end.x + 8.0, y + 13.0), "%d / %d steps" % [int(study.get("steps", 0)), int(study.get("steps_needed", 1))], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_meta + 3, steel_dark)
		y += 24.0
	# Right page: NEW, CAN MAKE NOW, CAN STUDY NOW.
	var ry := right_page.position.y
	for block in [["NEW", new_links, "Nothing new since you last read."], ["CAN MAKE NOW", make_links, "Nothing you know how to make has all its parts on the table."], ["CAN STUDY NOW", study_links, "No card on the table has recipes left to learn."]]:
		draw_outlined_text.call(Vector2(right_page.position.x, ry + 18.0), str(block[0]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
		ry += 30.0
		var links: Array = Array(block[1])
		if links.is_empty():
			canvas.draw_string(font, Vector2(right_page.position.x, ry + 12.0), str(block[2]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 8.0, font_size_card_meta + 3, tape_shade)
			ry += 28.0
			continue
		hits.append_array(_draw_journal_chip_line(canvas, Vector2(right_page.position.x, ry), right_page.end.x, "", links, panel_border, steel_dark, tape_shade, font_size_card_meta, 5))
		ry += 22.0 * minf(5.0, ceilf(float(links.size()) / 3.0)) + 14.0
	return hits

## A subject's spread. Left: name, picture, notes, its links, the STUDY strip.
## Right: MAKE IT and USED IN as rows of chips (several per page).
static func _draw_journal_subject_page(canvas: Control, left_page: Rect2, right_page: Rect2, nav: RefCounted, entry: Dictionary, can_copy: bool, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_banner: int, font_size_card_value: int, font_size_card_meta: int, wrap_text: Callable, draw_outlined_text: Callable, draw_entry_preview: Callable) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	draw_outlined_text.call(Vector2(left_page.position.x, left_page.position.y + 4.0), str(entry.get("title", "ENTRY")), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x - 20.0, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
	if bool(entry.get("unread", false)):
		canvas.draw_circle(Vector2(left_page.end.x - 12.0, left_page.position.y + 2.0), 5.0, Color("#D56E0C"))
	var is_operator := str(entry.get("subject_kind", "")) == "operator"
	var preview_size := Vector2(100.0, 122.0)
	var preview_rect := Rect2(Vector2(left_page.position.x, left_page.position.y + 26.0), preview_size)
	_draw_card_scaled(canvas, draw_entry_preview, preview_rect, entry)
	# Description beside the picture, notes below it.
	var text_x := preview_rect.end.x + 12.0
	var text_w := left_page.end.x - text_x - 6.0
	var desc_lines := Array(wrap_text.call(str(entry.get("description", "")), text_w, font_size_card_meta + 3, 8))
	for line_index in range(desc_lines.size()):
		canvas.draw_string(font, Vector2(text_x, preview_rect.position.y + 10.0 + float(line_index) * 13.0), str(desc_lines[line_index]), HORIZONTAL_ALIGNMENT_LEFT, text_w, font_size_card_meta + 3, steel_dark)
	var y := preview_rect.end.y + 16.0
	var subject_kind := str(entry.get("subject_kind", ""))
	var place_like := subject_kind in ["location", "enemy"]
	for section_variant in Array(entry.get("notes_sections", [])):
		var section: Dictionary = Dictionary(section_variant)
		# Places say what they yield and who lives there as links now.
		if place_like and str(section.get("title", "")).to_upper() in ["EXTRACTS", "THREATS"]:
			continue
		canvas.draw_string(font, Vector2(left_page.position.x, y), str(section.get("title", "")).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_meta + 2, tape_shade)
		y += 12.0
		for line in Array(wrap_text.call(str(section.get("text", "")), left_page.size.x - 8.0, font_size_card_meta + 3, 4)):
			canvas.draw_string(font, Vector2(left_page.position.x, y), str(line), HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x - 8.0, font_size_card_meta + 3, steel_dark)
			y += 12.0
		y += 4.0
	# Links (where it is found, who drops it, the goal that needs it).
	var links: Dictionary = Dictionary(entry.get("links", {}))
	var study_top := left_page.end.y - 52.0
	var left_links := ["GOAL", "MANUAL"] if place_like else ["GOAL", "FOUND AT", "DROPPED BY", "MANUAL"]
	for link_name in left_links:
		if not links.has(link_name):
			continue
		if y > study_top - 24.0:
			break
		y += 4.0
		canvas.draw_string(font, Vector2(left_page.position.x, y + 9.0), link_name, HORIZONTAL_ALIGNMENT_LEFT, 70.0, font_size_card_meta + 2, tape_shade)
		var chip_x := left_page.position.x + 72.0
		for link_variant in Array(links[link_name]):
			var link: Dictionary = Dictionary(link_variant)
			var chip := draw_journal_chip(canvas, Vector2(chip_x, y), link, steel_dark, panel_border, font_size_card_meta + 3)
			if chip.end.x > left_page.end.x - 4.0:
				# Next line.
				canvas.draw_rect(chip.grow(1.0), JOURNAL_PAPER)
				y += 22.0
				chip_x = left_page.position.x + 72.0
				if y > study_top - 20.0:
					break
				chip = draw_journal_chip(canvas, Vector2(chip_x, y), link, steel_dark, panel_border, font_size_card_meta + 3)
			hits.append(_journal_link_hit(chip, link))
			chip_x = chip.end.x + 6.0
		y += 22.0
	if not is_operator:
		_draw_journal_study_strip(canvas, left_page, Dictionary(entry.get("study", {})), panel_border, steel_dark, tape_shade, font_size_card_value, font_size_card_meta)
	if is_operator:
		draw_outlined_text.call(Vector2(right_page.position.x, right_page.position.y + 4.0), "IN MEMORY", HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
		var epitaph := Array(wrap_text.call(str(entry.get("description", "")), right_page.size.x - 16.0, font_size_card_value + 1, 10))
		for line_index in range(epitaph.size()):
			canvas.draw_string(font, Vector2(right_page.position.x, right_page.position.y + 44.0 + float(line_index) * 18.0), str(epitaph[line_index]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 16.0, font_size_card_value + 1, steel_dark)
		return hits
	if place_like:
		# Right page: what a place yields and who is there; what a creature
		# drops and where it is seen.
		var ry := right_page.position.y
		var blocks := [["YIELDS", "WHAT IT YIELDS"], ["DANGERS", "WHO LIVES THERE"]] if subject_kind == "location" else [["DROPS", "WHAT IT DROPS"], ["SEEN AT", "WHERE IT IS SEEN"]]
		for block in blocks:
			draw_outlined_text.call(Vector2(right_page.position.x, ry + 18.0), str(block[1]), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
			ry += 30.0
			var block_links: Array = Array(links.get(str(block[0]), []))
			if block_links.is_empty():
				canvas.draw_string(font, Vector2(right_page.position.x, ry + 12.0), "Nothing known.", HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_card_meta + 3, tape_shade)
				ry += 30.0
				continue
			hits.append_array(_draw_journal_chip_line(canvas, Vector2(right_page.position.x, ry), right_page.end.x, "", block_links, panel_border, steel_dark, tape_shade, font_size_card_meta, 4))
			ry += 22.0 * ceilf(float(block_links.size()) / 4.0) + 18.0
		return hits
	hits.append_array(_draw_journal_recipe_rows(canvas, right_page, nav, entry, can_copy, panel_border, steel_dark, tape_shade, font_size_banner, font_size_card_value, font_size_card_meta, draw_outlined_text))
	return hits

const JOURNAL_ROW_HEIGHT := 50.0

## MAKE IT then USED IN: one row per learned recipe, paged with < >.
static func _draw_journal_recipe_rows(canvas: Control, right_page: Rect2, nav: RefCounted, entry: Dictionary, can_copy: bool, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_banner: int, font_size_card_value: int, font_size_card_meta: int, draw_outlined_text: Callable) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	var lines: Array = []
	var make_it: Array = Array(entry.get("make_it", []))
	var used_in: Array = Array(entry.get("used_in", []))
	lines.append({"header": "MAKE IT", "count": make_it.size()})
	if make_it.is_empty():
		lines.append({"note": "No recipe makes it that you know. It is found or dropped."})
	for row in make_it:
		lines.append({"row": row})
	lines.append({"header": "USED IN", "count": used_in.size()})
	if used_in.is_empty():
		lines.append({"note": "Not used in any recipe you know."})
	for row in used_in:
		lines.append({"row": row})
	var unlearned := int(entry.get("unlearned_recipes", 0))
	if unlearned > 0:
		lines.append({"note": "%d more recipe%s to learn: study it or its ingredients at the JOURNAL." % [unlearned, "" if unlearned == 1 else "s"]})
	# Paging by height.
	var pages: Array = [[]]
	var used := 0.0
	var room := right_page.size.y - 30.0
	for line in lines:
		var h := JOURNAL_ROW_HEIGHT if Dictionary(line).has("row") else (26.0 if Dictionary(line).has("header") else 30.0)
		if used + h > room and not Array(pages[-1]).is_empty():
			pages.append([])
			used = 0.0
		Array(pages[-1]).append(line)
		used += h
	var page_index := clampi(int(nav.sub), 0, pages.size() - 1)
	nav.sub = page_index
	var y := right_page.position.y
	for line_variant in Array(pages[page_index]):
		var line: Dictionary = Dictionary(line_variant)
		if line.has("header"):
			draw_outlined_text.call(Vector2(right_page.position.x, y + 18.0), "%s (%d)" % [str(line.get("header", "")), int(line.get("count", 0))], HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x, font_size_banner, steel_dark, JOURNAL_PAPER_HI)
			y += 26.0
		elif line.has("note"):
			canvas.draw_string(font, Vector2(right_page.position.x, y + 14.0), str(line.get("note", "")), HORIZONTAL_ALIGNMENT_LEFT, right_page.size.x - 8.0, font_size_card_meta + 3, tape_shade)
			y += 30.0
		else:
			hits.append_array(_draw_journal_recipe_row(canvas, Rect2(Vector2(right_page.position.x, y), Vector2(right_page.size.x - 6.0, JOURNAL_ROW_HEIGHT - 6.0)), Dictionary(line.get("row", {})), can_copy, panel_border, steel_dark, tape_shade, font_size_card_meta))
			y += JOURNAL_ROW_HEIGHT
	if pages.size() > 1:
		var pager_y := right_page.end.y - 22.0
		if page_index > 0:
			var prev_rect := Rect2(Vector2(right_page.position.x, pager_y), Vector2(24.0, 18.0))
			_draw_journal_button(canvas, prev_rect, "<", panel_border, steel_dark, font_size_card_value + 2)
			hits.append({"rect": prev_rect, "action": "recipe_prev", "arg": null})
		if page_index < pages.size() - 1:
			var next_rect := Rect2(Vector2(right_page.end.x - 30.0, pager_y), Vector2(24.0, 18.0))
			_draw_journal_button(canvas, next_rect, ">", panel_border, steel_dark, font_size_card_value + 2)
			hits.append({"rect": next_rect, "action": "recipe_next", "arg": null})
		canvas.draw_string(font, Vector2(right_page.position.x, pager_y + 13.0), "RECIPES %d / %d" % [page_index + 1, pages.size()], HORIZONTAL_ALIGNMENT_CENTER, right_page.size.x - 6.0, font_size_card_meta + 2, steel_dark)
	return hits

static func _draw_journal_recipe_row(canvas: Control, rect: Rect2, row: Dictionary, can_copy: bool, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_card_meta: int) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	var ready := bool(row.get("ready", false))
	canvas.draw_rect(rect, (JN_PANEL if not ready else Color(JN_OCHRE, 0.16)))
	var chip_size := font_size_card_meta + 3
	var result_link := {"key": str(row.get("result_key", "")), "label": str(row.get("result", "")), "known": bool(row.get("result_known", false))}
	var chip := draw_journal_chip(canvas, rect.position + Vector2(5.0, 4.0), result_link, steel_dark, panel_border, chip_size, true)
	hits.append(_journal_link_hit(chip, result_link))
	var x := chip.end.x + 4.0
	canvas.draw_string(font, Vector2(x, rect.position.y + 17.0), "=", HORIZONTAL_ALIGNMENT_LEFT, -1, chip_size + 1, steel_dark)
	x += 12.0
	var station_links: Array = []
	for part_variant in Array(row.get("parts", [])):
		var part: Dictionary = Dictionary(part_variant)
		if bool(part.get("station", false)):
			station_links.append(part)
			continue
		var part_chip := draw_journal_chip(canvas, Vector2(x, rect.position.y + 4.0), part, steel_dark, panel_border, chip_size)
		if part_chip.end.x > rect.end.x - 4.0:
			canvas.draw_rect(part_chip.grow(1.0), JN_PANEL)
			canvas.draw_string(font, Vector2(rect.end.x - 18.0, rect.position.y + 17.0), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, chip_size, steel_dark)
			break
		hits.append(_journal_link_hit(part_chip, part))
		x = part_chip.end.x + 4.0
	# Second line: where it is made, what is missing, COPY.
	var y2 := rect.position.y + 25.0
	x = rect.position.x + 5.0
	if not station_links.is_empty():
		canvas.draw_string(font, Vector2(x, y2 + 12.0), "AT", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_meta + 2, tape_shade)
		x += 16.0
		for station in station_links:
			var station_chip := draw_journal_chip(canvas, Vector2(x, y2), Dictionary(station), steel_dark, panel_border, chip_size)
			hits.append(_journal_link_hit(station_chip, Dictionary(station)))
			x = station_chip.end.x + 4.0
	var missing: Array = Array(row.get("missing", []))
	var copy_rect := Rect2(Vector2(rect.end.x - 62.0, y2), Vector2(58.0, 17.0))
	if not missing.is_empty():
		canvas.draw_string(font, Vector2(x + 4.0, y2 + 12.0), "missing: " + ", ".join(missing), HORIZONTAL_ALIGNMENT_LEFT, copy_rect.position.x - x - 8.0, font_size_card_meta + 2, JN_OCHRE)
	if not bool(row.get("copyable", false)):
		canvas.draw_string(font, Vector2(copy_rect.position.x - 4.0, y2 + 12.0), "needs ?", HORIZONTAL_ALIGNMENT_RIGHT, copy_rect.size.x + 4.0, font_size_card_meta + 2, tape_shade)
	elif can_copy:
		canvas.draw_rect(copy_rect, JN_OCHRE)
		canvas.draw_rect(copy_rect, panel_border, false, 1.0)
		canvas.draw_string(font, Vector2(copy_rect.position.x, copy_rect.position.y + 12.0), "COPY", HORIZONTAL_ALIGNMENT_CENTER, copy_rect.size.x, font_size_card_meta + 3, steel_dark)
		hits.append({"rect": copy_rect, "action": "copy", "arg": Dictionary(row.get("recipe", {}))})
	else:
		canvas.draw_string(font, Vector2(copy_rect.position.x - 30.0, y2 + 12.0), "copy at the shelter", HORIZONTAL_ALIGNMENT_RIGHT, copy_rect.size.x + 30.0, font_size_card_meta + 2, tape_shade)
	return hits

static func _journal_link_hit(rect: Rect2, link: Dictionary) -> Dictionary:
	if bool(link.get("known", false)):
		return {"rect": rect, "action": "open", "arg": str(link.get("key", ""))}
	return {"rect": rect, "action": "unknown", "arg": str(link.get("kind", ""))}

## A link: a chip with the subject's small picture and its name, underlined in
## ochre. Unknown: a grey dashed chip with "?". have/need as "1/2" (red when
## short). Returns the chip's rect.
static func draw_journal_chip(canvas: Control, origin: Vector2, link: Dictionary, ink: Color, border: Color, font_size: int, bold: bool = false) -> Rect2:
	var font := ThemeDB.fallback_font
	var known := bool(link.get("known", false))
	var label := str(link.get("label", "")) if known else "?"
	var need := int(link.get("need", 0))
	var have := int(link.get("have", -1))
	var count_text := ""
	if known and str(link.get("kind", "")) == "material" and need > 0:
		count_text = " %d/%d" % [maxi(have, 0), need] if have >= 0 else " x%d" % need
	var icon_w := 14.0 if known else 0.0
	var text_w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var count_w := font.get_string_size(count_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var rect := Rect2(origin, Vector2(6.0 + icon_w + (3.0 if known else 0.0) + text_w + count_w + 6.0, 18.0))
	if known:
		canvas.draw_rect(rect, (JOURNAL_PAPER if not bold else Color(JN_OCHRE, 0.16)))
		canvas.draw_rect(rect, Color(border, 0.7), false, 1.0)
		var texture := _journal_subject_texture(str(link.get("key", "")))
		var icon := Rect2(rect.position + Vector2(4.0, 2.0), Vector2(14.0, 14.0))
		if texture != null:
			WorkshopArtData.draw_texture_fit(canvas, texture, icon, 0.0)
		canvas.draw_string(font, Vector2(icon.end.x + 3.0, rect.position.y + 13.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
		canvas.draw_line(Vector2(icon.end.x + 3.0, rect.end.y - 3.0), Vector2(icon.end.x + 3.0 + text_w, rect.end.y - 3.0), JOURNAL_OCHRE, 1.0)
		if not count_text.is_empty():
			var short := have >= 0 and have < need
			canvas.draw_string(font, Vector2(icon.end.x + 3.0 + text_w, rect.position.y + 13.0), count_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, JN_OCHRE if short else Color(ink, 0.7))
	else:
		var grey := Color(ink, 0.4)
		var x := rect.position.x
		while x < rect.end.x:
			canvas.draw_line(Vector2(x, rect.position.y), Vector2(minf(x + 3.0, rect.end.x), rect.position.y), grey, 1.0)
			canvas.draw_line(Vector2(x, rect.end.y), Vector2(minf(x + 3.0, rect.end.x), rect.end.y), grey, 1.0)
			x += 6.0
		canvas.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), grey, 1.0)
		canvas.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, grey, 1.0)
		canvas.draw_string(font, Vector2(rect.position.x + 6.0, rect.position.y + 13.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, grey)
	return rect

## The small picture for a subject key ("material_metal", "location_pond"...).
static func _journal_subject_texture(subject_key: String) -> Texture2D:
	var cut := subject_key.find("_")
	if cut == -1:
		return null
	var kind := subject_key.substr(0, cut)
	var type := subject_key.substr(cut + 1)
	match kind:
		"material":
			return WorkshopArtData._get_material_texture(type)
		"location":
			return WorkshopArtData.get_location_texture(type)
		"equipment":
			return WorkshopArtData._get_equipment_texture(type)
		"drone":
			return WorkshopArtData._get_drone_texture(type)
		"machine":
			return WorkshopArtData._get_machine_texture(type)
		"enemy":
			return WorkshopArtData._get_enemy_texture(type)
		"mechanism", "structure":
			return WorkshopArtData._get_crafted_texture(type)
	return WorkshopArtData.get_journal_category_texture(kind)

## A card drawn smaller (a thumbnail, a page picture): drawn at full card size
## and scaled down, so its layout (fixed pixel sizes) stays exact.
const FULL_CARD := Vector2(128.0, 156.0)
static func _draw_card_scaled(canvas: Control, draw_entry_preview: Callable, rect: Rect2, entry: Dictionary) -> void:
	var scale := minf(rect.size.x / FULL_CARD.x, rect.size.y / FULL_CARD.y)
	var origin := rect.position + (rect.size - FULL_CARD * scale) * 0.5
	canvas.draw_set_transform(origin, 0.0, Vector2(scale, scale))
	draw_entry_preview.call(Rect2(Vector2.ZERO, FULL_CARD), entry)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _draw_journal_button(canvas: Control, rect: Rect2, label: String, panel_border: Color, _ink: Color, font_size: int) -> void:
	canvas.draw_rect(rect, JOURNAL_TAB_IDLE)
	canvas.draw_rect(rect, panel_border, false, 1.0)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, rect.position.y + rect.size.y * 0.5 + float(font_size) * 0.36), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, JN_CREAM)

static func _draw_journal_tab_label(canvas: Control, tab: Rect2, spec: Dictionary, entries: Array, ink: Color, font_size_card_value: int, font_size_card_meta: int) -> void:
	var font := ThemeDB.fallback_font
	var section_id := str(spec.get("id", ""))
	var label := str(spec.get("label", section_id.to_upper()))
	var has_count := not JournalNavData.is_text_section(section_id)
	var label_y := tab.position.y + tab.size.y * 0.5 + (0.0 if has_count else 4.0)
	canvas.draw_string(font, Vector2(tab.position.x + 8.0, label_y), label, HORIZONTAL_ALIGNMENT_LEFT, tab.size.x - 14.0, font_size_card_value + 1, ink)
	if has_count:
		var known := JournalNavData.readable_entries(entries, section_id).size()
		var total := JournalNavData.section_entries(entries, section_id).size()
		canvas.draw_string(font, Vector2(tab.position.x + 8.0, label_y + 12.0), "%d / %d" % [known, total], HORIZONTAL_ALIGNMENT_LEFT, tab.size.x - 14.0, font_size_card_meta + 2, Color(ink, 0.65))
	if JournalNavData.section_unread(entries, section_id):
		canvas.draw_circle(Vector2(tab.end.x - 10.0, tab.position.y + 9.0), 4.0, Color("#D56E0C"))

## A section's subjects as card thumbnails: known ones open their page, unknown
## ones are "?" tiles with no page.
static func _draw_journal_section_grid(canvas: Control, left_page: Rect2, right_page: Rect2, nav: RefCounted, entries: Array, panel_border: Color, steel_dark: Color, tape_shade: Color, font_size_card_value: int, font_size_card_meta: int, wrap_text: Callable, draw_unread_badge: Callable, draw_entry_preview: Callable) -> Array:
	var hits: Array = []
	var font := ThemeDB.fallback_font
	# Filters: ALL / NEW / CAN MAKE.
	var filter_x := left_page.position.x
	for filter_spec in [["all", "ALL"], ["new", "NEW"], ["make", "CAN MAKE"]]:
		var label := str(filter_spec[1])
		var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size_card_meta + 3).x + 16.0
		var filter_rect := Rect2(Vector2(filter_x, left_page.position.y), Vector2(width, 18.0))
		var active := str(nav.filter) == str(filter_spec[0])
		canvas.draw_rect(filter_rect, JN_NAVY if active else JOURNAL_TAB_IDLE)
		canvas.draw_rect(filter_rect, panel_border, false, 1.0)
		canvas.draw_string(font, Vector2(filter_rect.position.x, filter_rect.position.y + 13.0), label, HORIZONTAL_ALIGNMENT_CENTER, filter_rect.size.x, font_size_card_meta + 3, JN_CREAM)
		hits.append({"rect": filter_rect, "action": "filter", "arg": str(filter_spec[0])})
		filter_x = filter_rect.end.x + 6.0
	left_page = Rect2(left_page.position + Vector2(0.0, 26.0), left_page.size - Vector2(0.0, 26.0))
	right_page = Rect2(right_page.position + Vector2(0.0, 26.0), right_page.size - Vector2(0.0, 26.0))
	var all: Array = JournalNavData.grid_entries(entries, str(nav.section))
	if str(nav.filter) != "all":
		var filtered: Array = []
		for candidate in all:
			var page_entry: Dictionary = Dictionary(candidate)
			if bool(page_entry.get("locked", false)):
				continue
			if str(nav.filter) == "new" and bool(page_entry.get("unread", false)):
				filtered.append(candidate)
			elif str(nav.filter) == "make":
				for row in Array(page_entry.get("make_it", [])):
					if bool(Dictionary(row).get("ready", false)):
						filtered.append(candidate)
						break
		all = filtered
	var sheet := clampi(int(nav.sub), 0, maxi(nav.grid_sheet_count(entries) - 1, 0))
	var per_page := JournalNavData.GRID_COLUMNS * JournalNavData.GRID_ROWS
	var start := sheet * JournalNavData.GRID_PER_SHEET
	var gap := 10.0
	for slot in range(JournalNavData.GRID_PER_SHEET):
		var index := start + slot
		if index >= all.size():
			break
		var entry: Dictionary = Dictionary(all[index])
		var page: Rect2 = left_page if slot < per_page else right_page
		var local := slot % per_page
		var column := local % JournalNavData.GRID_COLUMNS
		var row := floori(float(local) / float(JournalNavData.GRID_COLUMNS))
		var cell_w := (page.size.x - gap * float(JournalNavData.GRID_COLUMNS - 1)) / float(JournalNavData.GRID_COLUMNS)
		var cell_h := (page.size.y - 8.0) / float(JournalNavData.GRID_ROWS)
		var cell := Rect2(Vector2(page.position.x + float(column) * (cell_w + gap), page.position.y + 4.0 + float(row) * cell_h), Vector2(cell_w, cell_h - 6.0))
		var card_h := minf(cell.size.y - 30.0, cell.size.x * 156.0 / 128.0)
		var card_w := card_h * 128.0 / 156.0
		var card_rect := Rect2(Vector2(cell.position.x + (cell.size.x - card_w) * 0.5, cell.position.y), Vector2(card_w, card_h))
		var locked := bool(entry.get("locked", false))
		if locked:
			canvas.draw_rect(card_rect, JN_PANEL)
			canvas.draw_rect(card_rect, Color(panel_border, 0.5), false, 1.0)
			canvas.draw_string(font, Vector2(card_rect.position.x, card_rect.get_center().y + 12.0), "?", HORIZONTAL_ALIGNMENT_CENTER, card_rect.size.x, 34, Color(steel_dark, 0.35))
			continue
		_draw_card_scaled(canvas, draw_entry_preview, card_rect, entry)
		var name_lines := Array(wrap_text.call(str(entry.get("title", "")).to_upper(), cell.size.x, font_size_card_meta + 3, 2))
		for line_index in range(name_lines.size()):
			canvas.draw_string(font, Vector2(cell.position.x, card_rect.end.y + 13.0 + float(line_index) * 11.0), str(name_lines[line_index]), HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, font_size_card_meta + 3, steel_dark)
		if bool(entry.get("unread", false)):
			canvas.draw_circle(Vector2(card_rect.end.x - 4.0, card_rect.position.y + 4.0), 5.0, Color("#D56E0C"))
			canvas.draw_arc(Vector2(card_rect.end.x - 4.0, card_rect.position.y + 4.0), 5.0, 0.0, TAU, 12, steel_dark, 1.0)
		hits.append({"rect": Rect2(cell.position, Vector2(cell.size.x, card_h + 30.0)), "action": "open", "arg": str(entry.get("subject_key", ""))})
	if all.is_empty():
		canvas.draw_string(font, Vector2(left_page.position.x, left_page.position.y + 30.0), "Nothing here yet." if str(nav.filter) == "all" else "Nothing matches.", HORIZONTAL_ALIGNMENT_LEFT, left_page.size.x, font_size_card_value + 2, tape_shade)
	return hits

## What a click on the book does to the place in it. Returns {"close": bool,
## "copy": recipe or {}} for what the host itself must do.
static func apply_journal_hit(nav: RefCounted, hit: Dictionary, entries: Array) -> Dictionary:
	var outcome := {"close": false, "copy": {}}
	nav.note = ""
	match str(hit.get("action", "")):
		"unknown":
			var kind_name := str(hit.get("arg", "")).replace("_", " ").to_upper()
			nav.note = "UNKNOWN %s: hold one to know it." % (kind_name if not kind_name.is_empty() else "SUBJECT")
		"close":
			outcome["close"] = true
		"back":
			nav.back()
		"prev":
			nav.step(entries, -1)
		"next":
			nav.step(entries, 1)
		"tab":
			nav.open_section(str(hit.get("arg", "")))
		"open":
			nav.open_subject(entries, str(hit.get("arg", "")))
		"filter":
			nav.filter = str(hit.get("arg", "all"))
			nav.sub = 0
		"recipe_prev":
			nav.sub = maxi(int(nav.sub) - 1, 0)
		"recipe_next":
			nav.sub = int(nav.sub) + 1
		"copy":
			outcome["copy"] = Dictionary(hit.get("arg", {}))
	return outcome

static func journal_hit_at(hits: Array, point: Vector2) -> Dictionary:
	for index in range(hits.size() - 1, -1, -1):
		var hit: Dictionary = Dictionary(hits[index])
		if Rect2(hit.get("rect", Rect2())).has_point(point):
			return hit
	return {}
