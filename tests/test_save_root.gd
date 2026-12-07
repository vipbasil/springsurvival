extends SceneTree
## Tests write their saves under LASTSPRING_SAVE_ROOT (set by tests/run.sh),
## never into the player's user:// saves.
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func listing(dir: String) -> Array:
	return Array(DirAccess.get_files_at(dir)) if DirAccess.dir_exists_absolute(dir) else []
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	var env := OS.get_environment("LASTSPRING_SAVE_ROOT")
	check("runner gave a save root", not env.is_empty())
	check("SAVE_ROOT follows it", str(gs.SAVE_ROOT) == env, str(gs.get("SAVE_ROOT")))
	check("not the real user:// folder", str(gs.get("SAVE_ROOT")) != "user://")
	check("RUNS_DIR under SAVE_ROOT", str(gs.get("RUNS_DIR")).begins_with(env))
	var real_before := listing("user://runs")
	var run_id: String = gs.deploy_new_run("vega")
	check("run saved under the test root", FileAccess.file_exists("%sruns/%s.json" % [env, run_id]), run_id)
	check("nothing new in the real user://runs", listing("user://runs") == real_before)
	print("FAILS: %d" % fails)
	quit()
