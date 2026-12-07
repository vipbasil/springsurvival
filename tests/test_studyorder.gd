extends SceneTree
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func study(gs, t: String) -> Dictionary:
	var id := str(gs._add_material_card({"type": t, "quantity": 1}).get("id"))
	var r := {}
	for i in range(20):
		gs.operator_state["energy"] = 12
		r = gs.study_journal_subject_step({"kind": "material", "type": t, "card_id": id})
		if str(r.get("state")) in ["learned", "done", ""]: break
	return r
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	gs.deploy_new_run("vega")
	var r := study(gs, "metal")
	check("first METAL study teaches the SHOVEL", str(Dictionary(r.get("recipe", {})).get("result")) == "SHOVEL", str(Dictionary(r.get("recipe", {})).get("result")))
	r = study(gs, "metal")
	check("second METAL study goes on with the list", str(r.get("state")) == "learned" and str(Dictionary(r.get("recipe", {})).get("result")) != "SHOVEL", str(Dictionary(r.get("recipe", {})).get("result")))
	r = study(gs, "fiber")
	check("first FIBER study still teaches its own (PAPER, STEEPING JAR)", str(Dictionary(r.get("recipe", {})).get("result")) in ["PAPER", "STEEPING JAR"], str(Dictionary(r.get("recipe", {})).get("result")))
	print("FAILS: %d" % fails)
	quit()
