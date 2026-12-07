extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func mat(t: String, q: int) -> String:
	return str(gs._add_material_card({"type": t, "quantity": q}).get("id", ""))
func qty(t: String) -> int:
	return gs._get_total_material_quantity(t)
func night() -> Dictionary:
	var left: float = float(gs.get_day()) * gs.DAY_LENGTH_SECONDS - gs.get_run_clock() + 0.01
	var nights: Array = gs.advance_run_clock(left)
	return Dictionary(nights[-1]) if not nights.is_empty() else {}
func card_of(id: String) -> Dictionary:
	for c in gs.location_cards:
		if str(c.get("id")) == id: return c
	return {}
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("lera")   # LERA starts with a TOOL KIT
	for i in range(12): gs._add_material_to_stack("dry_rations", 1)
	gs._ensure_valley()
	var field := {}
	for s in gs.valley_sites:
		if str(s.get("type")) == "field" and gs.get_shelter_position().distance_to(gs._site_position(s)) <= gs.OPERATOR_WALK_RADIUS:
			field = s
	check("a field within walking range", not field.is_empty())
	var fid := str(field.get("id"))
	if gs.location_cards.filter(func(c): return str(c.get("id")) == fid).is_empty():
		gs.location_cards.append(gs._site_card(field, "test", 1))
	gs.operator_state["residents_test"] = 0
	gs.valley_sites[gs._find_site_index(fid)]["residents"] = 0   # no followers in the test
	check("LERA has a garden tool", gs.operator_has_garden_tool())
	check("plain foraging still allowed", gs.get_forage_blocker(fid, []) == "")
	# no tool: blocked
	var slots: Array = gs.operator_state["equipment_slots"].duplicate(true)
	gs.operator_state["equipment_slots"] = gs._default_equipment_slots()
	check("no tool: sowing blocked", gs.get_forage_blocker(fid, ["seeds"]).contains("KNIFE"))
	gs.operator_state["equipment_slots"] = slots
	# sow with fertiliser
	gs.operator_state["energy"] = 10
	var seeds := mat("seeds", 2); var fert := mat("fertiliser", 1)
	var r: Dictionary = gs.resolve_operator_forage(fid, [seeds, fert])
	check("sow: ok", bool(r.get("ok")) and str(r.get("garden_action")) == "sow", str(r))
	check("sow: 1 seed and the fertiliser used", qty("seeds") == 1 and qty("fertiliser") == 0)
	check("sow: energy -1", int(gs.operator_state.energy) == 9)
	var site: Dictionary = gs.get_valley_site(fid)
	check("field became a garden, wild stock gone", str(site.get("type")) == "garden" and Dictionary(site.get("stock")).is_empty())
	check("the card is a GARDEN, growing", str(card_of(fid).get("type")) == "garden" and str(Dictionary(card_of(fid).get("garden")).get("state")) == "growing", str(card_of(fid)))
	check("growing: harvest blocked", gs.get_forage_blocker(fid, []).contains("growing"))
	night(); night()
	check("2 nights: still growing", str(Dictionary(gs.get_valley_site(fid).get("garden")).get("state")) == "growing")
	var n := night()
	check("3rd night: ripe + alert", str(Dictionary(gs.get_valley_site(fid).get("garden")).get("state")) == "ripe" and JSON.stringify(n.get("lines")).contains("ripe"), str(n.get("lines")))
	check("ripe card bar full", float(card_of(fid).get("richness")) == 1.0 and not bool(card_of(fid).get("depleted")))
	gs.operator_state["energy"] = 10
	var veg0 := qty("vegetables")
	r = gs.resolve_operator_forage(fid, [])
	check("harvest: fertilised crop 3 VEGETABLES + 1 SEEDS", qty("vegetables") == veg0 + 3 and qty("seeds") == 2 and Array(r.get("found_all")).size() == 2, str(r))
	check("after harvest: bare", str(Dictionary(gs.get_valley_site(fid).get("garden")).get("state")) == "bare")
	check("bare: needs seeds", gs.get_forage_blocker(fid, []).contains("SEEDS"))
	# re-sow without fertiliser, harvest by drone
	var seeds_id := ""
	for c in gs.material_cards:
		if str(c.get("type")) == "seeds": seeds_id = str(c.get("id"))
	r = gs.resolve_operator_forage(fid, [seeds_id])
	check("re-sow a bare garden", bool(r.get("ok")) and str(r.get("garden_action")) == "sow", str(r))
	night(); night(); night()
	var haul: Array = gs._harvest_garden_by_drone(fid)
	check("drone PCK harvests 2 VEGETABLES + 1 SEEDS", haul.size() == 2 and int(haul[0].quantity) == 2, str(haul))
	# grows over after 4 idle nights
	for i in range(4): n = night()
	site = gs.get_valley_site(fid)
	check("4 bare nights: FIELD again", str(site.get("type")) == "field" and str(card_of(fid).get("type")) == "field", str(n.get("lines")))
	var left := 0
	for k in Dictionary(site.get("stock")).keys(): left += int(site.stock[k].left)
	check("gone wild: stock starts from nothing (+regrowth)", left <= 6, str(left))
	# vegetables are a meal
	var c := mat("vegetables", 1)
	gs.operator_state["energy"] = 0
	var r2: Dictionary = gs.use_material_card_on_operator(c)
	check("hand-fed VEGETABLES +2", bool(r2.get("ok")) and int(gs.operator_state.energy) == 2, str(r2))
	# save keeps the garden card
	var norm: Array = gs._normalize_saved_location_cards([{"id": "g", "type": "garden", "garden": {"state": "ripe"}}])
	check("save keeps a garden card's crop", str(Dictionary(norm[0].get("garden")).get("state")) == "ripe")
	print("FAILS: %d" % fails)
	quit()
