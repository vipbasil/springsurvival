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
	if t == "waste":
		return gs._get_total_material_quantity("waste") + gs._get_total_material_quantity("mould")
	return gs._get_total_material_quantity(t)
func bed(id: String) -> Dictionary:
	return Dictionary(gs.crafted_cards[gs._find_crafted_card_index(id)])
func mat(t: String, q: int) -> String:
	var c: Dictionary = gs._add_material_card({"type": t, "quantity": q})
	return str(c.get("id", ""))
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
	# craft spec and catalog
	var spec: Dictionary = gs._get_craft_result_spec("MUSHROOM BED")
	check("MUSHROOM BED crafts a mechanism", str(spec.get("kind", "")) == "mechanism" and str(spec.get("type", "")) == "mushroom_bed", str(spec))
	var b := "bed_test"
	gs.crafted_cards.append({"id": b, "type": "mushroom_bed", "display_name": "Mushroom Bed", "result": "MUSHROOM BED", "tank_slots": {}, "tank_batch": {}})
	var r: Dictionary = gs.insert_card_into_tank(b, "material", mat("bone", 1))
	check("bone refused", not bool(r.get("ok", false)), str(r.get("message")))
	r = gs.insert_card_into_tank(b, "material", mat("mushrooms", 1))
	check("mushrooms load as spawn", bool(r.get("ok", false)) and not Dictionary(bed(b).tank_slots.culture).is_empty(), str(r))
	r = gs.insert_card_into_tank(b, "material", mat("mushrooms", 1))
	check("second spawn refused", not bool(r.get("ok", false)))
	# night 1: operator eats -> 3 waste on table; bed eats 1 of it
	var w0 := qty("waste")
	var m_start := qty("mushrooms")
	var n1 := night()
	check("night 1: bed ate one table WASTE (3 made, 2 left)", qty("waste") - w0 == 2, "waste %d lines %s" % [qty("waste"), str(n1.get("lines"))])
	check("night 1: no mushrooms yet", qty("mushrooms") == m_start)
	var n2 := night()
	check("night 2: a flush of MUSHROOMS by the bed", qty("mushrooms") == m_start + 1 and JSON.stringify(n2.get("new_cards")).contains("tank:bed_test"), str(n2.get("lines")))
	# fertiliser
	r = gs.insert_card_into_tank(b, "material", mat("fertiliser", 1))
	r = gs.insert_card_into_tank(b, "material", mat("fertiliser", 1))
	check("bone meal tops up the fertiliser slot", int(Dictionary(bed(b).tank_slots.fertiliser).get("quantity", 0)) == 2, str(bed(b).tank_slots))
	var m0 := qty("mushrooms")
	var w0b := qty("waste")
	night(); night(); night()
	check("bone meal: one flush of 2 in 3 nights", qty("mushrooms") - m0 == 2, str(qty("mushrooms") - m0))
	check("one bone meal used for the flush (1 left)", int(Dictionary(bed(b).tank_slots.fertiliser).get("quantity", 0)) == 1, str(bed(b).tank_slots))
	check("one WASTE fed it 3 nights (9 made, 1 eaten)", qty("waste") - w0b == 8, "dw %d" % (qty("waste") - w0b))
	# slot feed (biomass) used before table waste, when the last feed runs out
	r = gs.insert_card_into_tank(b, "material", mat("biomass", 2))
	night()
	check("night 6: still fed by the old WASTE, biomass untouched", int(Dictionary(bed(b).tank_slots.feed).get("quantity", 0)) == 2, str(bed(b).tank_slots))
	var w1 := qty("waste")
	night()
	check("night 7: biomass in the slot eaten first (table waste +3)", qty("waste") - w1 == 3 and int(Dictionary(bed(b).tank_slots.feed).get("quantity", 0)) == 1, "dw %d" % (qty("waste") - w1))
	# starving: empty everything
	var withdrawn: Dictionary = gs.abort_tank_process_and_unload_all(b)
	check("double-click unloads spawn and feed (fertiliser used up)", Array(withdrawn.get("cards", [])).size() == 2, str(withdrawn))
	gs.insert_card_into_tank(b, "material", mat("mushrooms", 1))
	gs.consume_material_type_quantity("waste", qty("waste"))
	gs.operator_state["energy"] = 99
	# no rations -> operator hungry -> no waste
	gs.consume_material_type_quantity("dry_rations", qty("dry_rations"))
	gs.consume_material_type_quantity("mushrooms", qty("mushrooms"))
	gs.operator_state["hp"] = 10
	var h1 := night()
	check("hungry bed warns", JSON.stringify(h1.get("new_cards")).contains("went hungry"), str(h1.get("lines")))
	check("feed warning NEEDS WASTE", gs.get_tank_feed_warning(b) == "NEEDS WASTE", gs.get_tank_feed_warning(b))
	var h2 := night()
	check("second hungry night kills the spawn", Dictionary(bed(b).tank_slots.culture).is_empty(), str(h2.get("lines")))
	# mushrooms are a meal
	gs._add_material_to_stack("mushrooms", 1)
	var e0 := int(gs.operator_state.get("energy", 0))
	gs.operator_state["energy"] = 0
	night()
	check("operator eats raw mushrooms (+2)", int(gs.operator_state.get("energy", 0)) == 2, str(gs.operator_state.get("energy")))
	# save/load keeps bed slots
	gs.insert_card_into_tank(b, "material", mat("mushrooms", 1))
	gs.insert_card_into_tank(b, "material", mat("fertiliser", 2))
	gs.save_programmed_cartridges()
	gs.load_programmed_cartridges()
	check("save/load keeps spawn and fertiliser", not Dictionary(bed(b).tank_slots.culture).is_empty() and int(Dictionary(bed(b).tank_slots.fertiliser).get("quantity", 0)) == 2, str(bed(b).get("tank_slots")))
	# frass is a fertiliser too
	var b2 := "bed_frass"
	gs.crafted_cards.append({"id": b2, "type": "mushroom_bed", "display_name": "Mushroom Bed", "result": "MUSHROOM BED", "tank_slots": {}, "tank_batch": {}})
	gs.insert_card_into_tank(b2, "material", mat("mushrooms", 1))
	gs.insert_card_into_tank(b2, "material", mat("biomass", 1))
	var rf: Dictionary = gs.insert_card_into_tank(b2, "material", mat("fertiliser", 1))
	check("fertiliser from the mealworm path goes in the slot", bool(rf.get("ok", false)) and str(Dictionary(bed(b2).tank_slots.fertiliser).get("type", "")) == "fertiliser", str(rf))
	var rb: Dictionary = gs.insert_card_into_tank(b2, "material", mat("fertiliser", 1))
	check("fertiliser tops up the slot (2)", bool(rb.get("ok", false)) and int(Dictionary(bed(b2).tank_slots.fertiliser).get("quantity", 0)) == 2, str(rb))
	gs.operator_state["energy"] = 99
	var mf := qty("mushrooms")
	night(); night()
	check("FERTILISER: a flush of 2, one used", qty("mushrooms") - mf >= 2 and int(Dictionary(bed(b2).tank_slots.fertiliser).get("quantity", 0)) == 1, "dm %d %s" % [qty("mushrooms") - mf, str(bed(b2).tank_slots)])
	print("FAILS ", fails)
	quit()
