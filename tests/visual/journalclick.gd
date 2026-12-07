extends SceneTree
var ws
var GS
var shot_dir := OS.get_environment("SHOT_DIR")
var shot_n := 20
func _find(node):
	if node.has_method("_collect_stack_followers"): return node
	for c in node.get_children():
		var r = _find(c)
		if r: return r
	return null
func shot(label: String) -> void:
	ws.queue_redraw()
	await process_frame
	await process_frame
	shot_n += 1
	var path := "%s/%02d_%s.png" % [shot_dir, shot_n, label]
	root.get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path)
func cards() -> Array:
	return ws._get_table_visual_cards(ws._rect_in_root(ws.map_region))
func find_card(kind: String, type: String = "", label: String = "") -> Dictionary:
	for c in cards():
		if str(c.get("kind")) != kind: continue
		if not type.is_empty() and str(Dictionary(c.get("card_data", {})).get("type", "")) != type: continue
		if not label.is_empty() and str(c.get("label", "")) != label: continue
		return c
	return {}
func drag(card: Dictionary, to_point: Vector2, what: String) -> void:
	if card.is_empty():
		print("DRAG FAIL: no card for ", what); return
	var rect: Rect2 = card["rect"]
	var grab := Vector2(60, 70)
	var press := rect.position + grab
	ws._drag_candidate = ws.WorkshopTableControllerData.build_top_card_drag_state(press, card)
	ws._drag_start_root = press
	ws._drag_pickup_offset = grab
	var m := InputEventMouseMotion.new(); m.position = press + Vector2(30, 30); ws._input(m)
	m = InputEventMouseMotion.new(); m.position = to_point + grab; ws._input(m)
	var up := InputEventMouseButton.new(); up.button_index = MOUSE_BUTTON_LEFT; up.pressed = false; up.position = to_point + grab
	ws._input(up)
	print("DRAG ", what)
	await process_frame
func wait_game(seconds: float) -> void:
	await create_timer(seconds / Engine.time_scale, true, false, true).timeout
func dump_table(tag: String) -> void:
	var counts := {}
	for c in cards():
		var k := str(c.get("kind"))
		var t := str(Dictionary(c.get("card_data", {})).get("type", ""))
		var key := k if t.is_empty() else "%s:%s" % [k, t]
		counts[key] = int(counts.get(key, 0)) + 1
	print("TABLE[", tag, "] ", JSON.stringify(counts))
func bot_summary(i: int) -> String:
	var b: Dictionary = GS.bot_loadouts[i]
	return "status=%s power=%s tape=%s pos=%s" % [b.get("status", "?"), b.get("power", b.get("power_units", "?")), str(GS.get_bot_loaded_cartridge(i).get("label", "-")), b.get("position", "?")]
func bot_card(i: int) -> Dictionary:
	for c in cards():
		if str(c.get("kind")) == "bot" and int(c.get("bot_index", -1)) == i: return c
	return {}
func bot_state(i: int) -> String:
	var b: Dictionary = GS.bot_loadouts[i]
	var keys := ["status", "mission_status", "power", "outside", "available_in_workshop", "position", "facing", "terminal_status"]
	var parts := []
	for k in keys:
		if b.has(k): parts.append("%s=%s" % [k, b[k]])
	return " ".join(parts)
func frames(n: int) -> void:
	for i in n: await process_frame
func key_space() -> void:
	var k := InputEventKey.new(); k.keycode = KEY_SPACE; k.pressed = true
	ws._input(k)
func food() -> String:
	var parts := []
	for m in GS.material_cards:
		if str(m.get("type")) in ["dry_rations", "energy_bar", "bone"]:
			parts.append("%s=%d" % [m.get("type"), int(m.get("quantity", 0))])
	return ",".join(parts)
func op() -> String:
	return "energy=%d hp=%d status=%s" % [int(GS.operator_state.get("energy")), int(GS.operator_state.get("hp")), str(GS.operator_state.get("status"))]
func night(tag: String) -> void:
	var left: float = float(GS.get_day()) * GS.DAY_LENGTH_SECONDS - GS.get_run_clock() + 0.01
	for n in GS.advance_run_clock(left):
		ws._announce_night(n)
		print("NIGHT ", JSON.stringify(n))
	print(tag, " day=", GS.get_day(), " ", op(), " food=", food(), " dogs=", GS.dog_cards.size(), " days_left=", GS.count_food_for_days())
func click(p: Vector2) -> void:
	var down := InputEventMouseButton.new(); down.button_index = MOUSE_BUTTON_LEFT; down.pressed = true; down.position = p; down.global_position = p
	root.get_viewport().push_input(down)
	await frames(2)
	var up := InputEventMouseButton.new(); up.button_index = MOUSE_BUTTON_LEFT; up.pressed = false; up.position = p; up.global_position = p
	root.get_viewport().push_input(up)
	await frames(3)
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	GS = root.get_node("GameState")
	await frames(4)
	GS.deploy_new_run("lera")
	GS.save_programmed_cartridges()
	change_scene_to_file("res://scenes/main/Main.tscn")
	await frames(12)
	ws = current_scene
	var logs: Array = []
	root.get_node("EventBus").log_message.connect(func(m): logs.append(m))
	await wait_game(1.0)
	ws._open_journal_on("")
	await frames(3)
	# go to a section, then into a subject
	var tab_hit := {}
	for h in ws._journal_hits:
		if str(h.get("action")) == "tab" and str(h.get("arg")) != str(ws._journal_nav.section): tab_hit = h
	await click(Rect2(tab_hit.rect).get_center())
	var sec := str(ws._journal_nav.section)
	var open_hit := {}
	for h in ws._journal_hits:
		if str(h.get("action")) == "open": open_hit = h
	if not open_hit.is_empty():
		await click(Rect2(open_hit.rect).get_center())
	print("in section ", sec, " subject '", ws._journal_nav.key, "' journal open ", ws._journal_open)
	var cur_tab := {}
	for h in ws._journal_hits:
		if str(h.get("action")) == "tab" and str(h.get("arg")) == sec: cur_tab = h
	print("open tab clickable: ", not cur_tab.is_empty())
	if not cur_tab.is_empty():
		await click(Rect2(cur_tab.rect).get_center())
	print("after clicking the open tab: journal open ", ws._journal_open, " section ", ws._journal_nav.section, " subject '", ws._journal_nav.key, "'")
	# close by clicking beside the book, right on the BENCH card
	logs.clear()
	var bench: Rect2 = ws._fixed_card_rect("bench")
	var book: Rect2 = ws._get_journal_overlay_rect()
	print("bench outside the book: ", not book.has_point(bench.get_center()))
	await click(bench.get_center())
	print("after the closing click: journal open ", ws._journal_open, " drag candidate ", not ws._drag_candidate.is_empty(), " logs ", logs)
	quit()
