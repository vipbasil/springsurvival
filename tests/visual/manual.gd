extends SceneTree
var shot_dir := OS.get_environment("SHOT_DIR")
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(label: String) -> void:
	await frames(3)
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shot_dir, label])
	print("SHOT ", label)
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	var GS = root.get_node("GameState")
	await frames(4)
	GS.deploy_new_run("lera")
	change_scene_to_file("res://scenes/main/ProgrammingMain.tscn")
	await frames(10)
	var bench = current_scene
	await shot("bench")
	bench._open_journal()
	await shot("manual_basic_1")
	var jv = bench.journal_view
	var entries: Array = jv._entries()
	var n := 0
	for i in range(entries.size()):
		if str(Dictionary(entries[i]).get("subject_kind", "")) == "manual":
			n += 1
	print("BASIC MANUAL PAGES ", n)
	jv._page_index = 0
	jv.queue_redraw()
	await shot("index")
	GS._add_equipment_card({"type": "cam_engine"})
	entries = jv._entries()
	var k := 0
	for i in range(entries.size()):
		if str(Dictionary(entries[i]).get("subject_kind", "")) == "manual":
			jv._page_index = i
			jv.queue_redraw()
			k += 1
			await shot("manual_adv_%d" % k)
	print("ADVANCED MANUAL PAGES ", k)
	quit()
