extends SceneTree
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	for d in [0.0, 1.0, 1.41, 2.0, 3.0, 3.2]:
		print("d=", d, " chance=", gs.butterfly_scan_chance(d))
	quit()
