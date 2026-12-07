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
func opcard() -> Dictionary:
	for c in cards():
		if str(c.get("kind")) == "operator": return c
	return {}
func kinds() -> String:
	var k := {}
	for c in cards():
		var t := str(c.get("kind"))
		k[t] = int(k.get(t, 0)) + 1
	return JSON.stringify(k)
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	GS = root.get_node("GameState")
	await frames(4)
	GS.deploy_new_run("lera")
	GS.crafted_cards.append({"id": "structure_room1", "type": "room", "display_name": "Room", "result": "ROOM", "room_name": "PANTRY", "stored_cards": [], "captive_enemy": {}})
	GS.save_programmed_cartridges()
	change_scene_to_file("res://scenes/main/Main.tscn")
	await frames(12)
	ws = current_scene
	root.get_node("EventBus").log_message.connect(func(m): print("LOG ", m))
	await wait_game(1.0)
	var door := find_card("structure", "room")
	print("main table: ", kinds())
	await drag(find_card("material", "dry_rations"), Rect2(door["rect"]).position + Vector2(6, 6), "rations onto the PANTRY door")
	print("rations room: ", GS.get_card_room(GS.get_state_table_card_layout_key("material", str(GS.material_cards.filter(func(c): return str(c.type) == "dry_rations")[0].id))))
	print("main after: ", kinds())
	await shot("rooms_main")
	await drag(opcard(), Rect2(find_card("structure", "room")["rect"]).position + Vector2(6, 6), "operator into PANTRY")
	await wait_game(0.5)
	print("operator room: ", GS.get_operator_room(), " table: ", kinds())
	await shot("rooms_inside")
	var trash := find_card("trash_card")
	print("trash in the room: ", not trash.is_empty())
	var before: int = GS._get_total_material_quantity("dry_rations")
	await drag(find_card("material", "dry_rations"), Rect2(trash["rect"]).position + Vector2(6, 6), "rations into the room's trash")
	print("rations thrown away in the room: %d -> %d" % [before, GS._get_total_material_quantity("dry_rations")])
	var exit_rect: Rect2 = ws._room_exit_rect()
	await drag(opcard(), exit_rect.position + Vector2(6, 6), "operator back out")
	await wait_game(0.5)
	print("operator room after exit: '", GS.get_operator_room(), "' table: ", kinds())
	quit()
