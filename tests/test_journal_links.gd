extends SceneTree
## Every new subject has a journal page and teaches the right recipes.
var fails := 0
var seen := {}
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
	var subjects := ["material_algae_cake", "material_fertiliser", "material_mould", "material_steeping_jar", "material_bark_tea", "material_vegetables", "material_seeds", "material_preserves", "material_waste", "location_garden", "mechanism_mushroom_bed", "mechanism_fermenting_jar", "structure_shelter_panel", "structure_room", "equipment_shovel", "material_metal", "material_fiber", "mechanism_tank"]
	for key in subjects:
		var in_catalog: bool = not gs.ResearchSubjectCatalogData.get_subject(key).is_empty()
		var d: Dictionary = gs._get_research_subject_definition_by_key(key)
		var recipes: Array = []
		for r in gs._get_loaded_research_recipes(key):
			recipes.append(str(Dictionary(r).get("result", "")))
		var how := ""
		for sec in Array(d.get("notes_sections", [])):
			if str(Dictionary(sec).get("title", "")).contains("HOW"): how = "how-it-works"
		seen[key] = {"catalog": in_catalog, "title": str(d.get("title", "")), "teaches": recipes}
		check("%s has a catalog page" % key, in_catalog and not str(d.get("title", "")).is_empty())
	check("SHOVEL teaches ROOM", "ROOM" in Array(seen["equipment_shovel"].teaches))
	check("MOULD teaches MEDICINE", "MEDICINE" in Array(seen["material_mould"].teaches))
	check("STEEPING JAR has its own page", seen["material_steeping_jar"].title == "STEEPING JAR")
	print("FAILS: %d" % fails)
	quit()
