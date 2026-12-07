extends SceneTree
var shot_dir := OS.get_environment("SHOT_DIR")
var ws
var GS
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(label: String) -> void:
	ws.queue_redraw()
	await frames(3)
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shot_dir, label])
	print("SHOT ", label, "  crumb=", ws._journal_nav.breadcrumb(ws._get_journal_display_entries()), " hist=", ws._journal_nav.history.size())
func click(action: String, arg = null) -> bool:
	for h in ws._journal_hits:
		if str(h.get("action", "")) == action and (arg == null or str(h.get("arg", "")) == str(arg)):
			ws._handle_journal_modal_click(Rect2(h["rect"]).get_center())
			await frames(2)
			return true
	print("NO HIT ", action, " ", arg)
	return false
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	GS = root.get_node("GameState")
	await frames(4)
	GS.deploy_new_run("lera")
	change_scene_to_file("res://scenes/main/Main.tscn")
	await frames(12)
	ws = current_scene
	ws._open_journal_on("")
	await shot("j1_goals")
	await click("tab", "materials")
	await shot("j2_materials_grid")
	await click("open")
	await shot("j3_subject")
	await click("next")
	await shot("j4_next_subject")
	await click("tab", "manual")
	await shot("j5_manual")
	await click("next")
	await shot("j6_manual_next")
	await click("tab", "log")
	await shot("j7_log")
	await click("back")
	await shot("j8_back")
	await click("tab", "places")
	await shot("j9_places")
	await click("tab", "creatures")
	await shot("j10_creatures")
	change_scene_to_file("res://scenes/main/ProgrammingMain.tscn")
	await frames(10)
	var bench = current_scene
	bench._open_journal()
	await frames(3)
	root.get_viewport().get_texture().get_image().save_png("%s/j11_bench.png" % shot_dir)
	print("BENCH section=", bench.journal_view._nav.section)
	quit()
