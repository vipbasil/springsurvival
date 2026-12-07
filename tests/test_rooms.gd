extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func mat(t: String, q: int) -> String:
	return str(gs._add_material_card({"type": t, "quantity": q}).get("id", ""))
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.deploy_new_run("vega")
	# shovel recipe
	var srec: Dictionary = gs._get_loaded_recipe_by_id("metal_shovel")
	check("SHOVEL recipe loads", not srec.is_empty())
	var sbp: Dictionary = gs.create_blueprint_card(srec)
	var sout: Dictionary = gs.resolve_blueprint_craft(str(sbp.id), [{"card_id": mat("metal", 2), "quantity": 2}, {"card_id": mat("fiber", 1), "quantity": 1}])
	check("METAL x2 + FIBER craft a SHOVEL", str(sout.get("kind")) == "equipment" and str(sout.get("type")) == "shovel", str(sout))
	# room needs the shovel on the operator
	var rrec: Dictionary = gs._get_loaded_recipe_by_id("shovel_room")
	var rbp: Dictionary = gs.create_blueprint_card(rrec)
	check("no shovel worn: ROOM blocked", gs.get_blueprint_craft_blocker(str(rbp.id)).contains("SHOVEL"), gs.get_blueprint_craft_blocker(str(rbp.id)))
	check("dig takes half a day", is_equal_approx(gs.get_blueprint_craft_seconds(str(rbp.id)), gs.DAY_LENGTH_SECONDS * 0.5), str(gs.get_blueprint_craft_seconds(str(rbp.id))))
	var eq: Dictionary = gs.equip_equipment_on_operator(str(sout.id))
	check("shovel worn", gs.operator_has_equipment("shovel"), str(eq))
	check("shovel worn: ROOM can start", gs.get_blueprint_craft_blocker(str(rbp.id)) == "")
	var noise0: float = float(Dictionary(gs.campaign.get("day_leaks", {})).get("noise", 0.0))
	var room: Dictionary = gs.resolve_blueprint_craft(str(rbp.id), [{"card_id": mat("fiber", 2), "quantity": 2}, {"card_id": mat("metal", 1), "quantity": 1}])
	check("dug a ROOM (a structure)", str(room.get("type")) == "room", str(room))
	var rid: String = str(room.get("id"))
	check("digging was loud", float(Dictionary(gs.campaign.get("day_leaks", {})).get("noise", 0.0)) > noise0)
	# rooms
	check("default name ROOM", gs.get_room_name(rid) == "ROOM")
	check("rename", gs.rename_room(rid, "pantry") and gs.get_room_name(rid) == "PANTRY")
	check("path", gs.get_room_path(rid) == ["SHELTER", "PANTRY"], str(gs.get_room_path(rid)))
	var inner: Dictionary = gs.resolve_blueprint_craft(str(gs.create_blueprint_card(rrec).id), [{"card_id": mat("fiber", 2), "quantity": 2}, {"card_id": mat("metal", 1), "quantity": 1}])
	var iid: String = str(inner.get("id"))
	gs.set_card_room(gs.get_state_table_card_layout_key("structure", iid), rid)
	gs.rename_room(iid, "tapes")
	check("room in a room: path", gs.get_room_path(iid) == ["SHELTER", "PANTRY", "TAPES"], str(gs.get_room_path(iid)))
	check("no cycles: PANTRY contains TAPES", gs.room_contains(rid, iid) and not gs.room_contains(iid, rid))
	gs.set_operator_room(iid)
	check("operator in TAPES", gs.get_operator_room() == iid)
	# a card in a removed room falls back to the main room
	var k: String = gs.get_state_table_card_layout_key("material", mat("paper", 1))
	gs.set_card_room(k, "gone_room")
	check("lost room = main room", gs.get_card_room(k) == "")
	# saves keep rooms
	gs.save_programmed_cartridges()
	var found := false
	for f in DirAccess.get_files_at(gs.RUNS_DIR):
		var text := FileAccess.get_file_as_string(gs.RUNS_DIR + "/" + f)
		if text.contains("card_rooms") and text.contains(iid):
			found = true
	check("save holds card_rooms and operator_room", found)
	print("FAILS: %d" % fails)
	quit()
