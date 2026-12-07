extends SceneTree
## Studying a subject to the end learns its recipe (and its own recipes first).
var fails := 0
var learned := {}
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	gs.deploy_new_run("lera")
	for t in ["fiber", "mushrooms", "mould", "algae"]:
		var id := str(gs._add_material_card({"type": t, "quantity": 3}).get("id"))
		var subj := {"kind": "material", "type": t, "id": id}
		var r := {}
		for i in range(12):
			gs.operator_state["energy"] = 10
			r = gs.study_journal_subject_step(subj)
			if str(r.get("state")) in ["learned", "done", ""]: break
		learned[t] = str(Dictionary(r.get("recipe", {})).get("id", ""))
	gs.invalidate_journal_cache()
	for e in gs.get_journal_display_entries():
		var k := str(e.get("subject_key", ""))
		if k.begins_with("material_"):
			print("  ", k, " locked=", e.get("locked", false), " recipes=", Array(e.get("recipes", [])).size(), " title=", e.get("title"))
	check("FIBER teaches PAPER first", learned.get("fiber") == "fiber_paper", str(learned))
	check("MOULD teaches the mould MEDICINE tank recipe", learned.get("mould") == "tank_mould_medicine_cycle", str(learned))
	check("ALGAE teaches ALGAE CAKE", learned.get("algae") == "algae_algae_cake", str(learned))
	print("FAILS: %d" % fails)
	quit()
