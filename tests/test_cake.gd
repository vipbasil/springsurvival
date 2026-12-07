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
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("dren")
	var recipe: Dictionary = gs._get_loaded_recipe_by_id("algae_algae_cake")
	check("ALGAE CAKE recipe loads", not recipe.is_empty(), str(recipe))
	var bp: Dictionary = gs.create_blueprint_card(recipe)
	var out: Dictionary = gs.resolve_blueprint_craft(str(bp.get("id", "")), [{"card_id": mat("algae", 2), "quantity": 2}])
	check("2 ALGAE craft an ALGAE CAKE", qty("algae_cake") == 1 and str(out.get("type")) == "algae_cake", str(out))
	# hand feed
	gs.operator_state["energy"] = 0
	var cake_id := ""
	for m in gs.material_cards:
		if str(m.get("type")) == "algae_cake": cake_id = str(m.get("id"))
	var r: Dictionary = gs.use_material_card_on_operator(cake_id)
	check("hand-fed ALGAE CAKE: +3", bool(r.get("ok", false)) and int(gs.operator_state.get("energy")) == 3, str(r))
	gs.operator_state["energy"] = 0
	r = gs.use_material_card_on_operator(mat("mushrooms", 1))
	check("hand-fed MUSHROOMS: +2", bool(r.get("ok", false)) and int(gs.operator_state.get("energy")) == 2, str(r))
	gs.operator_state["energy"] = 0
	r = gs.use_material_card_on_operator(mat("dry_rations", 1))
	check("hand-fed DRY RATIONS still +3", bool(r.get("ok", false)) and int(gs.operator_state.get("energy")) == 3, str(r))
	r = gs.use_material_card_on_operator(mat("metal", 1))
	check("METAL refused", not bool(r.get("ok", false)), str(r))
	# night meal order: rations first, then cake, before mushrooms
	gs.consume_material_type_quantity("dry_rations", qty("dry_rations"))
	gs.consume_material_type_quantity("mushrooms", qty("mushrooms"))
	gs._add_material_card({"type": "algae_cake", "quantity": 1})
	gs._add_material_card({"type": "mushrooms", "quantity": 1})
	var d0 := int(gs.count_food_for_days())
	check("food days count cakes and mushrooms (2)", d0 == 2, str(d0))
	gs.operator_state["energy"] = 0
	night()
	check("night: operator ate the cake before mushrooms", qty("algae_cake") == 0 and qty("mushrooms") == 1, "cake %d mush %d" % [qty("algae_cake"), qty("mushrooms")])
	print("FAILS ", fails)
	quit()
