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
	print("SHOT ", label, "  crumb=", ws._journal_nav.breadcrumb(ws._get_journal_display_entries()), " note=", ws._journal_nav.note)
func click(action: String, arg = null) -> bool:
	for h in ws._journal_hits:
		if str(h.get("action", "")) == action and (arg == null or str(h.get("arg", "")) == str(arg)):
			ws._handle_journal_modal_click(Rect2(h["rect"]).get_center())
			await frames(2)
			return true
	print("NO HIT ", action, " ", arg)
	return false
func learn(subject_key: String, recipe_id: String) -> void:
	var index: int = GS._get_journal_entry_index(subject_key)
	if index == -1:
		GS._seed_journal_subject(subject_key, false)
		index = GS._get_journal_entry_index(subject_key)
	var recipe: Dictionary = GS._get_loaded_recipe_by_id(recipe_id)
	var entry: Dictionary = GS.journal_entries[index]
	var recipes: Array = Array(entry.get("recipes", []))
	recipes.append({"id": recipe_id, "result": recipe.get("result"), "formula_parts": recipe.get("formula_parts"), "unread": true})
	entry["recipes"] = recipes
	GS.journal_entries[index] = entry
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
	learn("material_fiber", "fiber_paper")
	learn("material_biomass", "biomass_dry_rations")
	learn("material_biomass", "biomass_growth_medium")
	learn("material_metal", "knife_field_blade")
	GS._seed_journal_subject("material_bone", true)
	GS._add_material_to_stack("fiber", 2)
	GS._add_material_to_stack("biomass", 2)
	ws._open_journal_on("")
	await shot("k1_now")
	await click("tab", "materials")
	await shot("k2_grid")
	await click("filter", "make")
	await shot("k3_grid_canmake")
	await click("filter", "all")
	await click("open", "material_biomass")
	await shot("k4_biomass")
	await click("unknown")
	await shot("k5_unknown_note")
	await click("open", "location_pond")
	await shot("k6_pond")
	await click("back")
	await shot("k7_back_biomass")
	await click("tab", "manual")
	await shot("k8_manual_contents")
	await click("open")
	await click("next")
	await shot("k9_manual_clockwork")
	await click("tab", "goals")
	await shot("k10_goals")
	quit()
