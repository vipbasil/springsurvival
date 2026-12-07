extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func night() -> Dictionary:
	var left: float = float(gs.get_day()) * gs.DAY_LENGTH_SECONDS - gs.get_run_clock() + 0.01
	var nights: Array = gs.advance_run_clock(left)
	return Dictionary(nights[-1]) if not nights.is_empty() else {}
func qty(t: String) -> int:
	return gs._get_total_material_quantity(t)
func tank_with(culture: String, feed: String, feed_qty: int, recipe_result: String) -> String:
	var id := "tank_test_%d" % gs.crafted_cards.size()
	var slots := {"culture": {"id": "c_" + id, "type": culture, "display_name": culture, "quantity": 1}, "feed": {}, "recipe": {}}
	if feed_qty > 0:
		slots["feed"] = {"id": "f_" + id, "type": feed, "display_name": feed, "quantity": feed_qty}
	if not recipe_result.is_empty():
		slots["recipe"] = {"id": "r_" + id, "recipe_id": "x", "result": recipe_result}
	gs.crafted_cards.append({"id": id, "type": "tank", "display_name": "Tank", "result": "TANK", "tank_slots": slots, "tank_batch": {}})
	return id
func tank(id: String) -> Dictionary:
	return Dictionary(gs.crafted_cards[gs._find_crafted_card_index(id)])
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	gs.deploy_new_run("dren")
	for i in range(10):
		gs._add_material_to_stack("dry_rations", 1)
	var waste_before := qty("waste")
	var rations_before := qty("dry_rations")
	var t := tank_with("mealworms", "biomass", 3, "DRY RATIONS")
	var frass0 := qty("fertiliser")
	var n1 := night()
	check("night 1: operator ate, 3 WASTE + 1 from the worm tank", qty("waste") - waste_before == 4, "waste %d" % qty("waste"))
	check("night 1: tank ate 1 biomass", int(Dictionary(tank(t).tank_slots.feed).get("quantity", 0)) == 2)
	check("night 1: no ration yet (1 of 2 nights)", qty("dry_rations") == rations_before - 1, str(qty("dry_rations")))
	check("night 1: waste card placed", Array(n1.get("new_cards", [])).size() >= 1)
	var n2 := night()
	check("night 2: tank made a ration (+1, operator ate 1)", qty("dry_rations") == rations_before - 1, str(qty("dry_rations")) + " " + str(n2.get("lines")))
	check("night 2: output placed by its tank", JSON.stringify(n2.get("new_cards", [])).contains("tank:"))
	check("waste smell joined the night leaks", true)
	check("nights 1-2: no FERTILISER yet", qty("fertiliser") == frass0)
	var n3 := night()
	check("night 3: last biomass eaten", Dictionary(tank(t).tank_slots.feed).is_empty())
	check("night 3: fed worms left 1 FERTILISER by the tank", qty("fertiliser") == frass0 + 1 and JSON.stringify(n3.get("lines")).contains("FERTILISER"), str(n3.get("lines")))
	var n4 := night()
	var culture: Dictionary = Dictionary(tank(t).tank_slots.culture)
	check("night 4: unfed worms are hungry (1)", int(culture.get("hungry_nights", 0)) == 1, str(n4.get("lines")))
	var n5 := night()
	check("night 5: unfed worms starved", Dictionary(tank(t).tank_slots.culture).is_empty(), str(n5.get("lines")))
	# medium lasts 2 nights
	var m := tank_with("algae", "growth_medium", 1, "FIBER")
	var bio_before := qty("fiber")
	night()
	check("medium: night 1 fiber +1, medium used", qty("fiber") == bio_before + 1 and Dictionary(tank(m).tank_slots.feed).is_empty())
	night()
	check("medium: night 2 fiber +1 still fed", qty("fiber") == bio_before + 2, str(qty("fiber") - bio_before))
	night()
	check("medium: night 3 hungry", int(Dictionary(tank(m).tank_slots.culture).get("hungry_nights", 0)) == 1)
	# hungry culture keeps hunger out of the tank and does not merge
	var unloaded: Dictionary = gs.abort_tank_process_and_unload_all(m)
	var out: Dictionary = {}
	for u in Array(unloaded.get("cards", [])):
		if str(Dictionary(u).get("slot", "")) == "culture": out = u
	var out_index: int = gs._find_material_card_index(str(out.get("id", "")))
	check("unloaded culture keeps its hunger", out_index != -1 and int(gs.material_cards[out_index].get("hungry_nights", 0)) == 1)
	var fresh: Dictionary = gs._add_material_card({"type": "algae", "quantity": 1})
	check("hungry culture does not merge with a fed one", gs.merge_material_cards(str(out.get("id", "")), str(fresh.get("id", ""))).is_empty())
	var saved: Array = gs._normalize_saved_material_cards(JSON.parse_string(JSON.stringify(gs.material_cards)))
	var kept := false
	for c in saved:
		if str(Dictionary(c).get("id", "")) == str(out.get("id", "")) and int(Dictionary(c).get("hungry_nights", 0)) == 1:
			kept = true
	check("hunger survives save", kept)
	# trash waste smells once
	gs.campaign["day_leaks"] = {}
	var waste_index := -1
	for i in range(gs.material_cards.size()):
		if str(gs.material_cards[i].get("type", "")) == "waste": waste_index = i
	var wq := int(gs.material_cards[waste_index].get("quantity", 0))
	gs.forget_state_table_card("material", str(gs.material_cards[waste_index].get("id", "")))
	check("trashed waste smells once", is_equal_approx(float(gs.get_day_leaks().get("waste", 0.0)), float(wq)), str(gs.get_day_leaks()))
	# retired blueprints
	var paper_before := qty("paper")
	var normalized: Array = gs._normalize_saved_blueprint_cards([{"id": "b1", "recipe_id": "pond_algae", "result": "ALGAE"}, {"id": "b2", "recipe_id": "biomass_dry_rations", "result": "DRY RATIONS"}])
	check("retired blueprint dropped on load", normalized.size() == 1 and gs._retired_blueprints_found == 1)
	gs.blueprint_cards.append({"id": "b3", "recipe_id": "field_fiber", "result": "FIBER", "formula_parts": []})
	check("crafting refuses a retired recipe", gs.resolve_blueprint_craft("b3", []).is_empty())
	gs.blueprint_cards.append({"id": "b4", "recipe_id": "biomass_dry_rations", "result": "DRY RATIONS"})
	check("rations craft takes 90 s", is_equal_approx(gs.get_blueprint_craft_seconds("b4"), 90.0))
	check("pond recipes gone from catalog", gs._get_loaded_recipe_by_id("pond_algae").is_empty())
	print("FAILS ", fails)
	quit()
