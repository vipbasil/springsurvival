extends SceneTree
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var CG = load("res://scripts/data/CampaignGoals.gd")
	var acts: Array = CG.acts()
	check("3 acts", acts.size() == 3, str(acts.size()))
	var counts := []
	var titles := []
	for a in acts:
		counts.append(Array(a.goals).size())
		titles.append(str(a.title))
		check("act %s has an opening line" % a.title, not Array(a.get("opened_log", [])).is_empty())
	check("goal counts 10/11/5", counts == [10, 11, 5], str(counts))
	check("act titles", titles == ["SURVIVE THE FIRST WEEK", "GO QUIET", "BREAK THE WATCH"], str(titles))
	var all: Array = CG.all_goals()
	var ids := {}
	for g in all:
		ids[str(g.id)] = true
		check("goal %s has a logbook line" % g.id, not Array(g.get("log", [])).is_empty())
		for r in Array(g.get("reward", [])):
			check("goal %s reward type known" % g.id, not str(Dictionary(r).get("type", "")).is_empty() and int(Dictionary(r).get("quantity", 0)) > 0)
	check("26 unique ids", ids.size() == 26 and all.size() == 26, "%d/%d" % [ids.size(), all.size()])
	for nid in ["get_well", "bed_flush", "first_harvest", "put_food_by", "dig_room", "quiet_week", "hold_out", "records"]:
		check("new/moved goal %s present" % nid, ids.has(nid))
	check("records is in Act 2", int(CG.goal_by_id("records").act) == 1)
	var warden: Dictionary = CG.goal_by_id("warden")
	check("warden is last and flagged last", bool(warden.get("last", false)) and str(Array(acts[2].goals)[-1].id) == "warden")
	var gw: Dictionary = Dictionary(CG.goal_by_id("get_well").check)
	var stats := []
	for c in Array(gw.get("any", [])): stats.append(str(Dictionary(c).get("stat", "")))
	check("get_well = any(bark_tea_made, tank_medicine)", stats == ["bark_tea_made", "tank_medicine"], str(gw))
	check("quiet_week = 3 closed nights", Dictionary(CG.goal_by_id("quiet_week").check) == {"stat": "closed_nights_best", "at_least": 3})
	check("hold_out = 7 closed nights", Dictionary(CG.goal_by_id("hold_out").check) == {"stat": "closed_nights_best", "at_least": 7})
	check("step_outside text kept", str(CG.goal_by_id("step_outside").how).begins_with("Put the operator on the ROUTE TABLE"))
	check("warden log has 2+ lines", Array(warden.log).size() >= 2)
	print("FAILS: %d" % fails)
	quit()
