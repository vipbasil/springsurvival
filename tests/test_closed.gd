extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func stat(k: String) -> int:
	return int(Dictionary(gs.campaign.get("stats", {})).get(k, 0))
func night() -> Dictionary:
	var left: float = float(gs.get_day()) * gs.DAY_LENGTH_SECONDS - gs.get_run_clock() + 0.01
	var nights: Array = gs.advance_run_clock(left)
	return Dictionary(nights[-1]) if not nights.is_empty() else {}
func food(n: int) -> void:
	for i in range(n): gs._add_material_to_stack("dry_rations", 1)
func tape_rows(names: Array) -> Array:
	var codes := {"MOV": 1, "ROT": 2, "DIE": 17}
	var rows: Array = []
	for item in names:
		var index: int = int(codes[item]) if codes.has(item) else int(item)
		rows.append({"index": index, "bits": PunchEncoding.bits_for_index(index)})
	return rows
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	var run_id: String = gs.deploy_new_run("dren")
	food(20)
	# history: earlier trips and launches must not count against a quiet night
	gs.bump_campaign_stat("operator_trips", 4)
	gs.bump_campaign_stat("drone_launches", 2)
	# those happened before today: today's baselines already include them
	gs.campaign["stats"]["day_start_trips"] = 4
	gs.campaign["stats"]["day_start_launches"] = 2
	night()
	night()
	check("two quiet fed nights: streak 2", stat("closed_streak") == 2, str(stat("closed_streak")))
	# save_reload_mid_streak
	gs.save_programmed_cartridges()
	gs.continue_run(run_id)
	night()
	check("save + reload mid-streak: streak 3", stat("closed_streak") == 3, str(stat("closed_streak")))
	check("best 3", stat("closed_nights_best") == 3)
	# a trip opens the night
	gs.operator_state["energy"] = 12
	gs.resolve_operator_scan()
	night()
	check("trip day: streak 0, best kept", stat("closed_streak") == 0 and stat("closed_nights_best") == 3, "%d/%d" % [stat("closed_streak"), stat("closed_nights_best")])
	night()
	check("quiet again: streak 1", stat("closed_streak") == 1)
	# open_night_reasons: a dog with no food
	gs.consume_material_type_quantity("dry_rations", gs._get_total_material_quantity("dry_rations"))
	gs.consume_material_type_quantity("bone", gs._get_total_material_quantity("bone"))
	gs._add_material_to_stack("dry_rations", 1)  # only the operator eats
	gs._add_dog_card({})
	night()
	check("a dog went hungry: night open", stat("closed_streak") == 0, str(stat("closed_streak")))
	gs.dog_cards.clear()
	food(10)
	night()
	check("fed again: streak 1", stat("closed_streak") == 1)
	# a culture starves
	gs.crafted_cards.append({"id": "tank_s", "type": "tank", "display_name": "Tank", "result": "TANK", "tank_slots": {"culture": {"id": "c", "type": "mealworms", "display_name": "Mealworms", "quantity": 1, "hungry_nights": 1}, "feed": {}, "recipe": {}}, "tank_batch": {}})
	night()
	check("a culture starved: night open", stat("closed_streak") == 0, str(stat("closed_streak")))
	gs.crafted_cards = gs.crafted_cards.filter(func(c): return str(c.id) != "tank_s")
	night()
	# a drone launched
	var tape_id := str(gs.save_programmed_cartridge("OUT", tape_rows(["MOV", "ROT", 4, "MOV", "DIE"])).get("id", ""))
	gs.load_cartridge_into_bot(0, tape_id)
	gs.bot_loadouts[0]["power_charge"] = 50
	gs.bot_loadouts[0]["max_power_charge"] = 50
	var launched: bool = gs.launch_bot(0)
	check("the drone really launched", launched, gs.get_bot_launch_blocker(0))
	night()
	check("a drone went out: night open", stat("closed_streak") == 0, str(stat("closed_streak")))
	check("launch counted", stat("drone_launches") == 3, str(stat("drone_launches")))
	# bark tea
	gs._add_material_card({"type": "steeping_jar", "quantity": 2})
	night()
	check("two jars steeped: bark_tea_made 2", stat("bark_tea_made") == 2, str(stat("bark_tea_made")))
	print("FAILS: %d" % fails)
	quit()
