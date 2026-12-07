extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func mat(t: String, q: int) -> String:
	return str(gs._add_material_card({"type": t, "quantity": q}).get("id", ""))
func craft(recipe_id: String, parts: Array) -> Dictionary:
	var recipe: Dictionary = gs._get_loaded_recipe_by_id(recipe_id)
	var bp: Dictionary = gs.create_blueprint_card(recipe)
	var cons: Array = []
	for p in parts:
		cons.append({"card_id": mat(p[0], p[1]), "quantity": p[1]})
	return gs.resolve_blueprint_craft(str(bp.get("id", "")), cons)
func panels() -> int:
	var n := 0
	for c in gs.crafted_cards:
		if str(c.get("type", "")) == "shelter_panel": n += 1
	return n
func heat_for(amount: float) -> float:
	gs.campaign["day_leaks"] = {}
	gs.add_shelter_leaks({"heat": amount, "noise": amount, "trace": amount})
	return float(gs.get_day_leaks().get("heat", 0.0))
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("dren")
	var ids := []
	for r in gs._get_loaded_research_recipes("material_mushrooms"):
		ids.append(str(Dictionary(r).get("id", "")))
	check("studying MUSHROOMS teaches dry rations and the panel", "mushrooms_dry_rations" in ids and "mushrooms_shelter_panel" in ids, str(ids))
	var spec: Dictionary = gs._get_craft_result_spec("SHELTER PANEL")
	check("SHELTER PANEL is a structure", str(spec.get("kind")) == "structure" and str(spec.get("type")) == "shelter_panel", str(spec))
	var r0: int = gs._get_total_material_quantity("dry_rations")
	var out := craft("mushrooms_dry_rations", [["mushrooms", 2], ["fiber", 1]])
	check("2 MUSHROOMS + FIBER craft DRY RATIONS", gs._get_total_material_quantity("dry_rations") == r0 + 1, str(out))
	check("no panel: heat in full", is_equal_approx(heat_for(10.0), 10.0))
	out = craft("mushrooms_shelter_panel", [["mushrooms", 1], ["fiber", 2]])
	check("MUSHROOMS + 2 FIBER craft a SHELTER PANEL", panels() == 1, str(out))
	check("one panel: heat x0.75", is_equal_approx(heat_for(10.0), 7.5), str(gs.get_day_leaks()))
	check("one panel: noise x0.75, trace untouched", is_equal_approx(float(gs.get_day_leaks().get("noise", 0)), 7.5) and is_equal_approx(float(gs.get_day_leaks().get("trace", 0)), 10.0), str(gs.get_day_leaks()))
	craft("mushrooms_shelter_panel", [["mushrooms", 1], ["fiber", 2]])
	check("two panels: heat x0.5", is_equal_approx(heat_for(10.0), 5.0), str(gs.get_day_leaks()))
	craft("mushrooms_shelter_panel", [["mushrooms", 1], ["fiber", 2]])
	check("a third panel adds nothing", panels() == 3 and is_equal_approx(heat_for(10.0), 5.0), str(gs.get_day_leaks()))
	var entry: Dictionary = gs.get_research_subject_definition("structure_shelter_panel") if gs.has_method("get_research_subject_definition") else {}
	var legacy: Array = gs._normalize_saved_material_cards([{"id": "old1", "type": "bone_meal", "display_name": "Bone Meal", "quantity": 2}])
	check("old saves: BONE MEAL loads as FERTILISER", str(Dictionary(legacy[0]).get("type")) == "fertiliser" and str(Dictionary(legacy[0]).get("display_name")) == "Fertiliser", str(legacy))
	var spec_f: Dictionary = gs._get_craft_result_spec("FERTILISER")
	check("2 BONE recipe makes FERTILISER", str(spec_f.get("type")) == "fertiliser" and str(spec_f.get("kind")) == "material", str(spec_f))
	print("FAILS ", fails)
	quit()
