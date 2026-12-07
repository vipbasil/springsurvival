extends SceneTree
## Seedable randomness (#23): the same seed gives the same valley and the
## same rolls; ids built from the clock are not compared.
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func scenario(seed_value: int, profile: String) -> Array:
	gs.seed_rng(seed_value)
	gs.deploy_new_run(profile)
	var out: Array = []
	for s in gs.valley_sites:
		out.append("%s@%s" % [str(s.get("type", "")), str(s.get("position", {}))])
	for i in range(12):
		var drop: Dictionary = gs._roll_location_scavenge_drop("field", 1, "", [], [], 1.0)
		out.append("%s x%d" % [str(drop.get("type", "")), int(drop.get("quantity", 0))])
	for i in range(6):
		var enemy: Dictionary = gs._roll_location_encounter_card("nest", "", 1.0)
		out.append(str(enemy.get("type", "")))
	return out
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	var first := scenario(42, "lera")
	var again := scenario(42, "mira")
	var other := scenario(43, "dren")
	check("same seed: same valley, loot and encounters", first == again, "%d vs %d items" % [first.size(), again.size()])
	check("other seed: something differs", first != other)
	check("the scenario really rolled things", first.size() > 18)
	print("FAILS: %d" % fails)
	quit()
