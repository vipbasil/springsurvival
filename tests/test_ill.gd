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
func clear_food() -> void:
	for t in ["dry_rations", "energy_bar", "algae_cake", "mushrooms", "waste"]:
		gs.consume_material_type_quantity(t, qty(t))
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.deploy_new_run("dren")
	check("new run: not sick", not gs.is_operator_sick())
	# safe food never poisons
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs.illness_roll_override = 0.0
	gs.operator_state["hp"] = 6
	var n := night()
	check("rations with roll 0, 6 HP, no waste: not sick", not gs.is_operator_sick(), str(n.get("lines")))
	# raw mushrooms poison under 15%
	clear_food(); gs._add_material_card({"type": "mushrooms", "quantity": 1})
	gs.illness_roll_override = 0.10
	gs.consume_material_type_quantity("waste", qty("waste"))
	n = night()
	check("raw mushrooms, roll 0.10: sick", gs.is_operator_sick() and JSON.stringify(n.get("lines")).contains("raw MUSHROOMS"), str(n.get("lines")))
	check("night result says sick and a bubble", bool(n.get("operator_sick")) and JSON.stringify(n.get("new_cards")).contains("Sick"))
	# sick: half energy, -1 HP when no recovery
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs.operator_state["energy"] = 0
	var hp0 := int(gs.operator_state.get("hp"))
	gs.illness_roll_override = 0.9
	n = night()
	check("sick: rations give half (1)", int(gs.operator_state.get("energy")) == 1, str(gs.operator_state.get("energy")))
	check("sick: -1 HP", int(gs.operator_state.get("hp")) == hp0 - 1 and gs.is_operator_sick(), str(n.get("lines")))
	# recovery on a fed night
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs.illness_roll_override = 0.2
	var hp1 := int(gs.operator_state.get("hp"))
	n = night()
	check("fed, roll 0.2 < 0.35: recovered, no HP lost", not gs.is_operator_sick() and int(gs.operator_state.get("hp")) == hp1, str(n.get("lines")))
	# no recovery when hungry
	gs.operator_state["sick"] = true
	clear_food()
	gs.operator_state["hp"] = 4
	gs.illness_roll_override = 0.0
	n = night()
	check("hungry and sick: -1 hunger -1 illness, still sick", int(gs.operator_state.get("hp")) == 2 and gs.is_operator_sick(), str(n.get("lines")))
	# medicine cures
	var r: Dictionary = gs.use_material_card_on_operator(mat("medicine", 1))
	check("MEDICINE cures and heals +2", bool(r.get("ok")) and not gs.is_operator_sick() and int(gs.operator_state.get("hp")) == 4, str(r))
	gs.operator_state["sick"] = true
	gs.operator_state["hp"] = 6
	r = gs.use_material_card_on_operator(mat("medicine", 1))
	check("MEDICINE at full HP still cures a sick operator", bool(r.get("ok")) and not gs.is_operator_sick(), str(r))
	r = gs.use_material_card_on_operator(mat("medicine", 1))
	check("MEDICINE refused when healthy and full", not bool(r.get("ok")), str(r))
	# weak body
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs.operator_state["hp"] = 2
	gs.illness_roll_override = 0.25
	n = night()
	check("HP 2, roll 0.25 < 0.30: sick from weakness", gs.is_operator_sick() and JSON.stringify(n.get("lines")).contains("weakness"), str(n.get("lines")))
	# dirt
	gs.operator_state["sick"] = false
	gs.operator_state["hp"] = 6
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs._add_material_to_stack("waste", 5)
	check("chance with 5 WASTE left out is 0.15", absf(gs.get_illness_chance() - 0.15) < 0.001, str(gs.get_illness_chance()))
	gs.illness_roll_override = 0.12
	n = night()
	check("5 WASTE left out, roll 0.12 < 0.15: sick from dirt", gs.is_operator_sick() and JSON.stringify(n.get("lines")).contains("WASTE"), str(n.get("lines")) + " waste %d" % qty("waste"))
	# death from illness
	gs.operator_state["sick"] = true
	gs.operator_state["hp"] = 1
	clear_food(); gs._add_material_card({"type": "dry_rations", "quantity": 1})
	gs.illness_roll_override = 0.9
	n = night()
	check("sick at 1 HP: dies of illness", str(gs.operator_state.get("status")) == "dead" and str(gs.run_meta.get("cause", "")) == "illness", str(n.get("lines")))
	# save/load keeps sick
	gs.deploy_new_run("dren")
	gs.operator_state["sick"] = true
	gs.save_programmed_cartridges()
	gs.operator_state["sick"] = false
	gs.load_programmed_cartridges()
	check("save/load keeps SICK", gs.is_operator_sick())
	print("FAILS ", fails)
	quit()
