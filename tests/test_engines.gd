extends SceneTree

## Headless test of drone engines (#18): tiers, fitting, swapping, tape
## slots, YLD, SNS, save/reload and the legacy-save migration.

var gs
var fails := 0

func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok:
		fails += 1

func rows_of(names: Array) -> Array:
	var codes := {"NOP": 0, "MOV": 1, "ROT": 2, "SNS": 3, "CHG": 4, "SCN": 5, "PCK": 6, "DRP": 7, "OUT": 8, "INC": 9, "DEC": 10, "SET": 11, "YLD": 12, "JNZ": 13, "JMP": 15, "DIE": 17}
	var rows: Array = []
	for item in names:
		var index: int = int(codes[item]) if codes.has(item) else int(item)
		rows.append({"index": index, "bits": PunchEncoding.bits_for_index(index)})
	return rows

func tape(label: String, names: Array) -> String:
	var card: Dictionary = gs.save_programmed_cartridge(label, rows_of(names))
	return str(card.get("id", ""))

func run_bot(index: int, max_steps: int = 60) -> void:
	for _i in range(max_steps):
		if str(gs.bot_loadouts[index].get("outside_status", "")) != "active":
			return
		gs.tick_active_bots()

func spider() -> int:
	for i in range(gs.bot_loadouts.size()):
		if str(gs.bot_loadouts[i].get("drone_type", "")) == "spider":
			return i
	return 0

func give_power(index: int) -> void:
	gs.bot_loadouts[index]["power_charge"] = 50
	gs.bot_loadouts[index]["max_power_charge"] = 50

