extends SceneTree
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var Art = load("res://scripts/ui/WorkshopArt.gd")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/instructions/entities.json"))
	var missing: Array = []
	for section in ["materials", "equipment", "locations", "enemies", "drones", "machines", "mechanisms", "structures", "tapes", "resources"]:
		for e in Array(d.get(section, [])):
			var id := str(Dictionary(e).get("id", ""))
			var label := str(Dictionary(e).get("label", id))
			var tex = null
			match section:
				"materials": tex = Art._get_material_texture(id)
				"equipment": tex = Art._get_equipment_texture(id)
				"locations": tex = Art.get_location_texture(id)
				"enemies": tex = Art._get_enemy_texture(id)
				"drones": tex = Art._get_drone_texture(id)
				"machines": tex = Art._get_machine_texture(id)
				"mechanisms", "structures": tex = Art._get_crafted_texture(id)
				"tapes", "resources": tex = "skip"
			if tex == null:
				missing.append("%s|%s|%s" % [section, id, label])
	for m in missing:
		print("MISSING ", m)
	quit()
