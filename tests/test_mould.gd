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
func tank_with(culture: String, feed: String, feed_qty: int, recipe_result: String) -> String:
	var id := "tank_test_%d" % gs.crafted_cards.size()
	var slots := {"culture": {"id": "c_" + id, "type": culture, "display_name": culture, "quantity": 1}, "feed": {}, "recipe": {}}
	if feed_qty > 0:
		slots["feed"] = {"id": "f_" + id, "type": feed, "display_name": feed, "quantity": feed_qty}
	if not recipe_result.is_empty():
		slots["recipe"] = {"id": "r_" + id, "recipe_id": "x", "result": recipe_result}
	gs.crafted_cards.append({"id": id, "type": "tank", "display_name": "Tank", "result": "TANK", "tank_slots": slots, "tank_batch": {}})
	return id
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("dren")
	for i in range(12):
		gs._add_material_to_stack("dry_rations", 1)
	gs.consume_material_type_quantity("waste", qty("waste"))
	# --- mould grows on a pile left out 3 nights
	var n1 := night()   # night 1: no waste at the start; meal scraps appear
	check("night 1: no pile yet, no mould", qty("mould") == 0)
	var n2 := night(); var n3 := night()
	check("nights 2-3: pile counting, no mould yet", qty("mould") == 0, str(n3.get("lines")))
	var w_before := qty("waste")
	var n4 := night()
	check("night 4 (3rd night out): +1 MOULD", qty("mould") == 1 and JSON.stringify(n4.get("lines")).contains("MOULD"), str(n4.get("lines")))
	check("one WASTE became the mould (+3 scraps -1)", qty("waste") == w_before + 3 - 1, "%d -> %d" % [w_before, qty("waste")])
	# thrown out: count resets
	gs.consume_material_type_quantity("waste", qty("waste"))
	night(); night()
	check("new pile restarts the count", qty("mould") == 1)
	# save keeps the count
	var pile_nights := 0
	for c in gs.material_cards:
		if str(c.get("type")) == "waste": pile_nights = int(c.get("mould_nights", 0))
	var normalized: Array = gs._normalize_saved_material_cards(gs.material_cards)
	var kept := 0
	for c in normalized:
		if str(c.get("type")) == "waste": kept = int(c.get("mould_nights", 0))
	check("mould count survives a save", pile_nights > 0 and kept == pile_nights, "%d/%d" % [pile_nights, kept])
	# --- mould in a tank on growth medium with the MEDICINE recipe
	var med0 := qty("medicine")
	var t := tank_with("mould", "growth_medium", 2, "MEDICINE")
	check("mould fits the tank's culture slot", gs.TankProcessRulesData.slot_name_for_material("mould") == "culture")
	night(); night()
	check("2 nights: no medicine yet", qty("medicine") == med0)
	var n := night()
	check("3rd fed night: +1 MEDICINE", qty("medicine") == med0 + 1, str(n.get("lines")))
	# bacteria still make medicine their way
	var spec: Dictionary = gs.TankProcessRulesData.process_for_culture_and_recipe({"culture": {"type": "bacteria"}, "recipe": {"result": "MEDICINE"}, "feed": {}})
	check("bacteria + MEDICINE still the bacteria process", str(spec.get("process_id")) == "medicine_cycle", str(spec.get("process_id")))
	# --- bark tea
	var recipe: Dictionary = gs._get_loaded_recipe_by_id("fiber_bark_tea")
	check("BARK TEA recipe loads", not recipe.is_empty())
	var bp: Dictionary = gs.create_blueprint_card(recipe)
	var out: Dictionary = gs.resolve_blueprint_craft(str(bp.get("id", "")), [{"card_id": mat("fiber", 2), "quantity": 2}])
	check("2 FIBER make a STEEPING JAR", qty("steeping_jar") == 1, str(out))
	var jar_id := ""
	for c in gs.material_cards:
		if str(c.get("type")) == "steeping_jar": jar_id = str(c.get("id"))
	var r0: Dictionary = gs.use_material_card_on_operator(jar_id)
	check("a steeping jar is not drinkable yet", not bool(r0.get("ok")), str(r0))
	n = night()
	check("overnight: jar becomes BARK TEA", qty("steeping_jar") == 0 and qty("bark_tea") == 1, str(n.get("lines")))
	var tea_id := ""
	for c in gs.material_cards:
		if str(c.get("type")) == "bark_tea": tea_id = str(c.get("id"))
	gs.operator_state["sick"] = false
	var r1: Dictionary = gs.use_material_card_on_operator(tea_id)
	check("not sick: tea refused, kept", not bool(r1.get("ok")) and qty("bark_tea") == 1, str(r1))
	gs.operator_state["sick"] = true
	var r2: Dictionary = gs.use_material_card_on_operator(tea_id)
	check("sick: tea drunk", bool(r2.get("ok")) and qty("bark_tea") == 0 and bool(gs.operator_state.get("tea")), str(r2))
	check("sick after tea: still sick (no cure)", gs.is_operator_sick())
	gs.illness_roll_override = 0.5   # 0.35 <= 0.5 < 0.70
	n = night()
	check("tea night, roll 0.5: recovered", not gs.is_operator_sick() and not bool(gs.operator_state.get("tea")), str(n.get("lines")))
	gs.operator_state["sick"] = true
	n = night()
	check("no tea, roll 0.5: still sick", gs.is_operator_sick(), str(n.get("lines")))
	print("FAILS: %d" % fails)
	quit()
