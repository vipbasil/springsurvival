extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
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
	for i in range(10): gs._add_material_to_stack("dry_rations", 1)
	gs.consume_material_type_quantity("biomass", qty("biomass"))
	var id := "tank_w"
	gs.crafted_cards.append({"id": id, "type": "tank", "display_name": "Tank", "result": "TANK", "tank_slots": {"culture": {"id": "c", "type": "mushrooms", "display_name": "Mushrooms", "quantity": 1}, "feed": {"id": "f", "type": "waste", "display_name": "Waste", "quantity": 2}, "recipe": {"id": "r", "recipe_id": "tank_biomass_cycle", "result": "BIOMASS"}}, "tank_batch": {}})
	check("waste fits the tank's feed slot", gs.TankProcessRulesData.slot_name_for_material("waste") == "feed")
	night(); night()
	check("2 fed nights: no biomass yet, slot waste eaten", qty("biomass") == 0 and Dictionary(Dictionary(gs.crafted_cards[gs._find_crafted_card_index(id)]).tank_slots.feed).is_empty(), str(qty("biomass")))
	var w := qty("waste")
	var n := night()
	check("3rd night: +9 BIOMASS, the scrap came off the table", qty("biomass") == 9 and JSON.stringify(n.get("lines")).contains("BIOMASS"), str(n.get("lines")))
	check("table waste: +3 meal scraps -1 eaten", qty("waste") == w + 3 - 1, "%d -> %d" % [w, qty("waste")])
	gs.consume_material_type_quantity("waste", qty("waste"))
	gs.consume_material_type_quantity("dry_rations", qty("dry_rations"))
	check("no waste anywhere: NEEDS WASTE", gs.get_tank_feed_warning(id) == "NEEDS WASTE", gs.get_tank_feed_warning(id))
	var recipe: Dictionary = gs._get_loaded_recipe_by_id("mushrooms_biomass")
	check("the losing craft is gone", recipe.is_empty())
	print("FAILS: %d" % fails)
	quit()