func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	gs.start_new_run_with_operator("dren")
	for _i in range(20):
		gs.blank_cartridge_slots.append(true)
	var b := spider()
	var engine: Dictionary = gs.get_bot_engine(b)
	check("new run: drone has a CLOCKWORK", str(engine.get("type", "")) == "clockwork", str(engine))
	check("clockwork: 1 tape slot, 0 sensors", Array(engine.get("tapes", [])).size() == 1 and Array(engine.get("sensors", [])).size() == 0)

	# Straight tape runs on CLOCKWORK.
	var straight := tape("OUTBACK", ["MOV", "ROT", 4, "MOV", "DIE"])
	check("load straight tape", gs.load_cartridge_into_bot(b, straight))
	give_power(b)
	check("launch", gs.launch_bot(b), gs.get_bot_launch_blocker(b))
	run_bot(b)
	check("straight tape returns home", str(gs.bot_loadouts[b].get("outside_status", "")) == "returned", str(gs.bot_loadouts[b].get("last_mission_summary", "")))

	# A loop stops a CLOCKWORK with a readable reason.
	gs.unload_bot_cartridge(b)
	var looped := tape("LOOP", ["SET", 2, "DEC", "JNZ", 1, "DIE"])
	check("load loop tape", gs.load_cartridge_into_bot(b, looped))
	give_power(b)
	gs.launch_bot(b)
	run_bot(b)
	var summary := str(gs.bot_loadouts[b].get("last_mission_summary", ""))
	check("clockwork halts on SET with a reason", summary.contains("cannot read") and summary.contains("SET"), summary)

	# Too long a tape is refused.
	gs.unload_bot_cartridge(b)
	var long_names: Array = []
	for _i in range(33):
		long_names.append("NOP")
	var long_tape := tape("LONG", long_names)
	check("33-row tape refused by CLOCKWORK", not gs.load_cartridge_into_bot(b, long_tape))

	# Fit a CAM: the CLOCKWORK comes out as a card holding its tape.
	check("reload straight tape", gs.load_cartridge_into_bot(b, straight))
	var cam_card: Dictionary = gs._add_equipment_card({"type": "loop_engine"})
	var fit: Dictionary = gs.equip_equipment_on_bot(str(cam_card.get("id", "")), b)
	check("CAM fitted via equipment drop", bool(fit.get("ok", false)), str(fit.get("message", "")))
	var old_card: Dictionary = Dictionary(fit.get("engine_card", {}))
	check("old CLOCKWORK comes out as a card", str(old_card.get("type", "")) == "clockwork_engine")
	var old_engine: Dictionary = Dictionary(old_card.get("engine", {}))
	check("old engine card keeps its tape", Array(old_engine.get("tapes", [])).has(straight), str(old_engine))
	var straight_loc := str(gs.programmed_cartridges[gs._get_programmed_cartridge_index(straight)].get("location", ""))
	check("its tape sits in the engine card", straight_loc.begins_with("engine:"), straight_loc)
	check("CAM now empty of tapes", gs.get_bot_loaded_cartridge(b).is_empty())
	check("engine refuses operator slot", not bool(gs.equip_equipment_on_operator(str(old_card.get("id", ""))).get("ok", true)))

	# Coroutines: two tapes alternate with YLD.
	var tape_a := tape("A", ["SET", 3, "YLD", "MOV", "YLD", "ROT", 4, "MOV", "DIE"])
	var tape_b := tape("B", ["SET", 7, "YLD", "SET", 8, "YLD"])
	check("load tape A", gs.load_cartridge_into_bot(b, tape_a))
	check("load tape B into slot 2", gs.load_cartridge_into_bot(b, tape_b))
	var tapes: Array = Array(gs.get_bot_engine(b).get("tapes", []))
	check("both tape slots filled", tapes[0] == tape_a and tapes[1] == tape_b, str(tapes))
	give_power(b)
	gs.launch_bot(b)
	run_bot(b)
	var log_text := ""
	for entry in gs.get_bot_activity_log(b):
		log_text += str(Dictionary(entry).get("message", "")) + "\n"
	check("YLD switched to tape 2", log_text.contains("YLD -> tape 2"))
	check("YLD came back to tape 1", log_text.contains("YLD -> tape 1"))
	check("tape B kept its own ACC (SET 7 then SET 8)", log_text.contains("SET -> ACC 7") and log_text.contains("SET -> ACC 8"))
	check("coroutine run returns home", str(gs.bot_loadouts[b].get("outside_status", "")) == "returned", str(gs.bot_loadouts[b].get("last_mission_summary", "")))

	# SNS: no sensor halts; with a gauge it reads power.
	gs.unload_bot_cartridge(b)
	gs.unload_bot_cartridge(b)
	var sense := tape("SENSE", ["SNS", 0, "DIE"])
	gs.load_cartridge_into_bot(b, sense)
	give_power(b)
	gs.launch_bot(b)
	run_bot(b)
	log_text = ""
	for entry in gs.get_bot_activity_log(b):
		log_text += str(Dictionary(entry).get("message", "")) + "\n"
	check("SNS with no sensor halts", log_text.contains("no sensor in that slot"))
	var gauge: Dictionary = gs._add_equipment_card({"type": "tension_gauge"})
	var sensor_fit: Dictionary = gs.equip_equipment_on_bot(str(gauge.get("id", "")), b)
	check("gauge fitted in sensor slot 0", bool(sensor_fit.get("ok", false)), str(sensor_fit.get("message", "")))
	var whisker: Dictionary = gs._add_equipment_card({"type": "whisker"})
	check("CAM refuses a second sensor", not bool(gs.equip_equipment_on_bot(str(whisker.get("id", "")), b).get("ok", true)))
	give_power(b)
	gs.launch_bot(b)
	run_bot(b)
	log_text = ""
	for entry in gs.get_bot_activity_log(b):
		log_text += str(Dictionary(entry).get("message", "")) + "\n"
	check("SNS 0 reads the gauge (full = 8 after one step)", log_text.contains("TENSION GAUGE -> ACC 8"), log_text.right(300))

	# Save / reload keeps engines, engine cards and tape locations.
	# Save round-trip through the same serializers and normalizers (JSON text).
	var saved_bots: Variant = JSON.parse_string(JSON.stringify(gs._serialize_bot_loadouts()))
	var saved_cards: Variant = JSON.parse_string(JSON.stringify(gs.equipment_cards))
	var saved_tapes: Variant = JSON.parse_string(JSON.stringify(gs.programmed_cartridges))
	for i in range(gs.bot_loadouts.size()):
		gs.bot_loadouts[i] = gs._default_bot_state(i, str(Dictionary(saved_bots[i]).get("drone_type", "")))
		gs._apply_saved_bot_entry(i, Dictionary(saved_bots[i]))
	gs.equipment_cards = gs._normalize_saved_equipment_cards(Array(saved_cards))
	gs.programmed_cartridges = Array(saved_tapes)
	for i in range(gs.programmed_cartridges.size()):
		gs.programmed_cartridges[i]["location"] = "shelf"
	gs._reconcile_engine_tape_locations()
	var reloaded: Dictionary = gs.get_bot_engine(b)
	check("reload: CAM with gauge", str(reloaded.get("type", "")) == "loop" and Array(reloaded.get("sensors", [])).has("gauge"), str(reloaded))
	var clock_index: int = gs._find_equipment_card_index(str(old_card.get("id", "")))
	check("reload: loose CLOCKWORK card still there", clock_index != -1)
	if clock_index != -1:
		check("reload: loose card keeps its tape", Array(Dictionary(gs.equipment_cards[clock_index].get("engine", {})).get("tapes", [])).has(straight))
	straight_loc = str(gs.programmed_cartridges[gs._get_programmed_cartridge_index(straight)].get("location", ""))
	check("reload: tape still in the engine card", straight_loc.begins_with("engine:"), straight_loc)

	# Swap back: the CLOCKWORK brings its tape into the drone; CAM comes out with the gauge.
	var swap: Dictionary = gs.equip_equipment_on_bot(str(old_card.get("id", "")), b)
	check("swap back to CLOCKWORK", bool(swap.get("ok", false)), str(swap.get("message", "")))
	check("drone has the CLOCKWORK's tape again", str(gs.get_bot_loaded_cartridge(b).get("id", "")) == straight)
	var cam_out: Dictionary = Dictionary(swap.get("engine_card", {}))
	check("CAM card keeps the gauge", Array(Dictionary(cam_out.get("engine", {})).get("sensors", [])).has("gauge"))

	# Throwing an engine card away puts its tapes back on the shelf.
	var ext: Dictionary = gs.extract_engine_from_bot(b)
	check("extract engine", bool(ext.get("ok", false)))
	check("no engine: launch blocked", gs.get_bot_launch_blocker(b).begins_with("No engine"), gs.get_bot_launch_blocker(b))
	var ext_card: Dictionary = Dictionary(ext.get("engine_card", {}))
	gs.forget_equipment_card(str(ext_card.get("id", "")))
	straight_loc = str(gs.programmed_cartridges[gs._get_programmed_cartridge_index(straight)].get("location", ""))
	check("discarded engine's tape back on the shelf", straight_loc == "shelf", straight_loc)

	# Legacy save: a bot entry without an engine becomes a CAM holding its tape.
	var legacy := {"drone_type": "spider", "loaded_cartridge_id": straight}
	gs._apply_saved_bot_entry(b, legacy)
	var mig: Dictionary = gs.get_bot_engine(b)
	check("legacy bot migrates to CAM with its tape", str(mig.get("type", "")) == "loop" and Array(mig.get("tapes", [])).has(straight), str(mig))

	var whisker_def: Dictionary = gs._get_research_subject_definition({"kind": "equipment", "type": "whisker"})
	check("whisker has its recipe", Array(whisker_def.get("recipes", [])).size() == 1)
	var bench_def: Dictionary = gs._get_research_subject_definition({"kind": "machine", "type": "bench"})
	check("studying the BENCH lists engines and sensors", Array(bench_def.get("recipes", [])).size() >= 8, str(Array(bench_def.get("recipes", [])).size()))
	check("catalog has the CAM", not ResearchSubjectCatalog.get_subject("equipment_loop_engine").is_empty())
	var legacy_cards: Array = gs._normalize_saved_equipment_cards([{"id": "x1", "type": "cam_engine", "display_name": "Cam Engine", "engine": {"type": "cam", "tapes": [], "sensors": ["gauge"]}}])
	check("saved cam_engine card becomes a LOOP ENGINE", legacy_cards.size() == 1 and str(legacy_cards[0].get("type", "")) == "loop_engine" and str(legacy_cards[0].get("display_name", "")) == "Loop Engine", str(legacy_cards))
	check("its saved cam engine record keeps the gauge", legacy_cards.size() == 1 and Array(Dictionary(legacy_cards[0].get("engine", {})).get("sensors", [])).has("gauge"))
	var legacy_bot: Dictionary = {"drone_type": "spider", "engine": {"type": "cam", "tapes": [""], "sensors": [""]}}
	gs._apply_saved_bot_entry(b, legacy_bot)
	check("saved cam bot engine becomes LOOP", str(gs.get_bot_engine(b).get("type", "")) == "loop")
	print("FAILS ", fails)
	quit()
