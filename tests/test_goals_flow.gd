extends SceneTree
var gs
var CG
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func satisfy(check_def: Dictionary) -> void:
	if check_def.has("any"):
		satisfy(Dictionary(Array(check_def.any)[0])); return
	if check_def.has("stat"):
		var have := int(Dictionary(gs.campaign.get("stats", {})).get(str(check_def.stat), 0))
		gs.bump_campaign_stat(str(check_def.stat), maxi(int(check_def.at_least) - have, 0)); return
	if check_def.has("place_type"):
		gs.location_cards.append({"id": "loc_%s_%d" % [check_def.place_type, gs.location_cards.size()], "type": str(check_def.place_type), "position": {"x": 0, "y": gs.location_cards.size()}}); return
	if check_def.has("locations"):
		while gs.location_cards.size() < int(check_def.locations):
			gs.location_cards.append({"id": "loc_f_%d" % gs.location_cards.size(), "type": "field", "position": {"x": 1, "y": gs.location_cards.size()}})
func complete(goal_id: String) -> void:
	satisfy(Dictionary(CG.goal_by_id(goal_id).check))
func done() -> Array:
	return Array(gs.campaign.get("done", []))
func log_count(text: String) -> int:
	var n := 0
	for line in Array(gs.get_story_log_view().get("lines", [])):
		if str(Dictionary(line).get("text", "")) == text: n += 1
	return n
func act_goal_ids(act: int) -> Array:
	var ids := []
	for g in Array(Dictionary(CG.acts()[act]).goals): ids.append(str(g.id))
	return ids
func fresh() -> void:
	gs.deploy_new_run("vega")
	gs.location_cards.clear()
	gs.update_campaign()
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	CG = load("res://scripts/data/CampaignGoals.gd")
	# any_order
	fresh()
	check("act 1 opening line written once", log_count("First the body: food, warmth, mending. The rest can wait.") == 1)
	complete("make_medicine")
	gs.update_campaign()
	complete("step_outside")
	gs.update_campaign()
	check("any order: MAKE MEDICINE then STEP OUTSIDE", done() == ["make_medicine", "step_outside"], str(done()))
	check("NOW = first open goal of act 1 in list order", str(gs.get_first_open_goal().get("id", "")) == "drone_scan", str(gs.get_first_open_goal().get("id", "")))
	check("future acts hidden", Array(gs.get_campaign_view().acts).size() == 1 and gs.get_current_act() == 0)
	# future_early + tick_once_across_act_open
	complete("bed_flush")
	gs.update_campaign()
	check("future goal not ticked while its act is closed", not done().has("bed_flush"))
	var fert0: int = gs._get_total_material_quantity("fertiliser")
	for gid in act_goal_ids(0): complete(gid)
	var ticked: Array = gs.update_campaign()
	gs.update_campaign(); gs.update_campaign()
	check("act 1 complete -> act 2 open", gs.get_current_act() == 1, str(gs.get_current_act()))
	check("early act-2 goal ticked as act 2 opened, in the same call", done().has("bed_flush") and ticked.any(func(g): return str(g.id) == "bed_flush"))
	check("its reward paid once", gs._get_total_material_quantity("fertiliser") == fert0 + 1, "%d -> %d" % [fert0, gs._get_total_material_quantity("fertiliser")])
	check("its line written once", log_count("Mushrooms came up in the crate. They grew on what I threw away.") == 1)
	check("act 2 opening line once", log_count("I can live here. Now I must live here without being heard.") == 1)
	check("done has no duplicates", done().size() == Dictionary(Array(done()).reduce(func(a, x): a[x] = true; return a, {})).size())
	check("view shows acts 1 and 2", Array(gs.get_campaign_view().acts).size() == 2)
	# any_check
	fresh()
	gs.bump_campaign_stat("tank_medicine", 1)
	gs.update_campaign()
	check("GET WELL ticks with grown medicine", done().has("get_well"))
	fresh()
	gs.bump_campaign_stat("bark_tea_made", 1)
	gs.update_campaign()
	check("GET WELL ticks with bark tea", done().has("get_well"))
	# warden_waits
	fresh()
	gs.bump_campaign_stat("defeated_warden", 1)
	for a in range(3):
		for gid in act_goal_ids(a):
			if gid != "warden": complete(gid)
		gs.update_campaign()
		if a < 2: check("warden not ticked before the end (act %d)" % (a + 1), not done().has("warden"))
	gs.update_campaign()
	check("warden ticks last", done().size() > 0 and str(done()[-1]) == "warden" and done().has("hold_out"), str(done().slice(-3)))
	check("campaign complete", gs.is_campaign_complete() and gs.get_current_act() == 2)
	check("NOW empty when all done", gs.get_first_open_goal().is_empty())
	# migrations
	fresh()
	var lines0: int = Array(gs.get_story_log_view().get("lines", [])).size()
	gs.campaign = gs._normalize_campaign({"goals_version": 4, "goal_index": 10})
	gs.update_campaign()
	check("migrate v4 index 10 -> act 2 (index 1)", gs.get_current_act() == 1, str(gs.get_current_act()))
	check("v4 act 2: get_well done silently", done().has("get_well") and done().has("survive_visit") and not done().has("arm"))
	check("v4 act 2: no new logbook lines", Array(gs.get_story_log_view().get("lines", [])).size() == lines0, "%d -> %d" % [lines0, Array(gs.get_story_log_view().get("lines", [])).size()])
	gs.campaign = gs._normalize_campaign({"goals_version": 4, "goal_index": 15})
	check("migrate v4 index 15 -> act 3 (index 2)", gs.get_current_act() == 2, str(gs.get_current_act()))
	check("v4 act 3: act-2 new goals done, hold_out open", done().has("quiet_week") and done().has("dig_room") and not done().has("hold_out") and done().has("mantis"))
	gs.campaign = gs._normalize_campaign({"goals_version": 3, "goal_index": 8})
	check("migrate v3 index 8 (already Act 2) -> act 2", gs.get_current_act() == 1, str(gs.get_current_act()))
	gs.campaign = gs._normalize_campaign({"goals_version": 1, "goal_index": 9})
	check("migrate v1 index 9 -> not act 1 regression past its done goals", done().has("tank") and done().has("grow_food"), str(done()))
	var lines1: int = Array(gs.get_story_log_view().get("lines", [])).size()
	gs.campaign = gs._normalize_campaign({"goals_version": 4, "goal_index": 18})
	gs.update_campaign()
	check("migrate finished v4 -> complete", gs.is_campaign_complete() and gs.get_current_act() == 2)
	check("finished: no new lines", Array(gs.get_story_log_view().get("lines", [])).size() == lines1)
	# save_reload
	var run_id: String = gs.deploy_new_run("vega")
	gs.location_cards.clear()
	gs.update_campaign()
	for gid in act_goal_ids(0): complete(gid)
	gs.update_campaign()
	var before := done().duplicate()
	gs.save_programmed_cartridges()
	gs.continue_run(run_id)
	check("done list survives save + reload", done() == before, str(done().size()))
	gs.update_campaign()
	check("no act line written twice after reload", log_count("I can live here. Now I must live here without being heard.") == 1)
	print("FAILS: %d" % fails)
	quit()
