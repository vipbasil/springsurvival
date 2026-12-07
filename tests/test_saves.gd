extends SceneTree
## Safe saves (#23 step 1): versioned, atomic with a .bak, recover from the
## backup, never overwrite a damaged save, nothing leaks between runs.
var gs
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
func text_of(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
func parsed(path: String) -> Variant:
	return JSON.parse_string(text_of(path))
func qty(t: String) -> int:
	return gs._get_total_material_quantity(t)
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	# round_trip
	var a: String = gs.deploy_new_run("vega")
	gs._add_material_card({"type": "fiber", "quantity": 7})
	gs.save_programmed_cartridges()
	var fiber_a := qty("fiber")
	var path_a: String = gs._get_run_save_path(a)
	check("run file has save_version 2", int(Dictionary(parsed(path_a)).get("save_version", 0)) == 2)
	check("continue A", gs.continue_run(a) and qty("fiber") == fiber_a, str(qty("fiber")))
	check("archive has archive_version 1", int(Dictionary(parsed(gs.ARK_ARCHIVE_PATH)).get("archive_version", 0)) == 1)
	# old_save_loads (no save_version)
	var old := Dictionary(parsed(path_a))
	old.erase("save_version")
	put(path_a, JSON.stringify(old))
	check("a save without save_version loads", gs.continue_run(a) and qty("fiber") == fiber_a)
	# a .bak appears on the first save after a load
	gs.save_programmed_cartridges()
	check(".bak written on the first save after a load", FileAccess.file_exists(path_a + ".bak"))
	# interrupted_write_keeps_old_save: a leftover .tmp with garbage
	put(path_a + ".tmp", "{garbage")
	check("a leftover .tmp is ignored", gs.continue_run(a) and qty("fiber") == fiber_a)
	# bak_recovers: corrupt main, good .bak
	var bak_before := text_of(path_a + ".bak")
	put(path_a, "{not json")
	check("damaged main + good .bak: continue works", gs.continue_run(a) and qty("fiber") == fiber_a)
	check("the good .bak is not replaced by the damaged main", text_of(path_a + ".bak") == bak_before)
	gs.save_programmed_cartridges()
	check("the next save writes a good main file", typeof(parsed(path_a)) == TYPE_DICTIONARY)
	check("... and still keeps a good .bak", typeof(parsed(path_a + ".bak")) == TYPE_DICTIONARY)
	# backup_only_run: main missing, .bak present
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_a))
	var listed := false
	for r in gs.get_saved_runs():
		if str(r.run_id) == a: listed = true
	check("a run with only its .bak is listed", listed)
	check("... and continues", gs.continue_run(a) and qty("fiber") == fiber_a)
	# non_object_save_is_damaged
	var b: String = gs.deploy_new_run("mira")
	var path_b: String = gs._get_run_save_path(b)
	put(path_b, "[]")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_b + ".bak"))
	check("non-object save: continue fails", not gs.continue_run(b))
	check("... no active run left behind", str(gs.active_run_id) == "")
	gs.save_programmed_cartridges()
	check("... and the file is not overwritten", text_of(path_b) == "[]", text_of(path_b).left(40))
	var status := ""
	for r in gs.get_saved_runs():
		if str(r.run_id) == b: status = str(r.get("status", ""))
	check("the damaged run is listed as damaged", status == "damaged", status)
	# damaged_then_new_run
	var c: String = gs.deploy_new_run("dren")
	check("after a damaged run, a new run deploys", not c.is_empty())
	gs._add_material_card({"type": "bone", "quantity": 5})
	gs.save_programmed_cartridges()
	var bone_c := qty("bone")
	check("... saves, and continues", gs.continue_run(c) and qty("bone") == bone_c)
	# no_state_leaks_between_runs
	gs._add_dog_card({})
	gs.crafted_cards.append({"id": "structure_r1", "type": "room", "display_name": "Room", "result": "ROOM", "stored_cards": [], "captive_enemy": {}})
	gs.set_operator_room("structure_r1")
	gs.save_programmed_cartridges()
	check("C has a dog and the operator in a room", gs.dog_cards.size() == 1 and gs.get_operator_room() == "structure_r1")
	gs.continue_run(a)
	check("switching to A: no dog, no rooms, operator in the shelter", gs.dog_cards.is_empty() and gs.card_rooms.is_empty() and str(gs.operator_room) == "", "%d dogs, room '%s'" % [gs.dog_cards.size(), gs.operator_room])
	# archive_damaged_moved_aside
	put(gs.ARK_ARCHIVE_PATH, "{broken archive")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.ARK_ARCHIVE_PATH + ".bak"))
	gs._load_ark_archive()
	gs.save_programmed_cartridges()
	var aside := false
	for f in DirAccess.get_files_at(gs.SAVE_ROOT):
		if f.begins_with("ark_archive.damaged_") and FileAccess.get_file_as_string(gs.SAVE_ROOT + f) == "{broken archive": aside = true
	check("a damaged archive is kept aside before a new one is written", aside)
	check("... and a valid archive exists again", typeof(parsed(gs.ARK_ARCHIVE_PATH)) == TYPE_DICTIONARY)
	# wrong_shape_object_is_damaged: an object whose keys have the wrong types
	var d: String = gs.deploy_new_run("vega")
	var path_d: String = gs._get_run_save_path(d)
	put(path_d, '{"cartridges": "oops", "material_cards": 5}')
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_d + ".bak"))
	check("wrong-shape save: continue fails", not gs.continue_run(d))
	gs.save_programmed_cartridges()
	check("... and it is not overwritten", text_of(path_d) == '{"cartridges": "oops", "material_cards": 5}')
	# newer_version_is_not_downgraded
	var e: String = gs.deploy_new_run("mira")
	var path_e: String = gs._get_run_save_path(e)
	var newer := Dictionary(parsed(path_e))
	newer["save_version"] = 99
	newer["from_the_future"] = true
	put(path_e, JSON.stringify(newer))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_e + ".bak"))
	check("a save from a newer version is not loaded", not gs.continue_run(e))
	gs.save_programmed_cartridges()
	check("... and keeps its version and keys", int(Dictionary(parsed(path_e)).get("save_version", 0)) == 99 and Dictionary(parsed(path_e)).has("from_the_future"))
	# legacy_migration_never_overwrites_a_run
	put(gs.LEGACY_SAVE_PATH, JSON.stringify({"operator_state": {"profile_id": "lera"}, "run_meta": {}}))
	var stamp_iso := Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(gs.LEGACY_SAVE_PATH))
	var legacy_id := "lera_%s" % stamp_iso.replace(":", "").replace("-", "").replace("T", "_")
	put(gs._get_run_save_path(legacy_id), '{"save_version": 2, "played_since": true}')
	gs._migrate_legacy_save()
	check("a retried legacy migration leaves the existing run alone", Dictionary(parsed(gs._get_run_save_path(legacy_id))).has("played_since"))
	print("FAILS: %d" % fails)
	quit()
