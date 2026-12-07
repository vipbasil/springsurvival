extends SceneTree
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func night() -> void:
	var left: float = float(gs.get_day()) * gs.DAY_LENGTH_SECONDS - gs.get_run_clock() + 0.01
	gs.advance_run_clock(left)
func log_count(text: String) -> int:
	var n := 0
	for line in Array(gs.get_story_log_view().get("lines", [])):
		if str(Dictionary(line).get("text", "")) == text: n += 1
	return n
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.illness_roll_override = 0.99
	# new_run_first_night_trip: a trip on day 1 of a new run opens night 1
	gs.deploy_new_run("dren")
	for i in range(5): gs._add_material_to_stack("dry_rations", 1)
	gs.operator_state["energy"] = 12
	gs.resolve_operator_scan()
	night()
	check("new run, trip on day 1: night 1 is open", int(Dictionary(gs.campaign.stats).get("closed_streak", -1)) == 0, str(Dictionary(gs.campaign.stats).get("closed_streak", -1)))
	# act_line_once_when_only_the_archive_saved
	var run_id: String = gs.deploy_new_run("vega")
	gs.update_campaign()
	gs.save_ark_archive()
	gs.continue_run(run_id)
	gs.update_campaign()
	check("act 1 line written once though only the archive was saved", log_count("First the body: food, warmth, mending. The rest can wait.") == 1, str(log_count("First the body: food, warmth, mending. The rest can wait.")))
	print("FAILS: %d" % fails)
	quit()
