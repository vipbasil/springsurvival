extends SceneTree
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	gs.deploy_new_run("dren")
	var t0 := Time.get_ticks_usec()
	gs.invalidate_journal_cache(); gs.get_journal_display_entries()
	print("first build ms: ", float(Time.get_ticks_usec() - t0) / 1000.0)
	t0 = Time.get_ticks_usec()
	for i in range(10):
		gs.invalidate_journal_cache(); gs.get_journal_display_entries()
	print("rebuild (warm lookups) ms each: ", float(Time.get_ticks_usec() - t0) / 10000.0)
	t0 = Time.get_ticks_usec()
	for i in range(100):
		gs.get_journal_display_entries()
	print("cached ms each: ", float(Time.get_ticks_usec() - t0) / 100000.0)
	quit()
