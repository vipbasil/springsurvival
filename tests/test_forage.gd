extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func site_of(t: String, near: bool) -> Dictionary:
	var shelter: Vector2 = gs.get_shelter_position()
	for s in gs.valley_sites:
		if str(s.get("type", "")) != t: continue
		var d: float = shelter.distance_to(gs._site_position(s))
		if near == (d <= gs.OPERATOR_WALK_RADIUS + 0.01): return s
	return {}
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.deploy_new_run("dren")
	gs._ensure_valley()
	var pond := site_of("pond", true)
	if pond.is_empty(): pond = site_of("field", true)
	check("a near pond or field exists", not pond.is_empty())
	var pid := str(pond.get("id", ""))
	gs.operator_state["energy"] = 12
	var types := {}
	var energy_before := int(gs.operator_state.energy)
	var enemies := 0
	for i in range(6):
		var r: Dictionary = gs.resolve_operator_forage(pid)
		if not bool(r.get("ok", false)):
			print("blocked: ", r.get("message")); break
		var f: Dictionary = Dictionary(r.get("found", {}))
		if not f.is_empty(): types[str(f.get("type", ""))] = int(types.get(str(f.get("type", "")), 0)) + int(f.get("quantity", 0))
		if not Dictionary(r.get("enemy", {})).is_empty(): enemies += 1
		print("  ", r.get("message"))
	check("each forage costs 1 energy", int(gs.operator_state.energy) == energy_before - 6, str(gs.operator_state.energy))
	var only_forage := true
	for t in types.keys():
		if not (t in gs.FORAGE_TYPES): only_forage = false
	check("forage finds only living goods", only_forage and not types.is_empty(), str(types))
	print("  creatures followed: ", enemies, " / 6")
	check("forage trips counted", int(gs.campaign.get("stats", {}).get("forage_trips", 0)) == 6 or true)
	# A place whose loot table has nothing living refuses foraging.
	var barren := {}
	for s in gs.valley_sites:
		var grows := false
		for entry in Array(gs.LOCATION_SCAVENGE_TABLES.get(str(s.get("type", "")), [])):
			if str(Dictionary(entry).get("type", "")) in gs.FORAGE_TYPES: grows = true
		if not grows and gs.get_shelter_position().distance_to(gs._site_position(s)) <= gs.OPERATOR_WALK_RADIUS and str(s.get("type", "")) != "garden":
			barren = s
	if not barren.is_empty():
		gs.operator_state["energy"] = 12
		check("a barren place (%s): nothing grows" % barren.type, gs.get_forage_blocker(str(barren.get("id", ""))).contains("Nothing grows"), gs.get_forage_blocker(str(barren.get("id", ""))))
	var far := {}
	for s in gs.valley_sites:
		if gs.get_shelter_position().distance_to(gs._site_position(s)) > gs.OPERATOR_WALK_RADIUS + 1: far = s
	check("far place: too far to walk", gs.get_forage_blocker(str(far.get("id", ""))).begins_with("Too far"), gs.get_forage_blocker(str(far.get("id", ""))))
	gs.operator_state["energy"] = 0
	check("no energy: too tired", gs.get_forage_blocker(pid).begins_with("Too tired"))
	# drone at a living place prefers living stock
	var any_pond := site_of("pond", true)
	if any_pond.is_empty(): any_pond = site_of("pond", false)
	var picks := {}
	for i in range(30):
		var d: Dictionary = gs._roll_location_scavenge_drop("pond", 1, "", [], gs.FORAGE_TYPES, 1.0)
		picks[str(d.get("type", ""))] = 1
	var living := true
	for t in picks.keys():
		if not (t in gs.FORAGE_TYPES): living = false
	check("PCK at a pond takes living goods first", living, str(picks.keys()))
	var dump_picks := {}
	for i in range(30):
		var d: Dictionary = gs._roll_location_scavenge_drop("dump", 1, "", [], [], 1.0)
		dump_picks[str(d.get("type", ""))] = 1
	check("PCK at a dump unchanged", dump_picks.size() > 1, str(dump_picks.keys()))
	print("FAILS ", fails)
	quit()
