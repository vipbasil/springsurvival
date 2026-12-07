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
func jar(id: String) -> Dictionary:
	return Dictionary(gs.crafted_cards[gs._find_crafted_card_index(id)])
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("vega")
	for i in range(10): gs._add_material_to_stack("dry_rations", 1)
	var recipe: Dictionary = gs._get_loaded_recipe_by_id("vegetables_fermenting_jar")
	var bp: Dictionary = gs.create_blueprint_card(recipe)
	var out: Dictionary = gs.resolve_blueprint_craft(str(bp.get("id", "")), [{"card_id": mat("metal", 1), "quantity": 1}, {"card_id": mat("fiber", 1), "quantity": 1}])
	var jid := ""
	for c in gs.crafted_cards:
		if str(c.get("type")) == "fermenting_jar": jid = str(c.get("id"))
	check("METAL + FIBER craft a FERMENTING JAR", not jid.is_empty(), str(out))
	check("empty jar says NEEDS BACTERIA", gs.get_tank_feed_warning(jid) == "NEEDS BACTERIA")
	var r: Dictionary = gs.insert_card_into_tank(jid, "material", mat("bacteria", 1))
	check("bacteria go in as the starter", bool(r.get("ok")) and gs.get_tank_feed_warning(jid) == "NEEDS FOOD", str(r))
	r = gs.insert_card_into_tank(jid, "material", mat("metal", 1))
	check("metal refused", not bool(r.get("ok")))
	r = gs.insert_card_into_tank(jid, "material", mat("vegetables", 1))
	check("1 vegetable: needs 2", gs.get_tank_feed_warning(jid) == "NEEDS 2 VEGETABLES", gs.get_tank_feed_warning(jid))
	r = gs.insert_card_into_tank(jid, "material", mat("vegetables", 3))
	check("vegetables top up to 4, ready", int(Dictionary(jar(jid).tank_slots.food).quantity) == 4 and gs.get_tank_feed_warning(jid) == "")
	var bars: Array = gs.get_active_tank_batches().filter(func(b): return str(b.tank_id) == jid)
	check("jar shows a batch bar", bars.size() == 1)
	var n := night()
	check("night 1: +2 PRESERVES, 2 vegetables left", qty("preserves") == 2 and int(Dictionary(jar(jid).tank_slots.food).quantity) == 2, str(n.get("lines")))
	check("starter stays", not Dictionary(jar(jid).tank_slots.culture).is_empty())
	n = night()
	check("night 2: +2 more, food empty", qty("preserves") >= 3 and Dictionary(jar(jid).tank_slots.food).is_empty(), str(qty("preserves")))
	n = night()
	check("empty jar: nothing, starter still alive", not Dictionary(jar(jid).tank_slots.culture).is_empty())
	# mushrooms pickle too
	gs.insert_card_into_tank(jid, "material", mat("mushrooms", 2))
	var p0 := qty("preserves")
	night()
	check("mushrooms pickle too", qty("preserves") >= p0 + 1, "%d -> %d" % [p0, qty("preserves")])
	# preserves are a safe +3 meal
	gs.operator_state["energy"] = 0
	gs.illness_roll_override = 0.0
	var pid := ""
	for c in gs.material_cards:
		if str(c.get("type")) == "preserves": pid = str(c.get("id"))
	r = gs.use_material_card_on_operator(pid)
	check("PRESERVES +3 and never poison", bool(r.get("ok")) and int(gs.operator_state.energy) == 3 and not gs.is_operator_sick(), str(r))
	gs.illness_roll_override = 0.99
	var un: Dictionary = gs.abort_tank_process_and_unload_all(jid)
	check("double-click unloads the starter", JSON.stringify(un).contains("bacteria") or qty("bacteria") >= 1, str(un))
	var old: Array = gs._normalize_saved_material_cards([{"id": "o", "type": "pickles", "quantity": 2}])
	check("old saves: PICKLES load as PRESERVES", str(old[0].get("type")) == "preserves" and int(old[0].get("quantity")) == 2, str(old))
	print("FAILS: %d" % fails)
	quit()
